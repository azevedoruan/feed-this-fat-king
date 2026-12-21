class_name LevelHandler
extends Node2D

@export var grid_width: int = 3
@export var grid_height: int = 3
@export var cam_player: CameraPlayer

var grid_areas: ArrayMatrix
var current_grid_pos: Vector2i
var last_area: Node2D

func _ready() -> void:
	_prepare_areas()
	_desactive_all_areas()
	call_deferred("_initialize_level")


func _initialize_level() -> void:
	if not cam_player:
		printerr("CameraPlayer is required")
		get_tree().quit(1)
		return
	
	cam_player.position_changed.connect(_on_area_changed)
	var lvl_datas := LevelDTO.new(
		"Chegue ao Castelo",
		"Chegue ao Castelo",
		grid_areas,
		name,
		current_grid_pos,
		cam_player.position_changed
	)
	Game.register_level(lvl_datas)


func _prepare_areas() -> void:
	grid_areas = ArrayMatrix.new(grid_width, grid_height)
	
	var childreans: Array[Node] = get_children()
	for child in childreans:
		if child is Area:
			var grid_pos: String = child.name.right(2)
			if grid_pos.is_valid_int():
				var grid_x: int = grid_pos[0].to_int()
				if grid_x >= grid_width:
					printerr("There is an area with out grid width range. Please, fix it. Area: ", child.name)
					get_tree().quit(1)
					return
				var grid_y: int = grid_pos[1].to_int()
				if grid_y >= grid_height:
					printerr("There is an area with out grid height range. Please, fix it. Area: ", child.name)
					get_tree().quit(1)
					return
				grid_areas.add(child as Area, grid_x, grid_y)
			else:
				printerr("Areas's name must be 'AreaXY' where X and Y are index of the level scene grid.")
				get_tree().quit(1)
				return
	
	if grid_areas.count == 0:
		printerr("There is no areas in the scene or they name is invalid.")
		get_tree().quit(1)
		return
	
	# Debuga os nomes das areas mapeadas no grid e obtem a area inicial
	# A area inicial é a que tiver o player como filho.
	for x in range(grid_areas.width):
		for y in range(grid_areas.height):
			var area: Area = grid_areas.get_value(x, y)
			if area:
				if area.find_child("Player"):
					current_grid_pos = Vector2i(x, y)
					call_deferred("_on_area_changed", current_grid_pos)
				print(area.name)


func _on_area_changed(pos: Vector2i) -> void:
	current_grid_pos = pos
	var area: Area = grid_areas.get_value(pos.x, pos.y)
	if area:
		_active_area(area, true)
		
		if not area.player_owner:
			printerr("PlayerOwner of area %s is required (Geralmente é o tilemap 'Obstacle')." % area.name)
			get_tree().quit(1)
			return
		
		Game.player.reparent(area.player_owner)
		#_desactive_nearest_areas(pos) # TODO corrigir bug
		last_area = area
		
		print("current ", area.name)


func _desactive_nearest_areas(_pos: Vector2i) -> void:
	if grid_areas.size == 1:
		return
	if _pos.y != 0:
		_active_area(grid_areas.get_value(_pos.x, _pos.y - 1), false) # top
	if _pos.y != grid_areas.height - 1:
		_active_area(grid_areas.get_value(_pos.x, _pos.y + 1), false) # down
	if _pos.x != 0:
		_active_area(grid_areas.get_value(_pos.x - 1, _pos.y), false) # left
	if _pos.x != grid_areas.width - 1:
		_active_area(grid_areas.get_value(_pos.x + 1, _pos.y), false) # rigth


func _active_area(area: Area, enable: bool) -> void:
	if area == last_area:
		return # Não desativa a utlima area
	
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
