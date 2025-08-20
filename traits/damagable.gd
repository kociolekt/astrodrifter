class_name Damagable

signal damaged(amount: float, current_health: float, max_health: float)
signal destroyed()

var owner: Node2D

var default_label_color = Color(1.0, 1.0, 1.0)
var default_resistances: Dictionary[DamageInfo.DamageType, float] = {
	DamageInfo.DamageType.BLUNT: 0.0,
	DamageInfo.DamageType.DRILL: 0.0
}

var max_health: float
var health: float
var resistances: Dictionary[DamageInfo.DamageType, float]
var damage_stats: Dictionary[DamageInfo.DamageType, DamageInfo]

func _init(_owner: Node2D, _max_health: float = 100, _resistances: Dictionary[DamageInfo.DamageType, float] = default_resistances) -> void:
	owner = _owner
	max_health = _max_health
	health = _max_health
	resistances = _resistances

func _ready():
	owner.add_to_group("damagable")

func recieve_attack(attacks: Array[DamageInfo], pos: Vector2 = owner.global_position, color: Color = default_label_color) -> float:
	var total_damage = take_damage(attacks)
	DamageManager.show_label(total_damage, pos, color)
	return total_damage

func take_damage(attacks: Array[DamageInfo]) -> float:
	var total_damage = calculate_total_damage(attacks)
	
	health = max(health - total_damage, 0)
	damaged.emit(total_damage, health, max_health)
	
	if health == 0:
		destroyed.emit()
		
	return total_damage

func calculate_total_damage(attacks: Array[DamageInfo]) -> float:
	var total_damage = 0.0
	for attack in attacks:
		var base_damage = attack.base
		var modifier = attack.modifier
		var resistance = resistances.get(attack.damage_type, 0.0)
		var random_factor = randf_range(0.9, 1.1)
		var damage = base_damage * modifier * (1.0 - resistance) * random_factor
		total_damage += damage
	return total_damage

func create_collision_attack(speed: float) -> Array[DamageInfo]:
	return [DamageInfo.new(speed, 1.0, DamageInfo.DamageType.BLUNT)]
