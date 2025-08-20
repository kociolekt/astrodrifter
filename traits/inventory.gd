class_name Inventory

signal changed(type: ResourceType, amount: int)

enum ResourceType {
	IRON_ORE,
	COPPER_ORE,
	PLATINUM_ORE
}

var inventory = {}
var max_weight: int = 100
var current_weight: int = 0

func _init(max_space: int) -> void:
	max_weight = max_space

func add_resource(type: ResourceType, amount: int) -> int:
	if type in inventory:
		inventory[type] += amount
	else:
		inventory[type] = amount
	
	changed.emit(type, amount)
	
	return max(current_weight + amount - max_weight, 0)
	
func retrive_all_resources() -> Dictionary:
	var resources = inventory.duplicate()
	inventory = {}
	return resources
	
func is_full() -> bool:
	return current_weight == max_weight
	
