extends Node2D

class_name CelestialBody

@export var body_name := "Celestial Body"
@export var diameter := 20000.0
@export var semi_major_axis := 1.0
@export var semi_minor_axis := 0.9999
@export var orbit_period := 1.0
@export var color1 := Color(0.5, 0.5, 0.5)
@export var color2 := Color(0.8, 0.8, 0.8)

@onready var sprite2d := $Sprite2D

#@export var points_count := 180

var base_noise_scale := 4.5
var detail_noise_scale := 20.0
var light_dir := Vector3(0.0, -1, 0.5)
var light_dir_normalized: Vector3 = light_dir.normalized()

func initialize(props: Dictionary) -> void:
	if props.has("body_name"): body_name = props["body_name"] as String
	if props.has("diameter"): diameter = props["diameter"] as float
	if props.has("semi_major_axis"): semi_major_axis = props["semi_major_axis"] as float
	if props.has("semi_minor_axis"): semi_minor_axis = props["semi_minor_axis"] as float
	if props.has("orbit_period"): orbit_period = props["orbit_period"] as float
	if props.has("colors"): color1 = props["colors"][0] as Color
	if props.has("colors"): color2 = props["colors"][1] as Color

func _ready() -> void:
	var img = ImgCache.load("Orbitarium"+body_name)
	if not img:
		img = Generators.generate_planet_image(diameter/480.0, base_noise_scale, detail_noise_scale, color1, color2, light_dir_normalized)
		ImgCache.save("Orbitarium"+body_name, img)
	
	sprite2d.texture = ImageTexture.create_from_image(img)
	
	set_planet_size(sprite2d, diameter)

func _process(delta):
	if orbit_period == 0:
		return
	var t: float = Units.universe_time * (1.0 / orbit_period)
	var x: float = semi_major_axis * cos(t)
	var y: float = semi_minor_axis * sin(t)
	position = Vector2(x, y) * Units.px_to_au_ratio

func set_planet_size(sprite: Sprite2D, diameter_km: float):
	var diameter_px = Units.get_log_scaled_size(diameter_km)

	# Get texture size
	var tex_size = sprite.texture.get_size()
	
	# Scale proportionally
	var scale_factor = diameter_px / tex_size.x  # assuming circular sprite
	sprite.scale = Vector2(scale_factor, scale_factor)
