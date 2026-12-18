class_name NpcDialogueProperties extends Resource

@export var npc_name: String

## Lista de contextos.
## Cada contexto possui uma sequência de diálagos.
@export var dialogues: Array[PackedStringArray]

## Contexto atual do diálago.
var curr_ctxt: int = 0

func start_dialogue_context() -> PackedStringArray:
	curr_ctxt += 1
	return dialogues[curr_ctxt - 1]


func next_dialogue_context() -> PackedStringArray:
	if curr_ctxt < dialogues.size():
		var dialogue_temp := dialogues[curr_ctxt]
		curr_ctxt += 1
		return dialogue_temp
	
	curr_ctxt -= 1 # volta para o último contexto
	return PackedStringArray([])
