extends CanvasLayer
const Trail=preload("res://scripts/vfx/slash_trail.gd")
const MASK_BIT=4
var paint=ShaderMaterial.new()
var mask=SubViewport.new()
var lens=Camera3D.new()
var omen=Control.new()
var copy=BackBufferCopy.new()
var camera:Camera3D
var actors:Array
var effects:Node2D
var target:Vector3
var total:=0
var tier:=0
var mode:=0
var reduced:=false

func setup(fighters:Array,fx:Node2D):
	layer=5
	hide()
	actors=fighters
	effects=fx
	mask.transparent_bg=true
	mask.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(mask)
	lens.cull_mask=MASK_BIT
	lens.environment=Environment.new()
	mask.add_child(lens)
	add_child(omen)
	omen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	omen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	omen.draw.connect(draw_omen)
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)
	var panel=ColorRect.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	paint.shader=preload("res://assets/shaders/impact_frame.gdshader")
	paint.set_shader_parameter("fighters",mask.get_texture())
	panel.material=paint
	get_viewport().size_changed.connect(frame_view)

func trigger(hit_world_pos:Vector3,total_frames:int,level:int,cam:Camera3D):
	if total_frames<=0: return
	camera=cam
	target=hit_world_pos
	total=total_frames
	tier=level
	reduced=GameManager.reduced_flash
	camera.punch_in(target,.045 if reduced else (.18 if tier==2 else .13))
	show()
	frame_view()
	step_frame(total)

# Capture only the frozen rigs and attack ribbons. The arena shares the world
# but never receives this visibility bit. No second render between hits.
func frame_view():
	if !visible or !camera: return
	var size=get_viewport().get_visible_rect().size
	paint.set_shader_parameter("impact_uv",camera.unproject_position(target)/size)
	if reduced: return
	omen.queue_redraw()
	mask.size=Vector2i(size)
	lens.global_transform=camera.global_transform
	lens.fov=camera.fov
	for fighter in actors:
		for mesh in fighter.visual.find_children("*","GeometryInstance3D",true,false):
			mesh.layers |= MASK_BIT
	for child in mask.get_children():
		if child!=lens: child.free()
	for source in effects.get_children():
		if !(source is Trail) or source.is_queued_for_deletion(): continue
		var ribbon=Trail.new()
		for key in ["style","thrust","radius","tint","side","blade","camera","path","age","span"]:
			ribbon.set(key,source.get(key))
		ribbon.position=source.position
		mask.add_child(ribbon)
	mask.render_target_update_mode=SubViewport.UPDATE_ONCE

func step_frame(remaining_frames:int):
	if !visible: return
	if remaining_frames<=0:
		hide()
		for child in mask.get_children():
			if child!=lens: child.free()
		camera.reset_punch()
		mode=0
		paint.set_shader_parameter("mode",0)
		paint.set_shader_parameter("burst_intensity",0.)
		return
	var hidden_ticks=2 if tier==2 else 0
	var elapsed=total-remaining_frames
	mode=0
	if !reduced:
		if elapsed<hidden_ticks: mode=3
		elif remaining_frames*2>total-hidden_ticks: mode=1
		else: mode=2
	omen.visible=mode==3
	copy.visible=mode==3
	paint.set_shader_parameter("mode",mode)
	paint.set_shader_parameter("burst_intensity",.68+.32*float(remaining_frames)/total)

func draw_omen():
	var red=Color("ed002c")
	omen.draw_rect(Rect2(Vector2.ZERO,omen.size),Color.BLACK)
	var scale_factor=omen.size.y/720.
	omen.draw_set_transform(omen.size*Vector2(.5,.31),0.,Vector2.ONE*scale_factor)
	omen.draw_circle(Vector2.ZERO,262,red)
	omen.draw_circle(Vector2(0,12),245,Color.BLACK)
	for side in [-1,1]:
		omen.draw_set_transform(omen.size*Vector2(.5,.31),0.,Vector2(side,1)*scale_factor)
		omen.draw_colored_polygon([Vector2(0,12),Vector2(96,-96),Vector2(185,-64),Vector2(370,-175),Vector2(280,-26),Vector2(306,-32),Vector2(201,80),Vector2(124,108)],red)
		omen.draw_colored_polygon([Vector2(18,10),Vector2(142,-44),Vector2(276,-76),Vector2(191,58),Vector2(91,66)],Color.BLACK)
		omen.draw_colored_polygon([Vector2(35,8),Vector2(223,-39),Vector2(166,30),Vector2(105,40)],Color.WHITE)
		omen.draw_circle(Vector2(137,-2),32,red)
		omen.draw_colored_polygon([Vector2(137,-34),Vector2(150,0),Vector2(137,31),Vector2(123,0)],Color.BLACK)
		omen.draw_colored_polygon([Vector2(60,83),Vector2(186,104),Vector2(113,193),Vector2(120,129)],red)
