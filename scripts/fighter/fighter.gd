extends CharacterBody3D
const S=preload("res://scripts/fighter/fighter_state_machine.gd")
var fsm=S.new()
var hit=preload("res://scripts/fighter/hitbox.gd").new()
var hurt=preload("res://scripts/fighter/hurtbox.gd").new()
var visual=preload("res://scenes/fighter/articulated_rig.tscn").instantiate()
var face:=1
var clock:=0
# Fixed-tick samples for rendering. Body, hitboxes and combat clock stay authoritative.
var previous_position:=Vector3.ZERO
var previous_clock:=0
var previous_progress:=0.
var previous_weight:=0.
var previous_key:=""
var pose_key:=""
var pose_progress:=0.
var hp:=100
var weapon
var move
var buffer:=""
var ttl:=0
var chain:=0
var combo:=0
var best:=0
var damage:=0
var low:=false
var advantage:=0
var recoil:=0.0
var guard:=false
func _ready():
	axis_lock_linear_z=true
	add_child(visual)
	var shadow=MeshInstance3D.new()
	shadow.mesh=QuadMesh.new()
	shadow.scale=Vector3(2.03,.145,1)
	shadow.material_override=ShaderMaterial.new()
	shadow.material_override.shader=preload("res://assets/shaders/contact_shadow.gdshader")
	add_child(shadow)
	shadow.name="Shadow"
	add_child(hit)
	add_child(hurt)
func setup(id,w,training_dummy=false,model_id=""):
	hit.setup(1 if id==0 else 4,8 if id==0 else 2)
	hurt.setup(2 if id==0 else 8,4 if id==0 else 1)
	visual.setup_kid(id==1 or training_dummy,model_id)
	equip(w)
	reset(id)
var power=1.0
var chip=0
var burn=0
var side_effect=""
var blessing=0
var scorch_source:WeakRef
const YAKKU_DURATION=8*60
var yakku_ticks=0
var yakku_used=false
var weapon_variant=-1
var empowered_strike=false

func awaken():
	if yakku_used or hp<=0 or fsm.duration>0 or position.y>0: return false
	yakku_used=true
	yakku_ticks=YAKKU_DURATION
	change_form(true)
	return true

func change_form(awakened):
	visual.setup_kid(awakened)
	visual.equip(weapon,weapon_variant)
	refresh()
	set_devil(awakened or blessing<0)
	if awakened:
		visual.Cel.set_parameter(visual,"key_tint",Color("ff8127"))
		visual.Cel.set_parameter(visual,"rim_strength",[0.,.55,.9][GameManager.quality])

func end_yakku():
	if yakku_ticks>0:
		yakku_ticks=0
		change_form(false)

func advance_yakku(practice):
	if yakku_ticks==1:
		end_yakku()
		yakku_used=!practice
	elif yakku_ticks>1:
		yakku_ticks-=1

func empowered(base):
	var strike=base.duplicate()
	strike.startup_frames=maxi(2,roundi(base.startup_frames*.8))
	strike.damage=roundi(base.damage*1.3)
	strike.chip_damage+=3
	var extra=base.hitbox_size.x*.15
	strike.hitbox_size.x+=extra
	strike.hitbox_offset.x+=extra*.5
	return strike

var devil_form=false
func set_devil(on):
	devil_form=on
	visual.Cel.set_parameter(visual,"rim_color",Color("ff4214" if on else "95e4ff"))
func flash(on):
	visual.Cel.set_parameter(visual,"hit_flash",1.0 if on else 0.0)
func attune(cursed):
	set_devil(cursed)
	blessing=-1 if cursed else 1
	weapon=weapon.duplicate()
	weapon.trail_color=Color("ff3818" if cursed else "a1eaff")
	for slot in ["light_neutral","light_forward","heavy_neutral","heavy_low","kick","jump_attack","throw_move"]:
		var m=weapon.get(slot).duplicate()
		if cursed:
			m.chip_damage+=2
			m.recovery_frames+=4
		else:
			m.startup_frames=maxi(2,m.startup_frames-1)
		weapon.set(slot,m)
func equip(w):
	end_yakku()
	blessing=0
	var variants={"blessed":["kastane","Exorcist’s Kastane",6],"staff":["lansa","Staff",7],"sickle":["kastane","Sickle",8]}
	var variant=variants.get(w)
	if variant: w=variant[0]
	weapon=load("res://resources/weapons/"+w+".tres")
	if variant:
		weapon=weapon.duplicate()
		weapon.weapon_name=variant[1]
		weapon.trail_color=Color("ffcf55") if variant[2]==6 else Color("91e1ff")
	weapon_variant=variant[2] if variant else -1
	visual.equip(weapon,weapon_variant)
	refresh()
	set_devil(visual.devil_rig)
