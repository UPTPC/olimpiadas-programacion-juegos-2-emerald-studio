class_name GoalieActor
extends ActorBase
## Portero (elegible por P1/P2/CPU en Versus, y clase base de BossGoalie).
## Funciones: atajada con arco protector, bloqueo/escudo con energia, despeje y contraataque.

signal saved_ball(is_counter: bool)
signal shield_changed(current: float, maximum: float)

@export var max_shield_energy: float = 100.0
@export var shield_drain_rate: float = 38.0
@export var shield_regen_rate: float = 24.0
@export var guard_zone_left: float = 820.0
@export var guard_zone_right: float = 1170.0
@export var ai_reaction_speed: float = 1.0
@export var ai_counter_chance: float = 0.45

var ball: BallActor = null
var shooter_ref: Node2D = null
var shield_energy: float = 100.0
var shield_active: bool = false
var save_window_timer: float = 0.0
var save_cooldown_timer: float = 0.0
var dash_timer: float = 0.0
var ai_mode: bool = false
var spawn_pos: Vector2 = Vector2.ZERO
var _ai_dash_cd: float = 0.0

func _ready() -> void:
	team = "goalie"
	facing = -1.0
	super._ready()
	spawn_pos = global_position
	shield_energy = max_shield_energy
	if visual != null:
		visual.role = "goalie"
		visual.cloak_color = Color(0.24, 0.14, 0.34, 1.0)
		visual.accent_color = Color(0.95, 0.72, 0.34, 1.0)
	call_deferred("_auto_find_refs")

func _auto_find_refs() -> void:
	if ball == null:
		var b := get_tree().get_first_node_in_group("ball")
		if b is BallActor:
			ball = b as BallActor
	if shooter_ref == null:
		var s := get_tree().get_first_node_in_group("shooter")
		if s is Node2D:
			shooter_ref = s as Node2D

func configure_controls(slot: String) -> void:
	input_provider.player_slot = slot
	input_provider.allow_mouse_aim = false
	ai_mode = (slot == "cpu")

func _physics_process(delta: float) -> void:
	update_timers(delta)
	save_window_timer = maxf(0.0, save_window_timer - delta)
	save_cooldown_timer = maxf(0.0, save_cooldown_timer - delta)
	dash_timer = maxf(0.0, dash_timer - delta)
	_ai_dash_cd = maxf(0.0, _ai_dash_cd - delta)

	if locked_outcome:
		apply_gravity(delta)
		move_and_slide()
		_sync_visual()
		return

	if stun_timer > 0.0:
		shield_active = false
		set_state("StunRecover")
		velocity.x = move_toward(velocity.x, 0.0, friction_ground * 0.45 * delta)
		apply_gravity(delta)
		move_and_slide()
		_sync_visual()
		return

	if hurt_timer > 0.0:
		shield_active = false
		set_state("Hurt")
		apply_gravity(delta)
		move_and_slide()
		_sync_visual()
		return

	if ai_mode:
		_process_ai(delta)
	else:
		_process_player(delta)

	# Regeneracion/drenaje de escudo
	if shield_active:
		shield_energy = maxf(0.0, shield_energy - shield_drain_rate * delta)
		if shield_energy <= 0.5:
			shield_active = false
			stun_timer = 1.15
			AudioManager.play_sfx("shield_break")
			GameFeel.spawn_burst(get_parent(), global_position, Color(0.95, 0.72, 0.34), 16, 260.0, 4.0)
	else:
		shield_energy = minf(max_shield_energy, shield_energy + shield_regen_rate * delta)
	shield_changed.emit(shield_energy, max_shield_energy)

	_check_ball_interception()

	apply_gravity(delta)
	move_and_slide()

	if save_window_timer > 0.0:
		set_state("ShootSave")
	elif shield_active:
		set_state("ChargeShot")
	elif not is_on_floor():
		set_state("JumpFall")
	elif absf(velocity.x) > 25.0:
		set_state("Run")
	else:
		set_state("Idle")

	_sync_visual()

func _process_player(delta: float) -> void:
	var move_x: float = input_provider.get_move_x()
	if dash_timer <= 0.0:
		apply_horizontal(move_x, delta, move_speed * (0.55 if shield_active else 1.0))

	if input_provider.is_jump_just_pressed():
		jump_buffer_timer = jump_buffer_time
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		perform_jump()
	if not input_provider.is_jump_pressed() and velocity.y < -140.0:
		velocity.y *= 0.68

	# Escudo frontal
	shield_active = input_provider.is_secondary_pressed() and shield_energy > 8.0 and save_window_timer <= 0.0

	# Atajada / despeje
	if input_provider.is_action_just_pressed() and save_cooldown_timer <= 0.0:
		trigger_save(false)
	# Despeje potente / contraataque o dash de reflejo
	if input_provider.is_special_just_pressed() and save_cooldown_timer <= 0.0:
		trigger_save(true)
		var dir_x: float = move_x if absf(move_x) > 0.1 else facing
		velocity.x = dir_x * (move_speed * 1.65)
		dash_timer = 0.18

