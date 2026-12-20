extends SceneTree
func _initialize():
	call_deferred("run")
func touch(index,point,pressed=true):
	var e=InputEventScreenTouch.new()
	e.index=index
	e.position=point
	e.pressed=pressed
	root.push_input(e,true)
func drag(index,point):
	var e=InputEventScreenDrag.new()
	e.index=index
	e.position=point
	root.push_input(e,true)
func run():
	var gm=root.get_node("GameManager")
	gm.training=false
	var game=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.stage="play"
	game.hud.display("")
	var pad=game.ui.get_node_or_null("Touch")
	if !pad:
		pad=load("res://scripts/ui/touch.gd").new()
		game.ui.add_child(pad)
	var c=pad.center
	touch(1,c+Vector2(5,4))
	assert(game.a.axis()==0)
	drag(1,c+Vector2(180,0))
	assert(game.a.axis()==1)
	var view=root.get_visible_rect().size
	touch(2,view-Vector2(247,127))
	assert(Input.is_action_pressed("light") and game.a.axis()==1)
	touch(2,Vector2.ZERO,false)
	assert(!Input.is_action_pressed("light") and game.a.axis()==1)
	drag(1,c+Vector2(-60,60))
	assert(game.a.axis()==-1 and Input.is_action_pressed("down"))
	drag(1,c+Vector2(60,-60))
	assert(game.a.axis()==1 and Input.is_action_pressed("jump") and !Input.is_action_pressed("down"))
	if DisplayServer.get_name()!="headless":
		for i in 5: await process_frame
		root.get_texture().get_image().save_png("res://build/Thumbstick.png")
	touch(1,Vector2.ZERO,false)
	assert(pad.offset==Vector2.ZERO and game.a.axis()==0 and !Input.is_action_pressed("jump"))
	touch(3,c+Vector2.LEFT*60)
	game.toggle_pause()
	assert(game.a.axis()==0 and pad.finger==-1)
	print("Thumbstick passed")
	quit()