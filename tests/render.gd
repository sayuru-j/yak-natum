extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var gm=root.get_node("GameManager")
	gm.training=true
	gm.reduced_flash=false
	gm.weapon="kastane"
	gm.enemy="lansa"
	var count=0
	for dir in ["arena","main","ui","fighter","vfx"]:
		for file in DirAccess.get_files_at("res://scenes/"+dir):
			if !file.ends_with(".tscn"): continue
			var scene=load("res://scenes/"+dir+"/"+file).instantiate()
			root.add_child(scene)
			if file=="dojo_arena.tscn":
				for id in range(-1,6):
					scene.theme(id)
					assert(scene.stage.get_node("Boards").mesh!=null)
					var sky=scene.layers[0]
					assert(sky.has_node("Chani") and sky.has_node("Rivi")==(id==5))
					for part in scene.stage.get_children():
						if !(part is MeshInstance3D or part is MultiMeshInstance3D): continue
						var paint=part.material_override
						assert(paint.shader==preload("res://assets/shaders/cel_character.gdshader"))
						assert(paint.next_pass.shader==preload("res://assets/shaders/ink_outline.gdshader"))
					await process_frame
			if file=="match.tscn":
				scene.set_physics_process(false)
				assert(scene.cam.projection==Camera3D.PROJECTION_PERSPECTIVE)
				assert(scene.cam.position.z==13)
				for f in scene.fighters:
					var mesh=f.visual.kid.find_child("char1",true,false)
					var paint=mesh.get_active_material(0)
					assert(paint.shader==preload("res://assets/shaders/cel_character.gdshader"))
					assert(paint.next_pass.shader==preload("res://assets/shaders/ink_outline.gdshader"))
					assert(paint.get_shader_parameter("albedo_tex")!=null)
				scene.a.position.x=-.73
				scene.b.position.x=.73
				scene.a.queue("light_forward")
				scene.b.queue("heavy_neutral")
				for i in 18:
					scene._physics_process(0)
					if scene.stop>0: break
				assert(scene.b.hp<100)
				assert(scene.hud.banner=="COUNTER!")
				var target=scene.b.visual.kid.find_child("char1",true,false).get_active_material(0)
				assert(target.get_shader_parameter("hit_flash")==1.0)
				for f in scene.fighters:
					for part in [f,f.hurt,f.hit]: assert(part.global_position.z==0)
				await process_frame
				await process_frame
				for j in 8: scene._physics_process(0)
				assert(target.get_shader_parameter("hit_flash")==0.0)
				scene.hud.toggle_boxes()
				for w in gm.weapons:
					scene.a.equip(w)
					scene.a.attune(true)
					scene.a.refresh()
					var imported=0
					for socket in scene.a.visual.kid_held:
						for mesh in socket.find_children("*","MeshInstance3D",true,false):
							var paint=mesh.get_active_material(0)
							assert(paint.shader==preload("res://assets/shaders/cel_character.gdshader"))
							assert(paint.next_pass!=null)
							if paint.get_shader_parameter("albedo_tex")!=null:
								imported+=1
					assert(imported==(2 if w in ["unarmed","kinissa","pandam"] else 1),w)
					await process_frame
				scene.hud.display("COUNTER!")
			if file=="hit_spark.tscn": scene.burst(Vector2(150,150),true,1)
			if file=="slash_trail.tscn": scene.sweep(Vector2(300,300),140,Color.ORANGE,1,6)
			await process_frame
			await process_frame
			scene.queue_free()
			await process_frame
			count+=1
	print("Rendered ",count," scenes")
	gm.stop_audio()
	# Allow audio playback and the mixer cleanup queue to finish before exiting.
	await create_timer(1.6,true,false,true).timeout
	quit()