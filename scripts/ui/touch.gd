extends Node2D
const ICONS=preload("res://assets/attack_icons.svg")
const TRAVEL := 70.0
const GRAB_RADIUS := 110.0
const ACTIONS := [&"right", &"down", &"left", &"jump"]
var center := Vector2.ZERO
var offset := Vector2.ZERO
var finger := -1
var held: Array[StringName] = []

func _input(event):
	if !is_visible_in_tree(): return
	if event is InputEventScreenTouch:
		if !event.pressed or event.canceled:
			if event.index==finger: release_stick()
		elif finger==-1 and (event.position.distance_to(center)<=GRAB_RADIUS if GameManager.joystick_mode==0 else event.position.x<get_viewport_rect().size.x*.38 and event.position.y>get_viewport_rect().size.y*.42):
			if GameManager.joystick_mode==1: center=event.position
			finger=event.index
			move_stick(event.position)
	elif event is InputEventScreenDrag and event.index==finger:
		move_stick(event.position)

func move_stick(point:Vector2):
	offset=(point-center).limit_length(TRAVEL*GameManager.control_size)
	var vector=offset/(TRAVEL*GameManager.control_size)
	for i in ACTIONS.size():
		var action=ACTIONS[i]
		var amount=vector.dot(Vector2.RIGHT.rotated(i*PI/2))
		# Keep a held direction through small thumb movements near a sector edge.
		var threshold=0.56 if action==&"jump" else 0.40
		if action in held:
			if amount<threshold-0.13:
				Input.action_release(action)
				held.erase(action)
		elif amount>=threshold:
			held.append(action)
			Input.action_press(action)
	queue_redraw()

func release_stick():
	if finger==-1: return
	finger=-1
	for action in held: Input.action_release(action)
	held.clear()
	offset=Vector2.ZERO
	if is_inside_tree(): center=Vector2(149,(496 if GameManager.training else 593)+get_viewport_rect().size.y-720)
	queue_redraw()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_EXIT_TREE]:
		release_stick()
	elif what==NOTIFICATION_VISIBILITY_CHANGED and !is_visible_in_tree():
		release_stick()

func _ready():
	name="Touch"
	var y=496 if GameManager.training else 593
	center=Vector2(149,y)
	for spec in [["light",0,1033,y],["heavy",1,1123,y+58],["kick",2,1210,y-10],["grab",3,1123,y-59],["pause",-1,640,155]]:
		var key=TouchScreenButton.new()
		key.action=spec[0]
		key.set_meta("origin",Vector2(spec[2],spec[3]))
		key.shape=CircleShape2D.new()
		key.shape.radius=45*GameManager.control_size
		key.shape_centered=false
		add_child(key)
		if spec[1]>=0:
			var icon=Sprite2D.new()
			icon.texture=ICONS
			icon.hframes=4
			icon.frame=spec[1]
			icon.scale=Vector2.ONE*0.23*GameManager.control_size
			key.add_child(icon)
		key.pressed.connect(queue_redraw)
		key.released.connect(queue_redraw)
	get_viewport().size_changed.connect(layout)
	layout()
func layout():
	release_stick()
	var extra=get_viewport_rect().size-Vector2(1280,720)
	center.y=(496 if GameManager.training else 593)+extra.y
	for key in get_children():
		var origin:Vector2=key.get_meta("origin")
		key.position=origin+(Vector2(extra.x*.5,0) if key.action=="pause" else extra)
	queue_redraw()
func _draw():
	modulate.a=GameManager.control_opacity
	var gold=Color("ffce88")
	draw_circle(center,103*GameManager.control_size,Color("090d20a8"),true,-1,true)
	draw_arc(center,101*GameManager.control_size,0,TAU,96,Color("ffce88c0"),2,true)
	draw_arc(center,65*GameManager.control_size,0,TAU,80,Color("ffe1a73d"),1.5,true)
	for i in ACTIONS.size():
		var d=Vector2.RIGHT.rotated(i*PI/2)
		var p=center+d*88*GameManager.control_size
		var wing=d.orthogonal()*10
		var c=Color.WHITE if ACTIONS[i] in held else gold
		draw_polyline([p-d*8+wing,p,p-d*8-wing],c,4,true)
	var knob=center+offset
	draw_circle(knob+Vector2(0,4),39*GameManager.control_size,Color("09091688"),true,-1,true)
	draw_circle(knob,37*GameManager.control_size,Color("b64b2ce6") if finger>=0 else Color("313750ef"),true,-1,true)
	draw_arc(knob,36*GameManager.control_size,0,TAU,64,gold,2.5,true)
	draw_arc(knob,29*GameManager.control_size,PI*1.1,PI*1.8,32,Color("ffffff50"),2,true)
	for key in get_children():
		draw_circle(key.position,43*GameManager.control_size,Color("cc4729da") if key.is_pressed() else Color("0c1023d9"))
		draw_arc(key.position,43*GameManager.control_size,0,TAU,48,Color("ffce88"),2,true)
		if key.action=="pause":
			for side in [-1,1]:
				draw_rect(Rect2(key.position+Vector2(side*7-3,-11),Vector2(6,22)),Color("fff5dc"))