class_name MainMenu
extends Control

func _on_btn_start_pressed() -> void:
	Game.playgame()

func _on_btn_exit_pressed() -> void:
	Game.quit_game()
