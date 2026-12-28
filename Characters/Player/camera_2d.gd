extends Camera2D

# Player Camera2D Script

var target_zoom: float = 1.0
var active_tween: Tween

func change_zoom(step: float) -> void:
	target_zoom = clamp(target_zoom + step, 5, 10);
	
	if active_tween: 
		active_tween.kill();
	
	active_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT);
	active_tween.tween_property(self, "zoom", Vector2.ONE * target_zoom, 0.25);
