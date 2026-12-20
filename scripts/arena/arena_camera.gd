extends Camera3D
var shake:=0.0
var target:=0.0
var zoom:=7.2
var current_zoom:=7.2
const DISTANCE=13.0
var center_y=225.0*2.0*DISTANCE*tan(deg_to_rad(16.0))/720.0
func _ready():
	name="ArenaCamera"
	projection=PROJECTION_PERSPECTIVE
	get_viewport().size_changed.connect(fit_view)
	fit_view()
	position=Vector3(0,center_y,DISTANCE)
func _physics_process(_dt):
	position.x=lerpf(position.x,target,0.1)+randf_range(-shake,shake)
	position.y=center_y+randf_range(-shake,shake)
	shake*=0.76
	current_zoom=lerpf(current_zoom,zoom,0.13)
	fit_view()
func fit_view():
	var ratio=get_viewport().get_visible_rect().size.y/720.0
	fov=rad_to_deg(2.0*atan(tan(deg_to_rad(16.0))*ratio*current_zoom/7.2))