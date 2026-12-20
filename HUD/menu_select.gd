class_name MenuSelect
extends Control

const OFFSET_AREA_ICON: int = -7

@onready var grid_areas_map_pivot: Control = $Panel/ElementsMargin/Container/Map/MapContainer/GridAreasMap/Pivot
@onready var text_goal: Label = $Panel/ElementsMargin/Container/Goal/VBoxContainer/TextGoal

var icon_map_scene: PackedScene = preload("res://HUD/cell_map.tscn")
var icon_player_scene: PackedScene = preload("res://HUD/player_icon.tscn")

var grid_area_icons: ArrayMatrix
var _icon_player: PlayerIcon

func setup(lvl_datas: LevelDTO) -> void:
	if not lvl_datas.on_area_change.is_null():
		lvl_datas.on_area_change.connect(_on_visit_map)
	
	var grid_areas := lvl_datas.grid_areas
	text_goal.text = lvl_datas.goal_description
	
	if grid_areas.size == 0:
		return
	
	grid_area_icons = ArrayMatrix.new(grid_areas.width, grid_areas.height)
	
	for row in range(grid_area_icons.width):
		for col in range(grid_area_icons.height):
			var area: Area = grid_areas.get_value(row, col)
			if area:
				var area_icon: CellMapIcon = icon_map_scene.instantiate()
				grid_area_icons.add(area_icon, row, col)
				grid_areas_map_pivot.call_deferred("add_child", area_icon)
				area_icon.ready.connect(func():
					var new_pos := Vector2(
						row * (area_icon.size.x + OFFSET_AREA_ICON),
						col * (area_icon.size.y + OFFSET_AREA_ICON)
					)
					area_icon.position = new_pos
					area_icon.set_hidden()
				)
	
	_icon_player = icon_player_scene.instantiate()
	_icon_player.visible = false
	call_deferred("_on_visit_map", lvl_datas.current_grid_pos)


func _on_visit_map(grid_pos: Vector2i) -> void:
	print(grid_area_icons.get_value(grid_pos.x, grid_pos.y))
	var map_icon: CellMapIcon = grid_area_icons.get_value(grid_pos.x, grid_pos.y)
	if not map_icon:
		return
	
	map_icon.set_visited()
	
	if _icon_player.get_parent():
		_icon_player.get_parent().call_deferred("remove_child", _icon_player)
	map_icon.call_deferred("add_child", _icon_player)
	_icon_player.set_blink_on()
