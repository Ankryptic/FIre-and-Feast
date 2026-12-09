extends Node2D

# Level 2 Script

signal set_player(player: Player)

@onready var spawn_points: Node = $SpawnPoints

func _ready() -> void:
	spawn_points.load_entry_portal();


func _process(_delta: float) -> void:
	pass


## Set the Player Reference in the Current Level
func _set_player(player_ref: Player) -> void:
	set_player.emit(player_ref)
