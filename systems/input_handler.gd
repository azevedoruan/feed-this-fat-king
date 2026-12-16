## Singleton (definida em Autoloads)
## Classe responsável por gerenciar todas as entradas do player.
extends Node

signal release_attack()
signal dash_pressed()
signal select_pressed()
signal interact_pressed()

var movement_direction: Vector2

func _physics_process(_delta: float) -> void:
	movement_direction.x = Input.get_axis("move_left", "move_right")
	movement_direction.y = Input.get_axis("move_up", "move_down")
	movement_direction = movement_direction.normalized()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		release_attack.emit()
		return
	
	if event.is_action_pressed("dash"):
		dash_pressed.emit()
		return
	
	if event.is_action_pressed("select"):
		select_pressed.emit()
		return
	
	if event.is_action_pressed("interact"):
		interact_pressed.emit()
		return
