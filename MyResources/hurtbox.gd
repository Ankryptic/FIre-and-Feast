class_name Hurtbox
extends Area2D

var hit_direction : int = 1
var damage_amount: int 

func _ready() -> void:
	area_entered.connect(on_hitbox_entered)

func update_hit_direction(dir: int) -> void:
	hit_direction = dir

func on_hitbox_entered(area: Area2D) -> void:
	#print('Got Hit -> ', _area.owner.name)
	
	var knockback: int = 0
	
	if owner.has_method("get_damage"):
		if owner.knock_back != null:
			knockback = area.owner.knock_back
		owner.get_damage(hit_direction, knockback);
	
	if owner.has_method("take_damage"):
		owner.take_damage(area.owner.damage)
