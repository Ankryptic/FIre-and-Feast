class_name Player
extends CharacterBody2D

## This is Player Script

signal coin_changed(amount: int)

#region Enums
enum States {
	IDLE,
	WALK,
	RUN,
	HIT,
	ROLL,
	DEAD,
	JUMP
}
#endregion

#region CONSTANTS
const JUMP_VELOCITY = -300.0
#endregion 

#region Export variables
@export var camera_2d: Camera2D
@export var PlayerStat : Stats
@export var health_component: HealthComponent
#endregion

const RUN_SPEED := 80

#region regular variables
var speed := 40.0
var active_spawn_point : Node = right_spawn_point
var in_cutscene := false
var pause_movement: bool = false
var player_state: States = States.IDLE
var active_gravity: bool = true
var coin_collection: Array = []
var coin_value: int 
var got_hit: bool = false;
var knock_back: float = 0
var isdead: bool = false
var roll_timer: float = 0;
var roll_interval: float = 0.5;
var roll_direction: String = ""
var roll_distance : float = 20
var hold_other_animation: bool = false
#endregion

#region Onready variables
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var right_spawn_point: Marker2D = $RightSpawnPoint
@onready var left_spawn_point: Marker2D = $LeftSpawnPoint
@onready var projectiles: Node = %Projectiles
@onready var weapon_component: WeaponComponent = $WeaponComponent
#endregion

func _ready() -> void:
	health_component.died.connect(play_dead)
	coin_value = SaveLoad.save_data.coin_collected.size();
	#print("Coin Value: ", coin_value);


func _process(_delta: float) -> void:
	if !in_cutscene:
		handle_projectile()
	
	if Input.is_action_just_pressed("take_damage"):
		health_component.damage(10)


func _physics_process(delta: float) -> void:
	
	if isdead:
		return;
	
	# Add the gravity.
	add_gravity(delta)
	
	
	## Handle the player control according to the cutscene
	if in_cutscene:
		cutscene_movement_control()
	elif !in_cutscene:
		var direction := Input.get_axis("move_left", "move_right")
		
		handle_roll(delta)
		handle_movement(direction)
		handle_jump()
		handle_animation(direction)
		
		if hold_other_animation:
			check_animation_hold()
		
	knock_back = move_toward(knock_back, 0, 500 * delta)
	manage_state()
	move_and_slide()


func add_gravity(delta: float) -> void:
	if not active_gravity:
		return
	
	if not is_on_floor():
		velocity += get_gravity() * delta


func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor(): 
		change_state(States.JUMP);
		velocity.y = JUMP_VELOCITY


## Control Movement by Player
func handle_movement(direction: float) -> void:
	if direction:
		if direction == -1:
			turn_to(false)
		else:
			turn_to()
		
		velocity.x = direction * RUN_SPEED + knock_back
	elif direction == 0 && knock_back != 0:
		velocity.x = direction + knock_back
	elif direction == 0:
		velocity.x = move_toward(velocity.x, 0, RUN_SPEED)


## Manage Player Roll Input
func handle_roll(delta: float) -> void:
	roll_timer -= delta;
	
	if Input.is_action_just_pressed("move_left"):
		if roll_direction == "left" and roll_timer > 0:
			hold_other_animation = true
			play_roll_animation(roll_direction)
		else:
			roll_direction = "left";
			roll_timer = roll_interval
	
	elif Input.is_action_just_pressed("move_right"):
		if roll_direction == "right" and roll_timer > 0:
			hold_other_animation = true;
			play_roll_animation(roll_direction)
		else:
			roll_direction = "right";
			roll_timer = roll_interval;


func play_roll_animation(direction: String) ->  void:
	#print("Playing roll animation --> ", direction)
	if direction == "left":
		if sign(roll_distance) == 1:
			roll_distance *= -1
	elif direction == "right":
		if sign(roll_distance) == -1:
			roll_distance *= -1
	
	change_state(States.ROLL)


## Control Movement by cutscene
func cutscene_movement_control() -> void:
	if pause_movement:
		return;
	
	if velocity.x == 0 && !got_hit:
		change_state(States.IDLE)
	elif abs(velocity.x) > 0 && !got_hit:
		change_state(States.RUN)
		
		if sign(velocity.x) == 1:
			turn_to()
		else:
			turn_to(false)


