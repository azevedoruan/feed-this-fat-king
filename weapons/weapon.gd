class_name Weapon extends Node2D

const RIGHT_DEG: float = 270.0
const LEFT_DEG: float = 90.0
const UP_DEG: float = 180.0
const DOWN_DEG: float = 0.0

@export var sprites: AnimatedSprite2D
@export var pivot: Node2D
@export var hitbox: HitboxComponent

@onready var slice_sfx: AudioStreamPlayer = $SliceSFX

func _ready() -> void:
	sprites.animation_finished.connect(_disable)
	_disable()


func attack(direction: int) -> void:
	_activate()
	_play_slice_sfx()
	match(direction):
		Game.RIGHT:
			sprites.play("attacking")
			pivot.set_rotation(deg_to_rad(RIGHT_DEG))
		Game.LEFT:
			sprites.play("attacking")
			pivot.set_rotation(deg_to_rad(LEFT_DEG))
		Game.UP:
			sprites.play("attacking")
			pivot.set_rotation(deg_to_rad(UP_DEG))
		Game.DOWN:
			sprites.play("attacking")
			pivot.set_rotation(deg_to_rad(DOWN_DEG))


func _activate() -> void:
	sprites.visible = true
	pivot.call_deferred("add_child", hitbox)


func _disable() -> void:
	sprites.stop()
	sprites.visible = false
	pivot.call_deferred("remove_child", hitbox)


func _play_slice_sfx() -> void:
	slice_sfx.pitch_scale = randf_range(0.9, 1.1)
	slice_sfx.play()
	
