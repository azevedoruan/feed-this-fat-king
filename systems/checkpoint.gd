class_name Checkpoint
extends Area2D

@export var spawn_marker: Marker2D

func _on_body_entered(_body: Node2D) -> void:
	Game.current_checkpoint = spawn_marker.global_position if spawn_marker else global_position
	print("new checkpoint: ", Game.current_checkpoint)
