extends Node3D
const Cel=preload("res://scripts/fighter/cel.gd")

# Bake static parts together by finish, so repeated trim costs one draw per pass.
var batches={}
var finishes={}
var rng=RandomNumberGenerator.new()
var tube=CylinderMesh.new()
var stone=SphereMesh.new()
var stones=[]
var poles={}
var warm=false
var grove=false
var violet=false
static var weather:Texture2D

func finish(key,color,neon=.28):
	var source=StandardMaterial3D.new()
	source.albedo_color=Color(color)
	var paint=Cel.material(source)
	paint.set_shader_parameter("neon",neon)
	paint.set_shader_parameter("rim_strength",[0.,.008,.016][GameManager.quality])
	paint.set_shader_parameter("surface_kind",{"Boards":2,"Worn":2,"Stone":3,"Earth":3,"Bamboo":4,"Reed":4}.get(key,1))
	paint.set_shader_parameter("weather",weather)
	var haze="96705f" if warm else "627e79"
	paint.set_shader_parameter("haze_color",Color("815eaa" if violet else haze))
	paint.set_shader_parameter("shadow_tint",Color("726789"))
	paint.next_pass.set_shader_parameter("outline_width",.0035)
	finishes[key]=paint

func batch(key):
	if batches.has(key): return batches[key]
	var surfaces=SurfaceTool.new()
	surfaces.begin(Mesh.PRIMITIVE_TRIANGLES)
	batches[key]=surfaces
	return surfaces

func box(key,x,y,z,w,h,d,angle=0.):
	var part=BoxMesh.new()
	part.size=Vector3(w,h,d)
	batch(key).append_from(part,0,Transform3D(Basis(Vector3.BACK,angle),Vector3(x,y,z)))

func lathe(key,x,y,z,bottom,top,h):
	var part=CylinderMesh.new()
	part.radial_segments=8
	part.rings=0
	part.bottom_radius=bottom
	part.top_radius=top
	part.height=h
	batch(key).append_from(part,0,Transform3D(Basis.IDENTITY,Vector3(x,y,z)))

func build(id,violet_sky):
	violet=violet_sky
	name="Stage"
	warm=id in [2,3,5]
	grove=id in [-1,0,1]
	rng.seed=459+id
	tube.radial_segments=8
	tube.rings=0
	stone.radial_segments=7
	stone.rings=3
	if !weather:
		var noise=FastNoiseLite.new()
		noise.frequency=.068
		noise.fractal_octaves=5
		var image=noise.get_seamless_image(512,512)
		image.generate_mipmaps()
		weather=ImageTexture.create_from_image(image)
	var sun=DirectionalLight3D.new()
	sun.light_cull_mask=2
	sun.rotation_degrees=Vector3(-49,-32,0)
	sun.shadow_enabled=GameManager.quality>0
	sun.directional_shadow_max_distance=26
	sun.shadow_normal_bias=.45
	sun.light_energy=1.35
	if violet: sun.light_color=Color("d8b6ff")
	add_child(sun)
	finish("Boards","88664e" if warm else "766654",.03)
	finish("Earth","756551" if warm else "666354",.04)
	finish("Timber","663931" if warm else "514237",.06)
	finish("Stone","766454" if warm else "615f64",.05)
	finish("Worn","604b39" if warm else "52483e",.02)
	finish("Bronze","bd7937" if warm else "a77b50",.05)
	finish("Lacquer","a32320" if warm else "842f2c",.12)
	finish("Rope","bf995d",.03)
	finishes.Boards.set_shader_parameter("rim_strength",0.)
	deck()
	if grove or id in [2,4]:
		# Keep the cut reeds lighter than the stalks even in deep moonlight.
		var stalk="626b34" if grove else "514131"
		var reed="99854b" if grove else "826441"
		finish("Bamboo","624b86" if violet else stalk,.01)
		finish("Reed","97719d" if violet else reed,.02)
		woodland(id)
	if id in [3,5]:
		finish("Lamp","ff7721",.08)
		finishes.Lamp.set_shader_parameter("self_light",Color("ff871c")*1.45)
		balustrade()
		box("Timber",0,5.92,-2.5,38,.38,.65)
		box("Bronze",0,5.71,-2.5,38,.045,.69)
		for side in [-1,1]:
			for x in [6.76,10.7,14.64]:
				pillar(x*side,side)
				lantern((x-1.28)*side,3.76,-2.44)
	else:
		for side in [-1,1]: torch(side*5.88)
	if id==3: mask_hall()
	# Instance the many identical low-poly poles and rocks on the GPU.
	instances("Pebbles",stone,stones,finishes.Stone)
	for key in poles:
		instances(key+"Poles",tube,poles[key],finishes[key])
	stones.clear()
	poles.clear()
	for key in batches:
		var part=MeshInstance3D.new()
		part.name=key
		part.mesh=batches[key].commit()
		part.material_override=finishes[key]
		part.layers=2
		add_child(part)
	batches.clear()

