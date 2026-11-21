class_name ArrayMatrix
extends RefCounted

var width: int = 0
var height: int = 0
var size: int = 0
var count: int = 0

var _grid: Array[Variant]

func _init(_width: int, _height: int) -> void:
	width = _width
	height = _height
	size = width * height
	_grid.resize(width * height)
	_grid.fill(null)


func add(value: Variant, x: int, y: int) -> void:
	_grid[_get_index_flattened_1D_array(x, y)] = value
	count += 1


func remove(x: int, y: int) -> Variant:
	var value = _grid[_get_index_flattened_1D_array(x, y)]
	count -= 1
	return value


func get_value(x: int, y: int) -> Variant:
	return _grid[_get_index_flattened_1D_array(x, y)]


func _get_index_flattened_1D_array(x: int, y: int) -> int:
	return clampi(x, 0, width) + (clampi(y, 0, height) * width)
