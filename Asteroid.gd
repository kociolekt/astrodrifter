extends RigidBody2D

class_name Asteroid

var damagable = Damagable.new(self)

func _ready():
	add_to_group("interactive")
	angular_velocity = randf_range(-2.0, 2.0)
	damagable.destroyed.connect(_on_destroyed)
	
func _on_destroyed():
	self.queue_free()
