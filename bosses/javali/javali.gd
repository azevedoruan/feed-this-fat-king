class_name Javali extends CharacterBody2D

@export_range(0.0, 1.0, 0.1) var amortize_knockback_force: float = 0.5
@export var speed: float = 60.0
@export var acceleration: float = 800.0

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var hitbox: HitboxComponent = $AttackHitbox
@onready var collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	health.died.connect(_on_died)
	hitbox.activate()


func _physics_process(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
	
	move_and_slide()


func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	var amortized_force := force - (force * amortize_knockback_force)
	velocity = (global_position - source_position).normalized() * amortized_force


func _on_died() -> void:
	velocity = Vector2.ZERO
	hurtbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitorable", false)
	collision.set_deferred("disabled", true)
	print("javali morreu")
