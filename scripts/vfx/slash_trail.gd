extends Node2D
var style=""
var thrust=false
var radius:float
var tint:Color
var side:int
var blade
var camera:Camera3D
var path=PackedVector3Array()
var age:=0
var span:=6
func sweep(p,r,c,d,frames):
	position=p
	radius=r
	tint=c
	side=d
	span=frames
	if style=="pandam":
		material=ShaderMaterial.new()
		material.shader=preload("res://assets/shaders/pandam_trail.gdshader")
func follow(item,cam):
	blade=item
	camera=cam
	path=item.tip_path.duplicate()
	queue_redraw()

func _process(_delta):
	if camera and age<span and is_instance_valid(blade) and !path.is_empty() and path[-1]!=blade.display_tip:
		queue_redraw()

func step():
	age+=1
	if age>span+5: queue_free()
	queue_redraw()
var ribbons=[]
func _draw():
	if camera:
		draw_tip_path()
		return
	if radius<=0: return
	ribbons.clear()
	var t=minf(1,.69+float(age)*.48/span)
	var alpha=1-clampf((age-span)/6.0,0,1)
	var colors=[Color("d71b37"),tint,Color("ffd653"),Color.WHITE] if tint.r>.8 else [Color("2944ec"),tint,Color("9fffff"),Color.WHITE]
	var torch=style=="pandam"
	for j in (1 if torch else 4):
		var mesh=ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 57:
			var f=i/56.0
			var a=.58*t-(1-f)*2.09*t
			var v=Vector2(cos(a)*side,sin(a))
			var p=v*radius*(.8+.2*f)
			if thrust:
				p=Vector2(side*radius*(.28+.76*f),0)
				v=Vector2.DOWN
			elif style=="ethunu":
				p=Vector2(side*radius*(.26+.77*f),sin(f*7.3-age*.27)*44-28)
				v=Vector2.DOWN
			elif style=="pandam":
				var spin=f*3.6-2.6+age*.19
				v=Vector2(side*cos(spin),sin(spin))
				p=v*radius*.87
			var width=[34.,24.,13.,5.][j]*sin(f*PI)*alpha
			if thrust: width*=.39
			if torch: width*=2.15
			for k in [-1,1]:
				var pt=p+v*width*(k*.55-.3)
				if torch: mesh.surface_set_uv(Vector2(f,(k+1)*.5))
				mesh.surface_set_color(Color(colors[j],alpha))
				mesh.surface_add_vertex_2d(pt)
		mesh.surface_end()
		ribbons.append(mesh)
		draw_mesh(mesh,null)
# Samples are recorded only on simulation ticks, including startup. Project
# again whenever the effect advances so camera movement cannot detach it.
func draw_tip_path():
	if age<span and is_instance_valid(blade) and blade.tip_path.size()>1:
		path=blade.tip_path.duplicate()
		path[-1]=blade.display_tip
	if path.size()<2: return
	var points=PackedVector2Array()
	for p in path: points.append(camera.unproject_position(p)-position)
	var fade=1.-clampf(float(age-span+1)/6.,0.,1.)
	var torch=style=="pandam"
	ribbons.clear()
	for layer in (1 if torch else 3):
		var mesh=ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var width=32. if torch else [15.,8.,2.5][layer]
		var color=Color.WHITE if torch else [Color(tint,.43),tint,Color.WHITE][layer]
		for i in points.size():
			var f=float(i)/(points.size()-1)
			var normal=points[maxi(0,i-1)].direction_to(points[mini(i+1,points.size()-1)]).orthogonal()
			for k in 2:
				mesh.surface_set_color(Color(color,color.a*fade*sqrt(f)))
				if torch: mesh.surface_set_uv(Vector2(f,k))
				mesh.surface_add_vertex_2d(points[i]+normal*(k*2-1)*width*sin(f*2.86))
		mesh.surface_end()
		ribbons.append(mesh)
		draw_mesh(mesh,null)
