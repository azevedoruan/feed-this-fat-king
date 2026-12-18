class_name EventOpenDoor extends Node

@export var door: Door

func open_door() -> void:
	door.open()
