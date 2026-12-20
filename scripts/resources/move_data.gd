class_name MoveData
extends Resource
enum Level { HIGH, MID, LOW }
@export var move_name:String
@export var animation_name:StringName
@export var startup_frames:int
@export var active_frames:int
@export var recovery_frames:int
@export var damage:int
@export var chip_damage:int
@export var hitstun_frames:int
@export var blockstun_frames:int
@export var hitstop_frames:int
@export var knockback:Vector2
@export var hit_level:Level
@export var hitbox_offset:Vector3
@export var hitbox_size:Vector3
@export var causes_knockdown:bool
@export var can_cancel_into:Array[StringName]