func reset(id):
	end_yakku()
	yakku_used=false
	empowered_strike=false
	face=1-id*2
	position=Vector3(-face*2.4,0,0)
	velocity=Vector3.ZERO
	recoil=0
	hp=100
	burn=0
	side_effect=""
	move=null
	guard=false
	low=false
	combo=0
	chain=0
	ttl=0
	buffer=""
	fsm.enter(S.IDLE)
	hit.enable(false)
	walk(0,face)
	refresh()
	snapshot_pose()
func walk(direction:int,side:int):
	if position.y<=0:
		face=side
		visual.rotation.y=0 if side==1 else PI
		velocity.x=direction*(3.6 if direction==side else 2.45)
	position.x=clampf(position.x+(velocity.x+recoil)/60,-5.45,5.45)
	recoil*=.85
	position.y=maxf(0,position.y+velocity.y/60)
	velocity.y=velocity.y-0.48 if position.y>0 else 0
	global_position.z=0
func queue(action:String):
	if action!="":
		buffer=action
		ttl=8
func read_keys():
	var action=""
	if Input.is_action_just_pressed("jump"): action="jump"
	if Input.is_action_just_pressed("kick"): action="kick"
	if Input.is_action_just_pressed("light"): action="light_forward" if axis()==face else "light_neutral"
	if Input.is_action_just_pressed("heavy"): action="heavy_low" if Input.is_action_pressed("down") else "heavy_neutral"
	if Input.is_action_just_pressed("grab") or (action.begins_with("light") and Input.is_action_pressed("heavy")) or (action.begins_with("heavy") and Input.is_action_pressed("light")): action="throw_move"
	queue(action)
func axis():
	return int(Input.is_action_pressed("right"))-int(Input.is_action_pressed("left"))
func stunned():
	return fsm.state in [S.HITSTUN,S.KNOCKDOWN,S.KO]
func active():
	return fsm.state==S.ATTACK and fsm.frame>=move.startup_frames and fsm.frame<move.startup_frames+move.active_frames
func advance_idle():
	snapshot_pose()
	clock+=1
	refresh()

func snapshot_pose():
	previous_position=position
	previous_clock=clock
	previous_key=pose_key
	previous_progress=pose_progress
	previous_weight=visual.strike_weight

func render_between_ticks(fraction:float):
	# Apply the displacement to the art only. Keep the ground shadow on the floor.
	visual.position=previous_position.lerp(position,fraction)-position
	$Shadow.position.x=visual.position.x
	# Never blend across a new move, a cancel or a state change.
	if previous_key!=pose_key or pose_progress<previous_progress: return
	var weight=visual.strike_weight
	visual.strike_weight=lerpf(previous_weight,weight,fraction)
	visual.pose(pose_key,lerpf(previous_progress,pose_progress,fraction),
		lerpf(previous_clock,clock,fraction),false)
	visual.strike_weight=weight

func tick(other,dir:int,down:bool):
	snapshot_pose()
	clock+=1
	var was_airborne=position.y>0
	if burn>0:
		burn-=1
		if burn%15==0 and hp>1:
			hp-=1
			var source=scorch_source.get_ref()
			if source: source.damage+=1
	fsm.frame+=1
	if fsm.duration>0 and fsm.frame>=fsm.duration:
		if fsm.state==S.KNOCKDOWN: fsm.enter(S.WAKEUP,13)
		else: fsm.enter(S.IDLE)
	if fsm.state!=S.KO:
		var free=fsm.duration==0
		var cancel=fsm.state==S.ATTACK and hit.already_hit and fsm.frame<move.startup_frames+move.active_frames+7 and chain<(4 if weapon.style in ["kinissa","pandam"] else 3) and StringName(buffer) in move.can_cancel_into
		if free:
			if position.y==0: face=1 if other.position.x>=position.x else -1
			low=down and position.y==0
			guard=dir==-face and position.y==0
			var next=S.IDLE
			if position.y>0: next=S.JUMP
			elif guard and other.fsm.state==S.ATTACK: next=S.BLOCK_LOW if low else S.BLOCK_HIGH
			elif low: next=S.CROUCH
			elif dir!=0: next=S.WALK_FORWARD if dir==face else S.WALK_BACK
			if fsm.state!=next: fsm.enter(next)
		if ttl>0 and (free or cancel):
			if buffer=="jump":
				if position.y==0:
					GameManager.sound("jump")
					velocity.y=8.65
					velocity.x=dir*4.5
					position.y=.001
					fsm.enter(S.JUMP)
					ttl=0
			else:
				side_effect=""
				chain=chain+1 if cancel else 1
				move=weapon.get("jump_attack" if position.y>0 else buffer)
				empowered_strike=yakku_ticks>0 and move.animation_name!=&"throw_move"
				if empowered_strike: move=empowered(move)
				fsm.enter(S.ATTACK,move.startup_frames+move.active_frames+move.recovery_frames)
				hit.already_hit=false
				guard=false
				low=move.animation_name==&"heavy_low"
				ttl=0
		ttl=maxi(0,ttl-1)
		if fsm.state==S.ATTACK and move.animation_name==&"light_forward" and fsm.frame<move.startup_frames: recoil=face*float({"kinissa":5.4,"lansa":.45,"ethunu":0.0,"pandam":3.4}.get(weapon.style,2.2))
		walk(dir if fsm.state in [S.WALK_FORWARD,S.WALK_BACK] else 0,face)
	if was_airborne and position.y==0 and !stunned(): GameManager.sound("land")
	if fsm.state==S.KNOCKDOWN and fsm.frame==9: GameManager.sound("knockdown")
	refresh()
