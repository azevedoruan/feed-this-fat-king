class_name Door extends Node2D

signal opened()

@onready var _exit_area: Area2D = $Exit

func _ready() -> void:
	call_deferred("remove_child", _exit_area)
	$Animation.animation_finished.connect(func():
		call_deferred("add_child", _exit_area)
		opened.emit()
		print("porta abriu")
	)


func open() -> void:
	$Animation.play("opening")


func _on_exit_body_entered(body: Node2D) -> void:
	print("player saiu")
