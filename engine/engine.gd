extends Node2D

@export var max_size: float = 1

func set_thrust(force: float):
	var scale: float = minf(max_size * force, max_size)
	$FlameNode.scale = Vector2(scale, scale)
	if force == 0:
		$FlameNode/EngineFumes.emitting = false
	else:
		$FlameNode/EngineFumes.emitting = true
