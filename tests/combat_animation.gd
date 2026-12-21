extends SceneTree

const LIBRARY=preload("res://assets/animations/combat.res")
const LOOPS=["idle","walk_forward","walk_back","crouch","block_high","block_low"]
const TIMED=["jump","hitstun","blockstun","knockdown","wakeup","ko","light_neutral",
	"light_forward","heavy_neutral","heavy_low","kick","jump_attack","throw_move"]

func _initialize():
	call_deferred("run")

func run():
	var gm=root.get_node("GameManager")
	gm.training=true
	gm.weapon="kinissa"
	gm.enemy="lansa"
	var match_node=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(match_node)
	match_node.set_physics_process(false)
	var a=match_node.a
	var b=match_node.b
	for fighter in [a,b]:
		var rig=fighter.visual
		var player=rig.kid_animation
		assert(player.get_animation_library("combat")==LIBRARY)
		assert(player.callback_mode_process==AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL)
		for key in LOOPS+TIMED:
			var clip=LIBRARY.get_animation(key)
			assert(clip!=null and clip.length>0)
			assert((clip.loop_mode==Animation.LOOP_LINEAR)==(key in LOOPS))
			for track in clip.get_track_count():
				var path=clip.track_get_path(track)
				assert(rig.kid_skeleton.find_bone(path.get_subname(0))>=0)
				if clip.track_get_type(track)==Animation.TYPE_POSITION_3D:
					assert(path.get_subname(0)=="mixamorig_Hips")
					for index in clip.track_get_key_count(track):
						var pos=clip.track_get_key_value(track,index)
						assert(pos.x==0 and pos.z==0)
				else: assert(clip.track_get_type(track)==Animation.TYPE_ROTATION_3D)
			rig.pose(key,.37,257)
			assert(player.current_animation=="combat/"+key)
			var expected=fmod(257./60.,clip.length) if key in LOOPS else clip.length*.37
			assert(is_equal_approx(player.current_animation_position,expected))
			assert(fighter.position.z==0 and rig.position==Vector3.ZERO)
		for weapon in gm.weapons:
			fighter.equip(weapon)
			for key in ["block_high","light_neutral","heavy_low"]:
				rig.pose(key,.44,27)
				await process_frame
				for i in 2:
					var grip=rig.grips[i]
					if !grip: continue
					var socket=rig.kid_held[i]
					assert(grip.get_parent()==socket)
					var palm=rig.kid_skeleton.global_transform*rig.kid_skeleton.get_bone_global_pose(socket.bone_idx)
					assert(grip.global_position.distance_to(palm.origin)<.1)
					assert(grip.global_transform.is_finite())
	a.equip("kinissa")
	a.reset(0)
	b.reset(1)
	a.clock=109
	a.walk(0,-1)
	a.refresh()
	assert(a.visual.transform.basis.x.x<0)
	var time=a.visual.kid_animation.current_animation_position
	assert(a.awaken())
	assert(a.visual.devil_rig and a.visual.kid_animation.get_animation_library("combat")==LIBRARY)
	assert(is_equal_approx(time,a.visual.kid_animation.current_animation_position))
	a.walk(0,1)
	assert(a.visual.transform.basis.x.x>0)
	a.position.x=-.5
	b.position.x=.5
	a.queue("light_neutral")
	for i in 25:
		match_node._physics_process(0)
		if match_node.stop>0: break
	assert(match_node.stop>0 and a.active())
	time=a.visual.kid_animation.current_animation_position
	var hand=a.visual.bone_frame(a.visual.kid_bones.LeftHand)
	for i in match_node.stop:
		match_node._physics_process(0)
		assert(a.visual.kid_animation.current_animation_position==time)
		assert(hand.is_equal_approx(a.visual.bone_frame(a.visual.kid_bones.LeftHand)))
	a.end_yakku()
	assert(!a.visual.devil_rig and a.visual.kid_animation.current_animation=="combat/light_neutral")
	assert(is_equal_approx(time,a.visual.kid_animation.current_animation_position))
	match_node.queue_free()
	await process_frame
	print("Shared clips, root lock, playback, sockets, facing, transformation and hitstop passed")
	quit()
