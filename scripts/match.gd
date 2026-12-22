extends Node
const Fighter=preload("res://scenes/fighter/fighter.tscn")
const AI=preload("res://scripts/fighter/fighter_ai.gd")
var arena=preload("res://scenes/arena/dojo_arena.tscn").instantiate()
var cam=arena.cam
var a=Fighter.instantiate()
var b=Fighter.instantiate()
var fighters=[a,b]
var impact=preload("res://scripts/vfx/impact_frame.gd").new()
var ui=CanvasLayer.new()
var fx=Node2D.new()
var hud=preload("res://scenes/ui/hud.tscn").instantiate()
var story=GameManager.story
var ai
var wins=[0,0]
var practice:=false
var dummy:=0
var time:=5940
var stop:=0
var wait:=0
var stage:="intro"
var pause_menu
var yakku_request=false
var winner
var flashed
var flash_ticks=0
var interpolating=false
func _ready():
	practice=GameManager.training
	GameManager.play_music(GameManager.SHRINE if practice else GameManager.DRUMS)
	arena.initial_theme=story.act()+1 if story.active else (0 if practice else -1)
	add_child(arena)
	for f in fighters: arena.add_child(f)
	a.setup(0,story.ARMS[story.arm] if story.active else GameManager.weapon)
	var model_id=story.opponent_model()
	b.setup(1,GameManager.weapons.pick_random() if GameManager.enemy=="random" else GameManager.enemy,practice,model_id)
	add_child(fx)
	add_child(impact)
	impact.setup(fighters,fx)
	ui.layer=6
	add_child(ui)
	ui.add_child(hud)
	hud.game=self
	if model_id!="":
		hud.enemy_portrait=load("res://assets/portraits/"+model_id+".png")
	hud.setup_yakku()
	if practice: hud.training_bar()
	if OS.has_feature("mobile") or DisplayServer.is_touchscreen_available():
		ui.add_child(preload("res://scripts/ui/touch.gd").new())
	begin()
func begin():
	impact.step_frame(0)
	interpolating=false
	yakku_request=false
	ai=AI.new(GameManager.difficulty)
	if story.active:
		ai=AI.new(mini(2,story.act()/2+int(story.boss())))
		story.prepare(self)
	elif practice:
		b.weapon=b.weapon.duplicate()
		b.weapon.weapon_name="Dojo Dummy"
	for i in 2: fighters[i].reset(i)
	time=5940
	stop=0
	cam.zoom=7.2
	cam.target=0
	wait=84
	stage="play" if practice else "intro"
	hud.reset_round()
	if !practice: GameManager.sound("round_start")
	hud.display("" if practice else "ROUND "+str(1+wins[0]+wins[1]))
	if story.active and story.phase==6: hud.display("SOLAR FIRE")
func toggle_pause():
	if pause_menu:
		pause_menu.queue_free()
		pause_menu=null
	else:
		pause_menu=preload("res://scenes/ui/pause_menu.tscn").instantiate()
		ui.add_child(pause_menu)
		pause_menu.open(self)
	cam.set_physics_process(!pause_menu)
	if ui.has_node("Touch"): ui.get_node("Touch").visible=!pause_menu
func _process(_delta):
	if !interpolating or pause_menu or stop>0 or !is_physics_processing(): return
	if !GameManager.interpolate_fighters(): return
	var fraction=Engine.get_physics_interpolation_fraction()
	for f in fighters:
		if stage!="finish" or f.hp==0: f.render_between_ticks(fraction)

