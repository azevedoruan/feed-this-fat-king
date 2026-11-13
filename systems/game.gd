## Singleton (definido no autoload, sempre deixar no topo da fila de load).
## Classe responsável por gerenciar os core systems do game.
extends Node

enum { UP, DOWN, LEFT, RIGHT }

var player_datas: PlayerDatas
var player: Player
@onready var hud: HUD = $HUD

func _ready() -> void:
	player_datas = PlayerDatas.new()
	player_datas.initialize()

func register_player(new_player: Player) -> void:
	player = new_player
	hud.setup(player.health)
