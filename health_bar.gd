extends ProgressBar

@onready var player_ship = get_node('/root/AsteroidField/PlayerShip') as PlayerShip

func _ready() -> void:
	# Connect using callable - the modern Godot 4.x way
	player_ship.damagable.damaged.connect(_on_damage_taken)
	
func _on_damage_taken(amount: int, current_health: int, max_health: int) -> void:
	value = float(current_health)/float(max_health)*100.0
