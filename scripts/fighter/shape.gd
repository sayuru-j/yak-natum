extends Node3D
const Cel=preload("res://scripts/fighter/cel.gd")
func pigment(parent):
	match str(parent.name):
		"Head","Forearm","Hand": return "d8875f"
		"Torso","Arm0","Arm1": return "ac303f"
		"Pelvis","Thigh0","Thigh1": return "394066"
		"Shin","Foot": return "242035"
		"Mask": return "efbb70"
	return "d9a657"
func joint(parent,title,x=0.0,y=0.0,z=0.0):
	var j=Node3D.new()
	j.name=title
	parent.add_child(j)
	j.position=Vector3(x,y,z)
	return j
func part(parent,mesh,x,y,z,angle,col):
	var m=MeshInstance3D.new()
	m.mesh=mesh
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(pigment(parent) if col=="" else col)
	m.material_override=Cel.material(mat)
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