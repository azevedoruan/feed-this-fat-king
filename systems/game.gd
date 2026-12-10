## Singleton (definido no autoload, sempre deixar no topo da fila de load).
## Classe responsável por gerenciar os core systems do game.
extends Node

enum { UP, DOWN, LEFT, RIGHT }

const DEFAULT_SHAKE_STRENGTH: float = 15.0

signal camera_shake_requested(strength: float)

var player_datas: PlayerDatas
var player: Player

func _ready() -> void:
	player_datas = PlayerDatas.new()
	player_datas.initialize()


## Ativa o camera shake na câmera ativa a partir de qualquer parte do código.[br]
## [param strength] define a força do shake em pixels (ex: 5.0 = fraco, 15.0 = médio, 35.0 = forte).
func shake_camera(strength: float = DEFAULT_SHAKE_STRENGTH) -> void:
	camera_shake_requested.emit(strength)
