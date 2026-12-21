class_name Door extends Node2D

signal opened()

@onready var _exit_area: Area2D = $Exit

func _ready() -> void:
	call_deferred("remove_child", _exit_area)
	$Animation.animation_finished.connect(func():
		call_deferred("add_child", _exit_area)
		opened.emit()
	)


func open() -> void:
	$Animation.play("opening")
	$DoorSFX.play()


func _on_exit_body_entered(_body: Node2D) -> void:
	get_tree().change_scene_to_file("res://levels/area_do_javali/area_do_javali.tscn")
