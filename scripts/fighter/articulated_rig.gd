extends "res://scripts/fighter/shape.gd"
var pelvis
var torso
var head
var scarf
var limbs=[]
var sockets=[]
var player=AnimationPlayer.new()
var swing:=0.0
var phase:=0.0
var kid:Node3D
var kid_animation:AnimationPlayer
var kid_skeleton:Skeleton3D
var kid_held=[]
var kid_bones={}
var kid_blade_angle:=0.8
var kid_rear_angle:=-0.8
func _ready():
	pelvis=joint(self,"Pelvis")
	oval(pelvis,0,0,.56,.4)
	torso=joint(pelvis,"Torso")
	taper(torso,0,.37,.343,.209,.69)
	oval(torso,0,.64,.65,.39)
	taper(torso,0,.82,.104,.14,.26)
	taper(torso,0,.064,.278,.274,.128,0,0,"261621")
	taper(torso,0,.08,.281,.28,.022,0,0,"ae4b28")
	for side in [-1,1]:
		taper(pelvis,side*.264,-.17,.106,.135,.57,side*34)
	head=joint(torso,"Head",.04,.91)
	oval(head,0,.134,.403,.49)
	oval(head,.09,.062,.257,.29,-16)
	taper(head,.19,.088,.001,.059,.106,15)
	taper(head,0,.18,.207,.213,.06,0,0,"562023")
	oval(head,-.055,.108,.382,.428,0,0,"242136")
	taper(head,.025,.015,.222,.162,.19,0,0,"30213b")
	taper(head,0,.161,.222,.221,.052,0,0,"aa3344")
	for side in [-1,1]:
		oval(head,.128,.108,.146,.045,-12,side*.169,"26172e")
		oval(head,.154,.113,.108,.031,-12,side*.203,"ffcf61")
		oval(head,.002,.15,.072,.074,0,side*.219,"db853c")
	scarf=joint(head,"Scarf",-.15,.16)
	taper(scarf,-.295,.02,.013,.052,.64,83,0,"841f21")
	taper(scarf,-.237,-.087,.003,.045,.51,111,0,"b22f1d")
	for i in 2:
		var side=2*i-1
		var thigh=joint(pelvis,"Thigh"+str(i),side*.11,0,side*.105)
		taper(thigh,0,-.315,.201,.141,.65)
		oval(thigh,0,-.43,.36,.527)
		var shin=joint(thigh,"Shin",0,-.66)
		oval(shin,0,0,.29,.29)
		taper(shin,0,-.31,.131,.071,.63)
		oval(shin,-.025,-.183,.26,.431)
		for j in 4:
			taper(shin,0,-.37-j*.06,.107-j*.006,.105-j*.006,.024,0,0,"21161c")
		var foot=joint(shin,"Foot",0,-.61)
		oval(foot,.083,-.023,.395,.162,-8)
		taper(foot,.079,-.073,.066,.068,.36,90)
		var arm=joint(torso,"Arm"+str(i),side*.145,.654,-side*.24)
		oval(arm,0,0,.363,.356)
		taper(arm,0,-.208,.167,.107,.447)
		oval(arm,0,-.214,.282,.421)
		var elbow=joint(arm,"Forearm",0,-.424)
		oval(elbow,0,-.045,.23,.27)
		taper(elbow,0,-.204,.126,.068,.412)
		taper(elbow,0,-.31,.098,.085,.143,0,0,"21181d")
		var hand=joint(elbow,"Hand",0,-.438)
		oval(hand,0,0,.21,.235)
		oval(hand,.068,.037,.097,.16,23)
		sockets.append(joint(hand,"WeaponSocket"))
		limbs.append([thigh,shin,foot,arm,elbow])
	add_child(player)
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var lib=AnimationLibrary.new()
	for key in ["idle","walk_forward","walk_back","jump","crouch","block_high","block_low","hitstun","blockstun","knockdown","wakeup","ko","light_neutral","light_forward","heavy_neutral","heavy_low","kick","jump_attack","throw_move"]:
		var anim=Animation.new()
		var t=anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(t,NodePath(".:phase"))
		anim.track_insert_key(t,0,0.0)
		anim.track_insert_key(t,1,1.0)
		lib.add_animation(key,anim)
	player.add_animation_library("",lib)
func costume(rival,training_dummy=false):
	if training_dummy:
		setup_kid(true)
		return
	if rival:
		hat.append(taper(head,0,.305,.009,.517,.27,-7,0,"cc8046"))
		hat.append(taper(head,.018,.17,.52,.535,.028,-7,0,"54283a"))
	else:
		setup_kid()
