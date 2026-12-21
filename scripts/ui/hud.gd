extends "res://scripts/ui/base.gd"
var strip:Panel
func fit_ui():
	if !is_inside_tree(): return
	super()
	position.y=0
	var view=get_viewport_rect().size
	if yakku_button: yakku_button.position.x=123-position.x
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
# Fixed GLB close-ups keep the crop independent of skeleton update timing.
const PORTRAITS=[
	preload("res://assets/portraits/kid.png"),
	preload("res://assets/portraits/devil.png"),
	preload("res://assets/portraits/yakku.png")
]
var enemy_portrait:Texture2D=PORTRAITS[1]
const BLACK=Color("0a0810")


func _ready():
	super()
	font.font_names=["Palatino Linotype","Georgia","DejaVu Serif"]
	font.font_weight=700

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
func slab(x,y,w,h,lean,c):
	draw_colored_polygon([Vector2(x,y),Vector2(x+w,y),Vector2(x+w+lean,y+h),Vector2(x+lean,y+h)],c)
const BRASS=Color("d3a260")
const IVORY=Color("fff0cb")
const PLUM=Color("170f28")
const SIDES=[Color("bf9aff"),Color("ffad58")]

func diamond(p,r,c):
	draw_colored_polygon([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r],c)

func caption(s,x,y,sz,tint,face,align=0):
	var width=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pt=Vector2(roundf(x-width*align),y)
	draw_string_outline(face,pt+Vector2(0,1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,BLACK)
	draw_string(face,pt,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,tint)

func portrait(i):
	var center=Vector2(73,61)
	var active=i==0 and game.a.yakku_ticks>0
	var accent=SIDES[1] if active else SIDES[i]
	var flip=-1 if active else 1-2*i
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	for j in 8:
		var v=Vector2.from_angle((j+.5)*TAU/8.)
		points.append(center+v*46.)
		uv.append(Vector2(.5,.5)+v*Vector2(.53*flip,.53))
	draw_polyline(points+PackedVector2Array([points[0]]),BLACK,11,true)
	draw_polyline(points+PackedVector2Array([points[0]]),BRASS,5,true)
	var shades=PackedColorArray()
	for point in points:
		shades.append(PLUM.lerp(accent,.08+.45*(point.y-17.)/88.))
	draw_polygon(points,shades)
	draw_polygon(points,PackedColorArray([Color.WHITE]),uv,enemy_portrait if i==1 else PORTRAITS[2 if active else 0])
	draw_polyline(points+PackedVector2Array([points[0]]),BLACK,2,true)
	diamond(center+Vector2(0,44),8,BLACK)
	diamond(center+Vector2(0,44),5,accent)

func meter(i,half):
	var fighter=game.fighters[i]
	var length=half-191.
	var hp=clampf(fighter.hp,0.,100.)
	var fill=length*hp*.01
	var accent=SIDES[i]
	var low=hp<=20
	var tip=Color("ff565e") if low else accent
	var base=Color("b62249") if low else Color("7134d2" if i==0 else "da4c23")
	# Mirror the frame and fill together, then draw labels in screen space.
	var d=1-2*i
	var origin=640.-half*d
	draw_set_transform(Vector2(origin,0),0,Vector2(d,1))
	draw_polygon([Vector2(76,12),Vector2(half-49,12),Vector2(half-72,79),Vector2(76,79)],
		[Color("100a20e8"),Color("100a2060"),PLUM,PLUM])
	slab(99,42,length+36,35,-13,BLACK)
	slab(100,45,length+31,29,-11,BRASS)
	slab(101,47,length+27,25,-10,PLUM)
	draw_set_transform(Vector2(origin+d*124,50),0,Vector2(d,1))
	if drain[i]>hp:
		slab(0,0,drain[i]*length*.01,19,-8,Color("ec4654"))
		slab(0,0,(drain[i]+hp)*length*.005,19,-8,Color("ffdf83"))
	if fill>0:
		draw_polygon([Vector2.ZERO,Vector2(fill,0),Vector2(fill-8,19),Vector2(-8,19)],
			[tip,tip.lightened(.5),tip,base])
		slab(0,0,fill,2,-1,Color("fffadcb0"))
		slab(-6,14,fill,5,-2,Color("1c0b383b"))
		draw_line(Vector2(fill,0),Vector2(fill-8,19),IVORY,2,true)
	for k in range(1,4):
		var x=length*k*.25
		draw_line(Vector2(x,0),Vector2(x-8,19),Color("160c2988"),1.5,true)
	draw_set_transform(Vector2(origin,0),0,Vector2(d,1))
	portrait(i)
	if !game.practice:
		for k in 2:
			var p=Vector2(half-85-k*23,86)
			diamond(p,10,BLACK)
			diamond(p,7.5,BRASS)
			diamond(p,6,IVORY if game.wins[i]>k else PLUM)
	draw_set_transform(Vector2.ZERO)
	var role="P1" if i==0 else ("DOJO" if game.practice else "CPU")
	caption(role,origin+127*d,36,15,accent,sans,i)
	var title=fighter.weapon.weapon_name.to_upper()
	var start=127+sans.get_string_size(role,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+13
	var sz=20
	while sz>12 and font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>half-161-start:
		sz-=1
	caption(title,origin+start*d,37,sz,IVORY,font,i)
	caption("%d HP"%int(hp),origin+(half-68)*d,36,17,tip,sans,1-i)

func clock_face():
	var p=Vector2(640,56)
	draw_circle(p,50,BLACK,true,-1,true)
	draw_circle(p,46,BRASS,true,-1,true)
	draw_circle(p,44,PLUM,true,-1,true)
	draw_arc(p,39,0,TAU,80,Color("775476"),1.4,true)
	for side in [-1,1]:
		var at=p+Vector2(49*side,0)
		diamond(at,11,BLACK)
		diamond(at,8,BRASS)
		diamond(at,5,SIDES[0 if side<0 else 1])
	draw_circle(p+Vector2(0,-30),7,IVORY,true,-1,true)
	draw_circle(p+Vector2(0,-33),6,PLUM,true,-1,true)
	diamond(p+Vector2(0,34),4,BRASS)
	var seconds=ceili(game.time/60.)
	caption("\u221e" if game.practice else str(seconds),640,72,43,IVORY if game.practice or seconds>10 else Color("ff645d"),sans,.5)

func callout(s,x,y,sz,index,c):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*pops[index])
	var w=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+sz*.8
	var h=sz*.64
	for d in [-1,1]:
		draw_polygon([Vector2(0,-h),Vector2(w*.72*d,-h),Vector2(w*.72*d,h),Vector2(0,h)],
			[Color("10091ef5"),Color("10091e00"),Color("10091e00"),Color("10091ef5")])
		draw_line(Vector2(-w*.5,h*d),Vector2(w*.5,h*d),BRASS,2,true)
		for side in [-1,1]: diamond(Vector2(w*.5*side,h*d),4,IVORY)
	caption(s,0,sz*.34,sz,c,font,.5)
	draw_set_transform(Vector2.ZERO)
var yakku_button:Button
var yakku_key=""
func setup_yakku():
	yakku_button=Button.new()
	var keys=InputMap.action_get_events("yakku")
	yakku_key="Click"
	if !keys.is_empty() and keys[0] is InputEventKey:
		var key=keys[0]
		yakku_key=OS.get_keycode_string(key.physical_keycode if key.physical_keycode else key.keycode)
	if OS.has_feature("mobile"): yakku_key="Tap"
	yakku_button.focus_mode=Control.FOCUS_NONE
	yakku_button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	yakku_button.tooltip_text="Unleash the curse left by the Dream Devil to enter Yakku Form, temporarily boosting strike speed, damage, and guard-break pressure."
	for state in ["normal","pressed","hover","hover_pressed","disabled","focus"]:
		yakku_button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	yakku_button.button_down.connect(request_yakku)
	var width=maxf(223.,178.+sans.get_string_size(yakku_key.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
	place(yakku_button,123-position.x,77,width,40)
func request_yakku():
	if game.stage=="play" and !game.pause_menu: game.yakku_request=true
func draw_yakku():
	var ticks=game.a.yakku_ticks
	var tint=SIDES[1] if ticks else SIDES[0]
	var status=yakku_key.to_upper()
	if ticks: status="%d S"%ceili(ticks/60.)
	elif game.a.yakku_used:
		status="USED"
		tint=Color("aca3bb")
	var x=yakku_button.position.x+5
	var w=yakku_button.size.x
	slab(x,80,w-5,31,-13,BLACK)
	slab(x+2,82,w-11,27,-11,PLUM)
	var fraction=float(ticks)/game.a.YAKKU_DURATION if ticks else 1.
	slab(x-8,107,(w-13)*fraction,2,-1,tint)
	diamond(Vector2(x+12,94),9,tint)
	diamond(Vector2(x+12,94),5,PLUM)
	caption("YAKKU FORM",x+30,100,15,tint,sans)
	caption(status,x+w-26,100,15,IVORY,sans,1)

func _draw():
	if !game: return
	var half=get_viewport_rect().size.x*.5
	draw_yakku()
	if GameManager.show_fps: caption(str(Engine.get_frames_per_second())+" FPS",640,125,14,IVORY,sans,.5)
	for i in 2:
		var f=game.fighters[i]
		var d=1-i*2
		var x=640.-(half-112)*d
		meter(i,half)
		if f.burn>0: caption("BURN",x+103*d,144,20,SIDES[1],sans,.5)
		if f.side_effect!="" and f.fsm.state==f.S.ATTACK: caption("RECOIL",x+103*d,144,20,GOLD,sans,.5)
		if GameManager.show_combo and combo_age[i]>0 and f.combo>=2:
			callout("%d HITS!"%f.combo,x+103*d,191,35,i,SIDES[i])
		if boxes:
			for area in [f.hurt,f.hit]:
				if area.box.disabled: continue
				var bounds=area.bounds()
				var start=game.cam.unproject_position(Vector3(bounds.position.x,bounds.position.y,0))
				var end=game.cam.unproject_position(Vector3(bounds.end.x,bounds.end.y,0))
				var rect=Rect2(start,end-start).abs()
				rect.position-=position
				draw_rect(rect,Color.CYAN if area==f.hurt else Color.RED,false,3)
	clock_face()
	if banner!="":
		var counter=banner in ["COUNTER!","YAKKU FORM"]
		callout(banner,640,get_viewport_rect().size.y*(.32 if counter else .44),37 if counter else 67,2,SIDES[1] if counter else IVORY)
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