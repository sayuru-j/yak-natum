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
	stop_voice()
	Engine.time_scale=1
	get_tree().change_scene_to_file("res://scenes/main/"+scene+".tscn")
var music:=0.8
var voice:=0.9
const VOICE_DIR="res://assets/audio/voice-over/"
const SFX_DIR="res://assets/audio/sfx/"
var narrator=AudioStreamPlayer.new()
var voice_paths={}
var current_line=""
var muted:=false
var quality:=2
var screen_mode:=0
var resolution:=0
var vsync:=true
var fps_limit:=120 if OS.has_feature("android") else 60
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
const SETTINGS=["master","music","sfx","voice","muted","quality","screen_mode","resolution","vsync","fps_limit","joystick_mode","control_size","control_opacity","haptic","shake_level","reduced_flash","show_combo","show_fps","bindings"]
var sounds={}
var tracks={}
var current_track=""
var crossfade:Tween
const SHRINE="moonlit_shrine_ambience"
const DRUMS="yak_bera_drums"
var fullscreen:=OS.has_feature("mobile")
var unlimited_fps:=false
func _ready():
	story.restore()
	for a in ["left","right","jump","down","light","heavy","kick","grab","yakku","pause"]:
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
	setup_audio()
	apply_settings()

func setup_audio():
	for bus in ["Music","SFX","Voice"]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	narrator.name="Narrator"
	narrator.bus="Voice"
	add_child(narrator)
	for file in ResourceLoader.list_directory(VOICE_DIR):
		if !file.ends_with(".ogg"): continue
		var key=file.get_basename() if file.begins_with("ending_") else file.get_slice("_",0)
		voice_paths[key]=VOICE_DIR+file
	for file in ResourceLoader.list_directory(SFX_DIR):
		if !file.ends_with(".wav"): continue
		var cue=file.get_basename()
		var player=AudioStreamPlayer.new()
		player.name=cue
		player.bus="SFX"
		player.stream=load(SFX_DIR+file)
		player.max_polyphony=3
		player.volume_db=-9.0 if cue.begins_with("slash") or cue in ["menu","land","jump","knockdown"] else -6.0
		add_child(player)
		sounds[cue]=player
	for track in [SHRINE,DRUMS]:
		var player=AudioStreamPlayer.new()
		player.name=track
		player.bus="Music"
		player.stream=load(SFX_DIR+track+".ogg")
		player.volume_linear=0.
		add_child(player)
		tracks[track]=player

func narrate(key:String):
	# Weapon selection redraws the encounter without changing the narration.
	if current_line==key: return
	stop_voice()
	if !voice_paths.has(key):
		push_warning("Missing narration for "+key)
		return
	current_line=key
	narrator.stream=load(voice_paths[key])
	if DisplayServer.get_name()!="headless": narrator.play()

func stop_voice():
	current_line=""
	narrator.stop()
	narrator.stream=null

func play_music(track):
	if current_track==track or DisplayServer.get_name()=="headless": return
	current_track=track
	if crossfade: crossfade.kill()
	crossfade=create_tween().set_parallel().set_ignore_time_scale(true)
	for key in tracks:
		var player=tracks[key]
		if key==track:
			if !player.playing: player.play()
			crossfade.tween_property(player,"volume_linear",.34 if track==SHRINE else .25,.65)
		elif player.playing:
			crossfade.tween_property(player,"volume_linear",0.,.5)
			crossfade.tween_callback(player.stop).set_delay(.51)

func stop_audio():
	stop_voice()
	if crossfade: crossfade.kill()
	current_track=""
	for player in tracks.values(): player.stop()
	for player in sounds.values(): player.stop()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: stop_audio()

func sound(id):
	if DisplayServer.get_name()=="headless": return
	var player=sounds[id]
	if id.begins_with("slash") or id.begins_with("hit") or id=="guard":
		player.pitch_scale=randf_range(.96,1.04)
	player.play()

func apply_audio():
	for bus in ["Master","Music","SFX","Voice"]:
		var idx=AudioServer.get_bus_index(bus)
		var level=float(get(bus.to_lower()))
		AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(level,.00001)))
		AudioServer.set_bus_mute(idx,level<=0 or (bus=="Master" and muted))

func interpolate_fighters():
	# Skip the additional pose evaluation at a normal 60 FPS cap.
	return Engine.max_fps==0 or Engine.max_fps>Engine.physics_ticks_per_second*Engine.time_scale

func apply_frame_limit():
	Engine.max_fps=fps_limit
	var sync_mode=DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode()!=sync_mode:
		DisplayServer.window_set_vsync_mode(sync_mode)
func apply_settings():
	apply_audio()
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