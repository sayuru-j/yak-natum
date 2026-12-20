extends Area3D
var box:CollisionShape3D
func setup(layer,mask):
	box=CollisionShape3D.new()
	collision_layer=layer
	collision_mask=mask
	box.shape=BoxShape3D.new()
	add_child(box)
func fit(offset,size3):
	position=Vector3(offset.x,offset.y,0)
	box.shape.size=size3
func bounds():
	var extent=Vector2(box.shape.size.x,box.shape.size.y)
	return Rect2(Vector2(global_position.x,global_position.y)-extent*.5,extent)