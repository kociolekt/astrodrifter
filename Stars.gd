extends Node2D


@export var star_texture: Texture2D
@export var num_stars: int = 200
@export var field_size: Vector2 = Vector2(1024, 1024)
@export var parallax_factor: float = 0.1
@export var size: Vector2 = Vector2(10, 10)
@export var rotation_speed: float = 0

var scales: Array[Vector2]
var original_positions: Array[Vector2]
var multimesh: MultiMesh

var start_time = Time.get_ticks_msec()

func _ready():
	# Prepare multimesh
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.instance_count = num_stars

	# Assign multimesh to instance
	var instance = $MultiMeshInstance2D
	instance.multimesh = multimesh

	# Create quad mesh
	var mesh = QuadMesh.new()
	mesh.size = size  # tiny star dot or sprite
	instance.texture = star_texture  # ✅ Assign texture here in 4.4
	instance.multimesh.mesh = mesh

	# Generate star positions
	for i in num_stars:
		var size = Vector2.ONE * randf_range(0.8, 1.2)
		var pos = Vector2(
			randf_range(-field_size.x/2, field_size.x/2),
			randf_range(-field_size.y/2, field_size.y/2)
		)
		scales.append(size)
		original_positions.append(pos)
		multimesh.set_instance_transform_2d(i, Transform2D(0, size, 0, pos))

func _process(_delta):
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return

	var cam_pos = cam.get_screen_center_position()
	var elapsed = float(Time.get_ticks_msec() - start_time) / 1000.0

	for i in num_stars:
		var size = scales[i]
		var base_pos = original_positions[i]
		var raw_offset = base_pos - cam_pos * parallax_factor
		var offset = Vector2(
			fposmod(raw_offset.x, field_size.x) + cam_pos.x - field_size.x / 2,
			fposmod(raw_offset.y, field_size.y) + cam_pos.y - field_size.y / 2
		)

		multimesh.set_instance_transform_2d(i, Transform2D(0, size, 0, offset))
