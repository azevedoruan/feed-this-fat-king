class_name MainMenu
extends Control

@export_group("Audio")
@export var hover_sfx: AudioStream
@export var click_sfx: AudioStream
@export var back_sfx: AudioStream
@export var menu_music: AudioStream

@onready var btn_start: Button = $MainMargin/VBoxContainer/MenuButtons/BtnStart
@onready var btn_options: Button = $MainMargin/VBoxContainer/MenuButtons/BtnOptions
@onready var btn_controls: Button = $MainMargin/VBoxContainer/MenuButtons/BtnControls
@onready var btn_credits: Button = $MainMargin/VBoxContainer/MenuButtons/BtnCredits
@onready var btn_exit: Button = $MainMargin/VBoxContainer/MenuButtons/BtnExit

@onready var sub_menu_overlay: ColorRect = $SubMenuOverlay
@onready var options_panel: PanelContainer = $SubMenuOverlay/CenterContainer/OptionsPanel
@onready var controls_panel: PanelContainer = $SubMenuOverlay/CenterContainer/ControlsPanel
@onready var credits_panel: PanelContainer = $SubMenuOverlay/CenterContainer/CreditsPanel

@onready var master_slider: HSlider = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/AudioGrid/MasterSlider
@onready var master_value: Label = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/AudioGrid/MasterValue
@onready var music_slider: HSlider = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/AudioGrid/MusicSlider
@onready var music_value: Label = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/AudioGrid/MusicValue
@onready var sfx_slider: HSlider = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/AudioGrid/SfxSlider
@onready var sfx_value: Label = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/AudioGrid/SfxValue
@onready var btn_options_back: Button = $SubMenuOverlay/CenterContainer/OptionsPanel/VBoxContainer/BtnOptionsBack
@onready var btn_controls_back: Button = $SubMenuOverlay/CenterContainer/ControlsPanel/VBoxContainer/BtnControlsBack
@onready var btn_credits_back: Button = $SubMenuOverlay/CenterContainer/CreditsPanel/VBoxContainer/BtnCreditsBack

@onready var ui_sfx_player: AudioStreamPlayer = $UISfxPlayer
@onready var music_player: AudioStreamPlayer = $MusicPlayer

var _main_buttons: Array[Button] = []
var _last_menu_button: Button
var _ui_ready: bool = false


func _ready() -> void:
	Game.register_main_menu()
	_main_buttons = [btn_start, btn_options, btn_controls, btn_credits, btn_exit]
	_setup_fallback_sfx()
	_setup_music()
	_setup_focus_navigation()
	_connect_signals()
	_sync_options_from_system()

	sub_menu_overlay.visible = false
	options_panel.visible = false
	controls_panel.visible = false
	credits_panel.visible = false

	_last_menu_button = btn_start
	btn_start.grab_focus()
	_ui_ready = true


func _unhandled_input(event: InputEvent) -> void:
	if sub_menu_overlay.visible and event.is_action_pressed("ui_cancel"):
		_play_back_sfx()
		_close_submenus()
		get_viewport().set_input_as_handled()


func _setup_fallback_sfx() -> void:
	if not hover_sfx:
		hover_sfx = _make_tone(440.0, 0.045, 0.16)
	if not click_sfx:
		click_sfx = _make_tone(587.33, 0.08, 0.22)
	if not back_sfx:
		back_sfx = _make_tone(329.63, 0.08, 0.20)


func _setup_music() -> void:
	if menu_music:
		music_player.stream = menu_music
		music_player.play()


func _setup_focus_navigation() -> void:
	for i in range(_main_buttons.size()):
		var prev_btn := _main_buttons[(i - 1 + _main_buttons.size()) % _main_buttons.size()]
		var next_btn := _main_buttons[(i + 1) % _main_buttons.size()]
		_main_buttons[i].focus_neighbor_top = prev_btn.get_path()
		_main_buttons[i].focus_neighbor_bottom = next_btn.get_path()


func _connect_signals() -> void:
	var all_buttons: Array[Button] = [
		btn_start,
		btn_options,
		btn_controls,
		btn_credits,
		btn_exit,
		btn_options_back,
		btn_controls_back,
		btn_credits_back,
	]
	for btn in all_buttons:
		btn.mouse_entered.connect(_play_hover_sfx)
		btn.focus_entered.connect(_play_hover_sfx)

	btn_start.pressed.connect(_on_btn_start_pressed)
	btn_options.pressed.connect(_on_btn_options_pressed)
	btn_controls.pressed.connect(_on_btn_controls_pressed)
	btn_credits.pressed.connect(_on_btn_credits_pressed)
	btn_exit.pressed.connect(_on_btn_exit_pressed)
	btn_options_back.pressed.connect(_on_btn_back_pressed)
	btn_controls_back.pressed.connect(_on_btn_back_pressed)
	btn_credits_back.pressed.connect(_on_btn_back_pressed)

	master_slider.value_changed.connect(_on_master_volume_changed)
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)


