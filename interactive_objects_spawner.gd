extends Node2D

var asteroid_scene = preload("res://asteroid.tscn")

@export var num_asteroids: int = 10
@export var field_size: Vector2 = Vector2(2048, 2048)

func spawn_asteroid(pos: Vector2, size: Vector2):
	var asteroid = asteroid_scene.instantiate()
	asteroid.position = pos
	asteroid.scale = size
	get_tree().current_scene.add_child.call_deferred(asteroid)
	
func _ready():
	for i in num_asteroids:
		var pos = Vector2(
			randf_range(-field_size.x/2, field_size.x/2),
			Random.normal(0, 300)
		)
		var size_x = randf_range(0.5, 3.0)
		var size_y = size_x
		var size = Vector2(size_x, size_y)
		spawn_asteroid(pos, size)
