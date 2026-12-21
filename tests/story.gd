extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var gm=root.get_node("GameManager")
	var s=gm.story
	s.save_path="user://campaign-test.cfg"
	assert(gm.voice_paths.size()==25)
	for path in gm.voice_paths.values():
		var clip=load(path)
		assert(clip is AudioStreamOggVorbis and !clip.loop and clip.get_length()>0)
	for take in [false,true]:
		s.restart(true)
		assert(!s.daylight)
		var home=load("res://scenes/main/dojo_home.tscn").instantiate()
		root.add_child(home)
		for page in 4:
			s.page=page
			home.show_page("story")
			assert(gm.current_line=="%02d"%page)
		s.page=4
		for step in 14:
			s.step=step
			home.show_page("story")
			assert(gm.current_line=="%02d"%(4+step))
		s.step=0
		home.show_page("home")
		assert(gm.current_line=="" and gm.narrator.stream==null)
		home.queue_free()
		await process_frame
		for k in 14:
			s.active=true
			s.choose(take and k==1)
			var g=load("res://scenes/main/match.tscn").instantiate()
			root.add_child(g)
			g.set_physics_process(false)
			assert(g.a.power==(1.3 if take and k==1 else 1.0))
			if k==13:
				g.wins=[1,0]
				g.begin()
				assert(s.phase==6)
				s.win()
			else:
				var victory_line="%02d"%(18+s.act()) if s.boss() else "22"
				g.wins=[2,0]
				g.stage="finish"
				g.winner=g.a
				g.wait=1
				g._physics_process(0)
				assert(gm.current_line==victory_line)
			assert(s.step==k+1)
			var copy=load("res://scripts/story.gd").new()
			copy.save_path=s.save_path
			copy.restore()
			assert(copy.daylight==(k==13 and !take))
			assert(copy.step==s.step and copy.dealt==s.dealt and copy.arm==s.arm)
			g.queue_free()
			await process_frame
		assert(s.complete() and s.masks()==5 and s.dealt==take)
		var h=load("res://scenes/main/dojo_home.tscn").instantiate()
		root.add_child(h)
		h.show_page("story")
		assert(gm.current_line==("ending_eclipse_dawn" if take else "ending_pure_dawn"))
		assert(h.arena.layers[0].eclipse==take)
		var sun=h.arena.layers[0].get_node("Rivi").material
		assert(sun.get_shader_parameter("solar") and sun.get_shader_parameter("eclipse")==take)
		h.show_page("home")
		assert(h.summit.material.shader==preload("res://assets/shaders/chani.gdshader"))
		assert(h.summit.material.get_shader_parameter("daylight")==!take)
		h.show_page("controls")
		assert(h.menu.blocker.material==h.summit.material)
		s.restart()
		assert(s.daylight==!take)
		h.queue_free()
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(s.save_path))
	print("Both journeys passed")
	quit()
