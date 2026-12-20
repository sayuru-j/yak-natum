extends "res://scripts/ui/ink_page.gd"
func open(home):
	home.sidebar()
	label("Y A K   N A T U M",0,24,448,14,GOLD,true,true)
	label("Armoury",0,52,448,30,MILK,true,true)
	var i=0
	for w in GameManager.weapons:
		var row=button(load("res://resources/weapons/"+w+".tres").weapon_name,105+i*45,select.bind(home,w),GameManager.weapon==w,53,347,44)
		if GameManager.weapon==w:
			var check=label("◆",357,114+i*45,30,16,GOLD,true)
			check.mouse_filter=Control.MOUSE_FILTER_IGNORE
			row.tooltip_text="Equipped"
		i+=1
	var item=home.hero.weapon
	var desc=label(item.description,53,431,353,15,MILK)
	desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	desc.size=Vector2(353,74)
	i=0
	for stat in ["Damage","Speed","Reach"]:
		label(stat,54,509+i*31,100,17)
		for k in 10:
			panel(156+k*25,518+i*31,21,10,CINNABAR if k<item.get(stat.to_lower()+"_rating") else Color("29294336"),Color.TRANSPARENT)
		i+=1
	button("Done",623,home.show_page.bind("home"),false,53,347)
func select(home,w):
	GameManager.weapon=w
	GameManager.save()
	home.show_page("armory")