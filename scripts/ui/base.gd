extends Control
const GOLD=Color("f9c779")
const MILK=Color("fff0ce")
const RED=Color("bb482d")
const INK=Color("16121c")
var font=SystemFont.new()
var sans=SystemFont.new()
func summit_material():
	return preload("res://assets/shaders/rivi.tres") if GameManager.story.daylight else preload("res://assets/shaders/chani.tres")

func fit_ui():
	if !is_inside_tree(): return
	var view=get_viewport_rect().size
	position=(view-size)*.5
	queue_redraw()
func _ready():
	size=Vector2(1280,720)
	get_viewport().size_changed.connect(fit_ui)
	fit_ui()
	mouse_filter=MOUSE_FILTER_IGNORE
	font.font_names=["Georgia","DejaVu Serif","Times New Roman"]
	font.font_weight=700
	sans.font_names=["Segoe UI","DejaVu Sans"]
	sans.font_weight=600
func box(bg,border=Color.TRANSPARENT):
	var b=StyleBoxFlat.new()
	b.bg_color=bg
	b.set_border_width_all(1)
	b.border_color=border
	b.content_margin_left=16
	b.content_margin_right=16
	return b
func panel(x,y,w,h,bg=Color("15111bf4"),border=Color("84603c")):
	var p=Panel.new()
	p.add_theme_stylebox_override("panel",box(bg,border))
	place(p,x,y,w,h)
	return p
func place(n,x,y,w,h):
	add_child(n)
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	return n
func label(s,x,y,w,sz=22,c=MILK,center=false,serif=false):
	var l=Label.new()
	if s.length()>46 and w<=370: l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.text=s
	l.add_theme_font_override("font",font if serif else sans)
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",c)
	if center: l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return place(l,x,y,w,sz+10)
func button(title,y,fn,accent=false,x=463,w=354,h=49):
	var b=Button.new()
	b.text=title
	b.add_theme_font_override("font",sans)
	b.add_theme_font_size_override("font_size",19)
	b.add_theme_color_override("font_color",MILK)
	b.add_theme_stylebox_override("normal",box(RED if accent else Color("29212a"),Color("936745") if accent else Color("493742")))
	b.add_theme_stylebox_override("hover",box(Color("873627"),GOLD))
	b.add_theme_stylebox_override("pressed",box(Color("70261c"),GOLD))
	b.pressed.connect(GameManager.sound.bind("menu"))
	b.pressed.connect(fn)
	place(b,x,y,w,h)
	return b
func brush(rect:Rect2):
	var scale_y=rect.size.y/54.
	draw_set_transform(Vector2(rect.position.x-328*rect.size.x/350.,rect.get_center().y),0,Vector2(rect.size.x/350.,scale_y))
	var y=0
	var random=RandomNumberGenerator.new()
	random.seed=321
	for j in range(-26,27):
		var lift=absf(j)/26.
		var l=328+random.randf_range(-10,10)+lift*20
		var r=678+random.randf_range(-19,13)-lift*34
		draw_line(Vector2(l,y+j),Vector2(r,y+j-2),Color("09090c"),2.6,true)
	for j in 290:
		var x=random.randf_range(337,652)
		var v=y+random.randf_range(23,29)*(1 if j%2 else -1)
		draw_line(Vector2(x,v),Vector2(x+random.randf_range(2,26),v-.5),Color("08080ab8"),random.randf_range(.4,1.8),true)
	draw_set_transform(Vector2.ZERO)
	seal(Vector2(rect.position.x+25*scale_y,rect.get_center().y),scale_y)
func seal(at:Vector2,factor:float):
	draw_set_transform(at,0,Vector2.ONE*factor)
	var p=Vector2.ZERO
	draw_circle(p,22,Color("100e13"),true,-1,true)
	draw_arc(p,20,0,TAU,64,Color("c63422"),3,true)
	for i in 5:
		var d=Vector2.from_angle(i*TAU/5.)
		var line=PackedVector2Array()
		for k in 24:
			var t=k/23.
			line.append(p+d*10+d.rotated(t*4.8-1.1)*(7.-5.*t))
		draw_polyline(line,Color("c63422"),2.8,true)
	draw_circle(p,3,Color("c63422"))
	draw_set_transform(Vector2.ZERO)