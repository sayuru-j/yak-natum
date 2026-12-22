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
var punch:=0.0
var home:Vector3
var released_at:=-1

func punch_in(world_target:Vector3,strength:float):
	if punch==0.: home=global_position
	punch=clampf(strength,0.,.2)
	global_position=home.lerp(Vector3(world_target.x,world_target.y,home.z),punch)
	fit_view()

func reset_punch():
	if punch==0.: return
	punch=0.
	global_position=home
	released_at=Engine.get_physics_frames()
	fit_view()

func _physics_process(_dt):
	# Keep the shake decay and RNG sequence independent of the visual lock.
	var jitter=Vector2(randf_range(-shake,shake),randf_range(-shake,shake))
	shake*=0.76
	if punch>0. or released_at==Engine.get_physics_frames(): return
	position.x=lerpf(position.x,target,0.1)+jitter.x
	position.y=center_y+jitter.y
	current_zoom=lerpf(current_zoom,zoom,0.13)
	fit_view()
func fit_view():
	var ratio=get_viewport().get_visible_rect().size.y/720.0
	fov=rad_to_deg(2.0*atan(tan(deg_to_rad(16.0))*ratio*current_zoom/7.2))*(1.-punch)