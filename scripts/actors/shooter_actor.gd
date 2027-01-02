class_name ShooterActor
extends ActorBase
## Lanzador (POV principal en Campana, elegible por P1/P2/CPU en Versus).
## Funciones: movimiento agil, salto con coyote/buffer, carga de tiro, tiro con efecto,
## Recall anti-softlock y Ball Hop (rebote aereo en el balon).

signal shot_fired(shot_type: String, power_ratio: float)
signal charge_changed(ratio: float)
signal recall_cooldown_changed(ratio: float)
signal ball_ejected_by_hit
signal ball_collected

@export var shot_params: ShotParams
@export var ball_path: NodePath

var ball: BallActor = null
var active_ball: BallActor:
	get:
		return ball
var has_ball: bool:
	get:
		return ball != null and ball.is_held and ball.holder == self
var is_charging: bool = false
var charge_time: float = 0.0
var action_lock_timer: float = 0.0
var recall_cd_timer: float = 0.0
var ball_hop_cooldown: float = 0.0
var aim_dir: Vector2 = Vector2.RIGHT
var ai_mode: bool = false
var _ai_timer: float = 0.0
var _ai_charge_target: float = 0.35
var _ai_pickup_cooldown: float = 0.0
var _ai_aim_offset_y: float = -20.0
var goal_target_pos: Vector2 = Vector2(1080, 440)
var spawn_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	team = "shooter"
	if shot_params == null:
		shot_params = load("res://resources/default_shot_params.tres") as ShotParams
	super._ready()
	spawn_pos = global_position
	if visual != null:
		visual.role = "shooter"
	if not ball_path.is_empty():
		ball = get_node_or_null(ball_path) as BallActor
	if ball == null:
		call_deferred("_auto_find_ball")

func _auto_find_ball() -> void:
	var found := get_tree().get_first_node_in_group("ball")
	if found is BallActor:
		ball = found as BallActor

func configure_controls(slot: String, allow_mouse: bool = true) -> void:
	input_provider.player_slot = slot
	input_provider.allow_mouse_aim = allow_mouse
	ai_mode = (slot == "cpu")

func _physics_process(delta: float) -> void:
	update_timers(delta)
	action_lock_timer = maxf(0.0, action_lock_timer - delta)
	recall_cd_timer = maxf(0.0, recall_cd_timer - delta)
	ball_hop_cooldown = maxf(0.0, ball_hop_cooldown - delta)
	_ai_pickup_cooldown = maxf(0.0, _ai_pickup_cooldown - delta)
	recall_cooldown_changed.emit(1.0 - clampf(recall_cd_timer / maxf(0.01, shot_params.recall_cooldown), 0.0, 1.0))

	if locked_outcome:
		apply_gravity(delta)
		move_and_slide()
		_sync_visual(delta)
		return

	if stun_timer > 0.0:
		set_state("StunRecover")
		velocity.x = move_toward(velocity.x, 0.0, friction_ground * 0.5 * delta)
		apply_gravity(delta)
		move_and_slide()
		_sync_visual(delta)
		return

	if hurt_timer > 0.0:
		set_state("Hurt")
		apply_gravity(delta)
		move_and_slide()
		_sync_visual(delta)
		return

	if ai_mode:
		_process_ai(delta)
	else:
		_process_player(delta)

	# Ball Hop: apoyo de movilidad si esta en el aire cerca del balon
	if not is_on_floor() and ball != null and ball_hop_cooldown <= 0.0 and velocity.y > -80.0:
		if not ball.is_held and global_position.distance_to(ball.global_position) < 52.0:
			if ball.global_position.y > global_position.y - 4.0:
				velocity.y = shot_params.ball_hop_velocity
				ball_hop_cooldown = 0.45
				ball.apply_bounce_impulse(Vector2(0, 220.0))
				AudioManager.play_sfx("bounce", 0.08)
				GameFeel.spawn_ring(get_parent(), ball.global_position, Color(0.17, 0.90, 0.61), 40.0, 0.2)
				if visual != null:
					visual.trigger_squash(Vector2(0.75, 1.28))

	apply_gravity(delta)
	move_and_slide()

	if is_charging:
		set_state("ChargeShot")
	elif action_lock_timer > 0.0:
		set_state("ShootSave")
	elif not is_on_floor():
		set_state("JumpFall")
	elif absf(velocity.x) > 25.0:
		set_state("Run")
	else:
		set_state("Idle")

	_sync_visual(delta)

