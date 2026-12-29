extends Node

# Level 2 spawn points script

@onready var entry_portal_sp: Marker2D = $EntryPortalSP
@onready var env: Node = $"../Environment"
@onready var player_sp: Marker2D = $PlayerSP
@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var boss_sp_1: Marker2D = $BossSP1
@onready var boss_sp_2: Marker2D = $BossSP2
@onready var detector: Area2D = $Detector
@onready var entity: Node = $"../Entity"


var boss_uid: String = 'uid://xbil3sfsbwc1';
var boss_scene: PackedScene
var portal_uid: String = 'uid://c34yyw0lmmfud';
var portal_Scene: PackedScene;
var parent: Node2D
var player: Player
var checkpoint_hit: bool = false
var sp_arr: Array[Marker2D]

func _ready() -> void:
	parent = get_parent()
	parent.set_player.connect(set_player_ref);
	parent.trigger_checkpoint_hit.connect(on_checkpoint_flag);
	
	load_packed_scenes()
	detector.target_detected.connect(boss_fight);
	sp_arr = [boss_sp_1, boss_sp_2];


func load_packed_scenes() -> void:
	load_portal_scene();
	load_boss_scene();


func load_boss_scene() -> void:
	if boss_uid == "":
		printerr("Boss 2 UID not found!!!");
		return
	
	boss_scene = ResourceLoader.load(boss_uid, "PackedScene") as PackedScene;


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
	
	player.activate_camera(false);
	player.modulate.a = 0;
	player.in_cutscene = true
	player.global_position = player_sp.global_position
	set_player_camera_limit();
	
	var timer = get_tree().create_timer(2);
	
	await timer.timeout
	var tween = create_tween();
	tween.tween_property(player, 'modulate:a', 1, 0.5)
	
	await tween.finished
	portal.dissappear();
	animation_player.play("level_camera_zoom_out")
	
	await animation_player.animation_finished
	env.level_camera_activate(false);
	player.activate_camera();
	player.in_cutscene = false;


func set_player_ref(player_ref: Player) -> void:
	player = player_ref


func set_player_camera_limit() -> void:
	var left: int = env.LEFT_L;
	var right: int = env.RIGHT_L;
	var top: int = env.TOP_L;
	var bottom: int = env.BOTTOM_L;
	
	if left == null or right == null or top == null or bottom == null:
		printerr("Camera Limit not found in LEVEL 2 ENV!!");
		return
	
	player.set_camera_limit(left, right, top, bottom);


## Connected to Checkpoints Component
func on_checkpoint_flag() -> void:
	checkpoint_hit = true


func load_checkpoint() -> void:
	player._get_player_location_from_file();
	set_player_camera_limit();
	env.level_camera_activate(false);
	player.activate_camera();


func boss_fight() -> void:
	# TODO : Pause Player ( Block all Input for some seconds )
	# TODO : player camera zoom-in
	# TODO : Spawn Bosses
	# TODO : Player camera zoom-out
	
	player.velocity.x = 0;
	player.in_cutscene = true;
	
	player.camera_2d.change_zoom(7);
	
	await get_tree().create_timer(1.0).timeout
	
	if boss_scene == null:
		printerr("Boss 2 Scene not found!!!");
		return
	
	spawn_boss();


func spawn_boss() -> void:
	for sp in sp_arr:
		var boss = boss_scene.instantiate();
		entity.add_child(boss);
		boss.global_position = sp.global_position;
