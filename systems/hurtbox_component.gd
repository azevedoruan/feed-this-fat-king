class_name HurtboxComponent
extends Area2D

signal hit(damage: int, source_position: Vector2, knockback_force: float)
signal hit_cooldown_finished()

@export var health_component: HealthComponent
@export var hit_cooldown := 0.7
@export var is_cooldown_invincible := false

var _invincible := false
var _end_hit_callback: Callable

func _ready() -> void:
	if not health_component:
		printerr("HealthComponent is required for this Hurtbox. Owner %s." % owner.name)
		get_tree().quit(1)
		return

func set_end_hit_callback(callback: Callable) -> void:
	_end_hit_callback = callback


func take_hit(damage: int, source_position: Vector2 = Vector2.ZERO, knockback_force: float = 0.0) -> void:
	if _invincible:
		return
	
	if health_component:
		health_component.take_damage(damage)
	
	hit.emit(damage, source_position, knockback_force)
	
	if hit_cooldown > 0.0:
		_invincible = true if is_cooldown_invincible else false
		await get_tree().create_timer(hit_cooldown).timeout
		hit_cooldown_finished.emit()
		_invincible = false
		if _end_hit_callback.is_valid():
			_end_hit_callback.call()
