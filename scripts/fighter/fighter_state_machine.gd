extends RefCounted
enum { IDLE, WALK_FORWARD, WALK_BACK, CROUCH, JUMP, ATTACK, BLOCK_HIGH, BLOCK_LOW, HITSTUN, BLOCKSTUN, KNOCKDOWN, WAKEUP, KO }
const NAMES=["idle","walk_forward","walk_back","crouch","jump","attack","block_high","block_low","hitstun","blockstun","knockdown","wakeup","ko"]
var state:=IDLE
var frame:=0
var duration:=0
func enter(next:int,length:=0):
	state=next
	frame=0
	duration=length