func refresh():
	visual.position=Vector3.ZERO
	$Shadow.position=Vector3(0,-position.y,-.05)
	var h=1.47 if low else 2.47
	hurt.fit(Vector3(0,h/2,0),Vector3(.62,h,.8))
	hit.enable(active())
	visual.strike_weight=0.
	var key=S.NAMES[fsm.state]
	var t=float(fsm.frame)/maxi(1,fsm.duration-1)
	if fsm.state==S.JUMP:
		# Jump is untimed in the FSM. Velocity tracks the physics arc even
		# when the fighter returns to jump after an aerial attack.
		t=clampf((8.65-velocity.y)/17.3,0.,1.)
	if fsm.state==S.ATTACK:
		key=String(move.animation_name)
		var frames=move.startup_frames+move.active_frames+move.recovery_frames
		t=float(fsm.frame)/maxi(1,frames-1)
		# Aim only the prop, never the bones or collision shapes. The supplied
		# general clips have no weapon-specific wrist orientation.
		var wind=smoothstep(0.,float(move.startup_frames),float(fsm.frame))
		var recover=smoothstep(float(move.startup_frames+move.active_frames),float(frames),float(fsm.frame))
		visual.strike_weight=wind*(1.-recover)
		visual.strike_target=move.hitbox_offset+Vector3.RIGHT*move.hitbox_size.x*.32
		if active(): hit.fit(move.hitbox_offset*Vector3(face,1,0),move.hitbox_size)
	if fsm.state==S.KO: t=minf(1,fsm.frame/32.0)
	pose_key=key
	pose_progress=t
	visual.pose(key,t,clock)
func connects(o):
	return hit.touches(o.hurt) and o.fsm.state not in [S.KNOCKDOWN,S.WAKEUP,S.KO] and (move.animation_name!=&"throw_move" or o.position.y==0)
func strike(o,sandbox=false):
	hit.already_hit=true
	var blocked=o.guard and move.animation_name!=&"throw_move" and (move.hit_level==1 or (move.hit_level==2)==o.low)
	var bonus=1.25 if weapon.weapon_name=="Exorcist’s Kastane" else 1.
	var loss=move.chip_damage+chip if blocked else roundi(move.damage*power*bonus)
	if blocked and o.blessing==1: loss=maxi(0,loss-1)
	var blade=move.animation_name in [&"light_neutral",&"light_forward",&"heavy_neutral",&"heavy_low"]
	var broken=blocked and (weapon.style=="keththa" or empowered_strike) and move.animation_name==&"heavy_neutral"
	if blocked and weapon.style=="ethunu" and blade and absf(position.x-o.position.x)<1.8:
		fsm.duration+=16
		side_effect="Recoil"
	if weapon.style=="pandam" and blade:
		o.burn=45
		o.scorch_source=weakref(self)
	o.hp=maxi(1 if sandbox else 0,o.hp-loss)
	damage+=loss
	combo=0 if blocked else (combo+1 if o.fsm.state==S.HITSTUN else 1)
	best=maxi(best,combo)
	var stun=move.blockstun_frames if blocked else move.hitstun_frames
	advantage=stun-(fsm.duration-fsm.frame)
	o.recoil=face*move.knockback.x*(.5 if blocked else 1.0)
	o.velocity.x=0
	if !blocked or broken:
		o.velocity.y=move.knockback.y
		o.guard=false
	o.hit.enable(false)
	o.low=false
	if o.hp==0: o.fsm.enter(S.KO)
	elif broken: o.fsm.enter(S.KNOCKDOWN,stun)
	elif blocked: o.fsm.enter(S.BLOCKSTUN,stun)
	else: o.fsm.enter(S.KNOCKDOWN if move.causes_knockdown else S.HITSTUN,stun)
	var impact="hit"
	if broken: impact="guard_break"
	elif blocked: impact="guard"
	elif move.animation_name==&"throw_move": impact="throw"
	elif blade and weapon.style=="pandam": impact="hit_fire"
	elif str(move.animation_name).begins_with("heavy") or devil_form: impact="hit_heavy"
	elif blade and weapon.style!="unarmed": impact="hit_blade"
	GameManager.sound(impact)
	o.refresh()
	return blocked and !broken