func instances(label,mesh,transforms,paint):
	var group=MultiMeshInstance3D.new()
	group.name=label
	group.layers=2
	group.material_override=paint
	var data=MultiMesh.new()
	data.transform_format=MultiMesh.TRANSFORM_3D
	data.mesh=mesh
	data.instance_count=transforms.size()
	for i in transforms.size(): data.set_instance_transform(i,transforms[i])
	group.multimesh=data
	add_child(group)

func rand_between(a,b):
	return rng.randf_range(a,b)

func rock(at,size):
	var shape=Basis(Vector3.UP,rand_between(0.,TAU)).scaled(size)
	stones.append(Transform3D(shape,at))

func deck():
	# Physical floor remains y=0. The scenery leaves room for foot shadows.
	box("Earth",0,-.34,1.,46,.36,22.)
	for i in range(-25,26):
		var x=i*.62
		var width=rand_between(.39,.59)
		var back=rand_between(-2.48,-1.05)
		var front=rand_between(1.75,5.5)
		if grove and i%5==2: front=rand_between(.14,1.65)
		if i%3==0: front=5.9
		if absf(x)>5.7: back+=rand_between(0.,2.)
		box("Worn" if i%3==0 else "Boards",x,rand_between(-.145,-.108),(front+back)*.5,width,.105,front-back)
		if i%3==1 and front<3.:
			box("Worn",x+.027,-.12,front+2.78,width-.03,.1,4.6)
	for i in 145:
		var at=Vector3(rand_between(-12.,12.),-.115,rand_between(-4.,-2.25))
		var r=rand_between(.05,.48)
		rock(at,Vector3(r*1.45,r*.77,r))
	for i in 85:
		var at=Vector3(rand_between(-8.,8.),-.156,rand_between(1.,5.))
		rock(at,Vector3(.24,.074,.36)*rand_between(.3,1.))
	for i in 155:
		var x=rng.randi_range(-14,14)*.62+.31
		var z=rand_between(-2.,6.)
		var r=rand_between(.034,.124)
		rock(Vector3(x,-.145,z),Vector3(r,r*.79,r*1.6))

func pole(key,a:Vector3,b:Vector3,radius):
	var v=b-a
	var basis=Basis(Quaternion(Vector3.UP,v.normalized()))
	var scale_axes=Basis.from_scale(Vector3(radius*2.,v.length()*.5,radius*2.))
	if !poles.has(key): poles[key]=[]
	poles[key].append(Transform3D(basis*scale_axes,(a+b)*.5))

func torch(x):
	var z=-1.89
	lathe("Stone",x,.06,z,.41,.31,.42)
	lathe("Timber",x,1.66,z,.107,.077,2.94)
	for y in [.29,.4,1.42,1.49,2.78,2.85,2.92]:
		lathe("Rope",x,y,z,.122,.122,.053)
	lathe("Bronze",x,3.05,z,.09,.21,.21)
	var fire=preload("res://scripts/vfx/pandam_fire.gd").new()
	fire.position=Vector3(x,3.17,z)
	fire.flare=.55
	add_child(fire)
	if fire.light:
		fire.light.light_cull_mask=2
		fire.light.omni_range=3.3
		fire.light.omni_attenuation=.82

