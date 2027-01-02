class_name BossCampoBase
extends ActorBase
## Esqueleto inicial del Jefe Final (Portero/Guardian) para Nivel 1 — Campo Base.
## Estados base: Idle, Move, DefendSave, Hurt. Listo para acoplar arte final y fases avanzadas.

signal boss_phase_changed(phase: int, boss_name: String)

@export var display_name: String = "Guardián del Campo Base"
@export var arena_left_limit: float = 2850.0
@export var arena_right_limit: float = 3520.0
@export var defend_cooldown: float = 1.6

var arena_active: bool = false
var ball: BallActor = null
var shooter_ref: Node2D = null
var shield_active: bool = false
var _defend_timer: float = 0.0
var _defend_cd_timer: float = 0.0
var boss_fsm: StateMachine

func _ready() -> void:
	team = "goalie"
	max_hp = 6
	move_speed = 230.0
	facing = -1.0
	super._ready()
	if visual != null:
		visual.role = "boss"
		visual.accent_color = Color(0.17, 0.90, 0.61, 1.0)
		visual.cloak_color = Color(0.10, 0.24, 0.22, 1.0)
	_setup_fsm()

func _setup_fsm() -> void:
	boss_fsm = StateMachine.new()
	boss_fsm.name = "BossStateMachine"
	add_child(boss_fsm)

	for st_script in [_IdleState, _MoveState, _DefendSaveState, _HurtState]:
		var s: State = st_script.new()
		s.name = s.get_state_label()
		boss_fsm.add_child(s)

	boss_fsm.setup(self, "Idle")

func activate_boss(shooter: Node2D, ball_node: BallActor) -> void:
	arena_active = true
	shooter_ref = shooter
	ball = ball_node
	boss_phase_changed.emit(1, display_name)
	AudioManager.play_sfx("boss_phase")
	GameFeel.spawn_ring(get_parent(), global_position, Color(0.17, 0.90, 0.61), 100.0, 0.4)
	boss_fsm.transition_to("Move")

func _physics_process(delta: float) -> void:
	update_timers(delta)
	_defend_cd_timer = maxf(0.0, _defend_cd_timer - delta)
	_defend_timer = maxf(0.0, _defend_timer - delta)

	if not arena_active or locked_outcome:
		apply_gravity(delta)
		move_and_slide()
		_sync_visual()
		return

	if boss_fsm != null:
		boss_fsm.physics_update(delta)

	apply_gravity(delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, arena_left_limit, arena_right_limit)
	_sync_visual()

func take_damage(info: DamageInfo) -> void:
	if locked_outcome or i_frame_timer > 0.0:
		return
	if shield_active and info.hit_type != "charged":
		AudioManager.play_sfx("shield")
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -44), "BLOQUEADO", Color(0.95, 0.85, 0.45), 14)
		return
	super.take_damage(info)
	if hp > 0 and boss_fsm != null:
		boss_fsm.transition_to("Hurt")

func _sync_visual() -> void:
	if visual == null:
		return
	visual.facing = facing
	visual.move_speed_ratio = clampf(absf(velocity.x) / maxf(1.0, move_speed), 0.0, 1.0)
	visual.shield_active = shield_active

class _IdleState extends State:
	func get_state_label() -> String: return "Idle"
	func enter(_data: Dictionary = {}) -> void:
		var b := actor as BossCampoBase
		b.shield_active = false
		b.set_state("Idle")

class _MoveState extends State:
	func get_state_label() -> String: return "Move"
	func enter(_data: Dictionary = {}) -> void:
		var b := actor as BossCampoBase
		b.shield_active = false
		b.set_state("Run")
	func physics_update(delta: float) -> void:
		var b := actor as BossCampoBase
		if b.shooter_ref != null and is_instance_valid(b.shooter_ref):
			b.facing = signf(b.shooter_ref.global_position.x - b.global_position.x)
			if absf(b.facing) < 0.1:
				b.facing = -1.0
		if b.ball != null and is_instance_valid(b.ball):
			var target_x: float = clampf(b.ball.global_position.x + 120.0, b.arena_left_limit, b.arena_right_limit)
			var dx: float = target_x - b.global_position.x
			b.apply_horizontal(clampf(dx / 60.0, -1.0, 1.0) if absf(dx) > 18.0 else 0.0, delta)
			# Entra en DefendSave si el balon viene rapido hacia la porteria
			if not b.ball.is_held and b.ball.hostile_to_team == "goalie" and b._defend_cd_timer <= 0.0:
				if b.global_position.distance_to(b.ball.global_position) < 170.0:
					state_machine.transition_to("DefendSave")
		else:
			b.apply_horizontal(0.0, delta)

class _DefendSaveState extends State:
	func get_state_label() -> String: return "DefendSave"
	func enter(_data: Dictionary = {}) -> void:
		var b := actor as BossCampoBase
		b.shield_active = true
		b._defend_timer = 0.65
		b._defend_cd_timer = b.defend_cooldown
		b.set_state("ShootSave")
		AudioManager.play_sfx("shield", 0.06, -4.0)
	func physics_update(delta: float) -> void:
		var b := actor as BossCampoBase
		b.apply_horizontal(0.0, delta)
		if b.ball != null and not b.ball.is_held and b.ball.hostile_to_team == "goalie":
			if b.global_position.distance_to(b.ball.global_position) < 76.0:
				var deflect := Vector2(b.facing, -0.35).normalized()
				b.ball.apply_bounce_impulse(deflect * 540.0)
				GameFeel.spawn_popup(b.get_parent(), b.global_position + Vector2(0, -44), "ATAJADA", Color(0.95, 0.85, 0.45), 15)
				AudioManager.play_sfx("save")
				GameManager.register_save()
		if b._defend_timer <= 0.0:
			state_machine.transition_to("Move")

class _HurtState extends State:
	func get_state_label() -> String: return "Hurt"
	func enter(_data: Dictionary = {}) -> void:
		var b := actor as BossCampoBase
		b.shield_active = false
		b.set_state("Hurt")
	func physics_update(_delta: float) -> void:
		var b := actor as BossCampoBase
		if b.hurt_timer <= 0.0:
			state_machine.transition_to("Move")
