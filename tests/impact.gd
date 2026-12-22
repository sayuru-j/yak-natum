extends SceneTree
class Still:
	func think(_b,_a,_dummy): return [0,false]

func _initialize():
	call_deferred("run")

func run():
	var gm=root.get_node("GameManager")
	gm.training=true
	gm.weapon="kastane"
	gm.enemy="kinissa"
	var g=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.cam.set_physics_process(false)
	await process_frame
	for test in ["light","block","heavy","counter","throw","yakku","reduced","ko"]:
		g.practice=true
		g.begin()
		gm.reduced_flash=test=="reduced"
		g.dummy=2 if test=="block" else 0
		g.a.position.x=0
		g.b.position.x=.87
		if test=="yakku": g.a.awaken()
		if test=="ko":
			g.practice=false
			g.b.hp=1
			g.ai=Still.new()
		var fov=g.cam.fov
		var pos=g.cam.position
		g.a.queue("light_neutral" if test in ["light","counter"] else ("throw_move" if test=="throw" else "heavy_neutral"))
		if test=="counter": g.b.queue("heavy_neutral")
		for i in 45:
			g._physics_process(0)
			if g.stop>0: break
		var ticks=g.stop
		print(test," ",ticks," mode ",g.impact.mode)
		assert(ticks>0 and ticks==g.a.move.hitstop_frames+(5 if test=="ko" else 0))
		var active=test not in ["light","block"]
		var hidden=2 if test in ["ko","yakku"] else 0
		var frame=g.a.fsm.frame
		var last=-1
		for left in range(ticks,0,-1):
			assert(g.stop==left and g.a.fsm.frame==frame)
			assert(g.impact.visible==active and (g.cam.fov<fov)==active)
			assert(g.ui.layer>g.impact.layer and Engine.time_scale==1.)
			var mode=0
			if active and test!="reduced":
				mode=3 if ticks-left<hidden else (1 if left*2>ticks-hidden else 2)
			assert(g.impact.mode==mode)
			if last!=mode and DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				var img=root.get_texture().get_image()
				img.resize(640,360)
				img.save_png("res://build/%s%d.png"%[test,mode])
			last=mode
			g._physics_process(0)
		assert(g.stop==0 and !g.impact.visible and g.cam.position==pos and g.cam.fov==fov)
		await process_frame
	for player in gm.find_children("*","AudioStreamPlayer",true,false): player.stop()
	if DisplayServer.get_name()!="headless": await create_timer(.35).timeout
	g.queue_free()
	await process_frame
	await process_frame
	print("Impact timing passed")
	quit()
