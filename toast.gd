extends Control

@export var toast_duration: float = 2.0

@onready var panel = $Panel
@onready var label = $Panel/Label

func show_message(message: String):
	label.text = message
	panel.modulate.a = 1.0

	var tween = create_tween()
	tween.tween_interval(toast_duration)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
