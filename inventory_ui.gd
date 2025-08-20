extends Control

@onready var grid = $Panel/GridContainer
@onready var player_ship = get_node('/root/AsteroidField/PlayerShip') as PlayerShip

var inventory: Inventory

func _ready():
	inventory = player_ship.inventory
	inventory.changed.connect(_on_inventory_changed)

func refresh_ui():
	clear_container(grid)

	for resource_type in inventory.inventory.keys():
		var amount = inventory.inventory[resource_type]
		var slot = preload("res://inventory_slot_ui.tscn").instantiate()
		grid.add_child(slot)
		slot.set_slot(resource_type, amount)

func clear_container(container: Node):
	for child in container.get_children():
		child.queue_free()
		
func _on_inventory_changed(type, amounttfawwww):
	refresh_ui()
	
func _process(delta):
	if Input.is_action_just_released("ui_inventory"):
		if visible:
			hide()
		else:
			show()
