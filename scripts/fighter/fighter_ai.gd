extends RefCounted
var style=0
var profile
var history=[]
var decision:=0
var direction:=0
var duck:=false
var last_attack:=-1
var counter:=0
func _init(rank):
	profile=load("res://resources/ai/"+["novice","sensei","shadow_master"][rank]+".tres")
func think(me,other,dummy=-1):
	var d=absf(me.position.x-other.position.x)
	var attacking=other.fsm.state==other.S.ATTACK
	var attack_id=other.clock-other.fsm.frame if attacking else -1
	var level=other.move.hit_level if attacking else 0
	var past_active=attacking and other.fsm.frame>=other.move.startup_frames+other.move.active_frames
	history.append([attack_id,level,past_active,d])
	if dummy>=0:
		history.pop_front()
		if dummy==2 and attacking: return [-me.face,level==2]
		if dummy==3:
			if me.stunned(): counter=10
			elif counter>0:
				me.queue("light_forward")
				counter=0
		return [0,dummy==1]
	if history.size()<=profile.reaction_delay_frames: return [0,false]
	var seen=history.pop_front()
	var rank=profile.rank
	var reach=me.weapon.light_neutral.hitbox_size.x+.39
	var spacing="too_far" if seen[3]>reach else ("close" if seen[3]<reach*.57 else "sweet_spot")
	decision-=1
	if seen[0]!=-1 and seen[0]!=last_attack:
		last_attack=seen[0]
		if randf()<profile.guard_chance:
			decision=16
			direction=-me.face
			duck=seen[1]==2
	if me.fsm.state==me.S.ATTACK:
		if me.hit.already_hit and me.chain<rank+1 and me.fsm.frame==me.move.startup_frames+2:
			me.queue("light_forward" if me.chain==1 else "heavy_neutral")
		return [0,false]
	if decision<=0 and !me.stunned():
		if style==5 and randf()<.38:
			decision=randi_range(5,13)
			direction=-me.face
			duck=false
			me.visual.scarf.rotation.z=.7
			return [direction,false]
		if style in [1,2,4,6]:
			decision=randi_range(5,10)
			direction=me.face if d>reach else 0
			duck=false
			if style==1 and randf()<.23:
				duck=true
				direction=-me.face
			elif d<=reach:
				if style==4: me.queue(["heavy_neutral","heavy_low"].pick_random())
				else: me.queue(["light_neutral","light_neutral","heavy_low","light_forward"].pick_random())
			return [direction,duck]
		decision=randi_range(9,18)+(2-rank)*6
		duck=false
		direction=0
		if seen[2] and rank>0 and seen[3]<reach+.55:
			me.queue("light_forward")
		elif spacing=="too_far":
			direction=me.face
			if rank==2 and randf()<.14: me.queue("jump")
		elif randf()<.17 and spacing=="close":
			direction=-me.face
		elif randf()<.57+.18*rank:
			var choices=["light_neutral","light_neutral","heavy_neutral","kick"]
			if rank>0: choices.append_array(["heavy_low","light_forward","light_neutral"])
			me.queue("throw_move" if rank==2 and d<1.23 and randf()<.4 else choices.pick_random())
	return [direction,duck]