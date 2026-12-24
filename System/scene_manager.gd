extends Node

# Scene Manager

var player: Player
var main_game: MainGame

func load_scene(new_scene: String) -> void:
	get_tree().change_scene_to_file(new_scene)


func reload_current_scene() -> void:
	get_tree().reload_current_scene();
