extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var gm=root.get_node("GameManager")
	gm.training=true
	gm.weapon="kinissa"
	gm.enemy="kastane"
	for limit in [60,90,120,0]:
		Engine.max_fps=limit
		assert(gm.interpolate_fighters()==(limit!=60))
	assert(Engine.physics_ticks_per_second==60)
	var game=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(game)
	var a=game.a
	var rig=a.visual
	var player=rig.kid_animation
	# Deliberately cross an idle loop boundary.
	var length=player.current_animation_length
	a.clock=roundi(length*60.)-1
	a.refresh()
	a.advance_idle()
	a.render_between_ticks(.5)
	assert(is_equal_approx(player.current_animation_position,length-.5/60.))
	a.tick(game.b,1,false)
	var start=a.position
	a.tick(game.b,1,false)
	var finish=a.position
	var hurt=a.hurt.global_transform
	var clock=a.clock
	a.render_between_ticks(.25)
	assert(rig.global_position.is_equal_approx(start.lerp(finish,.25)))
	assert(a.position==finish and a.hurt.global_transform==hurt and a.clock==clock)
	assert(is_equal_approx(a.get_node("Shadow").global_position.x,rig.global_position.x))
	a.queue("light_neutral")
	a.tick(game.b,0,false)
	for j in a.move.startup_frames: a.tick(game.b,0,false)
	assert(a.active())
	var frame=a.fsm.frame
	var hit=a.hit.global_transform
	var blade=rig.grips[0]
	var history=blade.tip_path.duplicate()
	var last_time=-1.
	var last_tip=blade.display_tip
	for fraction in [.25,.5,.75]:
		a.render_between_ticks(fraction)
		assert(player.current_animation_position>last_time)
		assert(!last_tip.is_equal_approx(blade.display_tip))
		assert(blade.tip_path==history)
		assert(a.fsm.frame==frame and a.hit.global_transform==hit and a.active())
		last_time=player.current_animation_position
		last_tip=blade.display_tip
	game.interpolating=true
	game.toggle_pause()
	game._process(.01)
	assert(player.current_animation_position==last_time)
	game.toggle_pause()
	game.stop=1
	game._process(.01)
	game._physics_process(1./60.)
	game._process(.01)
	assert(player.current_animation_position==last_time)
	a.reset(0)
	a.render_between_ticks(.5)
	assert(rig.position==Vector3.ZERO)
	game.queue_free()
	await process_frame
	print("Render interpolation, loop wrap, weapons, physics isolation, pause and hitstop passed")
	quit()
