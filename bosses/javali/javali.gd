class_name Javali extends CharacterBody2D

@export_range(0.0, 1.0, 0.1) var amortize_knockback_force: float = 0.5
@export var speed: float = 60.0
@export var acceleration: float = 800.0

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var hitbox: HitboxComponent = $AttackHitbox
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hit_fx_shader: ShaderMaterial = material as ShaderMaterial

func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	hurtbox.set_end_hit_callback(func():
		hit_fx_shader.set_shader_parameter("enable", false)
	)
	health.died.connect(_on_died)
	hitbox.activate()


func _physics_process(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
	
	move_and_slide()


func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	var amortized_force := force - (force * amortize_knockback_force)
	var dir := (global_position - source_position).normalized()
	velocity = dir * amortized_force
	Game.fx_factory.create_hit_fx(global_position, dir)
	hit_fx_shader.set_shader_parameter("enable", true)


func _on_died() -> void:
	velocity = Vector2.ZERO
	hurtbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitorable", false)
	collision.set_deferred("disabled", true)
	print("javali morreu")
