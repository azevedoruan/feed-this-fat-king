class_name BosqueDevil
extends CharacterBody2D

enum State { IDLE, MOVING, ATTACKING }

@export var obstacle_check_distance: float = 24.0

@export_group("Movements")
@export var speed: float = 40.0
@export var attacking_speed: float = 60.0
@export var acceleration: float = 500.0
@export var friction: float = 800.0

@export_group("Timers")
@export var min_move_time: float = 1.0
@export var max_move_time: float = 3.0
@export var min_idle_time: float = 1.0
@export var max_idle_time: float = 3.0

var current_state: State = State.IDLE
var movement_direction: Vector2 = Vector2.ZERO

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hitbox: HitboxComponent = $AttackHitbox
@onready var obstacle_ray: RayCast2D = $ObstacleRaycast
@onready var animation: AnimatedSprite2D = $Animation
@onready var hit_fx_shader: ShaderMaterial = material as ShaderMaterial
@onready var walk_sfx: AudioStreamPlayer2D = $WalkSFX

var _player: Player
var _timer: float = 0.0


func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	hurtbox.set_end_hit_callback(func():
		hit_fx_shader.set_shader_parameter("enable", false)
	)
	health.died.connect(_on_died)
	hitbox.activate()
	_choose_idle()


func _physics_process(_delta: float) -> void:
	match current_state:
		State.ATTACKING:
			var direction: Vector2 = _player.global_position - global_position
			direction = direction.normalized()
			velocity = velocity.move_toward(direction * attacking_speed, acceleration * _delta)
			animation.play("walk")
			if not walk_sfx.playing:
				walk_sfx.play()
		State.IDLE:
			_process_idle(_delta)
			animation.play("idle")
			walk_sfx.stop()
		State.MOVING:
			_process_movement(_delta)
			animation.play("walk")
			if not walk_sfx.playing:
				walk_sfx.play()
	
	move_and_slide()


func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	var dir := (global_position - source_position).normalized()
	velocity = dir * force
	Game.fx_factory.create_hit_fx(global_position, dir)
	hit_fx_shader.set_shader_parameter("enable", true)


func _on_died() -> void:
	velocity = Vector2.ZERO
	hurtbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitorable", false)
	collision.set_deferred("disabled", true)
	Game.fx_factory.create_death_fx(global_position, Vector2.ZERO)
	var t: Tween = create_tween()
	t.tween_property(animation, "self_modulate", Color.TRANSPARENT, 0.5)
	t.tween_callback(queue_free)


func _on_player_detector_area_body_entered(body: Node2D) -> void:
	_player = body as Player
	current_state = State.ATTACKING


func _on_player_detector_area_body_exited(_body: Node2D) -> void:
	if health.is_dead:
		_choose_idle()
		return
	_choose_movement()


func _process_idle(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	_timer -= delta
	if _timer <= 0:
		_choose_movement()


func _process_movement(delta: float) -> void:
	velocity = velocity.move_toward(movement_direction * speed, acceleration * delta)
	_timer -= delta
	if _timer <= 0:
		_choose_idle()


func _choose_idle() -> void:
	current_state = State.IDLE
	_timer = randf_range(min_idle_time, max_idle_time)


func _choose_movement() -> void:
	current_state = State.MOVING
	
	# Escolhe uma direção aleatória
	var directions: Array[Vector2] = [
		Vector2.UP,
		Vector2.DOWN,
		Vector2.LEFT,
		Vector2.RIGHT
	]
	
	# Embaralha as direções para evitar uma ordem previsível
	directions.shuffle()

	# Procura direções sem obstáculos
	for dir in directions:
		obstacle_ray.target_position = dir * obstacle_check_distance
		obstacle_ray.force_raycast_update()
		
		if not obstacle_ray.is_colliding():
			movement_direction = dir
			current_state = State.MOVING
			_timer = randf_range(min_move_time, max_move_time)
			return
		
	# Se todas as direções estiverem bloqueadas, fica parado
	_choose_idle()
