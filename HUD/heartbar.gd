class_name HeartBar
extends HBoxContainer

@export var full_heart := "♥"
@export var empty_heart := "♡"
@export var full_color := Color.RED
@export var empty_color := Color(0.35, 0.35, 0.35)
@export var font_size := 32

func setup(health: HealthComponent) -> void:
	health.health_changed.connect(_update)
	_update(health.current_health, health.max_health)

func _update(current: int, max_value: int) -> void:
	for i in max_value:
		var heart := _get_heart(i)
		var is_full := i < current
		heart.text = full_heart if is_full else empty_heart
		heart.add_theme_color_override("font_color", full_color if is_full else empty_color)

func _get_heart(index: int) -> Label:
	if index < get_child_count():
		return get_child(index) as Label
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	add_child(label)
	return label