func handle_animation(direction : float) -> void:
	if is_on_floor():
		if !got_hit and !hold_other_animation:    # Pause other animation other than hit and dead
			if direction == 0:
				change_state(States.IDLE)
			else:
				change_state(States.RUN)
	else:
		change_state(States.JUMP);


## Check for the animation that pauses the other animation. Like Roll_animation
func check_animation_hold() -> void:
	global_position.x = move_toward(global_position.x, global_position.x + roll_distance, 1)
	await animated_sprite.animation_finished
	hold_other_animation = false


## Changes the Player current State
func change_state(next_state: States ) -> void:
	if player_state == next_state:
		return
	else:
		player_state = next_state


## Manages the Current State of the Actress
func manage_state() -> void:
	match player_state:
		States.IDLE:
			animated_sprite.play("Idle")
		States.WALK:
			animated_sprite.play("")
		States.RUN:
			animated_sprite.play("Run")
		States.HIT:
			animated_sprite.play("hit")
		States.ROLL:
			animated_sprite.play("roll")
		States.DEAD:
			animated_sprite.play("dead")
		States.JUMP:
			animated_sprite.play("Jump");


func handle_projectile() -> void:
	if Input.is_action_just_pressed("shoot"):
		if weapon_component.weapon_on_hand == null:
			return
		
		var melee = weapon_component.weapon_on_hand.instantiate();
		
		if animated_sprite.flip_h:
			active_spawn_point = left_spawn_point
			melee.direction = -1
		else:
			active_spawn_point = right_spawn_point
			melee.direction = 1
		
		melee.global_position = active_spawn_point.global_position
		projectiles.add_child(melee)


func turn_to(right: bool = true) -> void:
	if right:
		animated_sprite.flip_h = false
	else:
		animated_sprite.flip_h = true


func activate_camera(status: bool = true) -> void:
	if camera_2d != null:
		camera_2d.enabled = status
	else:
		push_error("Camera not found ", camera_2d)


func set_camera_limit(left := -250, right := 2236, top := -700, bottom := 200) -> void:
	camera_2d.limit_left = left
	camera_2d.limit_right = right
	camera_2d.limit_top = top
	camera_2d.limit_bottom = bottom


## Get the Player saved data
func _get_player_location_from_file() -> void:
	global_position.x = SaveLoad.save_data.player_location["x"]
	global_position.y = SaveLoad.save_data.player_location["y"]
	health_component.curr_health = SaveLoad.save_data.player_health.get("current_heatlh", 100)
	health_component.max_health = SaveLoad.save_data.player_health.get("current_heatlh", 100)


## Set the Player data in the save files
func _set_player_location_to_file() -> void:
	SaveLoad.save_data.player_location = {
		"x": global_position.x,
		"y": global_position.y
	}


func _set_player_health_to_file() -> void:
	SaveLoad.save_data.player_health = {
		"current_health": health_component.curr_health,
		"max_health": health_component.max_health
	}


func _set_weapon_collection() -> void:
	SaveLoad.save_data.weapon_collection = weapon_component.weapons


func _emit_coin_Changed() -> void:
	coin_value += 1
	coin_changed.emit(coin_value)


func get_damage(hit_direection: int, knockback: int) -> void:
	knock_back = hit_direection * knockback;
	
	got_hit = true
	change_state(States.HIT)
	await animated_sprite.animation_finished
	got_hit = false;
	change_state(States.IDLE)


func take_damage(amount: int) -> void:
	health_component.damage(amount);


func play_dead() -> void:
	got_hit = true;
	change_state(States.DEAD)
	await animated_sprite.animation_finished
	
	if not is_inside_tree():
		return;
	
	isdead = true;
	restore_health()
	SceneManager.reload_current_scene();

## Restore Players full health after dying
func restore_health() -> void:
	SaveLoad.save_data.player_health = {
		"current_health": health_component.max_health,
		"max_health": health_component.max_health
	}
	SaveLoad._save_game();
