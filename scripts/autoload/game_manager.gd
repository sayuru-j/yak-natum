extends Node
var story=preload("res://scripts/story.gd").new()
var weapon := "unarmed"
var enemy := "random"
var difficulty := 1
var training := false
var armory := false
var master := 0.8
var sfx := 0.8
var weapons := ["unarmed","kastane","kinissa","lansa","keththa","ethunu","pandam"]
func go(scene:String):
	Engine.time_scale=1
	get_tree().change_scene_to_file("res://scenes/main/"+scene+".tscn")
var music:=0.8
var muted:=false
var quality:=2
var screen_mode:=0
var resolution:=0
var vsync:=true
var fps_limit:=60
var joystick_mode:=0
var control_size:=1.0
var control_opacity:=0.85
var haptic:=true
var shake_level:=2
var reduced_flash:=false
var show_combo:=true
var show_fps:=false
var bindings={}
var defaults={}
const SETTINGS=["master","music","sfx","muted","quality","screen_mode","resolution","vsync","fps_limit","joystick_mode","control_size","control_opacity","haptic","shake_level","reduced_flash","show_combo","show_fps","bindings"]
var sounds={}
var fullscreen:=OS.has_feature("mobile")
var unlimited_fps:=false
func _ready():
	story.restore()
	for a in ["left","right","jump","down","light","heavy","kick","grab","pause"]:
		defaults[a]=InputMap.action_get_events(a).duplicate()
	var settings_cfg=ConfigFile.new()
	if settings_cfg.load("user://settings.cfg")==OK:
		for k in SETTINGS: set(k,settings_cfg.get_value("settings",k,get(k)))
		apply_bindings()
	var cfg=ConfigFile.new()
	if cfg.load("user://dojo.cfg")==OK:
		for k in ["weapon","difficulty","enemy"]:
			set(k,cfg.get_value("dojo",k,get(k)))
		if !FileAccess.file_exists("user://settings.cfg"):
			for k in ["master","sfx","fullscreen","unlimited_fps"]: set(k,cfg.get_value("dojo",k,get(k)))
			fps_limit=0 if unlimited_fps else 60
			screen_mode=0 if fullscreen else 2
			vsync=!unlimited_fps
	for path in ResourceLoader.list_directory("res://resources/weapons"):
		if path.get_basename() in ["katana","naginata","twin_sai"]: continue
		if path.ends_with(".tres") and !weapons.has(path.get_basename()): weapons.append(path.get_basename())
	var aliases={"katana":"kastane","naginata":"lansa","twin_sai":"kinissa"}
	weapon=aliases.get(weapon,weapon)
	enemy=aliases.get(enemy,enemy)
	apply_settings()
	for id in ["hit","guard","slash","menu"]:
		var data=PackedByteArray()
		var n=11025 if id!="menu" else 4410
		var noise=0.
		for j in n:
			var t=j/22050.0
			noise=lerpf(noise,randf_range(-1,1),.38)
			var sample=sin(TAU*(58*t-1.75*exp(-63*t)))*.64+noise*.37
			if id=="guard": sample=.32*sin(TAU*t*933)+.24*sin(TAU*t*1543)+noise*.42
			if id=="slash": sample=noise*.56*sin(PI*minf(1,t*6))
			if id=="menu": sample=.23*sin(TAU*t*439)+.15*sin(TAU*t*661)
			data.append(clampi(roundi(sample*123*exp(-t*(17 if id!="slash" else 7))),-128,127) & 255)
		var stream=AudioStreamWAV.new()
		stream.mix_rate=22050
		stream.data=data
		sounds[id]=stream
func sound(id):
	if DisplayServer.get_name()=="headless": return
	var p=AudioStreamPlayer.new()
	p.stream=sounds[id]
	p.volume_db=linear_to_db(maxf(sfx,.00001))
	p.pitch_scale=randf_range(.89,1.08)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
func apply_frame_limit():
	Engine.max_fps=fps_limit
	var sync_mode=DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode()!=sync_mode:
		DisplayServer.window_set_vsync_mode(sync_mode)
func apply_settings():
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(master,.00001)))
	AudioServer.set_bus_mute(0,muted)
	if !OS.has_feature("mobile") and DisplayServer.get_name()!="headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,screen_mode==1)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if screen_mode==0 else DisplayServer.WINDOW_MODE_WINDOWED)
		if screen_mode==1: DisplayServer.window_set_size(DisplayServer.screen_get_size())
		elif screen_mode==2: DisplayServer.window_set_size([Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][resolution])
	apply_frame_limit()
func save():
	var cfg=ConfigFile.new()
	for k in ["master","sfx","weapon","fullscreen","unlimited_fps","difficulty","enemy"]:
		cfg.set_value("dojo",k,get(k))
	cfg.save("user://dojo.cfg")
	var settings_cfg=ConfigFile.new()
	for k in SETTINGS: settings_cfg.set_value("settings",k,get(k))
	settings_cfg.save("user://settings.cfg")
func apply_bindings():
	for action in defaults:
		InputMap.action_erase_events(action)
		if bindings.has(action) and bindings[action]!=0:
			var ev=InputEventKey.new()
			ev.physical_keycode=bindings[action]
			InputMap.action_add_event(action,ev)
		elif !bindings.has(action):
			for ev in defaults[action]: InputMap.action_add_event(action,ev)