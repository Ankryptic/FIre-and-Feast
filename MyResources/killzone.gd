extends Area2D

@onready var timer: Timer = $Timer

func _on_body_entered(body: Node2D) -> void:
	print("You Died!")
	Engine.time_scale = 0.5
	#GlobalManager.score = 0
	timer.start()
	body.get_node("CollisionShape2D").queue_free()
	if body.has_method("restore_health"):
		body.restore_health();

func _on_timer_timeout() -> void:
	get_tree().reload_current_scene()
	Engine.time_scale = 1
