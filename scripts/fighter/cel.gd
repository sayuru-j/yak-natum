extends RefCounted
const CEL=preload("res://assets/shaders/cel_character.gdshader")
const INK=preload("res://assets/shaders/ink_outline.gdshader")

static func material(source:Material) -> ShaderMaterial:
	if source is ShaderMaterial and source.shader==CEL: return source
	var paint=ShaderMaterial.new()
	paint.shader=CEL
	paint.set_shader_parameter("rim_strength",[0.0,0.23,0.4][GameManager.quality])
	if source is BaseMaterial3D:
		paint.set_shader_parameter("albedo_color",source.albedo_color)
		if source.albedo_texture: paint.set_shader_parameter("albedo_tex",source.albedo_texture)
	var stroke=ShaderMaterial.new()
	stroke.shader=INK
	if !(source is BaseMaterial3D and source.albedo_texture):
		stroke.set_shader_parameter("outline_width",.012)
	paint.next_pass=stroke
	return paint

static func apply_cel_material(root:Node):
	if root is MeshInstance3D and root.mesh:
		if root.material_override:
			root.material_override=material(root.material_override)
		else:
			for i in root.mesh.get_surface_count():
				root.set_surface_override_material(i,material(root.get_active_material(i)))
	for child in root.get_children(): apply_cel_material(child)

static func set_parameter(root:Node,key:StringName,value):
	for mesh in root.find_children("*","MeshInstance3D",true,false):
		if !mesh.mesh or mesh.is_queued_for_deletion(): continue
		for i in mesh.mesh.get_surface_count():
			var paint=mesh.get_active_material(i)
			if paint is ShaderMaterial and paint.shader==CEL:
				paint.set_shader_parameter(key,value)