func _process_ai(delta: float) -> void:
	if ball == null:
		return
	var target_x: float = clampf(ball.global_position.x + ball.velocity.x * 0.14, guard_zone_left, guard_zone_right)
	var dx: float = target_x - global_position.x
	if absf(dx) > 16.0 and dash_timer <= 0.0:
		apply_horizontal(clampf(dx / 55.0, -1.0, 1.0), delta, move_speed * ai_reaction_speed)
	elif dash_timer <= 0.0:
		apply_horizontal(0.0, delta)

	if shooter_ref != null and is_instance_valid(shooter_ref):
		facing = signf(shooter_ref.global_position.x - global_position.x)
		if absf(facing) < 0.1:
			facing = -1.0

	# Salto reactivo si el balon viene alto
	var dist: float = global_position.distance_to(ball.global_position)
	if dist < 240.0 and ball.global_position.y < global_position.y - 55.0 and is_on_floor():
		perform_jump()

	# Activar atajada o contraataque cuando se acerca el balon
	if dist < 96.0 and not ball.is_held and ball.hostile_to_team == "goalie" and save_cooldown_timer <= 0.0:
		var do_counter: bool = randf() < ai_counter_chance
		trigger_save(do_counter)
		if do_counter and _ai_dash_cd <= 0.0:
			velocity.x = signf(ball.global_position.x - global_position.x) * move_speed * 1.25
			dash_timer = 0.14
			_ai_dash_cd = 1.6

func trigger_save(is_counter: bool) -> void:
	save_window_timer = 0.24 if is_counter else 0.20
	save_cooldown_timer = 0.42
	if visual != null:
		visual.trigger_squash(Vector2(1.24, 0.78))
	AudioManager.play_sfx("counter" if is_counter else "shield", 0.06, -4.0)

func _check_ball_interception() -> void:
	if ball == null or ball.is_held or ball.is_recalling:
		return
	if ball.owner_team == "goalie" and ball.shot_type == "counter":
		return
	var dist: float = global_position.distance_to(ball.global_position)
	var reach: float = 68.0 if save_window_timer > 0.0 else (56.0 if shield_active else 0.0)
	if reach <= 0.0 or dist > reach:
		return

	var to_shooter: Vector2 = Vector2(facing, -0.22).normalized()
	if shooter_ref != null and is_instance_valid(shooter_ref):
		to_shooter = (shooter_ref.global_position + Vector2(0, -10) - ball.global_position).normalized()

	if save_window_timer > 0.0:
		var is_counter: bool = ball.shot_type in ["normal", "curve"] or ai_mode
		if ball.shot_type == "charged" and not is_counter:
			# Tiro cargado fuerte empuja al portero al bloquearlo
			velocity.x = -facing * 240.0
		ball.deflect_as_counter(to_shooter, 1.08 if is_counter else 0.78)
		save_window_timer = 0.0
		GameManager.register_save()
		if is_counter:
			GameManager.register_counter()
			GameFeel.hitstop(get_tree(), 0.065)
			GameFeel.shake(get_tree(), 8.5, 0.18)
			GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -40), "¡CONTRA!", Color(0.95, 0.35, 0.45), 18)
			AudioManager.play_sfx("counter")
		else:
			GameFeel.hitstop(get_tree(), 0.04)
			GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -38), "ATAJADA", Color(0.95, 0.85, 0.45), 16)
			AudioManager.play_sfx("save")
		saved_ball.emit(is_counter)
	elif shield_active:
		if ball.shot_type == "charged":
			shield_energy = maxf(0.0, shield_energy - 52.0)
			if shield_energy <= 1.0:
				shield_active = false
				stun_timer = 1.25
				AudioManager.play_sfx("shield_break")
				GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -40), "¡ROTO!", Color(1.0, 0.42, 0.48), 18)
				return
		else:
			shield_energy = maxf(0.0, shield_energy - 18.0)
		var deflect_dir: Vector2 = (to_shooter + Vector2(0, -0.35)).normalized()
		ball.apply_bounce_impulse(deflect_dir * 520.0)
		GameManager.register_save()
		AudioManager.play_sfx("shield")
		GameFeel.spawn_ring(get_parent(), ball.global_position, Color(0.95, 0.78, 0.36), 44.0, 0.2)
		saved_ball.emit(false)

func _sync_visual() -> void:
	if visual == null:
		return
	visual.facing = facing
	visual.move_speed_ratio = clampf(absf(velocity.x) / maxf(1.0, move_speed), 0.0, 1.0)
	visual.shield_active = shield_active
	visual.body_tilt = clampf(velocity.x / move_speed, -1.0, 1.0) * 0.14
