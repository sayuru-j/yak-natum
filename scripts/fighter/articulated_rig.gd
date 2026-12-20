extends Node3D
const Cel=preload("res://scripts/fighter/cel.gd")
var swing:=0.0
var kid:Node3D
var kid_animation:AnimationPlayer
var kid_skeleton:Skeleton3D
var kid_held=[]
var kid_bones={}
var weapon_kind:=0
var grips=[null,null]
var devil_rig=false

func setup_kid(devil=false):
	if kid:
		remove_child(kid)
		kid.queue_free()
		kid_held.clear()
		grips=[null,null]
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
	for name in ["Spine","Head","LeftHand","RightHand","LeftArm","LeftForeArm","RightArm","RightForeArm","LeftUpLeg","LeftLeg","RightUpLeg","RightLeg"]:
		kid_bones[name]=kid_skeleton.find_bone("mixamorig_"+name)
	for side in ["Left","Right"]:
		var socket=BoneAttachment3D.new()
		socket.bone_name="mixamorig_"+side+"Hand"
		kid_skeleton.add_child(socket)
		kid_held.append(socket)
var style=""
func equip(w,kind=-1):
	style=w.style
	for i in 2:
		var socket=kid_held[i]
		for child in socket.get_children():
			socket.remove_child(child)
			child.queue_free()
		grips[i]=null
		if i!=0 and weapon_kind not in [0,3,4,12]: continue
		var weapon=w.weapon_scene.instantiate()
		if kind>=0: weapon.kind=kind
		weapon_kind=weapon.kind
		weapon.hand=i
		socket.add_child(weapon)
		Cel.apply_cel_material(weapon)
		grips[i]=weapon
	pose("idle",0.,0)

func pose(key:String,t:float,clock:int):
	var phase=clampf(t,0.,1.)
	var wave=sin(clock*.083)
	var stride=0.0
	var lean=-12.0+wave*2
	var low=0.0
	var arms=[-28.,138.,44.,74.]
	var blade=-38.0+wave*3
	var kick=0.0
	var fall=0.0
	if key.begins_with("walk"):
		stride=sin(phase*TAU)*25
	if key in ["crouch","block_low","heavy_low"]: low=1
	if key=="jump":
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
	for hand in ["LeftHand","RightHand"]:
		kid_skeleton.reset_bone_pose(kid_bones[hand])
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
	rotation.z=fall*PI*.5
	position=Vector3(.62*fall,.26*fall,0)
	if weapon_kind:
		pose_grips(key,t,reach,wave,clock,blade,rear,low)
	elif grips[0]:
		for i in 2:
			var side="Left" if i==0 else "Right"
			var hand=kid_bones[side+"Hand"]
			var elbow=bone_frame(kid_bones[side+"ForeArm"]).origin
			kid_skeleton.set_bone_pose_scale(hand,Vector3(.83,.55,.83))
			var wrist=bone_frame(hand)
			var up=wrist.origin.direction_to(elbow)
			aim_bone(hand,wrist.basis.y,-up)
			var axes=Basis(Quaternion(Vector3.UP,up))
			grips[i].transform=bone_frame(hand).affine_inverse()*Transform3D(axes,wrist.origin)
func kid_rotate(bone:String,angles:Vector3):
	var idx:int=kid_bones[bone]
	if idx>=0:
		kid_skeleton.set_bone_pose_rotation(idx,kid_skeleton.get_bone_pose_rotation(idx)*Quaternion.from_euler(angles))

# Convert bone space to the fighter's local space, including the GLB import scale.
func bone_frame(idx:int)->Transform3D:
	return global_transform.affine_inverse()*kid_skeleton.global_transform*kid_skeleton.get_bone_global_pose(idx)

func aim_bone(idx:int,from_dir:Vector3,to_dir:Vector3):
	var parent=bone_frame(kid_skeleton.get_bone_parent(idx)).basis.orthonormalized()
	var turn=Quaternion((parent.inverse()*from_dir).normalized(),(parent.inverse()*to_dir).normalized())
	kid_skeleton.set_bone_pose_rotation(idx,turn*kid_skeleton.get_bone_pose_rotation(idx))

