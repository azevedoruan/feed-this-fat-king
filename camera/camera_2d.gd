class_name CameraPlayer
extends Camera2D

signal position_changed(pos: Vector2i)

@onready var screen_size: Vector2 = get_viewport_rect().size

@export var matrix_index: Vector2

var _player_node: Node2D
var _last_matrix: Vector2 = Vector2.ZERO

func _ready() -> void:
	call_deferred("_initialize_camera")


func _process(_delta: float) -> void:
	set_screen_position()


func _initialize_camera() -> void:
	await get_tree().process_frame # garante que ser chamado no próximo frame
	_player_node = Game.player
	set_screen_position()
	position_smoothing_enabled = true
	position_smoothing_speed = 7.0


func set_screen_position() -> void:
	if not _player_node:
		_player_node = Game.player # Tenta obter o player de Game novamente
		return
	
	var player_pos := _player_node.global_position
	var matrix: Vector2 = Vector2i(
		floor(player_pos.x / screen_size.x),
		floor(player_pos.y / screen_size.y)
	)
	var x: float = matrix.x * screen_size.x + screen_size.x / 2
	var y: float = matrix.y * screen_size.y + screen_size.y / 2
	global_position = Vector2(x, y)
	
	if matrix != _last_matrix:
		_last_matrix = matrix
		position_changed.emit(matrix)
