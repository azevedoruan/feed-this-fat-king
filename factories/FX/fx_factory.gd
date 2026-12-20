class_name FXFactory extends Node

@onready var _hit_fx: PackedScene = load("res://FX/hit_fx.tscn")
@onready var _death_fx: PackedScene = load("res://FX/death_fx.tscn")
@onready var _hit_sfx: AudioStreamPlayer = $HitSFX
@onready var _death_sfx: AudioStreamPlayer = $DeathSFX

func _ready() -> void:
	call_deferred("_initialize")


func _initialize() -> void:
	Game.register_fx_factory(self)


func create_hit_fx(_global_pos: Vector2, _global_dir: Vector2, _parent: Node2D = null) -> void:
	var instance: Node2D = _hit_fx.instantiate()
	instance.global_position = _global_pos
	instance.global_rotation = _global_pos.angle_to(_global_dir)
	instance.get_child(0).emitting = true # GPUParticles2D
	
	var t: Tween = create_tween()
	t.tween_callback(instance.queue_free).set_delay(0.5)
	
	_hit_sfx.play()
	
	if _parent:
		_parent.call_deferred("add_child", instance)
		return
	
	call_deferred("add_child", instance)


func create_death_fx(_global_pos: Vector2, _global_dir: Vector2, _parent: Node2D = null) -> void:
	var instance: Node2D = _death_fx.instantiate()
	instance.global_position = _global_pos
	instance.global_rotation = _global_pos.angle_to(_global_dir)
	
	var t: Tween = create_tween()
	t.tween_callback(instance.queue_free).set_delay(1.0)
	
	_death_sfx.play(0.13)
	
	if _parent:
		_parent.call_deferred("add_child", instance)
		return
	
	call_deferred("add_child", instance)
