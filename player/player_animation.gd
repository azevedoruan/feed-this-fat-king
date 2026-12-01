## Classe responsável pela animanção do player.
class_name PlayerAnimation extends AnimatedSprite2D

var current_direction: int

## Animação de movimento do player. Deve ser chamada dentro de um process.[br]
## [param input_vector] -> vetor direcional.[br]
## [param anim_prefix] -> prefixo do nome da animação. Ex: 'walk' para animações de 'walk_left', 'walk_right', etc...
func movement_process(input_vector: Vector2, anim_prefix: String) -> void:
	if input_vector != Vector2.ZERO:
		if abs(input_vector.x) > abs(input_vector.y):
			# apply animation horizontally
			if input_vector.x > 0.0:
				play(anim_prefix + "_right")
				current_direction = Game.RIGHT
			elif input_vector.x < 0.0:
				play(anim_prefix + "_left")
				current_direction = Game.LEFT
			
		else:
			# apply animation vertically
			if input_vector.y > 0.0:
				play(anim_prefix + "_down")
				current_direction = Game.DOWN
			elif input_vector.y < 0.0:
				play(anim_prefix + "_up")
				current_direction = Game.UP
	else:
		play_last_direction("idle")


func play_attack() -> void:
	play_last_direction("attack")


func play_dash() -> void:
	play_last_direction("dash")


func play_falling() -> void:
	play("idle_down")


func play_dead() -> void:
	play("dead")


## Inicia uma animação apontado para o último estado de direção sem necessidade de atualizar todo o tempo.[br]
## [param prefix_anim] -> prefixo do nome da animação. Ex: 'idle' para animações de 'idle_left', 'idle_right', etc...
func play_last_direction(prefix_anim: String) -> void:
	match(current_direction):
		Game.RIGHT:
			play(prefix_anim + "_right")
		Game.LEFT:
			play(prefix_anim + "_left")
		Game.UP:
			play(prefix_anim + "_up")
		Game.DOWN:
			play(prefix_anim + "_down")
