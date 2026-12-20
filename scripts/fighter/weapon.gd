extends "res://scripts/fighter/shape.gd"
@export var kind:int
var strip=ImmediateMesh.new()
var flames=[]
func ribbon(points,widths):
	var body=MeshInstance3D.new()
	body.mesh=strip
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("c2eaff")
	body.material_override=Cel.material(mat)
	add_child(body)
	draw_strip(points,widths)
func draw_strip(points,widths):
	strip.clear_surfaces()
	# Two faces with beveled normals keep the ink behind either side of a turning blade.
	for face in [-1,1]:
		strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in points.size():
			var normal=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized().orthogonal()
			for side in [face,-face]:
				var p=points[i]+normal*widths[i]*side
				strip.surface_set_normal(Vector3(normal.x*side,normal.y*side,face*.65).normalized())
				strip.surface_add_vertex(Vector3(p.x,p.y,face*.002))
		strip.surface_end()
func animate(extension,clock):
	if kind==11:
		var points=[]
		var widths=[]
		var p=Vector2(0,.15)
		for i in 53:
			var u=i/52.
			points.append(p)
			widths.append(.036-.014*u)
			var angle=(1.-extension)*u*7.45+sin(u*8-clock*.16)*(.09+extension*.36)
			p+=Vector2(sin(angle),cos(angle))*.061
		draw_strip(points,widths)
	elif kind==12:
		for i in flames.size():
			flames[i].scale.y=.95+.22*sin(clock*.33+i*2)
			flames[i].rotation.z=.23*sin(clock*.21+i)
func _ready():
	if kind in [4,5,6,9,10,11,12]:
		taper(self,0,0,.035,.04,.45)
		if kind==9:
			taper(self,0,.43,.034,.041,3.25)
			taper(self,0,2.25,.002,.109,.54)
			taper(self,0,1.935,.11,.038,.12)
			taper(self,0,-1.24,.042,.003,.21)
		elif kind==12:
			taper(self,0,.23,.064,.029,.95)
			taper(self,0,.685,.115,.063,.24)
			for i in 3:
				flames.append(taper(self,(i-1)*.046,.9,.001,.07,.32+i*.06,0,0,"ff5710"))
			flames.append(taper(self,0,.9,.001,.063,.31,0,.073,"ffe979"))
			taper(self,0,.71,.118,.111,.048)
		elif kind==11:
			ribbon([Vector2.ZERO,Vector2.UP],[.03,.03])
			animate(0,0)
		elif kind==10:
			taper(self,0,.22,.048,.042,1.18)
			ribbon([Vector2(0,.57),Vector2(.02,.94),Vector2(.04,1.23),Vector2(.15,1.45),Vector2(.43,1.52)],[.055,.139,.19,.134,.001])
		elif kind==4:
			ribbon([Vector2(0,.12),Vector2(.014,.32),Vector2(.09,.56),Vector2(.214,.72)],[.068,.061,.042,.001])
			taper(self,0,.116,.125,.104,.052)
		else:
			ribbon([Vector2(0,.14),Vector2(0,.56),Vector2(-.045,.95),Vector2(-.146,1.29),Vector2(-.291,1.51)],[.052,.056,.05,.038,.001])
			taper(self,0,.146,.156,.151,.05)
			taper(self,-.133,-.025,.024,.036,.34)
			oval(self,-.044,-.19,.219,.123,18)
			taper(self,.124,-.142,.011,.042,.187,54)
			oval(self,.122,.194,.131,.112)
			taper(self,.162,.248,.004,.035,.134,-29)
			oval(self,.146,.205,.025,.026,0,.064,"ffdc72")
		return
	if kind==0: return
	if kind==7:
		taper(self,0,.46,.044,.044,3.65)
		return
	if kind==8:
		taper(self,0,.38,.044,.044,1.26)
		for j in 9:
			var a=j*.24
			taper(self,-.35+.35*cos(a),1+.35*sin(a),.04-j*.004,.048-j*.004,.11,rad_to_deg(a))
		return
	var pole=kind==2
	var sai=kind in [3,4]
	var base=.93 if pole else (.07 if sai else .16)
	taper(self,0,0,.032,.032,(2.7 if pole else .42))
	taper(self,0,base,.091,.091,.038,0,0,"bf7337")
	var n=4 if sai else (13 if pole else 11)
	for i in n:
		var bend=0 if sai else (i*.0011 if pole else i*.00068)
		taper(self,-bend*i,base+.06+i*.11,.035 if i<n-1 else 0,.035,.125,rad_to_deg(2*bend/.11))
		if i<n-1:
			taper(self,.027-bend*i,base+.06+i*.11,.005,.005,.12,rad_to_deg(2*bend/.11),.012,"ffc989")
	if kind==3:
		for side in [-1,1]:
			taper(self,side*.092,.165,.009,.025,.22,-side*14)