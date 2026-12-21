extends "res://scripts/ui/base.gd"
var arena=preload("res://scenes/arena/dojo_arena.tscn").instantiate()
var hero=preload("res://scenes/fighter/fighter.tscn").instantiate()
var layer=CanvasLayer.new()
var story=GameManager.story
var summit=TextureRect.new()
var menu
var mode:="home"
const DIFFICULTIES=["Novice","Sensei","Shadow Master"]
func _ready():
	super()
	story.active=false
	GameManager.play_music(GameManager.SHRINE)
	arena.initial_theme=6
	add_child(arena)
	add_child(layer)
	arena.add_child(hero)
	hero.setup(0,GameManager.weapon)
	summit.texture=preload("res://assets/summit.png")
	summit.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	summit.mouse_filter=Control.MOUSE_FILTER_IGNORE
	arena.layers[0].get_parent().add_child(summit)
	get_viewport().size_changed.connect(frame_summit)
	hero.position.x=.94
	arena.cam.zoom=5.42
	arena.cam.current_zoom=5.42
	arena.cam.fit_view()
	arena.cam.target=-.36
	arena.cam.position.x=-.36
	show_page("armory" if GameManager.armory else ("story" if story.returning else "home"))
	story.returning=false
	GameManager.armory=false
func _process(_dt):
	if hero.visible and GameManager.interpolate_fighters():
		hero.render_between_ticks(Engine.get_physics_interpolation_fraction())

func _physics_process(_dt):
	hero.advance_idle()
	if summit.visible: hero.get_node("Shadow").position.y=.01
	if Input.is_action_just_pressed("pause") and mode!="home":
		show_page("settings" if mode=="controls" else "home")
func show_page(page):
	if page!="story": GameManager.stop_voice()
	if menu:
		layer.remove_child(menu)
		menu.queue_free()
	var previous=mode
	mode=page
	refresh_summit()
	summit.visible=!(page=="story" and story.complete())
	hero.visual.rotation.y=PI/2+.59 if page=="home" else 0.
	arena.cam.zoom=6.6 if summit.visible else 5.42
	arena.cam.current_zoom=arena.cam.zoom
	arena.cam.fit_view()
	frame_summit()
	arena.theme(6 if page=="story" and story.complete() else 0,false)
	hero.visible=page!="story" or !story.complete()
	hero.equip(story.ARMS[story.arm] if page in ["home","story"] else GameManager.weapon)
	hero.visual.Cel.set_parameter(hero.visual,"neon",0.06)
	if page=="home":
		menu=preload("res://scripts/ui/ink_menu.gd").new()
		layer.add_child(menu)
		menu.open(self,previous)
		return
	if page in ["armory","settings"]:
		menu=load("res://scenes/ui/"+page+"_menu.tscn").instantiate()
		layer.add_child(menu)
		menu.open(self)
		return
	menu=preload("res://scripts/ui/ink_page.gd").new()
	layer.add_child(menu)
	if page=="controls":
		menu.controls(show_page.bind("settings"))
		return
	if page=="confirm": return
	sidebar()
	if page=="story": chapter()
	elif page=="duel":
		heading("Quick Duel","BEST OF THREE")
		menu.label("Difficulty",62,224,328,17,GOLD)
		menu.button("‹     "+DIFFICULTIES[GameManager.difficulty]+"     ›",263,cycle.bind(true),false,62,334).name="Difficulty"
		menu.label("Opponent weapon",62,341,328,17,GOLD)
		menu.button("‹     "+("Random" if GameManager.enemy=="random" else load("res://resources/weapons/"+GameManager.enemy+".tres").weapon_name)+"     ›",379,cycle.bind(false),false,62,334).name="Opponent"
		menu.button("Begin Duel",512,start.bind(false),true,62,334)
		menu.button("Back",578,show_page.bind("home"),false,62,334)
func sidebar():
	menu.make_sidebar()
func heading(title,sub):
	menu.label(sub,0,68,450,15,GOLD,true)
	menu.label(title,0,105,450,35,MILK,true,true)
