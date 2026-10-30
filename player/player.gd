## Classe responsável pelo player.[br]
## Nota: recomendável não inserir todo tipo de lógica aqui dentro. Escolha
## sempre utilizar composições, mantendo cada lógica em Nodes/classes separados.
## @tutorial(Godot Compositions) https://www.youtube.com/watch?v=rCu8vQrdDDI
class_name Player extends CharacterBody2D

@export var attack_cooldown := 1.0
@export var dash_speed := 1000.0
@export var dash_duration := 0.15
@export var dash_cooldown := 1.5

enum { IDLE, WALK, ATTACKING, DASH }

const SPEED: float = 10.0

@onready var max_speed: float = Game.player_datas.current_speed
@onready var acceleration: float = Game.player_datas.acceleration
@onready var friction: float = Game.player_datas.friction
@onready var animation: PlayerAnimation = $PlayerSprite

var current_state: int = IDLE
var can_attack: = true
var can_dash := true
var dash_time_left := 0.0
var dash_direction := Vector2.DOWN

func _ready() -> void:
	InputHandler.release_attack.connect(_on_release_attack)
	InputHandler.dash_pressed.connect(_on_dash_pressed)
	

#########################MOVEMENT################################
func _physics_process(delta: float) -> void:
	var input_vector: Vector2 = InputHandler.movement_direction
	match(current_state):
		IDLE:
			_movement_process(input_vector, delta)
			animation.movement_process(input_vector, "idle")
		WALK:
			_movement_process(input_vector, delta)
			animation.movement_process(input_vector, "walk")
		ATTACKING:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			move_and_slide()
		DASH:
			_dash_process(delta)

func _movement_process(input_vector: Vector2, delta: float) -> void:
	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
		current_state = WALK
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		current_state = IDLE
	move_and_slide()
	
#########################ATTACK################################
func _on_release_attack() -> void:
	if current_state in [ATTACKING, DASH] or not can_attack:
		return
	_attack()

func _attack() -> void:
	current_state = ATTACKING #Precisa da sprite de ataque + configurar colisão para a animação
	can_attack = false
	animation.play_attack()
	await animation.animation_finished
	current_state = IDLE
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func _on_hitbox_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"): #Nenhum nó do grupo enemies ainda
		body.animation.play("hit") #Enemies precisa de animação de hit

#########################DASH################################
func _on_dash_pressed() -> void:
	if not can_dash or current_state in [ATTACKING, DASH]:
		return
	_start_dash()
	
func _direction_to_vector(dir: int) -> Vector2:
	match dir:
		Game.RIGHT: return Vector2.RIGHT
		Game.LEFT: return Vector2.LEFT
		Game.UP: return Vector2.UP
		_: return Vector2.DOWN
		
func _start_dash() -> void:
	dash_direction = InputHandler.movement_direction
	if dash_direction == Vector2.ZERO:
		dash_direction = _direction_to_vector(animation.current_direction)
	current_state = DASH
	can_dash = false
	dash_time_left = dash_duration
	animation.speed_scale = 15.0

func _dash_process(delta: float) -> void:
	dash_time_left -= delta
	velocity = dash_direction * dash_speed
	move_and_slide()
	animation.movement_process(dash_direction, "walk")
	if dash_time_left <= 0.0:
		_end_dash()

func _end_dash() -> void:
	animation.speed_scale = 1.0
	velocity = velocity.limit_length(max_speed)
	current_state = IDLE
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true
	
