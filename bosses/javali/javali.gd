class_name Javali extends CharacterBody2D

enum State { WALKING, CHARGING, DEAD }

const WORLD_COLLISION_MASK: int = 1
const HORIZONTAL_COLLIDER_ROTATION: float = PI / 2.0
const VERTICAL_COLLIDER_ROTATION: float = 0.0
const QUERY_SHAPE_SHRINK: float = 2.0
const STUCK_TIMEOUT: float = 0.25
const CARDINAL_DIRECTIONS: Array[Vector2] = [
	Vector2.UP,
	Vector2.DOWN,
	Vector2.LEFT,
	Vector2.RIGHT,
]

@export_range(0.0, 1.0, 0.1) var amortize_knockback_force: float = 0.5

@export_group("Movement")
@export var speed: float = 60.0
@export var acceleration: float = 800.0
@export var obstacle_check_distance: float = 40.0
@export var min_direction_change_time: float = 1.5
@export var max_direction_change_time: float = 4.0

@export_group("Charge")
@export var charge_speed: float = 260.0
@export var charge_acceleration: float = 1400.0
@export var charge_duration: float = 1.5
@export var charge_cooldown: float = 3.0
@export var charge_animation_speed_scale: float = 2.0

@export_group("Audios")
@export var roar_assault_audios: Array[AudioStreamMP3]
@export var roar_audios: Array[AudioStreamMP3]
@export var footsteps_pitch_assault: float = 1.5
@export var footsteps_pitch_walk: float = 1.1

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var hitbox: HitboxComponent = $AttackHitbox
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var animation: AnimatedSprite2D = $Animation
@onready var player_detector: Area2D = $PlayerDetectorArea
@onready var hit_fx_shader: ShaderMaterial = material as ShaderMaterial
@onready var roar_sfx: AudioStreamPlayer2D = $RoarSFX
@onready var steps_sfx: AudioStreamPlayer2D = $StepsSFX

var current_state: State = State.WALKING
var current_direction: Vector2 = Vector2.ZERO

var _charge_timer: float = 0.0
var _charge_cooldown_timer: float = 0.0
var _direction_change_timer: float = 0.0
var _stuck_timer: float = 0.0
var _detector_needs_sync: bool = false
var _query_shape: Shape2D


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hurtbox.hit.connect(_on_hit)
	hurtbox.set_end_hit_callback(func():
		hit_fx_shader.set_shader_parameter("enable", false)
	)
	health.died.connect(_on_died)
	hitbox.activate()
	_query_shape = _create_query_shape()
	call_deferred("_initialize_movement")
	
	steps_sfx.play(randf_range(0.0, 0.9))


func _initialize_movement() -> void:
	if current_state != State.DEAD and current_direction == Vector2.ZERO:
		_choose_new_direction(false)


func _physics_process(delta: float) -> void:
	if current_state == State.DEAD:
		return

	if current_direction == Vector2.ZERO:
		_choose_new_direction(false)
		return

	if _charge_cooldown_timer > 0.0:
		_charge_cooldown_timer = maxf(0.0, _charge_cooldown_timer - delta)

	match current_state:
		State.WALKING:
			_process_walking(delta)
		State.CHARGING:
			_process_charging(delta)


func _process_walking(delta: float) -> void:
	if _detector_needs_sync:
		_detector_needs_sync = false
	elif _charge_cooldown_timer <= 0.0 and _is_player_in_front():
		_start_charge()
		_process_charging(delta)
		return

	_direction_change_timer -= delta
	if _direction_change_timer <= 0.0:
		_choose_new_direction(true)
		return

	var prev_pos := global_position
	velocity = velocity.move_toward(current_direction * speed, acceleration * delta)
	move_and_slide()

	if _has_hit_world_obstacle() or _is_blocked_without_progress(prev_pos, speed, delta):
		_choose_new_direction(true)