var devil_rig=false
func setup_kid(devil=false):
	devil_rig=devil
	var scene=preload("res://assets/models/kid_devil_version/kid_devil_idle.glb") if devil else preload("res://assets/models/kid/kid_idle.glb")
	kid=scene.instantiate()
	add_child(kid)
	kid.scale=Vector3.ONE*1.32
	kid.rotation.y=PI/2
	kid_skeleton=kid.find_child("Skeleton3D",true,false)
	kid_animation=kid.find_child("AnimationPlayer",true,false)
	kid_animation.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	kid_animation.play("Idle_10" if devil else "Idle_5")
	Cel.apply_cel_material(kid)
	for name in ["Spine","Head","LeftArm","LeftForeArm","RightArm","RightForeArm","LeftUpLeg","LeftLeg","RightUpLeg","RightLeg"]:
		kid_bones[name]=kid_skeleton.find_bone("mixamorig_"+name)
	pelvis.hide()
	for side in ["Left","Right"]:
		var socket=BoneAttachment3D.new()
		socket.bone_name="mixamorig_"+side+"Hand"
		kid_skeleton.add_child(socket)
		kid_held.append(socket)
var crown
var hat=[]
func mask(id,variant):
	for n in hat: n.hide()
	if crown: crown.queue_free()
	crown=joint(head,"Mask",0,.12,-.23)
	var color=["2f819b","c92730","a765ce","613e39","ca6228"][id]
	if variant==1: color="bd3c29"
	if variant==2: color="19958f"
	oval(crown,.06,0,.45,.5,0,0,color)
	for i in range(4+id+variant):
		var a=-.9+i*.41
		taper(crown,-.31*cos(a),.31*sin(a),.002,.089,.36+id*.026,90-rad_to_deg(a))
	oval(crown,.16,.02,.19,.116,25,-.21)
	oval(crown,.18,.024,.101,.065,25,-.259,"ffdb66")
	for i in 3: taper(crown,.1+i*.066,-.167,.032,.001,.166,-15,-.18,"ffe2a5")
var held=[]
var style=""
func equip(w,kind=-1):
	held.clear()
	style=w.style
	for socket in sockets:
		for child in socket.get_children(): child.queue_free()
		var weapon=w.weapon_scene.instantiate()
		if kind>=0: weapon.kind=kind
		if socket==sockets[1] or weapon.kind in [3,4,12]:
			socket.add_child(weapon)
			Cel.apply_cel_material(weapon)
			held.append(weapon)
		else: weapon.free()
	if kid:
		for i in kid_held.size():
			var socket=kid_held[i]
			for child in socket.get_children():
				socket.remove_child(child)
				child.queue_free()
			var weapon=w.weapon_scene.instantiate()
			if kind>=0: weapon.kind=kind
			if i==1 or weapon.kind in [3,4,12]:
				socket.add_child(weapon)
				Cel.apply_cel_material(weapon)
				weapon.scale=Vector3.ONE*100.0/1.32
			else: weapon.free()
