extends Line2D

class_name Orbit

@onready var indicator: Sprite2D = $BodyIndicator

var body: CelestialBody
var camera: Camera2D

var orbit_points_count: int = 180
var base_width: float = 1.0
@onready var base_scale: Vector2 = indicator.scale

func _ready() -> void:
	width = base_width
	default_color = Color.AQUA
	z_index = -1
	closed = true
	
	camera = get_viewport().get_camera_2d()
	
func initialize(_body: CelestialBody) -> void:
	body = _body
	name = body.body_name+"Orbit"
	
	for i in orbit_points_count:
		var t = 2.0 * PI * float(i) / float(orbit_points_count)
		var x = body.semi_major_axis * cos(t)
		var y = body.semi_minor_axis * sin(t)
		#var rotated = Vector2(x, y).rotated(angle_offset)
		add_point(Vector2(x, y) * Units.px_to_au_ratio)

func _process(delta) -> void:
	if camera:
		var zoom = get_viewport().get_camera_2d().zoom
		width = base_width / zoom.x  # or zoom.y depending on your camera
		
		if body:
			indicator.position = body.position
			indicator.scale = base_scale / zoom.x
