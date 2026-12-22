class_name IceShard
extends Node2D

## This is IceShard script controls the direction, and spawn point of IceShard 

@export var SPEED: float = 160.0
@export var damage: int = 10
@export var knock_back: int = 100

var direction: int = 1
var stop: bool = false;
var stop_override: bool = false;

@onready var body: AnimatedSprite2D = $IceShardBody
@onready var visible_on_screen: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	visible_on_screen.visible = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if !stop_override:
		if direction > 0:
			body.flip_h = true
		elif direction < 0:
			body.flip_h = false
	
	if !stop:
		position.x += direction * SPEED * delta 


func flip_sprite() -> void:
	if direction > 0:
		body.flip_h = false;
	elif direction < 0:
		body.flip_h = true;


## Animate when collides with enemy
func boom() -> void:
	stop = true
	
	stop_override = true;
	flip_sprite();
	
	body.play("boom")


## Animate when collide with wall or static objects
func collide_to_wall() -> void:
	#print("Collide to wall")
	stop = true;
	stop_override = true;
	flip_sprite();
	body.play("boom")


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()


func _on_ice_shard_body_animation_finished() -> void:
	if body.animation == 'boom':
		queue_free()
