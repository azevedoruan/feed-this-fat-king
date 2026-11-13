class_name EnemyAnimation
extends AnimatedSprite2D

var current_direction: int = Game.DOWN

## Atualiza a direção para onde o inimigo está virado.
func face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	if abs(direction.x) > abs(direction.y):
		current_direction = Game.RIGHT if direction.x > 0.0 else Game.LEFT
	else:
		current_direction = Game.DOWN if direction.y > 0.0 else Game.UP

## Toca a animação (idle, walk, attack...) na direção atual.
func play_dir(prefix: String) -> void:
	var anim := prefix + "_" + _suffix()
	if animation != anim:
		play(anim)

## Vetor unitário da direção atual (serve para posicionar o hitbox do ataque).
func direction_vector() -> Vector2:
	match current_direction:
		Game.RIGHT:
			return Vector2.RIGHT
		Game.LEFT:
			return Vector2.LEFT
		Game.UP:
			return Vector2.UP
		_:
			return Vector2.DOWN

func _suffix() -> String:
	match current_direction:
		Game.RIGHT:
			return "right"
		Game.LEFT:
			return "left"
		Game.UP:
			return "up"
		_:
			return "down"
