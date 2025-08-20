extends Node2D

@export var planet_name := "Jupiter"
@export var radius := 512
@export var base_noise_scale := 4.5
@export var detail_noise_scale := 20.0
@export var light_dir := Vector3(0.0, -1, 0.5)

@export var dark_rock = Color(0.15, 0.1, 0.05)
@export var light_rock = Color(0.8, 0.75, 0.7)

@export var seed = 1337

var light_dir_normalized: Vector3 = light_dir.normalized()

func _ready():
	var img = ImgCache.load(planet_name)
	if not img:
		img = Generators.generate_planet_image(radius, base_noise_scale, detail_noise_scale, dark_rock, light_rock, light_dir_normalized)
		ImgCache.save(planet_name, img)
	
	var tex = ImageTexture.create_from_image(img)

	var sprite = Sprite2D.new()
	sprite.texture = tex
	sprite.centered = true
	sprite.position = Vector2(0, 0)  # Adjust as needed
	add_child(sprite)
	pass
