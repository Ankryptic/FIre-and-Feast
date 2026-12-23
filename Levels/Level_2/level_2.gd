extends Node2D

# Level 2 Script

signal set_player(player: Player)
signal trigger_checkpoint_hit

@onready var spawn_points: Node = $SpawnPoints
var player: Player
var checkpoint_hit: bool = false

func _ready() -> void:
	player = SceneManager.player
	_set_player(player)
	check_for_checkpoint()
	
	if checkpoint_hit:
		spawn_points.load_checkpoint()
		return;
	
	spawn_points.load_entry_portal();


func check_for_checkpoint() -> void:
	var checkpoint = SaveLoad.save_data.current_checkpoint
	if checkpoint.is_empty():
		return;
	
	checkpoint_hit = true;
	trigger_checkpoint_hit.emit()


## Set the Player Reference in the Current Level
func _set_player(player_ref: Player) -> void:
	set_player.emit(player_ref)
