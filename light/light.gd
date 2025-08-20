extends Node2D

@export var blink_size = Vector2(1.0, 1.0)
@export var tint_color = Color(1.0, 1.0, 1.0, 1.0)
@export var blink_period = 3.0
@export var blink_offset = 0.0
@export var brightness = 1.0
@export var sharpness = 50.0

func _ready():
	$Light.texture.duplicate()
	$Blink.texture.duplicate()
	$Blink.material = $Blink.material.duplicate()
	
	var shader_material = $Blink.material as ShaderMaterial
	shader_material.set_shader_parameter("tint_color", tint_color)
	shader_material.set_shader_parameter("blink_period", blink_period)
	shader_material.set_shader_parameter("blink_offset", blink_offset)
	shader_material.set_shader_parameter("max_brightness", brightness)
	shader_material.set_shader_parameter("sharpness", sharpness)
	$Blink.scale = blink_size
	$Light.modulate = tint_color
