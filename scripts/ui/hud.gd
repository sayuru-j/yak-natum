extends "res://scripts/ui/base.gd"
var strip:Panel
func fit_ui():
	if !is_inside_tree(): return
	super()
	position.y=0
	var view=get_viewport_rect().size
	if strip:
		strip.position=Vector2(-position.x,view.y-105)
		strip.size.x=view.x
		for item in get_children():
			if item is Control and item!=strip and item.has_meta("base_y"): item.position.y=view.y-720+item.get_meta("base_y")
var game
var drain=[100.,100.]
var banner:=""
var boxes:=false
var combo_age=[0,0]
var delay=[0,0]
var pops=[1.,1.,1.]
var tweens=[null,null,null]
var portraits=[]
const BLACK=Color("0a0810")
const LEMON=Color("ffea51")

func _ready():
	super()
	font.font_names=["Impact","Roboto Condensed","Arial Narrow","DejaVu Sans"]
	font.font_weight=900
	font.font_stretch=80

# Render one close-up per fighter on a separate stage, outside combat physics.
func make_portrait(i,awakened=false):
	var view=SubViewport.new()
	view.size=Vector2i(224,224)
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_4X
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	var rig=preload("res://scenes/fighter/articulated_rig.tscn").instantiate()
	view.add_child(rig)
	rig.setup_kid(i==1 or awakened)
	rig.rotation.y=(1-2*i)*(-.83)+(PI if i else 0.)
	rig.pose("idle",0,0)
	rig.set_process(false)
	if awakened:
		rig.Cel.set_parameter(rig,"key_tint",Color("ff8127"))
	if awakened or game.fighters[i].devil_form:
		rig.Cel.set_parameter(rig,"rim_color",Color("ff4214"))
	var light=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-28,32*(1-2*i),0)
	view.add_child(light)
	var camera=Camera3D.new()
	camera.position=Vector3(0,1.92,4)
	if rig.devil_rig: camera.position=Vector3(.19 if awakened else -.19,1.76,4)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=.85
	view.add_child(camera)
	portraits.append(view.get_texture())

func pop(index):
	if tweens[index]: tweens[index].kill()
	var tween=create_tween()
	tweens[index]=tween
	tween.tween_method(func(v): pops[index]=v; queue_redraw(),.48,1.14,.085).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(v): pops[index]=v; queue_redraw(),1.14,1.,.11)

func reset_round():
	drain=[100.,100.]
	combo_age=[0,0]
func display(s):
	if portraits.is_empty() and game:
		for i in 2: make_portrait(i)
		make_portrait(0,true)
	banner=s
	if s!="": pop(2)
	if s in ["COUNTER!","YAKKU FORM"]: tweens[2].tween_interval(.38).finished.connect(func(): display(""))
	queue_redraw()
func show_hits(i):
	combo_age[i]=52
	pop(i)
func step():
	for i in 2:
		var hp=game.fighters[i].hp
		if hp>=drain[i]:
			drain[i]=hp
			delay[i]=0
		elif delay[i]>0: delay[i]-=1
		else: drain[i]=move_toward(drain[i],hp,1.25)
		combo_age[i]-=1
	queue_redraw()
func word(s,x,y,sz,c=Color.WHITE):
	var f=font if s!="∞" else sans
	var p=Vector2(x-f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5,y)
	draw_string_outline(f,p+Vector2(2,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,BLACK)
	draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,3,BLACK)
	draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func slab(x,y,w,h,lean,c):
	draw_colored_polygon([Vector2(x,y),Vector2(x+w,y),Vector2(x+w+lean,y+h),Vector2(x+lean,y+h)],c)
func portrait(i):
	var d=1-i*2
	var x=29 if i==0 else 1251
	slab(x-5*d,24,94*d,95,15*d,Color("a85eff" if i==0 else "ff624a"))
	slab(x,17,96*d,96,15*d,BLACK)
	slab(x+5*d,21,88*d,88,14*d,Color("8460ea" if i==0 else "fa7554"))
	if portraits.size()<=i: return
	var pts=PackedVector2Array([Vector2(x+5*d,21),Vector2(x+93*d,21),Vector2(x+107*d,109),Vector2(x+19*d,109)])
	var uv=PackedVector2Array([Vector2(i,0),Vector2(1-i,0),Vector2(1-i,1),Vector2(i,1)])
	draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,portraits[2 if i==0 and game.a.yakku_ticks>0 else i])
func callout(s,x,y,sz,index,c):
	draw_set_transform(Vector2(x,y),-.06,Vector2.ONE*pops[index])
	var w=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+sz*.65
	slab(-w/2+10,-sz*.47,w,sz*.97,-18,BLACK)
	slab(-w/2-14,sz*.52,w*.64,5,-5,c)
	word(s,0,sz*.36,sz,c)
	draw_set_transform(Vector2.ZERO)

var yakku_button:Button
var yakku_key=""
func setup_yakku():
	yakku_button=Button.new()
	var keys=InputMap.action_get_events("yakku")
	yakku_key=keys[0].as_text().trim_suffix(" (Physical)") if !keys.is_empty() else "Click"
	if OS.has_feature("mobile"): yakku_key="Tap"
	yakku_button.focus_mode=Control.FOCUS_NONE
	yakku_button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	yakku_button.tooltip_text="Unleash the curse left by the Dream Devil to enter Yakku Form, temporarily boosting strike speed, damage, and guard-break pressure."
	for state in ["normal","pressed","hover","hover_pressed","disabled","focus"]:
		yakku_button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	yakku_button.button_down.connect(request_yakku)
	place(yakku_button,279,84,275,51)
