class_name MainMenu
extends Control

func _ready() -> void:
	call_deferred("_initialize_menu")

func _initialize_menu() -> void:
	Game.register_main_menu()

func _on_btn_start_pressed() -> void:
	Game.playgame()

func _on_btn_exit_pressed() -> void:
	Game.quit_game()
