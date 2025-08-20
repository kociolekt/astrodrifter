extends VBoxContainer

@export var single_toast_scene: PackedScene

@onready var player_ship = get_node('/root/AsteroidField/PlayerShip') as PlayerShip

var inventory: Inventory

func _ready():
	inventory = player_ship.inventory
	inventory.changed.connect(_on_inventory_changed)

func _on_inventory_changed(type, amount):
	var resource_type_name = Inventory.ResourceType.keys()[type].capitalize().replace("_", " ")
	var message = "Collected {amount} {resource_type}!".format({
		"amount": amount,
		"resource_type": resource_type_name
	})
	show_toast(message)
	
func show_toast(message: String):
	var toast_instance = single_toast_scene.instantiate()
	add_child(toast_instance)
	toast_instance.show_message(message)
