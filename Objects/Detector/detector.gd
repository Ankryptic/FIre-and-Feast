extends Area2D

# Detector script
signal target_detected;

@export_enum("player_group", "Enemy") var look_for_group: String = "player_group";

func _ready() -> void:
	body_entered.connect(body_detected)


func body_detected(body: CharacterBody2D) -> void:
	if not body.is_in_group(look_for_group):
		return;
	
	target_detected.emit();
