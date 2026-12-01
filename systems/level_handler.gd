class_name LevelHandler
extends Node2D

@export var grid_width: int = 3
@export var grid_height: int = 3

@onready var cam_player: CameraPlayer = $Camera2D

var grid_areas: ArrayMatrix
var current_grid_pos: Vector2i

func _ready() -> void:
	cam_player.position_changed.connect(_on_area_changed)
	_initialize_areas()
	_desactive_all_areas()
	
	var lvl_datas := LevelDTO.new(
		grid_areas,
		name,
		current_grid_pos,
		cam_player.position_changed
	)
	call_deferred("_register_level", lvl_datas)


func _register_level(lvl_datas: LevelDTO) -> void:
	Game.register_level(lvl_datas)


func _initialize_areas() -> void:
	grid_areas = ArrayMatrix.new(grid_width, grid_height)
	
	var childreans: Array[Node] = get_children()
	for child in childreans:
		if child is Area:
			var grid_pos: String = child.name.right(2)
			if grid_pos.is_valid_int():
				var grid_x: int = grid_pos[0].to_int()
				if grid_x >= grid_width:
					printerr("There is an area with out grid width range. Please, fix it. Area: ", child.name)
					return
				var grid_y: int = grid_pos[1].to_int()
				if grid_y >= grid_height:
					printerr("There is an area with out grid height range. Please, fix it. Area: ", child.name)
					return
				grid_areas.add(child as Area, grid_x, grid_y)
			else:
				printerr("Areas's name must be 'AreaXY' where X and Y are index of the level scene grid.")
				return
	
	if grid_areas.count == 0:
		printerr("There is no areas in the scene or they name is invalid.")
	
	# Debuga os nomes das areas mapeadas no grid e obtem a area inicial
	# A area inicial é a que tiver o player como filho.
	for x in range(grid_areas.width):
		for y in range(grid_areas.height):
			var area: Area = grid_areas.get_value(x, y)
			if area:
				if area.player_owner.find_child("Player"):
					current_grid_pos = Vector2i(x, y)
					call_deferred("_on_area_changed", current_grid_pos)
				print(area.name)


func _on_area_changed(pos: Vector2i) -> void:
	current_grid_pos = pos
	var area: Area = grid_areas.get_value(pos.x, pos.y)
	if area:
		_active_area(area, true)
		Game.player.reparent(area.player_owner)
		
		# Desactive nearest areas after 1s
		var tween: Tween = create_tween()
		tween.tween_callback(func():
			if pos.y != 0:
				_active_area(grid_areas.get_value(pos.x, pos.y - 1), false) # top
			if pos.y != grid_areas.height:
				_active_area(grid_areas.get_value(pos.x, pos.y + 1), false) # down
			if pos.x != 0:
				_active_area(grid_areas.get_value(pos.x - 1, pos.y), false) # left
			if pos.x != grid_areas.width:
				_active_area(grid_areas.get_value(pos.x + 1, pos.y), false) # rigth
		).set_delay(1.0)
		
		print("current ", area.name)


func _active_area(area: Area, enable: bool) -> void:
	if area:
		area.visible = enable
		area.set_process(enable)


func _desactive_all_areas() -> void:
	for row in range(grid_width):
		for col in range(grid_height):
			if Vector2i(row, col) == current_grid_pos:
				continue
			var area: Area = grid_areas.get_value(row, col)
			_active_area(area, false)
