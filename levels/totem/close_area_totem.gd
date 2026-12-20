class_name CloseAreaTotem extends Node2D

func _ready() -> void:
	Game.shake_camera(5.0)


func erase() -> void:
	Game.shake_camera(5.0)
	queue_free()