func balustrade():
	for y in [.17,.54]:
		box("Timber",0,y,-3.12,38,.09,.11)
	box("Bronze",0,.595,-3.12,38,.025,.12)
	for i in range(-12,13):
		var x=i*1.54
		box("Stone",x,.31,-3.12,.17,.78,.17)
		box("Timber",x,.68,-3.12,.25,.09,.25)
		lathe("Bronze",x,.79,-3.12,.105,.018,.14)

func pillar(x,side):
	var z=-2.55
	lathe("Lacquer",x,3.,z,.34,.29,5.55)
	box("Stone",x,.12,z,.89,.4,.89)
	lathe("Stone",x,.4,z,.56,.4,.22)
	for y in [.55,.72,4.85,5.06]:
		lathe("Bronze",x,y,z,.377,.377,.065)
	for i in 3:
		box("Timber",x,5.18+i*.19,z,.94+i*.43,.18,.75)
		box("Lacquer",x,5.26+i*.19,z,.98+i*.43,.04,.79)
	box("Timber",x-side*.7,5.12,z,.17,1.81,.24,side*.81)

func lantern(x,y,z,hanging=true):
	if hanging: lathe("Timber",x,(y+5.8)*.5,z,.022,.022,5.8-y)
	lathe("Lamp",x,y,z,.275,.275,.49)
	for sign_y in [-1,1]:
		lathe("Bronze",x,y+sign_y*.27,z,.32,.32,.06)
		lathe("Timber",x,y+sign_y*.32,z,.24,.24,.055)
	for i in 8:
		var a=i*TAU/8.
		box("Lacquer",x+cos(a)*.273,y,z+sin(a)*.273,.027,.5,.027)
	lathe("Timber",x,y+.42,z,.45,.09,.19)
	lathe("Bronze",x,y+.57,z,.08,.005,.16)
	if hanging: lathe("Lacquer",x,y-.53,z,.056,.023,.39)

func mask_hall():
	# Two banks leave the middle of the sky open to Chani.
	finish("Ivory","e6bd88",.08)
	for side in [-1,1]:
		for i in 9:
			var x=side*(2.05+(i%3)*1.34)
			var y=5.25-floori(i/3.)*1.06
			var z=-4.21
			var face=["Lacquer","Stone","Bronze"][i%3]
			box("Timber",x,(6.8+y)*.5,z,.034,6.8-y,.034)
			lathe(face,x,y,z,.24,.44,.63)
			lathe("Timber",x,y-.17,z,.248,.306,.14)
			lathe("Bronze",x,y+.32,z,.23,.04,.19)
			for d in [-1,1]:
				box("Timber",x+.16*d,y+.055,z+.29,.32,.135,.076,d*.4)
				box("Lamp",x+.16*d,y+.04,z+.334,.135,.04,.026,d*.4)
				lathe("Ivory",x+.155*d,y-.22,z+.24,.006,.059,.23)
				lathe("Ivory",x+.355*d,y+.36,z,.097,.004,.32)

func woodland(id):
	var foliage="54713d" if grove else "73503a"
	finish("Leaves","58477c" if violet else foliage,.03)
	# A clear opening over the fighting line keeps the moon and fighters visible.
	for side in [-1,1]:
		for i in [22,35,46][GameManager.quality]:
			var z=rand_between(-16.,-5.)
			var x=side*rand_between(3.7,12.)*(13.-z)/19.
			var a=Vector3(x,-.5,z)
			var b=a+Vector3(rand_between(-1.8,1.8),14.,rand_between(-.9,.9))
			var r=rand_between(.055,.24)
			pole("Bamboo" if i%4 else "Reed",a,b,r)
			if i%2==0:
				var stem=a.lerp(b,rand_between(.25,.52))
				var tip=stem+Vector3(-side*rand_between(.7,2.),rand_between(-.5,.7),.1)
				pole("Bamboo",stem,tip,.027)
				spray(stem,tip,10,.82)
		for i in 26:
			var at=Vector3(side*rand_between(.65,10.),-.1,rand_between(-3.1,-2.05))
			spray(at,at+Vector3(.28,.0,.0),8,.41)
		for x in [6.93,8.23,10.7]:
			var a=Vector3(x*side,-.19,-1.66)
			pole("Bamboo",a,a+Vector3(side*.5,8.,0),.17)
			for h in [1.18,1.25,1.32,1.4]:
				lathe("Rope",x*side+.09*side,h,-1.66,.19,.19,.047)
		for y in [.5,1.31]:
			pole("Reed",Vector3(side*5.88,y,-1.8),Vector3(side*16.,y,-1.8),.084)
	fence(id)
	if grove:
		for i in 52:
			var a=Vector3(rand_between(-7.,7.),-.34,rand_between(-6.2,-4.2))
			var b=a+Vector3(rand_between(-1.1,1.1),rand_between(1.6,2.62),rand_between(-.55,.15))
			pole("Bamboo" if i%3 else "Reed",a,b,rand_between(.055,.13))
		for side in [-1,1]:
			for i in 18:
				var stem=Vector3(side*rand_between(4.8,8.1),rand_between(6.1,8.6),rand_between(-9.,-4.2))
				var tip=stem+Vector3(-side*rand_between(1.2,4.15),rand_between(-1.,.1),0.)
				pole("Bamboo",stem,tip,.037)
				spray(stem,tip,18,1.04)
		hut(6.2 if id!=0 else -6.2)

