class_name CasteloDoJavali extends Node2D

func _ready() -> void:
	call_deferred("_initialize_level")


func _initialize_level() -> void:
	var grid_areas = ArrayMatrix.new(0, 0)
	var lvl_datas := LevelDTO.new(
		"Fale como o Conselheiro Real",
		"Fale com o Conselheiro Real",
		grid_areas,
		name,
		Vector2i.ZERO,
		Signal()
	)
	Game.register_level(lvl_datas)
