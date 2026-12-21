extends "res://scripts/ui/ink_page.gd"
var home
var tab=-1
var waiting=""
const TABS=["Audio","Display","Controls","Access","Save"]
func open(owner):
	home=owner
	show_tab(0)
func clear():
	for child in get_children():
		remove_child(child)
		child.queue_free()
func show_tab(index):
	var previous=active.position.y if tab==index and is_instance_valid(active) else -1.
	tab=index
	waiting=""
	clear()
	make_sidebar()
	label("Y A K   N A T U M",0,12,448,13,GOLD,true,true)
	label("Settings",0,36,448,29,MILK,true,true)
	for i in TABS.size():
		var widths=[87,103,119,101,85]
		var x=-24
		for j in i: x+=widths[j]+1
		var b=button(TABS[i],76,show_tab.bind(i),i==tab,x,widths[i],33)
		b.set_meta("tab",i==tab)
		b.alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_size_override("font_size",13)
		b.add_theme_font_override("font",sans)
		for state in ["normal","focus","hover","pressed","hover_pressed"]:
			var style=StyleBoxFlat.new()
			style.bg_color=Color.TRANSPARENT
			style.content_margin_left=24
			style.border_width_bottom=3 if i==tab else 1
			style.border_color=CINNABAR if i==tab else Color("241c3855")
			if state=="focus": style.border_color=CINNABAR
			b.add_theme_stylebox_override(state,style)
		b.size=Vector2(widths[i],33)
		highlight(active)
	match tab:
		0:
			slider("Master Volume","master",138)
			slider("Music Volume","music",220)
			slider("SFX Volume","sfx",302)
			slider("Voice Volume","voice",384)
			toggle("Mute All","muted",478)
		1:
			choice("Graphics Quality","quality",["Low","Medium","High"],130)
			if !OS.has_feature("mobile"):
				choice("Screen Mode","screen_mode",["Fullscreen","Borderless","Windowed"],193)
				choice("Resolution","resolution",["1280 × 720","1600 × 900","1920 × 1080"],256)
				toggle("V-Sync","vsync",319)
			choice("Visual FPS Limit","fps_limit",[60,90,120,0],382,["60","90","120","Unlimited"])
		2:
			if OS.has_feature("mobile"):
				choice("Joystick","joystick_mode",["Fixed","Floating"],132)
				slider("Controls Size","control_size",210,0.65,1.25)
				slider("Controls Opacity","control_opacity",294,0.25,1.0)
				toggle("Haptic Vibration","haptic",383)
			else:
				var actions=["left","right","jump","down","light","heavy","kick","grab","yakku","pause"]
				var names=["Left","Right","Jump","Crouch","Light","Heavy","Kick","Throw","Yakku Form","Pause"]
				for i in actions.size():
					var ev=InputMap.action_get_events(actions[i])
					var key=ev[0].as_text() if ev.size()>0 else "Unbound"
					button(names[i]+"    /    "+key,118+i*40,rebind.bind(actions[i]),false,46,353,39)
				button("Reset to defaults",526,reset_keys,false,46,353,42)
		3:
			choice("Screen Shake","shake_level",["Off","Reduced","Full"],138)
			toggle("Reduced Flashes","reduced_flash",202)
			toggle("Combo & Damage Popups","show_combo",266)
			toggle("Show FPS Counter","show_fps",330)
			label("Language    /    English",56,404,335,17,GOLD)
			label("Sinhala translation is not available yet.",56,435,340,14)
		4:
			label("Reset campaign progress and unlocked masks.",28,167,394,16,MILK,true)
			button("Reset Progress",252,confirm_first,false,47,353)
	button("Done",620,home.show_page.bind("home"),false,47,353)
	for node in get_children():
		if (node is Button or node is HSlider) and !node.has_meta("tab") and node.position.y==previous: node.grab_focus()
func slider(title,key,y,minimum=0.0,maximum=1.0):
	label(title.to_upper(),50,y,280,16,MILK,false,true)
	var value_text=label("%d%%"%roundi(GameManager.get(key)*100),333,y-5,65,17,GOLD)
	value_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var bar=HSlider.new()
	bar.min_value=minimum
	bar.max_value=maximum
	bar.step=0.01
	bar.value=GameManager.get(key)
	bar.value_changed.connect(slide.bind(key))
	bar.value_changed.connect(func(v): value_text.text="%d%%"%roundi(v*100))
	for state in ["slider","grabber_area","grabber_area_highlight"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("28223744") if state=="slider" else CINNABAR
		style.content_margin_top=3
		style.content_margin_bottom=3
		bar.add_theme_stylebox_override(state,style)
	for key_name in ["grabber","grabber_highlight"]:
		bar.add_theme_icon_override(key_name,preload("res://assets/ink_slider.svg"))
	place(bar,52,y+28,345,35)
	track(bar)
func slide(value,key):
	GameManager.set(key,value)
	GameManager.apply_audio()
	GameManager.save()
func choice(title,key,options,y,labels=[]):
	var value=GameManager.get(key)
	var idx=options.find(value) if key=="fps_limit" else int(value)
	var names=labels if labels.size()>0 else options
	button(title+"    /    "+str(names[idx])+"   ›",y,cycle.bind(key,options,idx),false,47,353,49)
func cycle(key,options,idx):
	var n=(idx+1)%options.size()
	GameManager.set(key,options[n] if key=="fps_limit" else n)
	GameManager.apply_settings()
	GameManager.save()
	show_tab(tab)
func toggle(title,key,y):
	button(title+"    /    "+("On" if GameManager.get(key) else "Off"),y,flip.bind(key),false,47,353,49)
func flip(key):
	GameManager.set(key,!GameManager.get(key))
	GameManager.apply_settings()
	GameManager.save()
	show_tab(tab)
func rebind(action):
	waiting=action
	label("Press a key for "+action+"  •  Esc cancels",30,580,390,14,GOLD,true)
	set_process_input(true)
func _input(event):
	if waiting=="" or !(event is InputEventKey) or !event.pressed or event.echo: return
	get_viewport().set_input_as_handled()
	if event.keycode!=KEY_ESCAPE:
		var key=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		for action in GameManager.defaults:
			if action!=waiting:
				for existing in InputMap.action_get_events(action):
					if existing is InputEventKey and (existing.physical_keycode==key or existing.keycode==key):
						GameManager.bindings[action]=0
		GameManager.bindings[waiting]=key
		GameManager.apply_bindings()
		GameManager.save()
	waiting=""
	show_tab(tab)
func reset_keys():
	GameManager.bindings.clear()
	GameManager.apply_bindings()
	GameManager.save()
	show_tab(tab)
func confirm_first():
	clear()
	make_sidebar()
	label("Reset progress?",0,161,448,29,GOLD,true,true)
	label("Erase campaign, masks and daylight unlock?",45,238,360,16)
	button("Continue",323,confirm_second,false,47,353)
	button("Cancel",392,show_tab.bind(4),true,47,353)
func confirm_second():
	clear()
	make_sidebar()
	label("Confirm reset",0,161,448,29,GOLD,true,true)
	label("This cannot be undone.",45,238,360,16)
	button("Erase progress",323,reset_progress,false,47,353)
	button("Cancel",392,show_tab.bind(4),true,47,353)
func reset_progress():
	GameManager.story.restart(true)
	home.refresh_summit()
	show_tab(4)