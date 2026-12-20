extends "res://scripts/ui/base.gd"
const ITEMS=[["Story","story"],["Duel","duel"],["Training Dojo","practice"],["Armoury","armory"],["Settings","settings"],["Quit","quit"]]
const BLACK=Color("0d1019")
var rows=[]
var selected=-1
func open(home,previous=""):
	var initial=0
	font.font_names=["Palatino Linotype","Georgia","DejaVu Serif"]
	var title=label("Y A K   N A T U M",391,97,356,17,Color("973224"),false,true)
	title.add_theme_color_override("font_outline_color",Color("ffffff77"))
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
	label("MOONLIT SHRINE    /    %d OF 5 MASKS"%home.story.masks(),391,511,350,14,BLACK)
	if !OS.has_feature("mobile"):
		label("↑  ↓   Select       Enter   Accept",338,657,300,16,BLACK,true)
func select(index):
	selected=index
	for i in rows.size():
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			rows[i].add_theme_color_override(key,Color("fffaf1") if i==index else BLACK)
	queue_redraw()
func _draw():
	if selected<0: return
	brush(Rect2(328,153+57*selected,350,54))