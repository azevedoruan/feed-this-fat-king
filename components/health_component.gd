class_name HealthComponent
extends Node

signal health_changed(current: int, max_value: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died

@export var max_health: int = 3

var current_health: int
var is_dead: bool = false

func _ready() -> void:
	current_health = max_health
	is_dead = false

func take_damage(amount: int) -> void:
	if is_dead or amount <= 0:
		return
	current_health = max(current_health - amount, 0)
	damaged.emit(amount)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		is_dead = true
		died.emit()

func heal(amount: int) -> void:
	if is_dead or amount <= 0:
		return
	var before := current_health
	current_health = min(current_health + amount, max_health)
	healed.emit(current_health - before)
	health_changed.emit(current_health, max_health)
