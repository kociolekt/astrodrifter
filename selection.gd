extends Node2D

class_name Selection

@export var target:Node
@export var following:bool = true
@export var size:float = 0.0

var corner_size:float = 17.0

func update_corners(new_size: float) -> void:
	var offset: float = maxf((new_size - corner_size) / 2.0, 0.0)
	
	$CornerLeftTop.position = Vector2(-offset, -offset)
	$CornerRightTop.position = Vector2(offset, -offset)
	$CornerLeftBottom.position = Vector2(-offset, offset)
	$CornerRightBottom.position = Vector2(offset, offset)
	
	size = new_size

func _ready() -> void:
	update_corners(size)

func _physics_process(delta: float) -> void:
	if following and is_instance_valid(target):
		global_position = target.global_position
