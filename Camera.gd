extends Camera2D
# In a script attached to the camera node:
@export var ship: Node2D

func _process(delta):
	if ship:
		global_position = ship.global_position
