class_name BossGoalie
extends GoalieActor
## Jefe Final de Campana adaptado de GoalieActor con 3 fases y variantes por mundo.

signal boss_phase_changed(phase: int, boss_name: String)

@export var boss_data: BossData

var current_phase: int = 1
var arena_active: bool = false
var _shield_cycle_timer: float = 0.0
var _slam_timer: float = 0.0
var _slam_dropping: bool = false
var _boss_shield_up: bool = false

func _ready() -> void:
	if boss_data == null:
		boss_data = load("res://resources/bosses/boss_citadel.tres") as BossData
	max_hp = boss_data.max_hp
	jump_velocity = boss_data.jump_velocity
	move_speed = boss_data.move_speed_p1
	ai_counter_chance = boss_data.counter_chance_p1
	ai_mode = true
	super._ready()
	if visual != null:
		visual.role = "boss"
		visual.accent_color = boss_data.accent_color
		visual.cloak_color = Color(0.14, 0.09, 0.18, 1.0)
		visual.phase_level = 1

func activate_boss(shooter: Node2D, ball_node: BallActor) -> void:
	arena_active = true
	shooter_ref = shooter
	ball = ball_node
	boss_phase_changed.emit(current_phase, boss_data.display_name)
	AudioManager.play_sfx("boss_phase")
	GameFeel.spawn_ring(get_parent(), global_position, boss_data.accent_color, 110.0, 0.45)

func _physics_process(delta: float) -> void:
	if not arena_active or locked_outcome:
		apply_gravity(delta)
		move_and_slide()
		_sync_visual()
		return

	_update_phase_logic(delta)

	if _slam_dropping:
		velocity.x = 0.0
		velocity.y = 880.0
		move_and_slide()
		if is_on_floor():
			_slam_dropping = false
			GameFeel.shake(get_tree(), 14.0, 0.28)
			GameFeel.spawn_ring(get_parent(), global_position + Vector2(0, 22), boss_data.accent_color, 140.0, 0.35)
			AudioManager.play_sfx("hurt", 0.05, 0.0)
			_spawn_orb_burst(boss_data.orb_burst_count_p3)
			# Ventana de vulnerabilidad tras salto sismico
			stun_timer = 0.75
		_sync_visual()
		return

	shield_active = _boss_shield_up and stun_timer <= 0.0
	super._physics_process(delta)

func _update_phase_logic(delta: float) -> void:
	var ratio: float = float(hp) / maxf(1.0, float(max_hp))
	var target_phase: int = 1
	if ratio <= boss_data.phase_3_threshold:
		target_phase = 3
	elif ratio <= boss_data.phase_2_threshold:
		target_phase = 2

	if target_phase != current_phase:
		current_phase = target_phase
		if visual != null:
			visual.phase_level = current_phase
		AudioManager.play_sfx("boss_phase")
		GameFeel.hitstop(get_tree(), 0.08)
		GameFeel.shake(get_tree(), 12.0, 0.32)
		GameFeel.spawn_ring(get_parent(), global_position, boss_data.accent_color, 130.0, 0.4)
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -56), "¡FASE %d!" % current_phase, boss_data.accent_color, 24)
		boss_phase_changed.emit(current_phase, boss_data.display_name)

	match current_phase:
		1:
			move_speed = boss_data.move_speed_p1
			ai_counter_chance = boss_data.counter_chance_p1
			_boss_shield_up = false
		2:
			move_speed = boss_data.move_speed_p2
			ai_counter_chance = boss_data.counter_chance_p2
			_shield_cycle_timer += delta
			if _shield_cycle_timer >= boss_data.shield_cooldown_p2:
				_shield_cycle_timer = 0.0
				_boss_shield_up = not _boss_shield_up
				if _boss_shield_up:
					AudioManager.play_sfx("shield")
					GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -48), "ESCUDO", boss_data.accent_color, 16)
		3:
			move_speed = boss_data.move_speed_p3
			ai_counter_chance = boss_data.counter_chance_p3
			_boss_shield_up = false
			_slam_timer += delta
			if _slam_timer >= boss_data.slam_cooldown_p3 and is_on_floor() and stun_timer <= 0.0:
				_slam_timer = 0.0
				velocity.y = -720.0
				await get_tree().create_timer(0.32).timeout
				if not locked_outcome and arena_active:
					_slam_dropping = true

func _spawn_orb_burst(count: int) -> void:
	if get_parent() == null:
		return
	var base_dir: Vector2 = Vector2.LEFT
	if shooter_ref != null and is_instance_valid(shooter_ref):
		base_dir = (shooter_ref.global_position - global_position).normalized()
	for i in range(count):
		var spread: float = (float(i) - float(count - 1) * 0.5) * 0.24
		var orb := HazardOrb.new()
		orb.global_position = global_position + Vector2(0, -10)
		orb.direction = base_dir.rotated(spread)
		orb.speed = 360.0
		orb.source_team = "goalie"
		orb.orb_color = boss_data.accent_color
		get_parent().add_child(orb)

func take_damage(info: DamageInfo) -> void:
	if _boss_shield_up and info.hit_type != "charged":
		AudioManager.play_sfx("shield")
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -44), "CARGA TU TIRO", Color(0.95, 0.85, 0.45), 15)
		return
	if _boss_shield_up and info.hit_type == "charged":
		_boss_shield_up = false
		_shield_cycle_timer = 0.0
		AudioManager.play_sfx("shield_break")
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -52), "¡ESCUDO ROTO!", Color(0.95, 0.85, 0.45), 18)
	super.take_damage(info)
