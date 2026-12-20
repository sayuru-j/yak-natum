extends "res://scripts/fighter/hurtbox.gd"
var already_hit:=false
func enable(on):
	monitoring=on
	box.disabled=!on
func touches(other):
	return !box.disabled and !already_hit and (collision_mask & other.collision_layer)!=0 and bounds().intersects(other.bounds())
