class_name DialogueBox extends Control

@onready var text_dialogue: RichTextLabel = $Panel/ElementsMargin/TextDialogue
@onready var label_npc_name: Label = $LabelNpcName

var _props: NpcDialogueProperties
var _dialogues: PackedStringArray
var _curr_dialogue_txt: int = 0

func start_dialogue(dialogue_props: NpcDialogueProperties) -> void:
	_props = dialogue_props
	
	_dialogues = PackedStringArray(dialogue_props.start_dialogue_context())
	_curr_dialogue_txt = 0
	next_dialogue_text()
	
	InputHandler.interact_pressed.connect(next_dialogue_text)
	label_npc_name.text = _props.npc_name
	print("start dialogue with %s" % _props.npc_name)


func next_dialogue_text() -> void:
	if _dialogues.is_empty():
		finish_dialogue()
		return
	
	text_dialogue.text = _dialogues[_curr_dialogue_txt]
	
	_curr_dialogue_txt += 1
	if _curr_dialogue_txt >= _dialogues.size():
		_curr_dialogue_txt = 0
		_dialogues = PackedStringArray(_props.next_dialogue_context())


func finish_dialogue() -> void:
	print("finish dialogue")
	_dialogues.clear()
	_props = null
	InputHandler.interact_pressed.disconnect(next_dialogue_text)
	Game.finish_npc_dialogue()
