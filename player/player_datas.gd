## Classe responsável pelos dados do player.
## É bom separar esses dados para facilitar na hora de salvar o progresso.
class_name PlayerDatas extends RefCounted

const INIT_MAX_HP: int = 10
const INIT_SPEED: float = 380
const INIT_FRICTION: float = 2500.0
const INIT_ACCELERATION: float = 2000.0
const INIT_KNOCKBACK_STRENGTH: float = 110.0

signal defeat()
signal speed_changed(new_speed: float)

var max_hp: int
var current_hp: int:
	set(value):
		current_hp = value
		if current_hp <= 0:
			current_hp = 0
			defeat.emit()
		elif current_hp > max_hp:
			current_hp = max_hp
	get:
		return current_hp

var current_speed: float:
	set(value):
		current_speed += value
		if current_speed < INIT_SPEED:
			current_speed = INIT_SPEED
		speed_changed.emit(current_speed)
	get:
		return current_speed

var knockback_strength: float
var acceleration: float
var friction: float

func initialize() -> void:
	max_hp = INIT_MAX_HP
	current_hp = max_hp
	current_speed = INIT_SPEED
	acceleration = INIT_ACCELERATION
	friction = INIT_FRICTION
	knockback_strength = INIT_KNOCKBACK_STRENGTH