func pose(key:String,t:float,clock:int):
	if player.current_animation!=key: player.play(key)
	player.seek(clampf(t,0,1),true)
	var wave=sin(clock*.083)
	var stride=0.0
	var lift=0.0
	var lean=-12.0+wave*2
	var low=0.0
	var arms=[-28.,138.,44.,74.]
	var blade=-38.0+wave*3
	var kick=0.0
	var fall=0.0
	var lunge=0.0
	if key.begins_with("walk"):
		stride=sin(phase*TAU)*25
		lift=cos(phase*TAU)
	if key in ["crouch","block_low","heavy_low"]: low=1
	if key=="jump":
		lift=1
		arms=[-55.,60.,91.,70.]
	if key.begins_with("block"):
		arms=[46.,101.,62.,96.]
		lean=-21
		blade=24
	if key=="hitstun":
		lean=33*(1-phase)-5
		arms=[-62.,43.,-12.,53.]
	if key in ["knockdown","ko","wakeup"]:
		fall=(1-phase if key=="wakeup" else minf(1,phase*2.3))
		lean=15
		arms=[-69.,47.,22.,31.]
	if key in ["kick","jump_attack"]:
		kick=phase
		lean+=42*kick
		arms=[-65.,63.,11.,79.]
		blade=-123
	elif key in ["light_neutral","light_forward","heavy_neutral","heavy_low","throw_move"]:
		var wind=maxf(0,-t)
		var heavy=key=="heavy_neutral"
		lean+=wind*24-phase*16
		lunge=phase*.23
		arms=[-25.-phase*31,120.-phase*64,51.+phase*56+wind*(94 if heavy else -68),68.-phase*62+wind*26]
		blade+=wind*102-phase*(64 if heavy else 49)
		if key=="light_neutral": arms[2]+=phase*22
		if key!="throw_move":
			blade+=swing*54
			arms[2]+=swing*16
			if key=="heavy_neutral":
				arms[2]+=swing*25
				blade+=swing*29
		if key=="heavy_low": arms[2]-=phase*27
		if key=="throw_move": arms=[-27.+phase*105,105.-phase*74,51.+phase*42,68.-phase*51]
	var cutting=key in ["light_neutral","light_forward","heavy_neutral","heavy_low"]
	var reach=phase if cutting else 0.
	var rear=119.
	if style in ["kinissa","pandam"]:
		rear=68+wave*6
		if key in ["idle","walk_forward","walk_back"]:
			arms=[-73.,39.,41.,70.]
		if cutting:
			arms[0]-=reach*35
			if key in ["light_forward","heavy_low"]:
				arms[0]=lerpf(arms[0],108.,reach)
				arms[1]=lerpf(arms[1],7.,reach)
				arms[2]-=reach*64
			rear+=reach*(205 if key in ["light_forward","heavy_low"] else 39)+swing*100
			if style=="pandam": blade+=swing*143
	elif style=="lansa":
		blade=lerpf(blade,-89 if key!="heavy_low" else -104,reach)
		if cutting and key!="heavy_low": arms[2]=lerpf(arms[2],94,reach)
	elif style=="kastane" and key=="light_forward":
		blade=lerpf(blade,-33,reach)
		arms[2]+=reach*29
	elif style=="keththa":
		blade+=maxf(0,-t)*65
		lean-=reach*9
	elif style=="ethunu":
		blade=lerpf(blade,-88+swing*65,reach)
	kid_blade_angle=0.8+deg_to_rad(blade+38)*0.8
	if style=="kastane" and key in ["idle","walk_forward","walk_back"]: kid_blade_angle=1.44+wave*.04
	kid_rear_angle=-0.8+deg_to_rad(rear-119)*0.6
	for item in held: item.animate(reach,clock)
	if kid:
		kid_animation.seek(fmod(clock/60.0,kid_animation.current_animation_length),true)
		if key!="idle":
			kid_rotate("Spine",Vector3(0,0,deg_to_rad(lean+12)*.45))
			for i in 2:
				var side="Left" if i==0 else "Right"
				kid_rotate(side+"Arm",Vector3(0,0,deg_to_rad(arms[i*2]-( -28. if i==0 else 44.))*.65))
				kid_rotate(side+"ForeArm",Vector3(0,0,deg_to_rad(arms[i*2+1]-(138. if i==0 else 74.))*.65))
				var motion=stride*(1 if i==0 else -1)
				kid_rotate(side+"UpLeg",Vector3(deg_to_rad(motion+low*30+(kick*65 if i==1 else 0)),0,0))
				kid_rotate(side+"Leg",Vector3(deg_to_rad(-low*55-(kick*40 if i==1 else 0)),0,0))
		for socket in kid_held:
			for item in socket.get_children(): item.animate(reach,clock)
	rotation.z=fall*PI*.5
	position=Vector3(.62*fall,.26*fall,0)
	pelvis.position=Vector3(lunge,1.135+wave*.022-.491*low-.09*absf(lift)+.109*kick,0)
	torso.rotation.z=deg_to_rad(lean)
	head.rotation.z=-torso.rotation.z*.65
	scarf.rotation.z=wave*.137
	for i in 2:
		var side=2*i-1
		var b=limbs[i]
		var dx=side*.535-lunge+stride*side*.009
		var dy=pelvis.position.y-.136-maxf(0,lift*side)*.28
		if key=="walk_back": dy=pelvis.position.y-.136-maxf(0,-lift*side)*.28
		if i==0: dx+=kick*.46
		var dist=clampf(Vector2(dx,dy).length(),.1,1.269)
		var a=rad_to_deg(atan2(dx,dy)+acos(clampf((dist*dist+.0635)/(1.32*dist),-1,1)))
		var knee=-rad_to_deg(acos(clampf((dist*dist-.8077)/.8052,-1,1)))
		if i==1:
			a=lerpf(a,109,kick)
			knee=lerpf(knee,-6,kick)
		b[0].rotation.z=deg_to_rad(a)
		b[1].rotation.z=deg_to_rad(knee)
		b[2].rotation.z=deg_to_rad(-a-knee+kick*side*33)
		b[3].rotation.z=deg_to_rad(arms[2*i]-lean)
		b[4].rotation.z=deg_to_rad(arms[2*i+1])
		sockets[i].rotation.z=deg_to_rad((blade if i else rear)-arms[2*i]-arms[2*i+1])
func kid_rotate(bone:String,angles:Vector3):
	var idx:int=kid_bones[bone]
	if idx>=0:
		kid_skeleton.set_bone_pose_rotation(idx,kid_skeleton.get_bone_pose_rotation(idx)*Quaternion.from_euler(angles))
func _process(_delta):
	if !kid: return
	for socket in kid_held:
		for weapon in socket.get_children():
			var facing=-1.0 if cos(rotation.y)<0 else 1.0
			var angle=(kid_blade_angle if socket==kid_held[1] else kid_rear_angle)
			weapon.global_basis=Basis(Vector3.UP,PI if facing<0 else 0)*Basis(Vector3.FORWARD,angle)