func hut(x):
	var z=-6.2
	finish("Window","ff9d34",.0)
	finishes.Window.set_shader_parameter("self_light",Color("ee8837")*.53)
	box("Timber",x,1.36,z,3.54,3.1,1.2)
	for side in [-1,1]:
		box("Worn",x+side*1.07,3.73,z,3.06,.21,2.15,-side*.75)
		for i in 24:
			var a=Vector3(x,4.89,z+1.05-i*.09)
			var b=Vector3(x+side*rand_between(2.1,2.33),rand_between(2.58,2.78),a.z)
			pole("Reed",a,b,.077)
		box("Window",x+side*.78,2.18,z+.62,1.05,.82,.07)
		for j in range(-2,3):
			box("Timber",x+side*.78+j*.215,2.18,z+.68,.046,.95,.08)
		for y in [1.73,2.15,2.63]:
			box("Timber",x+side*.78,y,z+.68,1.19,.068,.08)
	for i in range(-9,10):
		var h=1.84-.166*abs(i)
		box("Timber",x+i*.17,2.88+h*.5,z+.5,.174,h,.15)

func spray(a,b,count,length):
	for i in count:
		var start=a.lerp(b,rand_between(0.,1.))
		var v=Vector3(rand_between(-.85,.85),rand_between(.36,1.),rand_between(-.52,.52))*length
		if a.y>1.: v.y*=-.59
		var spine=start+v*.45+Vector3.UP*length*.14
		var across=Vector3(v.y,-v.x,.0)*.105
		var leaves=batch("Leaves")
		for point in [start,start+v,spine+across,start,spine-across,start+v]:
			leaves.set_normal((Vector3.BACK+v).normalized())
			leaves.add_vertex(point)

func fence(id):
	var z=-3.52
	for h in [.42,1.04]:
		pole("Timber",Vector3(-16.,h,z),Vector3(16.,h,z),.082)
	for i in range(-62,63):
		var x=i*.224+rand_between(-.08,.08)
		var h=rand_between(.72,2.01)+smoothstep(2.3,7.,absf(x))*rand_between(.48,2.32)
		if id in [2,4]: h*=.54
		var a=Vector3(x,-.19,z+rand_between(-.36,.23))
		var b=a+Vector3(rand_between(-.91,.91),h+.19,rand_between(-.16,.42))
		var r=rand_between(.06,.133)
		var axis=(b-a).normalized()
		pole("Reed" if i%3 else "Bamboo",a,b,r)
		pole("Timber",b,b+axis*.009,r*.69)
	for i in range(-9,10):
		var x=i*1.46
		var a=Vector3(x,-.12,-2.81)
		pole("Timber",a,a+Vector3.UP*1.22,.093)
		for y in [.66,.71,.76]:
			lathe("Rope",x,y,a.z,.112,.112,.043)
		for j in 5:
			var t=j*.2
			var p=Vector3(x+1.46*t,.72-.18*sin(PI*t),a.z)
			var q=Vector3(x+1.46*(t+.2),.72-.18*sin(PI*(t+.2)),a.z)
			pole("Rope",p,q,.028)
