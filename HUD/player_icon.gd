class_name PlayerIcon
extends TextureRect

var _tween: Tween


func set_blink_on() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_loops()
	_tween.tween_property(self, "visible", false, 0.25)
	_tween.tween_property(self, "visible", true, 0.25)


func set_blink_off() -> void:
	if _tween:
		_tween.kill()