func collect_ball() -> void:
	if ball == null:
		return
	ball.attach_to(self)
	ball_collected.emit()

func start_recall() -> bool:
	if ball == null or ball.is_held or recall_cd_timer > 0.0:
		return false
	ball.start_recall(self)
	recall_cd_timer = shot_params.recall_cooldown
	AudioManager.play_sfx("recall")
	GameFeel.spawn_ring(get_parent(), global_position, Color(0.17, 0.90, 0.61), 46.0, 0.22)
	return true

func take_damage(info: DamageInfo) -> void:
	var had_ball: bool = has_ball or (ball != null and not ball.is_held and not ball.is_recalling and global_position.distance_to(ball.global_position) < 64.0 and not ball.was_ejected_by_hit)
	var prev_hp: int = hp
	super.take_damage(info)
	if hp < prev_hp and had_ball and ball != null and info.hit_type != "spike":
		is_charging = false
		charge_time = 0.0
		charge_changed.emit(0.0)
		var eject_dir := info.knockback.normalized()
		if eject_dir.length_squared() < 0.01:
			eject_dir = Vector2(facing, -0.55).normalized()
		else:
			eject_dir = Vector2(signf(eject_dir.x) if absf(eject_dir.x) > 0.1 else facing, -0.55).normalized()
		ball.eject_from_hit(eject_dir, 660.0)
		ball_ejected_by_hit.emit()

func _process_player(delta: float) -> void:
	input_provider.update_mouse_state(self)
	var move_x: float = input_provider.get_move_x()
	var spd_mult: float = 0.62 if is_charging else 1.0
	apply_horizontal(move_x, delta, move_speed * spd_mult)

	if input_provider.is_jump_just_pressed():
		jump_buffer_timer = jump_buffer_time
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		perform_jump()
	if not input_provider.is_jump_pressed() and velocity.y < -140.0:
		velocity.y *= 0.68

	aim_dir = input_provider.get_aim_direction(global_position + Vector2(0, -10), facing)

	# Recall (invocar balon de vuelta - evita softlocks)
	if input_provider.is_secondary_just_pressed() and ball != null and recall_cd_timer <= 0.0:
		start_recall()

	# Recogida automatica al caminar cerca del balon tras proyeccion/disparo suave
	if ball != null and not ball.is_held and not ball.is_recalling and ball._ignore_pickup_timer <= 0.0:
		if ball.hostile_to_team != "shooter" and global_position.distance_to(ball.global_position) < 42.0:
			if ball.was_ejected_by_hit or ball.velocity.length() < 260.0:
				collect_ball()

	# Carga y disparo
	var can_shoot: bool = ball != null and (has_ball or global_position.distance_to(ball.global_position) < 92.0)
	if input_provider.is_action_pressed() and can_shoot:
		if not is_charging:
			is_charging = true
			charge_time = 0.0
			if not ball.is_held:
				collect_ball()
		charge_time = minf(shot_params.max_charge_time, charge_time + delta)
		charge_changed.emit(charge_time / shot_params.max_charge_time)
	elif is_charging:
		var is_curve: bool = input_provider.is_special_pressed()
		_release_shot(is_curve)
	elif input_provider.is_special_just_pressed() and can_shoot:
		charge_time = shot_params.max_charge_time * 0.65
		_release_shot(true)
	else:
		charge_changed.emit(0.0)

