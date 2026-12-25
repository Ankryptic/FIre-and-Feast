extends Node

# Level 2 CoinContainer Script

func _ready() -> void:
	check_for_collected_coins();


func check_for_collected_coins() -> void:
	var coins = SaveLoad.save_data.coin_collected
	
	if coins == null:
		return;
	
	var children = get_children(false)
	
	if children == null:
		return;
	
	for child in children:
		if coins.has(child.name):
			print("Matched");
			child.queue_free();
