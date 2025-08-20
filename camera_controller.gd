# camera_controller.gd
extends Node2D

@export var move_speed := 500.0		# Movement speed in pixels/second
@export var zoom_speed := 0.1		# Zoom increment per key press
@export var min_zoom := 0.2
@export var max_zoom := 5.0

@onready var camera: Camera2D = $Camera2D

func _process(delta):
	var input_vector := Vector2.ZERO
	
	if Input.is_action_pressed("orbitarium_up"):	# W
		input_vector.y -= 1
	if Input.is_action_pressed("orbitarium_down"):  # S
		input_vector.y += 1
	if Input.is_action_pressed("orbitarium_left"):  # A
		input_vector.x -= 1
	if Input.is_action_pressed("orbitarium_right"): # D
		input_vector.x += 1

	input_vector = input_vector.normalized()
	position += input_vector * move_speed * delta * (1.0/camera.zoom.x)

	# Zooming
	var zoom := camera.zoom

	if Input.is_action_pressed("orbitarium_zoom_in"):  # Q
		zoom *= 1.0 - zoom_speed
	if Input.is_action_pressed("orbitarium_zoom_out"): # Eda
		zoom *= 1.0 + zoom_speed

	zoom.x = clamp(zoom.x, min_zoom, max_zoom)
	zoom.y = clamp(zoom.y, min_zoom, max_zoom)
	camera.zoom = zoom
