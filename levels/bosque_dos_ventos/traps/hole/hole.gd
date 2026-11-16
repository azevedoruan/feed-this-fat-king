class_name Hole
extends Sprite2D

@export var position_to_fall: Marker2D

func _on_hole_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("hole faller"):
		body.fall_in_hole(position_to_fall)
