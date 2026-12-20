extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var gm=root.get_node("GameManager")
	var s=gm.story
	s.save_path="user://campaign-test.cfg"
	for take in [false,true]:
		s.restart()
		s.page=4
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
				g.wins=[2,0]
				g.stage="finish"
				g.winner=g.a
				g.wait=1
				g._physics_process(0)
			assert(s.step==k+1)
			var copy=load("res://scripts/story.gd").new()
			copy.save_path=s.save_path
			copy.restore()
			assert(copy.step==s.step and copy.dealt==s.dealt and copy.arm==s.arm)
			g.queue_free()
			await process_frame
		assert(s.complete() and s.masks()==5 and s.dealt==take)
		var h=load("res://scenes/main/dojo_home.tscn").instantiate()
		root.add_child(h)
		h.show_page("story")
		assert(h.arena.layers[0].eclipse==take)
		h.queue_free()
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(s.save_path))
	print("Both journeys passed")
	quit()
