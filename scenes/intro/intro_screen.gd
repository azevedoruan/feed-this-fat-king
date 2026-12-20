class_name IntroScreen
extends Control

@export var fade_in_time: float = 0.8
@export var hold_time: float = 1.8
@export var fade_out_time: float = 0.6
@export var skip_lock_time: float = 0.25
@export var intro_sfx: AudioStream

@onready var utfpr_slide: Control = $UtfprSlide
@onready var skip_hint: Label = $SkipHint
@onready var sfx_player: AudioStreamPlayer = $SfxPlayer

var _slide_elapsed: float = 0.0
var _is_exiting: bool = false
var _leaving_scene: bool = false
var _active_tween: Tween


func _ready() -> void:
	Game.register_main_menu()

	utfpr_slide.visible = true
	utfpr_slide.modulate.a = 0.0

	skip_hint.modulate.a = 0.0
	var hint_tween := create_tween()
	hint_tween.tween_property(skip_hint, "modulate:a", 0.65, 0.8)

	if intro_sfx:
		sfx_player.stream = intro_sfx
		sfx_player.play()

	_active_tween = create_tween()
	_active_tween.tween_property(utfpr_slide, "modulate:a", 1.0, fade_in_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_active_tween.tween_interval(hold_time)
	_active_tween.tween_property(utfpr_slide, "modulate:a", 0.0, fade_out_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_active_tween.tween_callback(_go_to_main_menu)


func _process(delta: float) -> void:
	_slide_elapsed += delta


func _input(event: InputEvent) -> void:
	if _leaving_scene or _is_exiting:
		return
	if _slide_elapsed < skip_lock_time:
		return

	var is_skip_input: bool = (
		(event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		or (event is InputEventJoypadButton and event.pressed)
	)
	if not is_skip_input:
		return

	get_viewport().set_input_as_handled()
	_skip_intro()


func _skip_intro() -> void:
	if _is_exiting or _leaving_scene:
		return
	_is_exiting = true
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()

	_active_tween = create_tween()
	_active_tween.tween_property(utfpr_slide, "modulate:a", 0.0, 0.2)
	_active_tween.tween_callback(_go_to_main_menu)


func _go_to_main_menu() -> void:
	if _leaving_scene:
		return
	_leaving_scene = true
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()
	get_tree().change_scene_to_packed(Game.main_menu_scene)
