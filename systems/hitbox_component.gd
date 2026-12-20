class_name HitboxComponent
extends Area2D

signal strike(force: float)

@export var damage: int = 1
@export var knockback_force: float = 180.0
@export var source_node: Node2D

func _ready() -> void:
	if source_node == null:
		source_node = owner as Node2D
	
	area_entered.connect(_on_area_entered)
	
	if monitoring:
		call_deferred("_check_existing_overlaps")


func _set_monitoring_safe(value: bool) -> void:
	monitoring = value
	if monitoring:
		call_deferred("_check_existing_overlaps")


func activate() -> void:
	monitoring = true
	_check_existing_overlaps()


func deactivate() -> void:
	monitoring = false


func _on_area_entered(area: Area2D) -> void:
	_process_hit(area)

## Verifica se existe colisões quando for ativado novamente
func _check_existing_overlaps() -> void:
	if not monitoring:
		return
	for area in get_overlapping_areas():
		_process_hit(area)


func _process_hit(area: Area2D) -> void:
	if area is HurtboxComponent:
		if source_node and area.owner == source_node:
			return
			
		var origin := source_node.global_position
		area.take_hit(damage, origin, knockback_force)
		strike.emit(knockback_force)
