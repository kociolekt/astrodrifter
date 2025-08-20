extends Node

func show_label(amount: float, pos: Vector2, color: Color = Color(1, 1, 1)) -> void:
	var damage_label = Label.new()
	damage_label.text = "%.2f" % amount
	damage_label.position = pos
	damage_label.rotation = 0
	
	# Style your label
	damage_label.add_theme_color_override("font_color", Color(color.r, color.g, color.b))  # Red text
	
	get_tree().root.add_child(damage_label)
	
	# Animate and remove
	var tween = create_tween()
	tween.tween_property(damage_label, "position", pos + Vector2(0, -50), 0.8)
	tween.tween_property(damage_label, "modulate", Color(color.r, color.g, color.b, 0), 0.3)
	tween.tween_callback(damage_label.queue_free)
