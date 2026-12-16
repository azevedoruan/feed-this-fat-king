class_name Fatking extends Node2D

@export var sounds_effects: Dictionary[String, AudioStreamMP3]

@onready var animation_sprite: AnimatedSprite2D = $AnimationSprite
@onready var sfx: AudioStreamPlayer2D = $SFX

var hangry_timer: Timer
var idle_timer: Timer

func _ready() -> void:
	hangry_timer = Timer.new()
	idle_timer = Timer.new()
	
	hangry_timer.one_shot = true
	idle_timer.one_shot = true
	
	hangry_timer.timeout.connect(_on_hangry_timeout)
	idle_timer.timeout.connect(_on_idle_timeout)
	call_deferred("_initialize_fatking")


func _initialize_fatking() -> void:
	add_child(hangry_timer)
	add_child(idle_timer)
	_on_hangry_timeout()


func _on_hangry_timeout() -> void:
	idle_timer.start(10.0)
	animation_sprite.play("idle")
	sfx.stream = sounds_effects["idle"]
	sfx.pitch_scale = 1.0
	sfx.play()


func _on_idle_timeout() -> void:
	hangry_timer.start(3.0)
	Game.shake_camera()
	animation_sprite.play("hangry")
	sfx.stream = sounds_effects["hangry"]
	sfx.pitch_scale = 0.8
	sfx.play()
