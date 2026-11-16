## Singleton (definido no autoload, sempre deixar no topo da fila de load).
## Classe responsável por gerenciar os core systems do game.
extends Node

enum { UP, DOWN, LEFT, RIGHT }

@onready var hud: HUD = $HUD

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
