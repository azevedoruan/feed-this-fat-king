## Classe responsável pelo player.[br]
## Nota: recomendável não inserir todo tipo de lógica aqui dentro. Escolha
## sempre utilizar composições, mantendo cada lógica em Nodes/classes separados.
## @tutorial(Godot Compositions) https://www.youtube.com/watch?v=rCu8vQrdDDI
class_name Player extends CharacterBody2D

enum { IDLE, WALK }

const SPEED: float = 10.0

@onready var max_speed: float = Game.player_datas.current_speed
@onready var acceleration: float = Game.player_datas.acceleration
@onready var friction: float = Game.player_datas.friction
@onready var animation: PlayerAnimation = $PlayerSprite

var current_state: int = IDLE

func _physics_process(delta: float) -> void:
	var input_vector := InputHandler.movement_direction
	match(current_state):
		IDLE:
			_movement_process(input_vector, delta)
			animation.movement_process(input_vector, "idle")
		WALK:
			_movement_process(input_vector, delta)
			animation.movement_process(input_vector, "walk")
		# TODO: restante dos estados aqui...


func _movement_process(input_vector: Vector2, delta: float) -> void:
	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
		current_state = WALK
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		current_state = IDLE
	move_and_slide()
