## Classe responsável pelo player.[br]
## Nota: recomendável não inserir todo tipo de lógica aqui dentro. Escolha
## sempre utilizar composições, mantendo cada lógica em Nodes/classes separados.
## @tutorial(Godot Compositions) https://www.youtube.com/watch?v=rCu8vQrdDDI
class_name Player extends CharacterBody2D

const DASH_STRENGHT: float = 900.0

@export var attack_cooldown := 0.14
@export var dash_speed := 1000.0
@export var dash_duration := 0.15
@export var dash_cooldown := 1.5

enum { IDLE, WALK, ATTACKING, DASH }

@onready var max_speed: float = Game.player_datas.current_speed
@onready var acceleration: float = Game.player_datas.acceleration
@onready var friction: float = Game.player_datas.friction
@onready var animation: PlayerAnimation = $PlayerSprite

var current_state: int = IDLE
var can_attack: = true
var can_dash := true
var dash_time_left := 0.0
var dash_direction := Vector2.DOWN
var current_weapon: Weapon

func _ready() -> void:
	InputHandler.release_attack.connect(_on_release_attack)
	InputHandler.dash_pressed.connect(_on_dash_pressed)
	
	var spade_scene := load("res://weapons/spade_weapon.tscn") as PackedScene
	current_weapon = spade_scene.instantiate()
	call_deferred("add_child", current_weapon)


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
			velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
			move_and_slide()
		DASH:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			move_and_slide()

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
	current_weapon.attack(animation.current_direction)
	await animation.animation_finished
	current_state = IDLE
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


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
	dash_direction = _direction_to_vector(animation.current_direction)
	velocity += dash_direction * DASH_STRENGHT
	current_state = DASH
	animation.play_dash()
	await animation.animation_finished
	current_state = IDLE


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
