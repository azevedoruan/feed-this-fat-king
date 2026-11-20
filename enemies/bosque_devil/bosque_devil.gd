class_name BosqueDevil
extends CharacterBody2D

@export var speed: float = 60.0
@export var acceleration: float = 800.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hitbox: HitboxComponent = $AttackHitbox

var _player: Player

func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	health.died.connect(_on_died)
	hitbox.activate()

func _physics_process(delta: float) -> void:
	# If player is not present, stay stopped
	if not _player:
		velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
		return
	
	# Follow the player if exists
	var direction: Vector2 = _player.global_position - global_position
	direction = direction.normalized()
	velocity = velocity.move_toward(direction * speed, acceleration * delta)
	
	move_and_slide()


func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	velocity = (global_position - source_position).normalized() * force


func _on_died() -> void:
	velocity = Vector2.ZERO
	hurtbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitorable", false)
	collision.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)


func _on_player_detector_area_body_entered(body: Node2D) -> void:
	_player = body as Player


func _on_player_detector_area_body_exited(_body: Node2D) -> void:
	_player = null
	velocity = Vector2.ZERO
