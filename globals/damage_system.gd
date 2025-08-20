extends Object
class_name DamageInfo

enum DamageType {
	BLUNT,
	DRILL
}

var base: float = 0.0
var modifier: float = 1.0
var damage_type: int = DamageType.BLUNT

func _init(base_value: float = 0.0, modifier_value: float = 1.0, damage_type_value: DamageType = DamageType.BLUNT):
	base = base_value
	modifier = modifier_value
	damage_type = damage_type_value
