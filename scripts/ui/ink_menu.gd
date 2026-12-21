extends "res://scripts/ui/base.gd"
const ITEMS=[["Story","story"],["Duel","duel"],["Training Dojo","practice"],["Armoury","armory"],["Settings","settings"],["Quit","quit"]]
const BLACK=Color("0d1019")
var rows=[]
var text_color=BLACK
var masks=0
var selected=-1
func open(home,previous=""):
	var initial=0
	masks=home.story.masks()
	if !home.story.daylight: text_color=Color("fff9ed")
	font.font_names=["Palatino Linotype","Georgia","DejaVu Serif"]
	var title=label("Y A K   N A T U M",391,97,356,17,Color("973224") if home.story.daylight else GOLD,false,true)
	title.add_theme_color_override("font_outline_color",Color("ffffff77") if home.story.daylight else BLACK)
	title.add_theme_constant_override("outline_size",3)
	for i in ITEMS.size():
		var b=Button.new()
		b.text=ITEMS[i][0].to_upper()
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font",font)
		b.add_theme_font_size_override("font_size",23)
		for k in ["normal","focus","hover","pressed","hover_pressed"]:
			var empty=StyleBoxEmpty.new()
			empty.content_margin_left=58
			b.add_theme_stylebox_override(k,empty)
		b.mouse_entered.connect(b.grab_focus)
		b.focus_entered.connect(select.bind(i))
		b.pressed.connect(GameManager.sound.bind("menu"))
		b.pressed.connect(home.choose.bind(ITEMS[i][1]))
		place(b,334,153+i*57,341,55)
		rows.append(b)
		if ITEMS[i][1]==previous: initial=i
	for i in rows.size():
		rows[i].focus_neighbor_top=rows[(i+rows.size()-1)%rows.size()].get_path()
		rows[i].focus_neighbor_bottom=rows[(i+1)%rows.size()].get_path()
	rows[initial].grab_focus()
	var shrine="SUNLIT SHRINE" if home.story.daylight else "MOONLIT SHRINE"
	label(shrine+"    /    %d OF 5 MASKS"%masks,391,511,350,14,text_color)
	if !OS.has_feature("mobile"):
		label("↑  ↓   Select       Enter   Accept",338,657,300,16,text_color,true)
func select(index):
	selected=index
	for i in rows.size():
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			rows[i].add_theme_color_override(key,Color("fffaf1") if i==index else text_color)
	queue_redraw()
func _draw():
	if selected<0: return
	brush(Rect2(328,153+57*selected,350,54))
	# Each empty hook becomes a lacquered mask as its seal is earned.
	draw_line(Vector2(390,551),Vector2(635,551),INK,4,true)
	draw_line(Vector2(390,550),Vector2(635,550),GOLD,1,true)
	for i in 5:
		var p=Vector2(412+50*i,577)
		draw_line(p-Vector2(0,26),p,INK,3,true)
		draw_circle(p,5,INK)
		draw_circle(p,2.5,GOLD)
		if i<masks: draw_mask(p,i)

func draw_mask(p,i):
	var lacquer=Color(["26bbb4","ec4633","b87ae2","be7640","ff9329"][i])
	for side in [-1,1]:
		draw_set_transform(p,0,Vector2(side,1))
		draw_colored_polygon([Vector2(0,-17),Vector2(11,-11),Vector2(21,-23),Vector2(18,4),Vector2(7,18),Vector2(0,21)],INK)
		draw_colored_polygon([Vector2(0,-14),Vector2(11,-7),Vector2(18,-16),Vector2(14,2),Vector2(5,13),Vector2(0,16)],lacquer)
		draw_colored_polygon([Vector2(1,1),Vector2(15,-6),Vector2(10,4),Vector2(4,4)],INK)
		draw_line(Vector2(5,1),Vector2(10,-1),GOLD,2,true)
		draw_line(Vector2(0,8),Vector2(10,6),INK,5,true)
		draw_colored_polygon([Vector2(4,7),Vector2(9,6),Vector2(5,15)],MILK)
	draw_set_transform(Vector2.ZERO)
	draw_line(p-Vector2(0,10),p-Vector2(0,4),GOLD,3,true)