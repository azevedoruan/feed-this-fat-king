class_name EndScreen
extends Control

@export var input_lock_time: float = 0.6
@export var fade_time: float = 0.5

@onready var prompt: Label = $MainMargin/VBoxContainer/PromptLabel
@onready var fade: ColorRect = $Fade

var _can_exit: bool = false
var _leaving: bool = false


func _ready() -> void:
	prompt.modulate.a = 0.0
	fade.color.a = 1.0

	var fade_tween := create_tween()
	fade_tween.tween_property(fade, "color:a", 0.0, fade_time)

	var lock_tween := create_tween()
	lock_tween.tween_interval(input_lock_time)
	lock_tween.tween_callback(_enable_exit)


func _input(event: InputEvent) -> void:
	if not _can_exit or _leaving:
		return

	var is_any_input: bool = (
		(event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventMouseButton and event.pressed)
		or (event is InputEventJoypadButton and event.pressed)
	)
	if not is_any_input:
		return

	get_viewport().set_input_as_handled()
	_leaving = true

	var out := create_tween()
	out.tween_property(fade, "color:a", 1.0, fade_time)
	out.tween_callback(_go_to_main_menu)


func _enable_exit() -> void:
	_can_exit = true
	var pulse := create_tween().set_loops()
	pulse.tween_property(prompt, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(prompt, "modulate:a", 0.3, 0.7).set_trans(Tween.TRANS_SINE)


func _go_to_main_menu() -> void:
	if Game.main_menu_scene:
		get_tree().change_scene_to_packed(Game.main_menu_scene)
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
