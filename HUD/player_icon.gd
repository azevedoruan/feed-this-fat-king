class_name PlayerIcon
extends TextureRect

func _ready() -> void:
	var tween: Tween = create_tween().set_loops()
	tween.tween_property(self, "visible", false, 0.25)
	tween.tween_property(self, "visible", true, 0.25)
