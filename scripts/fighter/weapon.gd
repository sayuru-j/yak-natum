extends "res://scripts/fighter/shape.gd"
@export var kind:int
var hand:=0
var fire:Sprite3D
var paint:ShaderMaterial
# Furthest blade vertices in the grip's local coordinates. Both dagger
# meshes use the same handle-relative offsets.
const TIPS={
	4:Vector3(-.082,.652,0), 5:Vector3(-.158,1.251,0), 7:Vector3(0,2.205,0),
	8:Vector3(-.63,1.25,0), 9:Vector3(0,2.435,0), 10:Vector3(-.045,1.524,0),
	11:Vector3(-.047,1.625,0), 12:Vector3(0,.716,0)
}
var tip_path=PackedVector3Array()
var display_tip:=Vector3.ZERO

func sample_tip(frame:Transform3D,extension:float,record:bool):
	var tip:Vector3=TIPS[ALIASES.get(kind,kind)]
	if kind==11:
		# Same extension as whip.gdshaderinc, after FBX unit conversion.
		tip.y+=1.614*extension
		tip.x*=1.-.65*extension
	display_tip=frame*tip
	if !record: return
	tip_path.append(display_tip)
	if tip_path.size()>6: tip_path.remove_at(0)

# Source handle centre in FBX space, then overall length in fighter units.
const MODELS={
	0:["angampora_hands",Vector3(-.245,-.12,.046),.52],
	4:["twin_kinissa",Vector3(-.276,-.124,0),.84],
	5:["kasthane",Vector3(-.323,-.012,0),1.52],
	9:["lansa",Vector3(-.106,0,0),4.02],
	10:["keththa",Vector3(-.315,-.026,0),1.87],
	11:["ethunu_kaduwa",Vector3(-.374,-.023,0),1.86],
	12:["pandama",Vector3(0,-.139,0),1.16]
}
const ALIASES={1:5,2:9,3:4,6:5}

func _ready():
	if kind in [7,8]:
		story_weapon()
		return
	var id=ALIASES.get(kind,kind)
	var spec=MODELS[id]
	var path="res://assets/models/weapons/%s/%s"%[spec[0],spec[0]]
	var model=load(path+".fbx").instantiate()
	add_child(model)
	var grip:Vector3=spec[1]
	if id in [0,4]:
		model.get_node("Grip"+str(1-hand)).free()
		if hand==1:
			if id==0: grip.x=-grip.x
			else: grip.y+=.244
	var mesh=model.find_children("*","MeshInstance3D",true,false)[0]
	var rotation_axis=Basis.IDENTITY if id in [0,12] else Basis(Vector3.BACK,PI*.5)
	model.basis=rotation_axis.scaled(Vector3.ONE*spec[2])
	model.position=-(model.basis*grip)
	var source=StandardMaterial3D.new()
	source.albedo_texture=load(path+".png")
	paint=Cel.material(source)
	paint.set_shader_parameter("steel",.12 if id==0 else .42)
	if kind==6: paint.set_shader_parameter("rim_color",Color("ffdc67"))
	# Account for the centimetre-to-metre conversion on the FBX mesh node.
	paint.next_pass.set_shader_parameter("outline_width",.009/(spec[2]*absf(mesh.scale.x)))
	mesh.material_override=paint
	if id==11: mesh.extra_cull_margin=2.0
	if id==12:
		fire=preload("res://scripts/vfx/pandam_fire.gd").new()
		fire.position.y=.716
		add_child(fire)

func animate(extension,_clock):
	if kind==11:
		paint.set_shader_parameter("uncoil",extension)
		paint.next_pass.set_shader_parameter("uncoil",extension)
	elif kind==12:
		fire.flare=extension

func story_weapon():
	if kind==7:
		taper(self,0,.46,.044,.044,3.65)
		return
	if kind==8:
		taper(self,0,.38,.044,.044,1.26)
		for j in 9:
			var a=j*.24
			taper(self,-.35+.35*cos(a),1+.35*sin(a),.04-j*.004,.048-j*.004,.11,rad_to_deg(a))
		return