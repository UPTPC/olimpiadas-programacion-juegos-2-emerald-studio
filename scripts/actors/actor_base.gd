class_name ActorBase
extends CharacterBody2D
## Clase base de personajes jugables y jefe. Garantiza los 8 estados obligatorios:
## Idle, Run, JumpFall, ChargeShot, ShootSave, Hurt, StunRecover, VictoryDefeat.

signal health_changed(current: int, maximum: int)
signal state_changed(new_state: String)
signal actor_defeated

@export var max_hp: int = 5
@export var move_speed: float = 340.0
@export var accel_ground: float = 2400.0
@export var friction_ground: float = 2200.0
@export var accel_air: float = 1650.0
@export var gravity: float = 1280.0
@export var jump_velocity: float = -540.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12
@export var team: String = "shooter"

var hp: int = 5
var facing: float = 1.0
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var hurt_timer: float = 0.0
var stun_timer: float = 0.0
var i_frame_timer: float = 0.0
var was_on_floor: bool = false
var locked_outcome: bool = false

var state_name: String = "Idle"
var input_provider := InputProvider.new()

@onready var visual: ActorVisual = $Visual
@onready var hurtbox: Hurtbox2D = $Hurtbox

func _ready() -> void:
	hp = max_hp
	if hurtbox != null:
		hurtbox.team = team
		hurtbox.damaged.connect(_on_hurtbox_damaged)
	health_changed.emit(hp, max_hp)

func set_state(new_state: String) -> void:
	if state_name == new_state:
		return
	state_name = new_state
	if visual != null:
		visual.anim_state = new_state
	state_changed.emit(new_state)

func apply_gravity(delta: float, scale: float = 1.0) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * scale * delta, 980.0)

func update_timers(delta: float) -> void:
	if is_on_floor():
		if not was_on_floor and velocity.y >= 0.0:
			if visual != null:
				visual.trigger_squash(Vector2(1.22, 0.78))
			AudioManager.play_sfx("land", 0.08, -8.0)
			GameFeel.spawn_burst(get_parent(), global_position + Vector2(0, 26), Color(0.85, 0.92, 0.88, 0.55), 5, 95.0, 2.5)
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)
	was_on_floor = is_on_floor()

	jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	hurt_timer = maxf(0.0, hurt_timer - delta)
	stun_timer = maxf(0.0, stun_timer - delta)
	if i_frame_timer > 0.0:
		i_frame_timer = maxf(0.0, i_frame_timer - delta)
		if hurtbox != null:
			hurtbox.invulnerable = i_frame_timer > 0.0
		if visual != null:
			visual.modulate.a = 0.55 if fmod(i_frame_timer * 18.0, 1.0) < 0.5 else 1.0
	else:
		if hurtbox != null:
			hurtbox.invulnerable = false
		if visual != null:
			visual.modulate.a = 1.0

func apply_horizontal(move_x: float, delta: float, speed_override: float = -1.0) -> void:
	var spd: float = move_speed if speed_override < 0.0 else speed_override
	var target: float = move_x * spd
	var rate: float = (accel_ground if absf(move_x) > 0.05 else friction_ground) if is_on_floor() else accel_air
	velocity.x = move_toward(velocity.x, target, rate * delta)
	if absf(move_x) > 0.08:
		facing = signf(move_x)

func perform_jump(vel_override: float = 0.0) -> void:
	velocity.y = jump_velocity if vel_override == 0.0 else vel_override
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	if visual != null:
		visual.trigger_squash(Vector2(0.76, 1.26))
	AudioManager.play_sfx("jump", 0.06, -4.0)
	GameFeel.spawn_burst(get_parent(), global_position + Vector2(0, 26), Color(0.55, 0.95, 0.8, 0.7), 6, 110.0, 3.0)

func take_damage(info: DamageInfo) -> void:
	if locked_outcome or i_frame_timer > 0.0:
		return
	hp = maxi(0, hp - info.amount)
	velocity = info.knockback
	i_frame_timer = 0.72
	hurt_timer = 0.24
	if info.stun_duration > 0.0:
		stun_timer = info.stun_duration
		set_state("StunRecover")
		AudioManager.play_sfx("stun")
	else:
		set_state("Hurt")
		AudioManager.play_sfx("hurt")
	if visual != null:
		visual.trigger_flash(1.0)
		visual.trigger_squash(Vector2(1.25, 0.75))
	GameFeel.shake(get_tree(), 9.0, 0.2)
	GameFeel.hitstop(get_tree(), 0.05)
	GameFeel.spawn_burst(get_parent(), global_position, Color(0.95, 0.35, 0.42, 0.95), 14, 240.0, 4.0)
	GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -34), "-%d" % info.amount, Color(1.0, 0.42, 0.48), 20)
	health_changed.emit(hp, max_hp)
	if hp <= 0:
		locked_outcome = true
		set_state("VictoryDefeat")
		actor_defeated.emit()

func heal(amount: int) -> void:
	hp = mini(max_hp, hp + amount)
	health_changed.emit(hp, max_hp)

func lock_victory_defeat() -> void:
	locked_outcome = true
	velocity.x = 0.0
	set_state("VictoryDefeat")

func _on_hurtbox_damaged(info: DamageInfo) -> void:
	take_damage(info)