func _process_ai(delta: float) -> void:
	_ai_timer += delta
	if ball == null:
		return
	if not ball.is_held:
		is_charging = false
		var dx: float = ball.global_position.x - global_position.x
		# Evitar quedarse pegado contra la pared izquierda tras retroceder por disparos
		if global_position.x < 180.0 and absf(dx) > 65.0:
			apply_horizontal(1.0, delta)
		else:
			apply_horizontal(clampf(dx / 60.0, -1.0, 1.0), delta)
		if absf(dx) > 180.0 and recall_cd_timer <= 0.0 and _ai_timer > 1.8:
			ball.start_recall(self)
			recall_cd_timer = shot_params.recall_cooldown + 0.8
			_ai_timer = 0.0
		if ball.global_position.y < global_position.y - 90.0 and is_on_floor():
			perform_jump()
		var can_pickup: bool = _ai_pickup_cooldown <= 0.0 and ball.hostile_to_team != "shooter"
		if can_pickup and global_position.distance_to(ball.global_position) < 76.0:
			ball.attach_to(self)
			is_charging = true
			charge_time = 0.0
			_ai_charge_target = randf_range(0.24, shot_params.max_charge_time * 0.88)
			_ai_aim_offset_y = randf_range(-60.0, 28.0)
		charge_changed.emit(0.0)
	elif ball.holder == self:
		# Si esta demasiado cerca del borde izquierdo, avanzar al centro para no quedarse atascado
		var move_dir: float = 0.8 if global_position.x < 210.0 else sin(_ai_timer * 2.1) * 0.55
		apply_horizontal(move_dir, delta, move_speed * 0.6)
		if not is_charging:
			is_charging = true
			charge_time = 0.0
			_ai_charge_target = randf_range(0.24, shot_params.max_charge_time * 0.88)
			_ai_aim_offset_y = randf_range(-60.0, 28.0)
		charge_time = minf(shot_params.max_charge_time, charge_time + delta)
		charge_changed.emit(charge_time / shot_params.max_charge_time)
		var target := goal_target_pos + Vector2(0, _ai_aim_offset_y)
		aim_dir = (target - global_position).normalized()
		facing = signf(aim_dir.x) if absf(aim_dir.x) > 0.05 else 1.0
		if charge_time >= _ai_charge_target:
			_release_shot(randf() < 0.35)
	else:
		is_charging = false
		charge_changed.emit(0.0)
		apply_horizontal(0.0, delta)

func _release_shot(curve_shot: bool) -> void:
	is_charging = false
	var ratio: float = clampf(charge_time / maxf(0.01, shot_params.max_charge_time), 0.0, 1.0)
	charge_time = 0.0
	charge_changed.emit(0.0)
	action_lock_timer = 0.22
	_ai_pickup_cooldown = 0.65
	if ball == null:
		return

	var shot_kind: String = "normal"
	if curve_shot:
		shot_kind = "curve"
	elif ratio >= 0.72:
		shot_kind = "charged"

	ball.launch(aim_dir, ratio, shot_kind, "shooter")
	velocity -= aim_dir * (110.0 + ratio * 150.0)
	if visual != null:
		visual.trigger_squash(Vector2(1.26, 0.76))
	GameManager.register_shot()
	shot_fired.emit(shot_kind, ratio)

	match shot_kind:
		"charged":
			AudioManager.play_sfx("shoot_charged", 0.04)
			GameFeel.shake(get_tree(), 7.5, 0.16)
			GameFeel.hitstop(get_tree(), 0.04)
			GameFeel.spawn_ring(get_parent(), ball.global_position, Color(0.95, 0.85, 0.45), 54.0, 0.24)
		"curve":
			AudioManager.play_sfx("shoot_curve", 0.05)
			GameFeel.shake(get_tree(), 4.5, 0.12)
		_:
			AudioManager.play_sfx("shoot", 0.06)
			GameFeel.shake(get_tree(), 3.2, 0.10)

func _sync_visual(_delta: float) -> void:
	if visual == null:
		return
	visual.facing = facing
	visual.move_speed_ratio = clampf(absf(velocity.x) / maxf(1.0, move_speed), 0.0, 1.0)
	visual.charge_ratio = clampf(charge_time / maxf(0.01, shot_params.max_charge_time), 0.0, 1.0) if is_charging else 0.0
	visual.body_tilt = clampf(velocity.x / move_speed, -1.0, 1.0) * 0.14
	visual.aim_angle = aim_dir.angle()
	queue_redraw()

func _draw() -> void:
	# Indicador sutil de direccion de apuntado cuando sostiene o carga el balon
	if locked_outcome or ball == null:
		return
	if (ball.is_held and ball.holder == self) or is_charging:
		var r: float = charge_time / maxf(0.01, shot_params.max_charge_time) if is_charging else 0.25
		var col: Color = Color(0.17, 0.90, 0.61, 0.72) if r < 0.72 else Color(0.95, 0.85, 0.45, 0.92)
		var len_px: float = 42.0 + r * 46.0
		var start := Vector2(0, -10) + aim_dir * 22.0
		var tip := Vector2(0, -10) + aim_dir * (22.0 + len_px)
		draw_line(start, tip, col, 2.5 + r * 1.5, true)
		var perp := Vector2(-aim_dir.y, aim_dir.x)
		draw_colored_polygon(PackedVector2Array([
			tip + aim_dir * 10.0,
			tip - aim_dir * 4.0 + perp * 6.0,
			tip - aim_dir * 4.0 - perp * 6.0,
		]), col)
