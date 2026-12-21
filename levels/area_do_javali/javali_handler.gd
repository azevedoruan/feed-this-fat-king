class_name JavaliHandler extends Node

var _cam_shake_strength: float = 0.75
var _tween_cam_shake_loop: Tween

func _ready() -> void:
	_footsteps_process()
	

func _footsteps_process() -> void:
	_tween_cam_shake_loop = create_tween().set_loops()
	_tween_cam_shake_loop.tween_callback(func():
		Game.shake_camera(1.5)
	).set_delay(1.0)
	

func _on_camera_2d_position_changed(_pos: Vector2i) -> void:
	_cam_shake_strength = 1.5


func _on_enemy_handler_area_cleaned() -> void:
	if _tween_cam_shake_loop.is_valid():
		_tween_cam_shake_loop.kill()
	
	var t: Tween = create_tween()
	t.tween_callback(func(): Game.end_game()).set_delay(5.0)
