extends Control

@onready var icon = $TextureRect
@onready var label = $Label

func set_slot(resource_type: int, amount: int) -> void:
	icon.texture = get_icon_for_resource(resource_type)
	label.text = str(amount)

func get_icon_for_resource(resource_type: int) -> Texture:
	match resource_type:
		Inventory.ResourceType.IRON_ORE:
			return preload("res://icons/iron_ore.png")
		Inventory.ResourceType.COPPER_ORE:
			return preload("res://icons/copper_ore.png")
		Inventory.ResourceType.PLATINUM_ORE:
			return preload("res://icons/platinum_ore.png")
		_:
			return null