func _process_charging(delta: float) -> void:
	if _detector_needs_sync:
		_detector_needs_sync = false

	_charge_timer -= delta
	var prev_pos := global_position
	velocity = velocity.move_toward(current_direction * charge_speed, charge_acceleration * delta)
	move_and_slide()

	if _has_hit_world_obstacle() or _is_blocked_without_progress(prev_pos, charge_speed, delta):
		_end_charge()
		_choose_new_direction(true)
		return

	if _charge_timer <= 0.0:
		_end_charge()


func _start_charge() -> void:
	current_state = State.CHARGING
	_charge_timer = charge_duration
	_stuck_timer = 0.0
	animation.speed_scale = charge_animation_speed_scale
	
	roar_sfx.stream = roar_assault_audios.pick_random()
	roar_sfx.play()
	steps_sfx.pitch_scale = footsteps_pitch_assault


func _end_charge() -> void:
	current_state = State.WALKING
	_charge_timer = 0.0
	_charge_cooldown_timer = charge_cooldown
	_stuck_timer = 0.0
	_reset_direction_change_timer()
	animation.speed_scale = 1.0
	
	steps_sfx.pitch_scale = footsteps_pitch_walk


func _reset_direction_change_timer() -> void:
	var min_time := minf(min_direction_change_time, max_direction_change_time)
	var max_time := maxf(min_direction_change_time, max_direction_change_time)
	_direction_change_timer = randf_range(maxf(0.1, min_time), maxf(0.1, max_time))


func _is_player_in_front() -> bool:
	var origin := to_global(collision.position)
	for body in player_detector.get_overlapping_bodies():
		if body is Player:
			var player := body as Player
			if player.health and player.health.is_dead:
				continue
			var to_player := player.global_position - origin
			if to_player.dot(current_direction) <= 0.0:
				continue
			if _has_line_of_sight_to_player(player):
				return true
	return false


func _has_line_of_sight_to_player(player: Player) -> bool:
	var origin := to_global(collision.position)
	var exclusions: Array[RID] = [get_rid(), player.get_rid()]
	var query := PhysicsRayQueryParameters2D.create(
		origin,
		player.global_position,
		WORLD_COLLISION_MASK,
		exclusions
	)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _has_hit_world_obstacle() -> bool:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		if col.get_collider() is Player:
			continue
		if col.get_normal().dot(current_direction) < -0.2:
			return true
	return false


func _is_blocked_without_progress(prev_pos: Vector2, target_speed: float, delta: float) -> bool:
	if velocity.dot(current_direction) < target_speed * 0.5:
		_stuck_timer = 0.0
		return false

	var moved_forward := (global_position - prev_pos).dot(current_direction)
	if moved_forward < target_speed * delta * 0.15:
		_stuck_timer += delta
		if _stuck_timer >= STUCK_TIMEOUT:
			_stuck_timer = 0.0
			return true
	else:
		_stuck_timer = 0.0
	return false


func _choose_new_direction(exclude_current: bool) -> void:
	if randf() < 0.5:
		roar_sfx.stream = roar_audios.pick_random()
		roar_sfx.play()
	
	var candidates: Array[Vector2] = CARDINAL_DIRECTIONS.duplicate()
	if exclude_current and current_direction != Vector2.ZERO:
		candidates.erase(current_direction)
	candidates.shuffle()

	for dir in candidates:
		var check := _check_direction_clearance(dir)
		if check["valid"]:
			_apply_direction(dir, check["shift"])
			return

	var fallback_dir := -current_direction if current_direction != Vector2.ZERO else Vector2.LEFT
	_apply_direction(fallback_dir, Vector2.ZERO)


func _check_direction_clearance(dir: Vector2) -> Dictionary:
	var space_state := get_world_2d().direct_space_state
	var target_rot := _get_collider_rotation(dir)
	var exclusions := _get_world_query_exclusions()

	var is_axis_changing := (
		current_direction != Vector2.ZERO
		and ((current_direction.x != 0.0) != (dir.x != 0.0))
	)

	var max_shift: float = 0.0
	if is_axis_changing and collision.shape is CapsuleShape2D:
		var capsule := collision.shape as CapsuleShape2D
		max_shift = maxf(0.0, (capsule.height * 0.5) - capsule.radius) + 4.0

	var shift_dist: float = 0.0
	while true:
		if _is_capsule_clear_and_movable(space_state, target_rot, dir * shift_dist, dir, exclusions):
			var final_shift := Vector2.ZERO if shift_dist == 0.0 else dir * (shift_dist + QUERY_SHAPE_SHRINK)
			return { "valid": true, "shift": final_shift }
		if shift_dist >= max_shift:
			break
		shift_dist = minf(shift_dist + 8.0, max_shift)

	return { "valid": false, "shift": Vector2.ZERO }


