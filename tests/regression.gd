extends SceneTree
var failed=false
func _initialize():
	call_deferred("run")
func verify(condition,detail):
	if !condition:
		failed=true
		push_error(detail)
func run():
	seed(9812)
	var gm=root.get_node("GameManager")
	for dir in ["arena","main","ui","fighter","vfx"]:
		for name in DirAccess.get_files_at("res://scenes/"+dir):
			if name.ends_with(".tscn"):
				var packed=load("res://scenes/"+dir+"/"+name)
				verify(packed!=null,name)
	var home=load("res://scenes/main/dojo_home.tscn").instantiate()
	root.add_child(home)
	for p in ["duel","armory","story","controls","settings","home"]:
		home.show_page(p)
		await process_frame
		if p=="settings":
			for tab in home.menu.TABS.size():
				home.menu.show_tab(tab)
				verify(home.menu.active.get_meta("tab",false),"Selected settings tab")
				await process_frame
			home.menu.confirm_first()
			verify(home.menu.active.text=="CANCEL","First safe choice")
			home.menu.confirm_second()
			verify(home.menu.active.text=="CANCEL","Second safe choice")
		elif p=="home":
			verify(home.menu.rows[home.menu.selected].text=="SETTINGS","Return focus")
	home.queue_free()
	await process_frame
	gm.training=true
	gm.weapon="kastane"
	gm.enemy="kinissa"
	var game=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.hud.toggle_boxes()
	for i in 4: game.hud.cycle_dummy()
	game.toggle_pause()
	game.pause_menu.controls(game.toggle_pause)
	game.toggle_pause()
	var a=game.a
	var b=game.b
	for w in gm.weapons:
		a.equip(w)
		for slot in ["heavy_neutral","light_neutral","light_forward","kick","heavy_low","jump_attack","throw_move"]:
			a.reset(0)
			b.reset(1)
			a.position.x=0
			b.position.x=.87
			a.queue(slot)
			var m=a.weapon.get(slot)
			var count=0
			for j in m.startup_frames+m.active_frames+m.recovery_frames:
				a.tick(b,0,false)
				b.tick(a,0,false)
				verify(a.active()==(j>=m.startup_frames and j<m.startup_frames+m.active_frames),slot+" timing")
				if a.connects(b):
					verify(j==m.startup_frames,slot+" missed first frame")
					a.strike(b)
					count+=1
			verify(count==1,w+" "+slot)
		print(w," move timing passed")
	a.equip("kastane")
	game.begin()
	a.position.x=1.24
	game.dummy=2
	a.queue("light_neutral")
	for i in 10: game._physics_process(0)
	verify(b.hp==99,"guard chip")
	a.queue("light_forward")
	for i in game.stop+1: game._physics_process(0)
	verify(a.chain==2,"hitstop cancel")
	game.dummy=0
	game.begin()
	a.position.x=1.24
	a.queue("light_neutral")
	for i in 10: game._physics_process(0)
	a.queue("light_forward")
	for i in game.stop+13: game._physics_process(0)
	a.queue("heavy_neutral")
	for i in game.stop+18: game._physics_process(0)
	verify(a.best>=3,"three hit combo")
	for i in 130: game._physics_process(0)
	verify(b.hp==100 and game.time==5940,"training recovery")
	game.practice=false
	game.begin()
	game.stage="play"
	game.time=1
	game._physics_process(0)
	verify(game.wins==[0,0],"draw")
	for rank in 3:
		gm.difficulty=rank
		game.wins=[0,0]
		game.begin()
		for j in 15000:
			game._physics_process(0)
			if game.stage=="result": break
		verify(game.stage=="result" and game.wins==[0,2],"AI test %d"%rank)
		print("AI ",rank," match ",game.wins)
	game.queue_free()
	await create_timer(.65).timeout
	print("FAILED" if failed else "PASS")
	quit(1 if failed else 0)