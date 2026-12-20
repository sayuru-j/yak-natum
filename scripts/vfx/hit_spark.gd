extends Node2D
var age:=0
var rays=[]
var tint:Color
func burst(p,block,face):
	position=p
	tint=Color("49efff") if block else Color("ff6026")
	for i in 35:
		rays.append(Vector2.from_angle(randf_range(-1.4,1.4)+(PI if i%4==0 else 0))*randf_range(3,16)*face)
func step():
	age+=1
	if age>=16: queue_free()
	queue_redraw()
func _draw():
	if rays.is_empty() or age>=16: return
	var fade=1-age/16.0
	for v in rays:
		var p=v*(age*.68+.8)+Vector2(0,age*age*.14)
		var w=v.orthogonal()*.32*fade
		draw_colored_polygon([p-w,p+v*4*fade,p+w],tint)
		draw_colored_polygon([p-w*.5,p+v*2.4*fade,p+w*.5],Color.WHITE)
	if age<8:
		for i in 8:
			var p=Vector2.from_angle(i*PI/4+.32)*(113 if i%2==0 else 48)*pow(fade,4)
			var w=p.orthogonal()*.12
			draw_colored_polygon([-w,p,w],Color.WHITE)