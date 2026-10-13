## Singleton (definido no autoload, sempre deixar no topo da fila de load).
## Classe responsável por gerenciar os core systems do game.
extends Node

enum { UP, DOWN, LEFT, RIGHT }

var player_datas: PlayerDatas
var player: Player

func _ready() -> void:
	player_datas = PlayerDatas.new()
	player_datas.initialize()