func _sync_options_from_system() -> void:
	_sync_slider_from_bus(master_slider, master_value, &"Master")
	_sync_slider_from_bus(music_slider, music_value, &"Songs")
	_sync_slider_from_bus(sfx_slider, sfx_value, &"sfx")


func _sync_slider_from_bus(slider: HSlider, label: Label, bus_name: StringName) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	var linear_val: float = 1.0
	if idx >= 0:
		if AudioServer.is_bus_mute(idx):
			linear_val = 0.0
		else:
			linear_val = clampf(db_to_linear(AudioServer.get_bus_volume_db(idx)), 0.0, 1.0)
	slider.set_value_no_signal(linear_val)
	label.text = "%d%%" % roundi(linear_val * 100.0)


func _apply_bus_volume(bus_name: StringName, linear_val: float, label: Label) -> void:
	var clamped := clampf(linear_val, 0.0, 1.0)
	label.text = "%d%%" % roundi(clamped * 100.0)
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	if clamped <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped))


func _set_main_buttons_enabled(enabled: bool) -> void:
	for btn in _main_buttons:
		btn.disabled = not enabled
		btn.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func _open_options() -> void:
	_last_menu_button = btn_options
	_sync_options_from_system()
	_set_main_buttons_enabled(false)
	sub_menu_overlay.visible = true
	controls_panel.visible = false
	credits_panel.visible = false
	options_panel.visible = true
	master_slider.grab_focus()


func _open_controls() -> void:
	_last_menu_button = btn_controls
	_set_main_buttons_enabled(false)
	sub_menu_overlay.visible = true
	options_panel.visible = false
	credits_panel.visible = false
	controls_panel.visible = true
	btn_controls_back.grab_focus()


func _open_credits() -> void:
	_last_menu_button = btn_credits
	_set_main_buttons_enabled(false)
	sub_menu_overlay.visible = true
	options_panel.visible = false
	controls_panel.visible = false
	credits_panel.visible = true
	btn_credits_back.grab_focus()


func _close_submenus() -> void:
	sub_menu_overlay.visible = false
	options_panel.visible = false
	controls_panel.visible = false
	credits_panel.visible = false
	_set_main_buttons_enabled(true)
	if is_instance_valid(_last_menu_button):
		_last_menu_button.grab_focus()
	else:
		btn_start.grab_focus()


func _on_btn_start_pressed() -> void:
	_play_click_sfx()
	Game.playgame()


func _on_btn_options_pressed() -> void:
	_play_click_sfx()
	_open_options()


func _on_btn_controls_pressed() -> void:
	_play_click_sfx()
	_open_controls()


func _on_btn_credits_pressed() -> void:
	_play_click_sfx()
	_open_credits()


func _on_btn_exit_pressed() -> void:
	_play_click_sfx()
	Game.quit_game()


func _on_btn_back_pressed() -> void:
	_play_back_sfx()
	_close_submenus()


func _on_master_volume_changed(value: float) -> void:
	_apply_bus_volume(&"Master", value, master_value)


func _on_music_volume_changed(value: float) -> void:
	_apply_bus_volume(&"Songs", value, music_value)


func _on_sfx_volume_changed(value: float) -> void:
	_apply_bus_volume(&"sfx", value, sfx_value)
	if _ui_ready:
		_play_hover_sfx()


func _play_hover_sfx() -> void:
	if not _ui_ready:
		return
	_play_sfx(hover_sfx)


func _play_click_sfx() -> void:
	_play_sfx(click_sfx)


func _play_back_sfx() -> void:
	_play_sfx(back_sfx)


func _play_sfx(stream: AudioStream) -> void:
	if not stream:
		return
	ui_sfx_player.stream = stream
	ui_sfx_player.play()


func _make_tone(freq_hz: float, duration: float, volume: float) -> AudioStreamWAV:
	var mix_rate: int = 22050
	var sample_count: int = maxi(1, int(mix_rate * duration))
	var data := PackedByteArray()
	data.resize(sample_count * 2)

	var attack_samples: int = maxi(1, int(sample_count * 0.12))
	var release_samples: int = maxi(1, int(sample_count * 0.35))

	for i in range(sample_count):
		var env: float = 1.0
		if i < attack_samples:
			env = float(i) / float(attack_samples)
		elif i > sample_count - release_samples:
			env = float(sample_count - i) / float(release_samples)
		var sample_val: float = sin(TAU * freq_hz * float(i) / float(mix_rate)) * volume * env
		var pcm: int = clampi(int(sample_val * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, pcm)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.data = data
	return wav
