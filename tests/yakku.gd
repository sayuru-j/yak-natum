extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var gm=root.get_node("GameManager")
	gm.training=true
	gm.weapon="kastane"
	gm.enemy="unarmed"
	var game=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var a=game.a
	var b=game.b
	var base=a.weapon.heavy_neutral
	var original=base.damage
	game.hud.request_yakku()
	game._physics_process(0)
	assert(a.yakku_ticks==480 and a.visual.devil_rig and !a.awaken())
	game.toggle_pause()
	game._physics_process(0)
	assert(a.yakku_ticks==480)
	game.toggle_pause()
	game.dummy=2
	a.position.x=b.position.x-1.25
	a.queue("heavy_neutral")
	game._physics_process(0)
	assert(a.move.startup_frames<base.startup_frames and a.move.damage>original)
	assert(a.move.hitbox_size.x>base.hitbox_size.x and a.move.chip_damage==base.chip_damage+3)
	for i in a.move.startup_frames: game._physics_process(0)
	assert(b.fsm.state==b.S.KNOCKDOWN)
	for i in 500: game._physics_process(0)
	assert(!a.visual.devil_rig and a.weapon.heavy_neutral.damage==original)
	assert(a.awaken())
	game.practice=false
	game.begin()
	assert(a.yakku_ticks==0 and !a.visual.devil_rig)
	a.attune(true)
	assert(a.awaken())
	for i in 480: a.advance_yakku(false)
	assert(!a.awaken() and a.devil_form and !a.visual.devil_rig)
	assert(a.blessing==-1 and a.visual.weapon_kind==5)
	game.queue_free()
	await process_frame
	print("Yakku Form passed")
	quit()
