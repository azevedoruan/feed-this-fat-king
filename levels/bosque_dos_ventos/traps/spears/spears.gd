class_name Spears
extends Sprite2D

func _on_hit_area_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		var pos_offset := global_position + Vector2(80.0, 80.0)
		area.take_hit(1, pos_offset, 400.0)
