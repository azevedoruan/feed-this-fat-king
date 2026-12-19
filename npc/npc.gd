class_name Npc extends Node2D

signal conversation_end()

@export var dialogue_porperties: NpcDialogueProperties

var _is_player_closing: bool = false
var _is_dialogue_started: bool = false
var _is_first_conversation: bool = true

func _ready() -> void:
	call_deferred("_initialize")


func _initialize() -> void:
	InputHandler.interact_pressed.connect(_on_interact_is_pressed)


func _on_interact_is_pressed() -> void:
	if _is_player_closing and not _is_dialogue_started:
		_is_dialogue_started = true
		Game.start_npc_dialogue(dialogue_porperties, _on_conversation_end)
		$Aniamtion.play("talking")
		$AudioStreamPlayer2D.play()


func _on_area_detect_body_entered(_body: Node2D) -> void:
	Game.show_interaction_marker(true)
	_is_player_closing = true


func _on_area_detect_body_exited(_body: Node2D) -> void:
	Game.show_interaction_marker(false)
	_is_player_closing = false
	_is_dialogue_started = false
	$Aniamtion.play("idle")


func _on_conversation_end() -> void:
	if _is_first_conversation:
		_is_first_conversation = false
		conversation_end.emit()
