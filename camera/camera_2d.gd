extends Camera2D

@onready var screen_size: Vector2 = get_viewport_rect().size

@export var player_node: Node2D
@export var matrix_index: Vector2

func _ready() -> void:
	set_screen_position()
	await get_tree().process_frame
	position_smoothing_enabled = true
	position_smoothing_speed = 7.0


func _process(_delta: float) -> void:
	set_screen_position()


func set_screen_position() -> void:
	var player_pos := player_node.global_position if player_node else Vector2.ZERO
	matrix_index = Vector2(floor(player_pos.x / screen_size.x), floor(player_pos.y / screen_size.y))
	var x: float = floor(player_pos.x / screen_size.x) * screen_size.x + screen_size.x / 2
	var y: float = floor(player_pos.y / screen_size.y) * screen_size.y + screen_size.y / 2
	global_position = Vector2(x, y)
