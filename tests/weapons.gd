extends SceneTree
var a
var b
func _initialize():
	call_deferred("run")
func swing(id,action,distance,guard=false):
	a.equip(id)
	a.reset(0)
	b.reset(1)
	a.position.x=0
	b.position.x=distance
	b.guard=guard
	a.queue(action)
	for j in a.weapon.get(action).startup_frames+1:
		a.tick(b,0,false)
	if !a.connects(b): return false
	a.strike(b)
	return true
func run():
	var gm=root.get_node("GameManager")
	gm.training=true
	var g=load("res://scenes/main/match.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	a=g.a
	b=g.b
	assert(!swing("kinissa","light_neutral",2.0))
	assert(swing("lansa","light_neutral",3.6))
	assert(swing("ethunu","heavy_neutral",4.63))
	assert(swing("ethunu","light_neutral",1.3,true))
	var close=a.fsm.duration
	assert(swing("ethunu","light_neutral",3.1,true))
	assert(close-a.fsm.duration==16)
	assert(swing("keththa","heavy_neutral",1.4,true))
	assert(b.hp==91 and b.fsm.state==b.S.KNOCKDOWN)
	assert(swing("pandam","light_neutral",1.2,true))
	for j in 45: b.tick(a,0,false)
	assert(b.hp==95)
	assert(swing("kinissa","light_neutral",1.0))
	for k in 3:
		a.queue("light_neutral")
		for j in 4:
			a.tick(b,0,false)
			b.tick(a,0,false)
		assert(a.connects(b))
		a.strike(b)
	assert(a.combo==4)
	for id in gm.weapons:
		a.equip(id)
		var base=a.weapon.light_neutral
		a.attune(true)
		assert(a.weapon.light_neutral.recovery_frames==base.recovery_frames+4)
		a.equip(id)
		a.attune(false)
		assert(a.weapon.light_neutral.startup_frames==base.startup_frames-1)
		a.equip(id)
		assert(a.weapon.light_neutral==base)
	print("Weapon mechanics passed")
	quit()
