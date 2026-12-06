extends Node2D

# Level 2 Script
@onready var spawn_points: Node = $SpawnPoints

func _ready() -> void:
	spawn_points.load_entry_portal();


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
