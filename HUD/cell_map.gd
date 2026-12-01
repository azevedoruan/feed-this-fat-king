class_name CellMapIcon
extends NinePatchRect

var has_visited: bool = false

func set_visited() -> void:
	visible = true
	has_visited = true


func set_as_nearest_neighbor() -> void:
	visible = true
	get_node("Background").self_modulate = Color.DARK_GRAY


func set_hidden() -> void:
	visible = false
