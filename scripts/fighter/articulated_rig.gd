extends Node3D
const Cel=preload("res://scripts/fighter/cel.gd")
const COMBAT=preload("res://assets/animations/combat.res")
const OVERRIDES={"lansa":"slash_spear","kinissa":"slash_dual","pandam":"slash_dual","keththa":"slash_heavy"}
const CUTS=["light_neutral","light_forward","heavy_neutral","heavy_low"]
var kid:Node3D
var kid_animation:AnimationPlayer
var kid_skeleton:Skeleton3D
var kid_held=[]
var kid_bones={}
var weapon_kind:=0
var grips=[null,null]
var devil_rig=false
var strike_target=Vector3.ZERO
var strike_weight=0.

var combat:AnimationLibrary

func setup_kid(devil=false,model_id=""):
	if kid:
		remove_child(kid)
		kid.queue_free()
		kid_held.clear()
		grips=[null,null]
	devil_rig=devil
	var scene=preload("res://assets/models/kid_devil_version/kid_devil_idle.glb") if devil else preload("res://assets/models/kid/kid_idle.glb")
	combat=COMBAT
	if model_id!="":
		var folder="res://assets/models/devils/"+model_id+"/"
		scene=load(folder+model_id+".glb")
		combat=load(folder+"combat.res")
	kid=scene.instantiate()
	add_child(kid)
	kid.scale=Vector3.ONE*1.32
	kid.rotation.y=PI/2
	kid_skeleton=kid.find_child("Skeleton3D",true,false)
	kid_animation=kid.find_child("AnimationPlayer",true,false)
	kid_animation.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	kid_animation.add_animation_library("combat",combat)
	Cel.apply_cel_material(kid)
	for name in ["LeftHand","RightHand","LeftForeArm","RightForeArm"]:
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

func pose(key:String,t:float,clock:float,record_tips:=true):
	var clip=key
	if key in CUTS and OVERRIDES.has(style) and combat.has_animation(OVERRIDES[style]):
		clip=OVERRIDES[style]
	if !combat.has_animation(clip): clip="idle"
	var path="combat/"+clip
	if kid_animation.current_animation!=path: kid_animation.play(path)
	var anim=combat.get_animation(clip)
	var progress=clampf(t,0.,1.)
	var time=fmod(clock/60.,anim.length) if anim.loop_mode==Animation.LOOP_LINEAR else progress*anim.length
	kid_animation.seek(time,true)
	pose_grips(key,progress,clock,record_tips)

# BoneAttachment3D includes the GLB's centimetre scale. Convert only the
# weapon transform back to fighter units, leaving all joint poses untouched.
func bone_frame(idx:int)->Transform3D:
	return global_transform.affine_inverse()*kid_skeleton.global_transform*kid_skeleton.get_bone_global_pose(idx)

func pose_grips(key,progress,clock,record_tips):
	var hands=[bone_frame(kid_bones.LeftHand),bone_frame(kid_bones.RightHand)]
	var palms=[]
	for hand in hands:
		palms.append(hand.origin+hand.basis.y.normalized()*.087)
	var reach=clampf(sin(progress*PI),0.,1.) if key in CUTS else 0.
	for i in 2:
		var item=grips[i]
		if !item: continue
		var elbow=bone_frame(kid_bones.LeftForeArm if i==0 else kid_bones.RightForeArm)
		var axis=elbow.origin.direction_to(hands[i].origin)
		var rotation_basis=Basis(Quaternion(Vector3.UP,axis))
		var center=palms[i]
		if weapon_kind==0:
			center=hands[i].origin
		elif weapon_kind in [2,7,9]:
			var shaft=palms[1].direction_to(palms[0])
			# Generic attack clips sometimes cross the palms. Keep the tip
			# forward on strikes when no dedicated spear clip was supplied.
			if key in CUTS and !combat.has_animation("slash_spear"):
				var target=center.direction_to(strike_target)
				shaft=shaft.lerp(target,strike_weight).normalized()
			rotation_basis=Basis(Quaternion(Vector3.UP,shaft))
		else:
			# Keep the blade readable in the combat plane as the wrist rolls.
			var angle=atan2(axis.x,axis.y)
			if weapon_kind==12: angle*=.45
			elif i==1: angle+=PI
			else: angle-=.34
			if key in CUTS and i==0:
				var aim=strike_target-center
				angle=lerp_angle(angle,atan2(aim.x,aim.y),strike_weight)
			rotation_basis=Basis(Vector3.FORWARD,angle)
		var mount=Transform3D(rotation_basis,center)
		item.transform=hands[i].affine_inverse()*mount
		item.animate(reach,clock)
		if weapon_kind!=0:
			if record_tips and (key not in CUTS or progress==0.): item.tip_path.clear()
			if key in CUTS: item.sample_tip(global_transform*mount,reach,record_tips)
