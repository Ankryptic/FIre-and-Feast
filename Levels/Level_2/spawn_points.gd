extends Node

# Level 2 spawn points script

@onready var entry_portal_sp: Marker2D = $EntryPortalSP

var portal_uid: String = 'uid://c34yyw0lmmfud';
var portal_Scene: PackedScene;

func _ready() -> void:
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