func cycle(diff):
	if diff: GameManager.difficulty=(GameManager.difficulty+1)%3
	else:
		var options=["random"]+GameManager.weapons
		GameManager.enemy=options[(options.find(GameManager.enemy)+1)%options.size()]
	show_page("duel")
	menu.get_node("Difficulty" if diff else "Opponent").grab_focus()
func choose(key):
	if key=="practice": start(true)
	elif key=="quit":
		GameManager.stop_audio()
		get_tree().quit()
	else: show_page(key)
func start(is_training):
	GameManager.training=is_training
	GameManager.save()
	GameManager.go("match")
func paragraph(t,y):
	var l=menu.label(t,47,y,361,18,MILK)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size=Vector2(361,140)
func chapter():
	if story.complete():
		GameManager.narrate("ending_eclipse_dawn" if story.dealt else "ending_pure_dawn")
		arena.sunrise(story.dealt)
		heading("Eclipse Dawn" if story.dealt else "Pure Dawn","THE FIFTH SEAL")
		paragraph(story.AFTER[4]+(" In the reflection, a dark ring holds fast. From inside my own shadow I hear a familiar voice. ‘A deal is a deal.’" if story.dealt else " My shadow falls behind me. It is mine alone. At the shrine, my teacher finally blows out the lamp."),198)
		menu.button("New journey",499,confirm_restart,false,48,354)
	elif story.page<story.INTRO.size():
		GameManager.narrate("%02d"%story.page)
		heading("Ten years ago","PROLOGUE    /    %d OF 4"%(story.page+1))
		paragraph(story.INTRO[story.page],203)
		menu.button("Continue",500,next_page,true,48,354)
	else:
		GameManager.narrate("%02d"%(4+story.step))
		menu.label("ACT %d    /    "%(story.act()+1)+story.PLACES[story.act()].to_upper(),0,58,450,15,GOLD,true)
		menu.label(story.ACTS[story.act()],0,98,450,23,MILK,true,true)
		menu.label("ENCOUNTER %02d    /    "%(story.step+1)+story.bout()[1].to_upper(),0,164,450,16,GOLD,true)
		paragraph(story.bout()[3],208)
		menu.button("Weapon    /    "+story.NAMES[story.arm],351,cycle_arm,false,48,354)
		if story.step>0 and story.choice==0:
			menu.label("Chani   •   1 frame faster, block 1 more chip",0,404,450,15,GOLD,true)
			menu.label("Deal   •   Deal 30% more, take 20% more",0,429,450,15,MILK,true)
			menu.label("Cursed +2 chip, +4 recovery. Changes ending.",0,454,450,15,MILK,true)
			menu.button("Blessed",501,fight.bind(false),true,48,170)
			menu.button("Cursed",501,fight.bind(true),false,231,171)
		else:
			menu.button("Fight with the Deal" if story.choice==1 else "Fight",501,fight.bind(false),true,48,354)
	menu.button("Shrine",581,show_page.bind("home"),false,48,354)
func confirm_restart():
	show_page("confirm")
	menu.modal("New journey")
	menu.label("Erase this journey and all five masks?",423,211,434,19,MILK,true)
	menu.button("Keep this journey",338,show_page.bind("story"),true)
	menu.button("Erase and restart",407,restart_story)
func restart_story():
	story.restart()
	show_page("story")
func cycle_arm():
	var list=story.unlocked()
	story.arm=list[(list.find(story.arm)+1)%list.size()]
	story.save()
	show_page("story")
func next_page():
	story.page+=1
	story.save()
	show_page("story")
func fight(deal):
	if story.choice==0:
		story.choose(deal)
		if story.step>0: GameManager.sound("devil_deal" if deal else "chani_bless")
	story.active=true
	start(false)
func refresh_summit():
	summit.material=summit_material()
func frame_summit():
	if !summit.visible:
		hero.position=Vector3(.94,0,0)
		return
	var view=get_viewport_rect().size
	var tex=summit.texture.get_size()
	summit.size=tex*maxf(view.x/tex.x,view.y/tex.y)
	var anchor=Vector2(.697,.761)
	summit.position=(view-summit.size)*anchor
	hero.position=arena.cam.project_position(view*anchor,arena.cam.position.z)
	hero.position.z=0
	hero.snapshot_pose()