func _is_capsule_clear_and_movable(
	space_state: PhysicsDirectSpaceState2D,
	target_rot: float,
	shift: Vector2,
	dir: Vector2,
	exclusions: Array[RID]
) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _query_shape
	query.collision_mask = WORLD_COLLISION_MASK
	query.exclude = exclusions
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.transform = Transform2D(target_rot, to_global(collision.position) + shift)
	query.motion = Vector2.ZERO

	if not space_state.intersect_shape(query, 1).is_empty():
		return false

	query.motion = dir * obstacle_check_distance
	var result := space_state.cast_motion(query)
	return result.size() == 2 and result[0] >= 1.0


func _get_world_query_exclusions() -> Array[RID]:
	var exclusions: Array[RID] = [get_rid()]
	if is_instance_valid(Game.player):
		exclusions.append(Game.player.get_rid())
	return exclusions


func _create_query_shape() -> Shape2D:
	if collision.shape is CapsuleShape2D:
		var capsule := collision.shape as CapsuleShape2D
		var shrunk := capsule.duplicate() as CapsuleShape2D
		shrunk.radius = maxf(1.0, capsule.radius - QUERY_SHAPE_SHRINK)
		shrunk.height = maxf(shrunk.radius * 2.0, capsule.height - QUERY_SHAPE_SHRINK * 2.0)
		return shrunk
	return collision.shape


func _apply_direction(dir: Vector2, shift: Vector2) -> void:
	if shift != Vector2.ZERO:
		global_position += shift
	current_direction = dir
	velocity = Vector2.ZERO
	_stuck_timer = 0.0
	_reset_direction_change_timer()
	_update_colliders_orientation(dir)
	player_detector.rotation = dir.angle()
	_detector_needs_sync = true
	_play_walk_animation(dir)


func _get_collider_rotation(dir: Vector2) -> float:
	if dir.y != 0.0:
		return VERTICAL_COLLIDER_ROTATION
	return HORIZONTAL_COLLIDER_ROTATION


func _update_colliders_orientation(dir: Vector2) -> void:
	var target_rot := _get_collider_rotation(dir)
	collision.rotation = target_rot
	hurtbox.rotation = target_rot
	hitbox.rotation = target_rot


func _play_walk_animation(dir: Vector2) -> void:
	if dir == Vector2.UP:
		animation.play(&"walk_up")
	elif dir == Vector2.DOWN:
		animation.play(&"walk_down")
	elif dir == Vector2.LEFT:
		animation.play(&"walk_left")
	elif dir == Vector2.RIGHT:
		animation.play(&"walk_right")


func _on_hit(_damage: int, source_position: Vector2, force: float) -> void:
	if current_state == State.DEAD:
		return
	var amortized_force := force - (force * amortize_knockback_force)
	var dir := (global_position - source_position).normalized()
	velocity = dir * amortized_force
	Game.fx_factory.create_hit_fx(global_position, dir)
	hit_fx_shader.set_shader_parameter("enable", true)


func _on_died() -> void:
	Game.fx_factory.create_death_fx(global_position, Vector2.ZERO)
	current_state = State.DEAD
	velocity = Vector2.ZERO
	animation.stop()
	hurtbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitorable", false)
	hitbox.set_deferred("monitoring", false)
	player_detector.set_deferred("monitoring", false)
	collision.set_deferred("disabled", true)
	$StepsParticles.emitting = false
	$StepsParticles2.emitting = false
	var t: Tween = create_tween()
	t.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	t.tween_callback(queue_free)
