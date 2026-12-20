class_name WeaponData
extends Resource
const MoveDataType = preload("res://scripts/resources/move_data.gd")
@export var weapon_name:String
@export var description:String
@export var reach_rating:int
@export var speed_rating:int
@export var damage_rating:int
@export var weapon_scene:PackedScene
@export var trail_color:Color
@export var light_neutral:MoveDataType
@export var light_forward:MoveDataType
@export var heavy_neutral:MoveDataType
@export var heavy_low:MoveDataType
@export var kick:MoveDataType
@export var jump_attack:MoveDataType
@export var throw_move:MoveDataType
@export var style:String=""