# Solve two arm segments with the elbow below and outside the wrist.
func elbow_point(shoulder:Vector3,target:Vector3,pole:Vector3,a:float,b:float)->Vector3:
	var axis=shoulder.direction_to(target)
	var d=clampf(shoulder.distance_to(target),absf(a-b)+.001,a+b-.001)
	var along=(d*d+a*a-b*b)/(2*d)
	return shoulder+axis*along+pole.slide(axis).normalized()*sqrt(maxf(0,a*a-along*along))

func move_palm(i:int,target:Vector3)->Transform3D:
	var side="Left" if i==0 else "Right"
	var upper=kid_bones[side+"Arm"]
	var lower=kid_bones[side+"ForeArm"]
	var hand=kid_bones[side+"Hand"]
	var start=bone_frame(upper).origin
	var joint_pos=bone_frame(lower).origin
	var wrist=bone_frame(hand).origin
	var elbow=elbow_point(start,target,Vector3(-.5,-1,-.65 if i==0 else .65),
		start.distance_to(joint_pos),joint_pos.distance_to(wrist)+.087)
	aim_bone(upper,joint_pos-start,elbow-start)
	var direction=target-elbow
	aim_bone(lower,bone_frame(hand).origin-bone_frame(lower).origin,direction)
	# Both supplied skeletons end at the wrist. Shorten the open hand for a closed grip.
	kid_skeleton.set_bone_pose_scale(hand,Vector3(1.17,.57,1.18))
	aim_bone(hand,bone_frame(hand).basis.y,direction)
	var palm=bone_frame(hand)
	palm.origin+=palm.basis.y.normalized()*.087
	return palm

func pose_grips(key,t,reach,wave,clock,blade,rear,low):
	var pole=weapon_kind in [2,7,9]
	var pair=weapon_kind in [3,4,12]
	var primary=0
	var support=1
	var wind=maxf(0,-t)
	var guard=key.begins_with("block")
	var drop=.16*low
	var height=1.39+wave*.025-drop
	var lead=Vector3(.62,height,-.12)
	var back=Vector3(.02,height-.18,.36)
	var angle=float({1:52,4:52,5:62,6:62,8:44,10:41,11:66,12:24}.get(weapon_kind,48))+wave*2
	var off_angle=-54. if weapon_kind==12 else -112.
	if guard:
		lead=Vector3(.48,height+.09,-.04)
		angle=9.
	elif reach>0 or wind>0:
		lead+=Vector3(.31*reach-.29*wind,.31*wind+(.05 if key!="heavy_low" else -.22)*reach,0)
		angle=lerpf(angle,-8.,wind)
		angle=lerpf(angle,clampf(-blade,48.,125.),reach)
		if key=="heavy_low": angle=lerpf(angle,108.,reach)
	elif key in ["kick","jump_attack"]:
		lead.y+=.18
		angle=24.
	if pair:
		back+=Vector3(.40*reach,.07*reach,0)
		off_angle=lerp_angle(deg_to_rad(off_angle),deg_to_rad(clampf(360.-rear,70.,121.)),reach)
		off_angle=rad_to_deg(off_angle)
	if pole:
		back=Vector3(.01+.34*reach-.15*wind,height-.15,.32)
		lead=back+Vector3(.59,.29-.28*reach+.22*wind,-.16)
		if key=="heavy_low": lead.y-=.18*reach
		if guard: lead=back+Vector3(.29,.62,-.12)
	var palms=[Transform3D.IDENTITY,Transform3D.IDENTITY]
	palms[primary]=move_palm(primary,lead)
	if pole or pair: palms[support]=move_palm(support,back)
	for i in 2:
		var item=grips[i]
		if !item: continue
		var palm:Transform3D=palms[i]
		var orientation=Basis(Vector3.FORWARD,deg_to_rad(angle if i==primary else off_angle))
		if pole:
			orientation=Basis(Quaternion(Vector3.UP,palms[support].origin.direction_to(palms[primary].origin)))
		var mount=bone_frame(kid_bones["LeftHand" if i==0 else "RightHand"])
		item.transform=mount.affine_inverse()*Transform3D(orientation,palm.origin)
		item.animate(reach,clock)