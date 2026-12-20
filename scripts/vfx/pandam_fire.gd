extends Sprite3D

var flame=ShaderMaterial.new()
var light:OmniLight3D
var sparks:CPUParticles3D
var previous:Vector3
var initialized=false
var drift=Vector2.ZERO
var phase=0.0
var flare=0.0

func _ready():
	phase=randf_range(0.0,20.0)
	# The spatial shader generates all colour and opacity from UVs.
	var surface=GradientTexture2D.new()
	surface.width=8
	surface.height=8
	texture=surface
	pixel_size=.2
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin=1.
	flame.shader=preload("res://assets/shaders/pandam_fire.gdshader")
	flame.set_shader_parameter("phase",phase)
	material_override=flame
	if GameManager.quality>0:
		light=OmniLight3D.new()
		light.light_color=Color("ff822d")
		light.omni_range=.65
		light.light_energy=1.35
		light.omni_attenuation=1.35
		light.shadow_enabled=false
		add_child(light)
	sparks=CPUParticles3D.new()
	sparks.emitting=false
	sparks.top_level=true
	sparks.local_coords=false
	sparks.amount=[4,9,16][GameManager.quality]
	sparks.lifetime=.62
	sparks.randomness=.65
	sparks.direction=Vector3.UP
	sparks.spread=24
	sparks.initial_velocity_min=.55
	sparks.initial_velocity_max=1.55
	sparks.gravity=Vector3(.16,.62,0)
	sparks.scale_amount_min=.45
	sparks.scale_amount_max=1.2
	sparks.mesh=QuadMesh.new()
	sparks.mesh.size=Vector2(.013,.029)
	var ember=StandardMaterial3D.new()
	ember.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ember.vertex_color_use_as_albedo=true
	ember.albedo_color=Color("ffab47")
	ember.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ember.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	ember.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	sparks.material_override=ember
	sparks.color_ramp=Gradient.new()
	sparks.color_ramp.set_color(0,Color("fff4a2"))
	sparks.color_ramp.set_color(1,Color("ff380000"))
	sparks.color_ramp.add_point(.42,Color("ff9017"))
	add_child(sparks)

func _process(delta):
	var tip=global_position
	var motion=tip-previous
	previous=tip
	var target=Vector2.ZERO
	if initialized and motion.length_squared()<1.0:
		var velocity=motion/maxf(.001,delta)
		target=Vector2(clampf(-velocity.x*.085,-.94,.94),clampf(-velocity.y*.042,-.24,.16))
	drift=drift.lerp(target,1.-exp(-delta*18.))
	flame.set_shader_parameter("drift",drift)
	flame.set_shader_parameter("flare",flare)
	sparks.global_position=tip+Vector3.UP*.12
	if !initialized:
		sparks.emitting=true
		initialized=true
	if light:
		var t=Time.get_ticks_msec()*.001+phase
		light.light_energy=1.35+.19*sin(t*17.)+.12*sin(t*31.)+.4*flare