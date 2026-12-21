extends SceneTree
# Run after importing the FBXs with Godot --headless --script tools/retarget_mixamo.gd.
const SOURCE="res://assets/animations/mixamo/"
const OUTPUT="res://assets/animations/combat.res"
const LOOP=["idle","walk_forward","walk_back","crouch","block_high","block_low"]
const TIMED=["jump","hitstun","blockstun","knockdown","wakeup","ko","light_neutral",
	"light_forward","heavy_neutral","heavy_low","kick","jump_attack","throw_move"]
const OPTIONAL=["slash_spear","slash_dual","slash_heavy"]
const RATE=60.

func _initialize():
	call_deferred("bake")

func bake():
	# Pass a devil folder name after -- to bake for its own rest pose.
	var args=OS.get_cmdline_user_args()
	var model="res://assets/models/kid/kid_idle.glb"
	var output=OUTPUT
	if !args.is_empty():
		model="res://assets/models/devils/%s/%s.glb"%[args[0],args[0]]
		output=model.get_base_dir()+"/combat.res"
	var library=AnimationLibrary.new()
	var target=load(model).instantiate()
	var rig=target.find_child("Skeleton3D",true,false)
	for key in LOOP+TIMED+OPTIONAL:
		var path=SOURCE+key+".fbx"
		if key in OPTIONAL and !ResourceLoader.exists(path): continue
		var scene=load(path).instantiate()
		var source=scene.find_child("Skeleton3D",true,false)
		var player=scene.find_child("AnimationPlayer",true,false)
		var names=player.get_animation_list()
		var clip=player.get_animation(names[0])
		var result=retarget(key,source,clip,rig)
		scene.free()
		if !result:
			target.free()
			quit(1)
			return
		library.add_animation(key,result)
	target.free()
	var err=ResourceSaver.save(library,output,ResourceSaver.FLAG_COMPRESS)
	print("Combat library: ",library.get_animation_list().size()," clips, ",error_string(err))
	quit(err)

# Align the Kid's lowered arms and bent knees to the source T-pose, keeping
# the skin's bone roll. Only rotations and a vertical hips track are baked.
func correction(source:Skeleton3D,rig:Skeleton3D,index:int)->Quaternion:
	var bone=rig.get_bone_name(index)
	var src=source.get_bone_global_rest(source.find_bone(bone)).basis.orthonormalized()
	var dst=rig.get_bone_global_rest(index).basis.orthonormalized()
	if !bone.ends_with("Head"):
		dst=Basis(Quaternion(dst.y,src.y))*dst
	return (src.inverse()*dst).get_rotation_quaternion()

func retarget(key:String,source:Skeleton3D,clip:Animation,rig:Skeleton3D)->Animation:
	var out=Animation.new()
	out.resource_name=key
	out.length=clip.length
	out.step=1./RATE
	if key in LOOP: out.loop_mode=Animation.LOOP_LINEAR
	var hips=rig.find_bone("mixamorig_Hips")
	var root_track=clip.find_track("Skeleton3D:mixamorig_Hips",Animation.TYPE_POSITION_3D)
	if root_track<0:
		push_error(key+" has no Mixamo hips track")
		return null
	var height_scale=rig.get_bone_rest(hips).origin.y/source.get_bone_rest(source.find_bone("mixamorig_Hips")).origin.y
	var vertical=out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(vertical,"Armature/Skeleton3D:mixamorig_Hips")
	var rotations=[]
	for index in rig.get_bone_count():
		var bone=rig.get_bone_name(index)
		if bone=="headfront" or bone.ends_with("_End"): continue
		var path="Skeleton3D:"+bone
		var track=clip.find_track(path,Animation.TYPE_ROTATION_3D)
		if track<0:
			push_error(key+" missing "+path)
			return null
		var parent=rig.get_bone_parent(index)
		var before=correction(source,rig,parent).inverse() if parent>=0 else Quaternion.IDENTITY
		var after=correction(source,rig,index)
		var dst=out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(dst,"Armature/"+path)
		rotations.append([index,track,before,after,dst])
	var feet=[]
	for side in ["Left","Right"]:
		feet.append(rig.find_bone("mixamorig_"+side+"ToeBase"))
		feet.append(rig.find_bone("mixamorig_"+side+"Foot"))
	rig.reset_bone_poses()
	for frame in roundi(clip.length*RATE)+1:
		var time=minf(frame/RATE,clip.length)
		for row in rotations:
			var q:Quaternion=row[2]*clip.rotation_track_interpolate(row[1],time)*row[3]
			q=q.normalized()
			out.rotation_track_insert_key(row[4],time,q)
			rig.set_bone_pose_rotation(row[0],q)
		var y=clip.position_track_interpolate(root_track,time).y*height_scale
		# The physics jump already supplies altitude. Keep knee compression.
		if key in ["jump","jump_attack"]: y=minf(y,rig.get_bone_rest(hips).origin.y)
		rig.set_bone_pose_position(hips,Vector3(0,y,0))
		var gap=INF
		for j in feet.size():
			var foot=rig.get_bone_global_pose(feet[j]).origin
			gap=minf(gap,foot.y-(3. if j%2==0 else 8.))
		# Set planted feet on the stage without lifting prone or airborne poses.
		if key in ["jump","jump_attack","knockdown","wakeup","ko"]: gap=minf(gap,0.)
		out.position_track_insert_key(vertical,time,Vector3(0,y-gap,0))
	return out
