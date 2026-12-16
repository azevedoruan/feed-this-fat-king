class_name CameraShaker extends Node

const MIN_SHAKE_THRESHOLD: float = 0.05

@export_group("Camera Shake")
## Multiplicador global da força do shake (1.0 = escala real em pixels).
@export_range(0.0, 10.0, 0.1) var shake_multiplier: float = 1.0
## Velocidade com que a força do shake decai até zero.
@export_range(0.1, 50.0, 0.5) var shake_decay: float = 10.0

var shake_strength: float = 0.0

var _shake_offset: Vector2 = Vector2.ZERO
var _camera: CameraPlayer


func initialize(camera: CameraPlayer) -> void:
	_camera = camera


func _process(delta: float) -> void:
	_screen_shake_process(delta)


## Ativa o camera shake com a força informada em pixels.
func shake(strength: float = 15.0) -> void:
	if _camera and not _camera.enabled or not _camera.is_current():
		return
	
	var target_strength: float = strength * shake_multiplier
	if target_strength <= 0.0:
		return
	shake_strength = maxf(shake_strength, target_strength)


func _screen_shake_process(_delta: float) -> void:
	if shake_strength <= 0.0:
		if _shake_offset != Vector2.ZERO:
			_camera.offset -= _shake_offset
			_shake_offset = Vector2.ZERO
		return
	
	_camera.offset -= _shake_offset
	_shake_offset = Vector2(
		randf_range(-shake_strength, shake_strength),
		randf_range(-shake_strength, shake_strength)
	)
	_camera.offset += _shake_offset
	
	shake_strength *= exp(-shake_decay * _delta)
	if shake_strength <= MIN_SHAKE_THRESHOLD:
		shake_strength = 0.0
