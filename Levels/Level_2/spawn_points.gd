extends Node

# Level 2 spawn points script

@onready var entry_portal_sp: Marker2D = $EntryPortalSP
@onready var player_sp: Marker2D = $PlayerSP

var portal_uid: String = 'uid://c34yyw0lmmfud';
var portal_Scene: PackedScene;
var parent: Node2D
var player: Player

func _ready() -> void:
	parent = get_parent()
	parent.set_player.connect(set_player_ref);
	
	load_packed_scenes()


func load_packed_scenes() -> void:
	load_portal_scene()


func load_portal_scene() -> void:
	if portal_uid == null:
		printerr("Portal UID not found");
		return;
	
	portal_Scene = ResourceLoader.load(portal_uid, "PackedScene") as PackedScene;


func load_entry_portal() -> void:
	if portal_Scene == null:
		printerr("Portal scene not found!");
		return;
	
	var portal := portal_Scene.instantiate();
	add_child(portal);
	portal.global_position = entry_portal_sp.global_position;
	portal.z_index = 5;
	portal.auto_dissapp = false
	portal.appear();
	
	if player == null:
		printerr("Player not found!!");
		return;
	
	player.global_position = player_sp.global_position
	
	var timer = get_tree().create_timer(2);
	
	await timer.timeout
	print("TIMEOUT!!")
	var tween = create_tween();
	tween.tween_property(player, 'modulate:a', 1, 0.5)


func set_player_ref(player_ref: Player) -> void:
	player = player_ref
