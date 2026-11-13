class_name HitboxComponent
extends Area2D

@export var damage: int = 1
@export var knockback_force: float = 250.0
@export var source_node: Node2D

func _ready() -> void:
	if source_node == null:
		source_node = owner as Node2D
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		var origin := source_node.global_position if source_node else global_position
		area.take_hit(damage, origin, knockback_force)