func _physics_process(_dt):
	interpolating=false
	if stage=="result": return
	if Input.is_action_just_pressed("pause"): toggle_pause()
	if pause_menu: return
	if flash_ticks>0:
		flash_ticks-=1
		if flash_ticks==0: flashed.flash(false)
	if stage=="play":
		a.read_keys()
		if Input.is_action_just_pressed("yakku"): yakku_request=true
	if stop>0:
		stop-=1
		impact.step_frame(stop)
		return
	for child in fx.get_children():
		if child.has_method("step"): child.step()
	hud.step()
	if stage=="intro":
		for f in fighters:
			f.advance_idle()
		interpolating=true
		wait-=1
		if wait==31:
			GameManager.sound("fight_bell")
			hud.display("FIGHT!")
		if wait==0:
			stage="play"
			hud.display("")
		return
	if stage=="finish":
		wait-=1
		if time<=0 and a.hp==b.hp and wait==57: hud.display("DRAW")
		elif winner.hp==100 and wait==57: hud.display("PERFECT!")
		for f in fighters:
			if f.hp==0:
				f.snapshot_pose()
				interpolating=true
				f.fsm.frame+=1
				f.position.y=maxf(0,f.position.y-.08)
				f.refresh()
		if wait==0:
			if 2 in wins:
				stage="result"
				GameManager.play_music(GameManager.SHRINE)
				if ui.has_node("Touch"): ui.get_node("Touch").hide()
				hud.display("")
				var results=preload("res://scenes/ui/results_screen.tscn").instantiate()
				ui.add_child(results)
				if story.active and wins[0]==2:
					var cleared=story.boss()
					var chapter=story.act()
					story.win()
					if story.complete():
						story.returning=true
						GameManager.go("dojo_home")
					else: results.story_win(cleared,chapter)
				else: results.open(self)
			else: begin()
		return
	a.advance_yakku(practice)
	if yakku_request:
		yakku_request=false
		if a.awaken():
			GameManager.sound("yakku_form")
			hud.display("YAKKU FORM")
	var cmd=ai.think(b,a,dummy if practice else -1)
	a.tick(b,a.axis(),Input.is_action_pressed("down"))
	b.tick(a,cmd[0],cmd[1])
	interpolating=true
	var gap=b.position.x-a.position.x
	if absf(gap)<.82 and absf(a.position.y-b.position.y)<1.13:
		var order=1 if gap>=0 else -1
		var mid=clampf((a.position.x+b.position.x)*.5,-5.04,5.04)
		a.position.x=mid-.41*order
		b.position.x=mid+.41*order
	cam.target=clampf((a.position.x+b.position.x)*.14,-.46,.46)
	for f in fighters:
		if f.active() and f.fsm.frame==f.move.startup_frames:
			var cue="slash_"+str(f.weapon.style)
			if f.move.animation_name in [&"kick",&"jump_attack"]: cue="slash_unarmed"
			if f.move.animation_name==&"throw_move": cue="slash"
			GameManager.sound(cue if GameManager.sounds.has(cue) else "slash")
			var trail=preload("res://scenes/vfx/slash_trail.tscn").instantiate()
			fx.add_child(trail)
			if f.move.animation_name in [&"light_neutral",&"light_forward",&"heavy_neutral",&"heavy_low"]:
				trail.style=f.weapon.style
				trail.thrust=trail.style=="lansa" and f.move.animation_name!=&"heavy_low"
			var hot=f.devil_form or str(f.move.animation_name).begins_with("heavy") or trail.style=="pandam"
			var tint=Color("ff4714" if hot else "09eaff")
			var origin=cam.unproject_position(f.global_position+Vector3.UP*f.move.hitbox_offset.y)
			var radius=f.move.hitbox_size.x*225/cam.center_y
			trail.sweep(origin,radius,tint,f.face,f.move.active_frames)
			if trail.style!="" and f.visual.weapon_kind!=0:
				trail.follow(f.visual.grips[0],cam)
				if f.visual.grips[1]:
					var second_trail=preload("res://scenes/vfx/slash_trail.tscn").instantiate()
					fx.add_child(second_trail)
					second_trail.style=trail.style
					second_trail.sweep(origin,radius,tint,f.face,f.move.active_frames)
					second_trail.follow(f.visual.grips[1],cam)
	var first=a if a.connects(b) else b
	var second=b if first==a else a
	if first.connects(second):
		var counter=second.fsm.state==second.S.ATTACK and second.fsm.frame<second.move.startup_frames
		var before=second.hp
		var blocked=first.strike(second,practice)
		if !blocked:
			if counter: hud.display("COUNTER!")
			if !GameManager.reduced_flash:
				if flashed: flashed.flash(false)
				flashed=second
				flash_ticks=3
				second.flash(true)
		var hit_pos=Vector3(second.position.x,clampf(first.hit.global_position.y,second.position.y+.23,second.position.y+2.1),0)
		stop=first.move.hitstop_frames
		var knockout=!practice and second.hp==0 and time>1
		var tier=impact_tier(first,blocked,counter,knockout)
		# The finish branch below adds five ticks to every KO.
		if tier: impact.trigger(hit_pos,stop+(5 if knockout else 0),tier,cam)
		var spark=preload("res://scenes/vfx/hit_spark.tscn").instantiate()
		fx.add_child(spark)
		if GameManager.reduced_flash: spark.modulate.a=0.25
		spark.burst(cam.unproject_position(hit_pos),blocked,first.face)
		hud.delay[fighters.find(second)]=16
		if !blocked: hud.show_hits(fighters.find(first))
		cam.shake=(.026 if blocked else first.move.damage*.005)*[0.0,0.4,1.0][GameManager.shake_level]
		if GameManager.haptic and OS.has_feature("mobile"): Input.vibrate_handheld(25 if blocked else 45)
		if GameManager.show_combo and before>second.hp:
			var popup=Label.new()
			popup.text="-%d"%(before-second.hp)
			popup.add_theme_font_override("font",hud.font)
			popup.add_theme_font_size_override("font_size",26)
			popup.add_theme_constant_override("outline_size",6)
			popup.position=spark.position
			fx.add_child(popup)
			var tween=create_tween()
			tween.tween_property(popup,"position:y",popup.position.y-40,0.5)
			tween.tween_callback(popup.queue_free)
	if practice:
		for f in fighters:
			if f.burn==0 and !f.stunned() and f.fsm.state!=f.S.BLOCKSTUN: f.hp=mini(100,f.hp+2)
		return
	time-=1
	if time<=0 or mini(a.hp,b.hp)==0:
		winner=a if a.hp>=b.hp else b
		if a.hp!=b.hp: wins[fighters.find(winner)]+=1
		stage="finish"
		wait=96
		hud.display("TIME OVER" if time<=0 else "K.O.!")
		if time>0:
			GameManager.sound("ko")
			if GameManager.haptic and OS.has_feature("mobile"): Input.vibrate_handheld(90)
			# A burn can finish the round without a direct strike.
			if stop==0:
				var loser=b if winner==a else a
				impact.trigger(loser.position+Vector3.UP,5,2,cam)
			stop+=5
			cam.zoom=6.45
			cam.target=clampf((a.position.x+b.position.x)*.42,-1.5,1.5)

func impact_tier(attacker,blocked,counter,knockout)->int:
	if blocked: return 0
	var key=String(attacker.move.animation_name)
	var heavy=key.begins_with("heavy")
	if knockout or (heavy and attacker.empowered_strike): return 2
	if counter or heavy or key=="throw_move": return 1
	return 0
