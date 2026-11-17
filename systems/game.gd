## Singleton (definido no autoload, sempre deixar no topo da fila de load).
## Classe responsável por gerenciar os core systems do game.
extends Node

enum { UP, DOWN, LEFT, RIGHT }

@onready var hud: HUD = $HUD
@onready var gameplay_scene: PackedScene = preload("res://levels/bosque_dos_ventos/tiles_test.tscn") as PackedScene
@onready var main_menu_scene: PackedScene = preload("res://scenes/main_menu.tscn") as PackedScene

var player_datas: PlayerDatas
var player: Player
var current_checkpoint: Vector2

func _ready() -> void:
	player_datas = PlayerDatas.new()
	player_datas.initialize()

func register_player(new_player: Player) -> void:
	player = new_player
	current_checkpoint = player.global_position # Posição inicial do player (por enquanto)
	hud.setup(player.health)

func playgame() -> void:
	get_tree().change_scene_to_packed(gameplay_scene)

func back_to_main_manu() -> void:
	get_tree().change_scene_to_packed(main_menu_scene)

func quit_game() -> void:
	get_tree().quit()
