extends Node3D
var cam=preload("res://scripts/arena/arena_camera.gd").new()
var layers=[]
var night=ShaderMaterial.new()
@export_range(-1,6) var initial_theme:int=-1
var stage:Node3D
var mist=ColorRect.new()
func _ready():
	night.shader=preload("res://assets/shaders/night_ink.gdshader")
	add_child(cam)
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_CANVAS
	cam.environment.background_canvas_max_layer=-2
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("a59fd9")
	cam.environment.ambient_light_energy=.24
	cam.environment.fog_enabled=true
	cam.environment.fog_light_color=Color("aca3dc")
	cam.environment.fog_density=.008
	var key=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-35,32,0)
	key.light_cull_mask=1
	add_child(key)
	var world=WorldEnvironment.new()
	world.environment=cam.environment
	add_child(world)
	var canvas=CanvasLayer.new()
	canvas.layer=-2
	add_child(canvas)
	for i in 3:
		var art=preload("res://scripts/arena/art.gd").new()
		art.index=i
		canvas.add_child(art)
		layers.append(art)
	get_viewport().size_changed.connect(fit_arena)
	fit_arena()
	mist.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mist.material=ShaderMaterial.new()
	mist.material.shader=preload("res://scripts/arena/atmosphere.gdshader")
	canvas.add_child(mist)
	var dust=GPUParticles3D.new()
	var m=ParticleProcessMaterial.new()
	m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents=Vector3(8,3,0.1)
	m.gravity=Vector3(0,0.04,0)
	m.direction=Vector3(1,0.65,0)
	m.initial_velocity_min=0.25
	m.initial_velocity_max=0.65
	m.scale_min=0.3
	m.scale_max=1.2
	dust.process_material=m
	dust.draw_pass_1=QuadMesh.new()
	dust.draw_pass_1.size=Vector2(.035,.016)
	var gold=StandardMaterial3D.new()
	gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color=Color("ffce78")
	dust.material_override=gold
	dust.amount=[16,36,65][GameManager.quality]
	cam.environment.glow_enabled=GameManager.quality==2
	dust.lifetime=6
	dust.preprocess=6
	dust.position=Vector3(0,3,-1)
	add_child(dust)
	theme(initial_theme)
func fit_arena():
	mist.size=get_viewport().get_visible_rect().size
	for art in layers:
		art.fit_bounds(mist.size)
func _process(_dt):
	for i in 3:
		var a=layers[i]
		a.scale=Vector2.ONE*7.2/cam.current_zoom
		a.position=mist.size*.5-Vector2(640,360)*a.scale.x-Vector2(cam.position.x*(10+i*43),225/cam.center_y*(cam.center_y-cam.position.y))*a.scale.x
func theme(id,show_stage=true):
	var moonlit=id in [-1,0,1,3,4]
	var blue_moon=id==1
	if stage:
		stage.free()
		stage=null
	if show_stage and id!=6:
		stage=preload("res://scripts/arena/stage.gd").new()
		add_child(stage)
		stage.build(id,moonlit and !blue_moon)
	layers[0].visible=show_stage or id==6
	layers[2].visible=id==6
	night.set_shader_parameter("blue_moon",blue_moon)
	mist.material.set_shader_parameter("blue_moon",blue_moon)
	mist.material.set_shader_parameter("moonlit",moonlit)
	for art in layers:
		art.material=night if moonlit else null
		if id!=6: art.modulate=Color.WHITE
		if art.place_id!=id or (art.index==0 and !art.primary):
			art.place_id=id
			if art.index==0: art.set_sky()
			art.queue_redraw()
func sunrise(eclipse):
	var dawn=layers[0]
	dawn.eclipse=eclipse
	dawn.modulate=Color("6586cb")
	var tween=create_tween()
	tween.tween_property(dawn,"modulate",Color.WHITE,2.7)