extends Node

var celestial_body_scene := preload("res://celestial_body.tscn")
var orbit_scene := preload("res://orbit.tscn")

enum CelestialBodyTypes {
	STAR,
	PLANET,
	MOON
}

var data = [
	{
		"body_name": "Sun",
		"body_type": CelestialBodyTypes.STAR,
		"diameter": 1392700.0,
		"semi_major_axis": 0.0,
		"semi_minor_axis": 0.0,
		"orbit_period": 0,
		"colors": [Color(1, 1, 1, 1), Color(0.92, 0.95, 1, 1)],
		"satellites": [
			{
				"body_name": "Mercury",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 4879.0,
				"semi_major_axis": 0.387,
				"semi_minor_axis": 0.378,
				"orbit_period": 0.241,
				"colors": [Color(0.35, 0.33, 0.32), Color(0.50, 0.48, 0.46)],
			},
			{
				"body_name": "Venus",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 12104.0,
				"semi_major_axis": 0.723,
				"semi_minor_axis": 0.723,
				"orbit_period": 0.615,
				"colors": [Color(0.93, 0.89, 0.75), Color(0.75, 0.72, 0.60)],
			},
			{
				"body_name": "Earth",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 12756.0,
				"semi_major_axis": 1.0,
				"semi_minor_axis": 1.0,
				"orbit_period": 1.0,
				"colors": [Color(0.03, 0.20, 0.45), Color(0.15, 0.45, 0.20)],
			},
			{
				"body_name": "Mars",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 6792.0,
				"semi_major_axis": 1.524,
				"semi_minor_axis": 1.517,
				"orbit_period": 1.881,
				"colors": [Color(0.75, 0.45, 0.30), Color(0.45, 0.25, 0.18)],
			},
			{
				"body_name": "Jupiter",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 142984.0,
				"semi_major_axis": 5.204,
				"semi_minor_axis": 5.19,
				"orbit_period": 11.86,
				"colors": [Color(0.92, 0.89, 0.85), Color(0.75, 0.60, 0.45)],
			},
			{
				"body_name": "Saturn",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 120536.0,
				"semi_major_axis": 9.582,
				"semi_minor_axis": 9.556,
				"orbit_period": 29.46,
				"colors": [Color(0.91, 0.83, 0.60), Color(0.75, 0.66, 0.45)],
			},
			{
				"body_name": "Uranus",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 51118.0,
				"semi_major_axis": 19.201,
				"semi_minor_axis": 19.158,
				"orbit_period": 84.0,
				"colors": [Color(0.55, 0.85, 0.85), Color(0.45, 0.75, 0.80)],
			},
			{
				"body_name": "Neptune",
				"body_type": CelestialBodyTypes.PLANET,
				"diameter": 49528.0,
				"semi_major_axis": 30.047,
				"semi_minor_axis": 30.043,
				"orbit_period": 164.8,
				"colors": [Color(0.13, 0.35, 0.70), Color(0.55, 0.75, 0.90)],
			},
		]
	}
]

func _ready():
	create_solar_system(data, get_tree().current_scene)
	
func create_solar_system(bodies, target_scene: Node2D):
	for body in bodies:
		# Add Celestial Body
		var body_instance := celestial_body_scene.instantiate() as CelestialBody
		body_instance.initialize(body)
		
		if(body.has("satellites")):
			create_solar_system(body["satellites"], body_instance)
		
		target_scene.add_child.call_deferred(body_instance)
		
		# Add Orbit Line
		var body_orbit := orbit_scene.instantiate() as Orbit
		body_orbit.initialize(body_instance)
		target_scene.add_child.call_deferred(body_orbit)
