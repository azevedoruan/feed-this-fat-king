## Câmera principal do jogo com suporte a tremedeira (camera shake).
class_name GameCamera extends Camera2D

const MIN_SHAKE_THRESHOLD: float = 0.05

@export_group("Camera Shake")
## Multiplicador global da força do shake (1.0 = escala real em pixels).
@export_range(0.0, 10.0, 0.1) var shake_multiplier: float = 1.0
## Velocidade com que a força do shake decai até zero.
@export_range(0.1, 50.0, 0.5) var shake_decay: float = 10.0

## Mede a força atual do shake (em pixels). Decai suavemente até 0.0.
var shake_strength: float = 0.0

var _shake_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	Game.camera_shake_requested.connect(_on_camera_shake_requested)


func _process(delta: float) -> void:
	if shake_strength <= 0.0:
		if _shake_offset != Vector2.ZERO:
			offset -= _shake_offset
			_shake_offset = Vector2.ZERO
		return

	offset -= _shake_offset
	_shake_offset = Vector2(
		randf_range(-shake_strength, shake_strength),
		randf_range(-shake_strength, shake_strength)
	)
	offset += _shake_offset

	shake_strength *= exp(-shake_decay * delta)
	if shake_strength <= MIN_SHAKE_THRESHOLD:
		shake_strength = 0.0


## Ativa o camera shake com a força informada em pixels.
func shake(strength: float = 15.0) -> void:
	var target_strength: float = strength * shake_multiplier
	if target_strength <= 0.0:
		return
	shake_strength = maxf(shake_strength, target_strength)


func _on_camera_shake_requested(strength: float) -> void:
	if not enabled or not is_current():
		return
	shake(strength)
