## Singleton (definido no autoload, sempre deixar no topo da fila de load).
## Classe responsável por gerenciar os core systems do game.
extends Node

const DEFAULT_SHAKE_STRENGTH: float = 15.0
const GAMEPLAY_SCENE: PackedScene = preload("res://levels/bosque_dos_ventos/bosque_dos_ventos.tscn")
const MAIN_MENU_SCENE: PackedScene = preload("res://scenes/main_menu.tscn")
const END_GAME_SCENE: PackedScene = preload("res://scenes/end/end_screen.tscn")

signal camera_shake_requested(strength: float)

enum { UP, DOWN, LEFT, RIGHT }
enum { MAIN_MENU, GAMEPLAY, PAUSE, MENU_SELECT, DIALOGUE, END_GAME }

@onready var hud: HUD = $HUD

var player_datas: PlayerDatas
var player: Player
var current_checkpoint: Vector2
var current_game_state: int = GAMEPLAY
var current_level_name: String
var end_conversation_callback: Callable
var fx_factory: FXFactory

func _ready() -> void:
	player_datas = PlayerDatas.new()
	player_datas.initialize()
	
	InputHandler.select_pressed.connect(toggle_menu_select)


func register_player(new_player: Player) -> void:
	player = new_player
	current_checkpoint = player.global_position # Posição inicial do player (por enquanto)
	hud.setup_player_health(player.health)


func register_level(level_datas: LevelDTO) -> void:
	current_level_name = level_datas.current_level_name
	hud.set_hud_gameplay()
	hud.setup_level_map(level_datas)
	current_game_state = GAMEPLAY


func register_main_menu() -> void:
	hud.set_all_menu_desactivated()
	current_game_state = MAIN_MENU


func register_fx_factory(new_fx_factory: FXFactory) -> void:
	if not fx_factory:
		fx_factory = new_fx_factory


func playgame() -> void:
	get_tree().change_scene_to_packed(GAMEPLAY_SCENE)
	current_game_state = GAMEPLAY


func back_to_main_manu() -> void:
	get_tree().change_scene_to_packed(MAIN_MENU_SCENE)
	current_game_state = MAIN_MENU


func quit_game() -> void:
	get_tree().quit()


func end_game() -> void:
	get_tree().change_scene_to_packed(END_GAME_SCENE)
	hud.set_all_menu_desactivated()
	current_game_state = END_GAME


func toggle_menu_select() -> void:
	if not current_game_state in [GAMEPLAY, MENU_SELECT]:
		return
	
	if current_game_state == MENU_SELECT:
		hud.set_hud_gameplay()
		current_game_state = GAMEPLAY
		return
	
	hud.set_hud_menu_select()
	current_game_state = MENU_SELECT


## Ativa o camera shake na câmera ativa a partir de qualquer parte do código.[br]
## [param strength] define a força do shake em pixels (ex: 5.0 = fraco, 15.0 = médio, 35.0 = forte).
func shake_camera(strength: float = DEFAULT_SHAKE_STRENGTH) -> void:
	camera_shake_requested.emit(strength)


func start_npc_dialogue(dialogue_props: NpcDialogueProperties, _end_conversation_callback: Callable) -> void:
	if current_game_state != GAMEPLAY:
		print("Game State is not in GAMEPLAY")
		return
	
	end_conversation_callback = _end_conversation_callback
	hud.start_npc_dialogue(dialogue_props)
	player.freeze()
	current_game_state = DIALOGUE


func finish_npc_dialogue() -> void:
	if current_game_state != DIALOGUE:
		print("Game State is not in DIALOGUE")
		return
	
	hud.finish_npc_dialogue()
	player.unfreeze()
	current_game_state = GAMEPLAY
	if end_conversation_callback.is_valid():
		end_conversation_callback.call()
		end_conversation_callback = Callable()


func show_interaction_marker(_show: bool) -> void:
	hud.show_interaction_marker(_show)
