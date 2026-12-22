class_name Checkpoint
extends Area2D

signal checkpoint_hit

@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	set_collision_mask_value(2, true)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player_group"):
		return
	
	checkpoint_hit.emit()
	
	# Avoid resave after respawn
	if SaveLoad.is_data_exist():
		var current_checkpoint = SaveLoad.save_data.current_checkpoint
		if current_checkpoint == name:
			queue_free()
			return
	
	#var coin_collection: Array[String]
	
	# Save Player Position, Health, Weapon Collection
	body._set_player_location_to_file()
	body._set_player_health_to_file()
	body._set_weapon_collection()
	
	SaveLoad.save_data.current_checkpoint = name
	SaveLoad.save_data.coin_collected = body.coin_collection
	SaveLoad.save_data.coin_value = body.coin_value
	SaveLoad._save_game()
	print("Checkpoint")
	queue_free()
