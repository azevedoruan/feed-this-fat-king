class_name HurtboxComponent
extends Area2D

signal hit(damage: int, source_position: Vector2, knockback_force: float)

@export var health_component: HealthComponent
@export var invincibility_time := 0.7

var _invincible := false

func _ready() -> void:
	if health_component == null and owner:
		health_component = owner.get_node_or_null("HealthComponent")
		if health_component == null:
			for child in owner.find_children("*", "HealthComponent", true, false):
				health_component = child
				break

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
