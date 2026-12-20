extends Node3D
const Cel=preload("res://scripts/fighter/cel.gd")
func part(parent,mesh,x,y,z,angle,col):
	var m=MeshInstance3D.new()
	m.mesh=mesh
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("d9a657" if col=="" else col)
	m.material_override=Cel.material(mat)
	if parent==self:
		if col in ["ff5710","ffe979"]:
			m.material_override.set_shader_parameter("neon",0.)
		elif col=="":
			m.material_override.set_shader_parameter("steel",.45)
	parent.add_child(m)
	m.position=Vector3(x,y,z)
	m.rotation.z=deg_to_rad(angle)
	return m
func taper(parent,x,y,top,bottom,h,angle=0,z=0,col=""):
	var m=CylinderMesh.new()
	m.top_radius=top
	m.bottom_radius=bottom
	m.height=h
	m.radial_segments=16
	return part(parent,m,x,y,z,angle,col)
func oval(parent,x,y,w,h,angle=0,z=0,col=""):
	var sphere=SphereMesh.new()
	sphere.radius=w*.5
	sphere.height=h
	return part(parent,sphere,x,y,z,angle,col)