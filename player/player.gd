## Classe responsável pelo player.[br]
## Nota: recomendável não inserir todo tipo de lógica aqui dentro. Escolha
## sempre utilizar composições, mantendo cada lógica em Nodes/classes separados.
## @tutorial(Godot Compositions) https://www.youtube.com/watch?v=rCu8vQrdDDI
class_name Player extends CharacterBody2D

@export_group("Attack")
@export var attack_cooldown := 0.1

@export_group("Movements")
@export var knockback_decay := 1200.0
@export var dash_speed := 1250.0
@export var dash_cooldown := 1.5

@export_group("SFX")
@export var audios: Dictionary[String, AudioStreamMP3]
@export_enum("steps", "steps_reverb") var curr_steps_sfx: String

enum { IDLE, WALK, ATTACKING, DASH, DYING }

@onready var max_speed: float = Game.player_datas.current_speed
@onready var acceleration: float = Game.player_datas.acceleration
@onready var friction: float = Game.player_datas.friction
@onready var animation: PlayerAnimation = $PlayerSprite
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var collision: CollisionShape2D = $PlayerCollision
@onready var sfx_player: AudioStreamPlayer2D = $SFXPlayer
@onready var steps_particles: GPUParticles2D = $StepsParticles
@onready var dash_particles: GPUParticles2D = $DashParticles
@onready var hit_particles: GPUParticles2D = $HitParticles
@onready var hit_fx_shader: ShaderMaterial = material as ShaderMaterial
@onready var hit_sfx: AudioStreamPlayer = $HitSFX

var current_state: int = IDLE
var can_move := true
var can_attack := true
var can_dash := true
var dash_time_left := 0.0
var dash_direction := Vector2.DOWN
var current_weapon: Weapon
var anim_end_pending: Tween

func fall_in_hole(pos: Node2D = null) -> void:
	if current_state in [DASH]:
		return
	
	var fallpos: Vector2 = pos.global_position if pos else global_position
	global_position = fallpos
	animation.play_falling()
	can_move = false
	velocity = Vector2.ZERO
	health.take_damage(1)
	var tween := create_tween()
	tween.tween_property(animation, "modulate", Color.TRANSPARENT, 0.5)
	tween.tween_callback(func():
		respawn(Game.current_checkpoint)
	).set_delay(0.25)


func respawn(pos: Vector2) -> void:
	print("TODO animação piscando")
	global_position = pos
	animation.modulate = Color.WHITE
	can_move = true


func freeze() -> void:
	can_move = false
	can_attack = false
	can_dash = false
	velocity = Vector2.ZERO
	animation.play_last_direction("idle")
	set_physics_process(false)


func unfreeze() -> void:
	can_move = true
	can_attack = true
	can_dash = true
	set_physics_process(true)


func _ready() -> void:
	call_deferred("_initialize_player")


func _physics_process(delta: float) -> void:
	var input_vector: Vector2 = InputHandler.movement_direction
	match(current_state):
		IDLE:
			_movement_process(input_vector, delta)
			animation.movement_process(input_vector, "idle")
			if sfx_player.playing:
				sfx_player.stop()
			if steps_particles.emitting:
				steps_particles.emitting = false
		WALK:
			_movement_process(input_vector, delta)
			animation.movement_process(input_vector, "walk")
			if not sfx_player.playing:
				sfx_player.stream = audios[curr_steps_sfx]
				sfx_player.play()
			if not steps_particles.emitting:
				steps_particles.emitting = true
		ATTACKING:
			velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
		DASH:
			velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
		DYING:
			velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)
	
	move_and_slide()


func _initialize_player() -> void:
	InputHandler.release_attack.connect(_on_release_attack)
	InputHandler.dash_pressed.connect(_on_dash_pressed)
	hurtbox.hit.connect(_on_hit)
	hurtbox.set_end_hit_callback(func():
		hit_fx_shader.set_shader_parameter("enable", false)
	)
	health.died.connect(_on_died)
	
	dash_particles.emitting = false
	steps_particles.emitting = false
	
	var spade_scene := load("res://weapons/spade_weapon.tscn") as PackedScene
	current_weapon = spade_scene.instantiate()
	current_weapon.hitbox.strike.connect(
		func(_force):
			var knockback_dir := _direction_to_vector(animation.current_direction) * -1.0 # Direção oposta
			velocity = knockback_dir * _force
	)
	call_deferred("add_child", current_weapon)
	
	Game.register_player(self)


func _movement_process(input_vector: Vector2, delta: float) -> void:
	if not can_move:
		return
	
	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
		current_state = WALK
		
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		current_state = IDLE


func _on_release_attack() -> void:
	if current_state in [ATTACKING, DASH, DYING] or not can_attack:
		return
	_attack()


func _attack() -> void:
	current_state = ATTACKING #Precisa da sprite de ataque + configurar colisão para a animação
	can_attack = false
	animation.play_attack()
	current_weapon.attack(animation.current_direction)
	await animation.animation_finished
	current_state = IDLE
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func _on_dash_pressed() -> void:
	if not can_dash or current_state in [ATTACKING, DASH, DYING]:
		return
	_start_dash()


func _direction_to_vector(dir: int) -> Vector2:
	match dir:
		Game.RIGHT: return Vector2.RIGHT
		Game.LEFT: return Vector2.LEFT
		Game.UP: return Vector2.UP
		_: return Vector2.DOWN


func _start_dash() -> void:
	dash_direction = _direction_to_vector(animation.current_direction)
	velocity = dash_direction * dash_speed
	current_state = DASH
	animation.play_dash()
	
	if sfx_player.playing:
		sfx_player.stop()
	sfx_player.stream = audios["dash"]
	sfx_player.play()
	
	dash_particles.emitting = true
	steps_particles.emitting = false
	
	if anim_end_pending:
		anim_end_pending.kill()
	anim_end_pending = create_tween()
	anim_end_pending.tween_await(animation.animation_finished)
	anim_end_pending.tween_callback(_end_dash)


func _end_dash() -> void:
	# Gambiarra para caso o player tenha finalizado o dash já dentro de uma área, ela possa detecta-lo.
	collision.set_deferred("disabled", true)
	collision.set_deferred("disabled", false)
	current_state = IDLE

# For TEST. Remove late...
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_L:
			_on_hit(1, global_position + Vector2.DOWN, 600.0)
			health.take_damage(1)
		elif event.keycode == KEY_O:
			health.heal(1)


func _on_died() -> void:
	if anim_end_pending:
		anim_end_pending.kill()
	
	can_move = false
	can_attack = false
	can_dash = false
	animation.play_dead()
	current_state = DYING
	anim_end_pending = create_tween()
	anim_end_pending.tween_await(animation.animation_finished)
	anim_end_pending.tween_callback(set_physics_process.bind(false))
	anim_end_pending.tween_callback(Game.back_to_main_manu).set_delay(2.0)
	sfx_player.stream = audios["death"]
	sfx_player.play()
	steps_particles.emitting = false


func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	if current_state == DYING:
		return
	
	if current_state == DASH and anim_end_pending:
		velocity = Vector2.ZERO
		anim_end_pending.kill()
		_end_dash()
	
	var dir := (global_position - source_position).normalized()
	velocity = dir * force
	hit_particles.global_rotation = hit_particles.global_position.angle_to(dir)
	hit_particles.emitting = true
	hit_fx_shader.set_shader_parameter("enable", true)
	hit_sfx.pitch_scale = randf_range(1.0, 1.8)
	hit_sfx.play()
