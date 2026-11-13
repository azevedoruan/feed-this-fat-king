class_name HurtboxComponent
extends Area2D

signal hit(damage: int, source_position: Vector2, knockback_force: float)

@export var health_component: HealthComponent
@export var invincibility_time := 0.7

var _invincible := false

func take_hit(damage: int, source_position: Vector2 = Vector2.ZERO, knockback_force: float = 0.0) -> void:
	if _invincible:
		return
	if health_component:
		health_component.take_damage(damage)
	hit.emit(damage, source_position, knockback_force)
	if invincibility_time > 0.0:
		_invincible = true
		await get_tree().create_timer(invincibility_time).timeout
		_invincible = false
