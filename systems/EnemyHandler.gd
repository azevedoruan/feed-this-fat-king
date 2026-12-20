class_name EnemyHandler extends Node

signal area_cleaned()
signal hunt_initiated()

@export var trigger_initiate_hunt: Area2D

@export_group("Close Area")
@export var close_area_totem_scene: PackedScene
@export var close_area_positions: Array[Marker2D]

@export_group("Enemies")
@export var enemies: Array[Node2D]

var _hunt_started: bool = false
var _total_enemies: int = 0
var _totems: Array[CloseAreaTotem]


func _ready() -> void:
	trigger_initiate_hunt.body_entered.connect(_on_player_entered)
	
	_total_enemies = enemies.size()
	for enemy: Node2D in enemies:
		enemy.tree_exited.connect(_on_enemy_die)
		


func _on_enemy_die() -> void:
	_total_enemies -= 1
	
	if _total_enemies <= 0:
		_on_area_clean()


func _on_player_entered(_body: Node2D) -> void:
	if not _hunt_started:
		_hunt_started = true
		hunt_initiated.emit()
		_instantiate_close_area()
		trigger_initiate_hunt.queue_free()


func _instantiate_close_area() -> void:
	for pos in close_area_positions:
		var instance: CloseAreaTotem = close_area_totem_scene.instantiate()
		instance.position = Vector2.ZERO
		_totems.append(instance)
		pos.call_deferred("add_child", instance)


func _on_area_clean() -> void:
	area_cleaned.emit()
	for totem in _totems:
		totem.erase()
	
	_totems.clear()
	print("Area clear")
	
