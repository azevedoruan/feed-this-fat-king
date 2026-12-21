
class_name HeartBar
extends HBoxContainer

@export var full_heart: Texture2D
@export var empty_heart: Texture2D

func setup(health: HealthComponent) -> void:
	health.health_changed.connect(_update)
	_update(health.current_health, health.max_health)

func _update(current: int, max_value: int) -> void:
	# Remove corações excedentes caso a vida máxima diminua.
	while get_child_count() > max_value:
		var child := get_child(get_child_count() - 1)
		remove_child(child)
		child.queue_free()

	for i in range(max_value):
		var heart := _get_heart(i)
		heart.texture = full_heart if i < current else empty_heart

func _get_heart(index: int) -> TextureRect:
	if index < get_child_count():
		return get_child(index) as TextureRect

	var heart := TextureRect.new()
	heart.offset_transform_enabled = true
	heart.offset_transform_scale = Vector2(0.75, 0.75)
	add_child(heart)
	return heart
