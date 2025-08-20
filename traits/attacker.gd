class_name Attacker

var owner: Node2D

var default_main_attack: Array[DamageInfo] = []

var main_attack: Array[DamageInfo]

var color_empty: Color = Color(1.0, 0.0, 1.0)

func _init(_owner: Node2D, _main_attack:Array[DamageInfo] = default_main_attack) -> void:
	owner = _owner
	main_attack = _main_attack
	
func attack(damagable: Damagable, _pos: Vector2 = Vector2.INF, _color: Color = color_empty) -> float:
	var pos = damagable.owner.position if _pos == Vector2.INF else _pos
	var color = damagable.default_label_color if _color == color_empty else _color
	return damagable.recieve_attack(main_attack, pos, color)
