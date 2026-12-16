class_name Fatking extends Node2D

@onready var animation_sprite: AnimatedSprite2D = $AnimationSprite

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


func _on_idle_timeout() -> void:
	hangry_timer.start(3.0)
	animation_sprite.play("hangry")
