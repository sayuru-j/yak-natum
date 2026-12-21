extends "res://scripts/ui/base.gd"
const TEXT=Color("0d1019")
const CINNABAR=Color("942d21")
const PAPER=Color("fffaf1")
var sidebar=false
var overlay=false
var active:Control
var blocker:Control

func _ready():
	super()
	font.font_names=["Palatino Linotype","Georgia","DejaVu Serif"]
func fit_ui():
	super()
	if sidebar: position.x+=284
	if is_instance_valid(blocker):
		blocker.position=-position
		blocker.size=get_viewport_rect().size
func make_sidebar():
	sidebar=true
	fit_ui()
func _draw():
	var center=224. if sidebar else 640.
	var view=get_viewport_rect().size
	# Fade a pale wash into the scene on both sides of the text.
	var width=210. if sidebar else 229.
	var edge=126. if sidebar else 206.
	var wash=Color("f8f8fc",.62 if overlay else .7)
	var clear=Color(wash,0.)
	var left=center-width
	var right=center+width
	var top=-position.y
	var bottom=top+view.y
	draw_rect(Rect2(left,top,width*2,view.y),wash)
	for side in [-1,1]:
		var a=left if side==-1 else right
		var b=a+edge*side
		draw_polygon([Vector2(a,top),Vector2(b,top),Vector2(b,bottom),Vector2(a,bottom)],[wash,clear,clear,wash])
	if is_instance_valid(active) and active.get_parent()==self:
		if active is Button:
			var rect=active.get_rect().grow_individual(0,-2,0,-2)
			if active.has_meta("tab"): rect=rect.grow_individual(0,0,4,0)
			brush(rect)
		elif active is HSlider:
			seal(active.position+Vector2(-22,active.size.y*.5),.54)
func label(s,x,y,w,sz=22,c=MILK,center=false,serif=false):
	var tone=CINNABAR if c==GOLD else TEXT
	return super(s.to_upper() if serif else s,x,y,w,sz,tone,center,serif)
func track(item):
	item.mouse_entered.connect(item.grab_focus)
	item.focus_entered.connect(highlight.bind(item))
	if !is_instance_valid(active) or active.get_parent()!=self or active.is_queued_for_deletion():
		item.grab_focus()
func highlight(item):
	active=item
	for node in get_children():
		if !(node is Button): continue
		var color=PAPER if node==active else TEXT
		if node.has_meta("tab") and node!=active and node.get_meta("tab"): color=CINNABAR
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			node.add_theme_color_override(key,color)
	queue_redraw()
func button(title,y,fn,accent=false,x=463,w=354,h=49):
	var b=Button.new()
	b.text=title.to_upper()
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font",font)
	var inset=roundi(h*.98)
	var sz=20 if h>=44 else 16
	while sz>12 and font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w-inset-18:
		sz-=1
	b.add_theme_font_size_override("font_size",sz)
	for state in ["normal","focus","hover","pressed","hover_pressed"]:
		var style=StyleBoxEmpty.new()
		style.content_margin_left=inset
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(GameManager.sound.bind("menu"))
	b.pressed.connect(fn)
	place(b,x,y,w,h)
	track(b)
	if accent: b.grab_focus()
	highlight(active)
	return b
func modal(title):
	overlay=true
	blocker=TextureRect.new()
	blocker.texture=preload("res://assets/summit.png")
	blocker.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	blocker.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	blocker.show_behind_parent=true
	if !GameManager.story.daylight: blocker.material=preload("res://assets/shaders/chani.tres")
	blocker.mouse_filter=Control.MOUSE_FILTER_STOP
	place(blocker,-position.x,-position.y,get_viewport_rect().size.x,get_viewport_rect().size.y)
	label("Y A K   N A T U M",414,70,452,15,GOLD,true,true)
	label(title,414,111,452,34,MILK,true,true)
	queue_redraw()
func controls(back):
	for n in get_children(): n.queue_free()
	modal("Controls")
	var i=0
	for row in [["Move","A  /  D   or   ←  →"],["Jump","W   or   Space"],["Crouch","S"],["Light  /  Heavy","J   /   K"],["Kick  /  Throw","L   /   U or J + K"],["Guard","Hold away"],["Low guard","Away + S"],["Advance  /  Sweep","Forward + J   /   S + K"],["Pause","Esc"]]:
		label(row[0],451,181+i*39,180,17,GOLD)
		label(row[1],635,181+i*39,220,17)
		i+=1
	button("Back",558,back,true)