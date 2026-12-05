extends Node

# Level 2 Environment Script 

@onready var camera_2d: Camera2D = $Camera2D

func _ready() -> void:
	set_camera_limit()
	pass

func set_camera_limit() -> void:
	camera_2d.set_limit(SIDE_LEFT, 5);
	camera_2d.set_limit(SIDE_RIGHT, 2575)
	camera_2d.set_limit(SIDE_TOP, 90)
	camera_2d.set_limit(SIDE_BOTTOM, 1000)
