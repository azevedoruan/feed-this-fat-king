class_name HUD
extends CanvasLayer

@onready var heart_bar: HeartBar = $MarginContainer/HeartBar

func setup(health: HealthComponent) -> void:
	heart_bar.setup(health)
