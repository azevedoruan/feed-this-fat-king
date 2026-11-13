class_name Enemy
extends CharacterBody2D

enum State { CHASE, ATTACK, KNOCKBACK, DEAD }

@export var speed := 80.0
@export var attack_range := 90.0
@export var attack_windup := 0.3
@export var attack_duration := 0.2
@export var attack_cooldown := 1.0
@export var knockback_decay := 900.0
@export_range(0.0, 1.0) var hue_shift := 0.0

@onready var sprite: EnemyAnimation = $AnimatedSprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var attack_hitbox: HitboxComponent = $AttackHitbox

var state := State.CHASE
var knockback_velocity := Vector2.ZERO
var next_attack_time := 0.0
var material_copy: ShaderMaterial

func _ready() -> void:
	material_copy = sprite.material.duplicate() as ShaderMaterial
	sprite.material = material_copy
	material_copy.set_shader_parameter("hue_shift", hue_shift)

	attack_hitbox.monitoring = false
	hurtbox.hit.connect(_on_hit)
	health.died.connect(_on_died)
	sprite.play_dir("idle")

func _physics_process(delta: float) -> void:
	match state:
		State.CHASE:
			_chase()
		State.ATTACK:
			velocity = Vector2.ZERO
		State.KNOCKBACK:
			_knockback(delta)
		State.DEAD:
			return
	move_and_slide()

func _chase() -> void:
	if not is_instance_valid(Game.player):
		velocity = Vector2.ZERO
		sprite.play_dir("idle")
		return

	var to_player := Game.player.global_position - global_position
	sprite.face(to_player)

	if to_player.length() <= attack_range:
		velocity = Vector2.ZERO
		sprite.play_dir("idle")
		if _now() >= next_attack_time:
			_start_attack()
		return

	velocity = to_player.normalized() * speed
	sprite.play_dir("walk")

func _start_attack() -> void:
	state = State.ATTACK
	next_attack_time = _now() + attack_cooldown
	# o golpe sai para onde o sprite está virado
	attack_hitbox.position = sprite.direction_vector() * 50.0
	# quando tiver a animação: sprite.play_dir("attack")

	await get_tree().create_timer(attack_windup).timeout
	if state != State.ATTACK:
		return
	attack_hitbox.set_deferred("monitoring", true)

	await get_tree().create_timer(attack_duration).timeout
	attack_hitbox.set_deferred("monitoring", false)
	if state == State.ATTACK:
		state = State.CHASE

func _knockback(delta: float) -> void:
	velocity = knockback_velocity
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_decay * delta)
	if knockback_velocity.length() < 10.0:
		state = State.CHASE

func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	if state == State.DEAD:
		return
	attack_hitbox.set_deferred("monitoring", false)
	knockback_velocity = (global_position - source_position).normalized() * force
	state = State.KNOCKBACK
	sprite.play_dir("idle")  # mantém a direção, sem virar para o golpe
	_flash()

func _on_died() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	hurtbox.set_deferred("monitorable", false)
	attack_hitbox.set_deferred("monitoring", false)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

func _flash() -> void:
	material_copy.set_shader_parameter("flash_amount", 1.0)
	var tween := create_tween()
	tween.tween_property(material_copy, "shader_parameter/flash_amount", 0.0, 0.15)

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