func request_yakku():
	if game.stage=="play" and !game.pause_menu: game.yakku_request=true
func draw_yakku():
	var ticks=game.a.yakku_ticks
	var color=Color("ff7944") if ticks else Color("bc81ff")
	var status=yakku_key.to_upper()
	if ticks: status="%d S"%ceili(ticks/60.)
	elif game.a.yakku_used:
		status="USED"
		color=Color("9995ac")
	slab(282,84,263,42,10,BLACK)
	var fraction=float(ticks)/game.a.YAKKU_DURATION if ticks else 1.
	slab(294,117,255*fraction,5,1,color)
	word("YAKKU FORM",375,109,20,color)
	word(status,495,109,17,Color.WHITE)
func _draw():
	if !game: return
	draw_yakku()
	if GameManager.show_fps: word(str(Engine.get_frames_per_second())+" FPS",640,134,17,LEMON)
	for i in 2:
		var f=game.fighters[i]
		var x=108 if i==0 else 1172
		var d=1-i*2
		slab(x,39,456*d,45,10*d,BLACK)
		slab(x,43,453*d,37,8*d,Color("47223a"))
		for item in [[drain[i],Color("ff4849")],[(drain[i]+f.hp)*.5,LEMON],[f.hp,Color("15d6a4")]]:
			if item[0]>0: slab(x,43,item[0]*4.53*d,37,8*d,item[1])
		if f.hp>0:
			slab(x,43,f.hp*4.53*d,5,d,Color("9affcc"))
			slab(x+7*d,74,f.hp*4.53*d,6,d,Color("0eaa8a"))
		var title=f.weapon.weapon_name.to_upper()
		word(title,x+224*d,71,23)
		slab(x+24*d,84,79*d,24,6*d,BLACK)
		word("P1" if i==0 else ("CPU" if !game.practice else "DOJO"),x+66*d,103,17,LEMON)
		for k in 2:
			var p=Vector2(x+d*(430-24*k),25)
			draw_circle(p,9,BLACK)
			draw_circle(p,5,LEMON if game.wins[i]>k else Color("615475"))
		portrait(i)
		if f.burn>0: word("BURN",x+103*d,144,20,Color("ffae53"))
		if f.side_effect!="" and f.fsm.state==f.S.ATTACK: word("RECOIL",x+103*d,144,20,GOLD)
		if GameManager.show_combo and combo_age[i]>0 and f.combo>=2:
			callout("%d HITS!"%f.combo,x+103*d,191,42,i,LEMON)
		if boxes:
			for area in [f.hurt,f.hit]:
				if area.box.disabled: continue
				var bounds=area.bounds()
				var start=game.cam.unproject_position(Vector3(bounds.position.x,bounds.position.y,0))
				var end=game.cam.unproject_position(Vector3(bounds.end.x,bounds.end.y,0))
				var rect=Rect2(start,end-start).abs()
				rect.position-=position
				draw_rect(rect,Color.CYAN if area==f.hurt else Color.RED,false,3)
	slab(587,20,106,81,0,BLACK)
	slab(591,24,98,73,0,Color("342949"))
	slab(591,89,98,8,0,Color("a16aff"))
	word("∞" if game.practice else str(ceili(game.time/60.0)),640,80,53)
	if banner!="":
		var counter=banner in ["COUNTER!","YAKKU FORM"]
		callout(banner,640,get_viewport_rect().size.y*(.32 if counter else .44),46 if counter else 85,2,Color("ff774d") if counter else LEMON)
var data
func training_bar():
	strip=panel(0,615,1280,105)
	data=label("Waiting for first strike",39,629,720,17)
	label("F1    Hitboxes      •      F2    Dummy behavior",39,666,620,16,GOLD)
	button("Hitboxes   ·   Off",643,toggle_boxes,false,763,184).name="Boxes"
	button("Dummy   ·   Stand",643,cycle_dummy,true,963,277).name="Dummy"
	for item in get_children():
		if item!=yakku_button: item.set_meta("base_y",item.position.y)
	fit_ui()
func cycle_dummy():
	game.dummy=(game.dummy+1)%4
	$Dummy.text="Dummy   ·   "+["Stand","Crouch","Auto-Guard","Counter-Attack"][game.dummy]
func toggle_boxes():
	boxes=!boxes
	$Boxes.text="Hitboxes   ·   "+("On" if boxes else "Off")
func _input(event):
	if game and event is InputEventScreenTouch and event.pressed and yakku_button.get_global_rect().has_point(event.position):
		request_yakku()
	if game and game.practice and !game.pause_menu and event is InputEventKey and event.pressed and !event.echo:
		if event.keycode==KEY_F1: toggle_boxes()
		if event.keycode==KEY_F2: cycle_dummy()
func _process(_dt):
	if GameManager.show_fps: queue_redraw()
	if data and game.a.move:
		var m=game.a.move
		var extra=16 if game.a.side_effect=="Recoil" else 0
		var recovery=m.recovery_frames+m.active_frames+extra
		var state=game.a.fsm
		var frame=state.frame
		var phase="Ready"
		if state.state==game.a.S.ATTACK:
			phase="Startup" if frame<m.startup_frames else ("Active" if game.a.active() else "Recovery")
			phase+=" "+str(frame+1)
		data.text="%s   /   %s   •   Startup %d   Active %d   Recovery %d   Hit %+d   Block %+d"%[m.move_name,phase,m.startup_frames,m.active_frames,m.recovery_frames+extra,m.hitstun_frames-recovery+extra,m.blockstun_frames-recovery]