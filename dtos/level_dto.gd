class_name LevelDTO extends RefCounted

var grid_areas: ArrayMatrix
var current_level_name: String
var current_grid_pos: Vector2i
var on_area_change: Signal

func _init(
	_grid_areas: ArrayMatrix,
	_current_level_name: String,
	_current_grid_pos: Vector2i,
	_on_area_change: Signal
) -> void:
	grid_areas = _grid_areas
	current_level_name = _current_level_name
	current_grid_pos = _current_grid_pos
	on_area_change = _on_area_change
