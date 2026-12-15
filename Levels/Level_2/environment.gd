extends Node

# Level 2 Environment Script 

@onready var camera_2d: Camera2D = $Camera2D

const LEFT_L: int = 5;   ## Left camera limit
const RIGHT_L: int = 2575; ## Right camera limit
const TOP_L: int = 90;  ## Top camera Limit
const BOTTOM_L: int = 1000; ## Bottom camera limit 

func _ready() -> void:
	set_camera_limit()


func set_camera_limit() -> void:
	camera_2d.set_limit(SIDE_LEFT, LEFT_L);
	camera_2d.set_limit(SIDE_RIGHT, RIGHT_L)
	camera_2d.set_limit(SIDE_TOP, TOP_L)
	camera_2d.set_limit(SIDE_BOTTOM, BOTTOM_L)
	
	print("Level Camera Loc: ", camera_2d.global_position);


func level_camera_activate(value: bool = true) -> void:
	camera_2d.enabled = value;
