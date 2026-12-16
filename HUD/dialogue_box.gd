class_name DialogueBox extends Control

var _curr_dialogue_txt: int = 0
var _end_dialogue_txt: int = 5

func start_dialogue() -> void:
	print("start dialogue")
	_curr_dialogue_txt = 0
	InputHandler.interact_pressed.connect(next_dialogue_text)


func next_dialogue_text() -> void:
	_curr_dialogue_txt += 1
	print("current dialogue is ", _curr_dialogue_txt)
	
	if _curr_dialogue_txt >= _end_dialogue_txt:
		finish_dialogue()


func finish_dialogue() -> void:
	print("finish dialogue")
	InputHandler.interact_pressed.disconnect(next_dialogue_text)
	Game.finish_npc_dialogue()
