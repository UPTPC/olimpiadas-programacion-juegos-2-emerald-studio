class_name SweeperEnemy
extends EnemyBase
## Enemigo Nivel 1 — Barredor (FSM con StateMachine).
## Barrido rasante de 2.0 s INMUNE al dano; vulnerable al terminar la pasada.

@export var patrol_left_offset: float = -120.0
@export var patrol_right_offset: float = 120.0
@export var sweep_speed: float = 210.0
@export var sweep_duration: float = 2.0
@export var vulnerable_duration: float = 1.6

var fsm: StateMachine
var origin_x: float = 0.0
var dir: float = 1.0
var is_immune: bool = false
var state_timer: float = 0.0
var contact_hb: Hitbox2D

func _ready() -> void:
	max_hp = 1
	origin_x = global_position.x
	super._ready()
	contact_hb = get_node_or_null("ContactHitbox") as Hitbox2D
	_setup_fsm()

func _setup_fsm() -> void:
	fsm = StateMachine.new()
	fsm.name = "StateMachine"
	add_child(fsm)

	var s_sweep := _SweepState.new()
	s_sweep.name = "Sweep"
	fsm.add_child(s_sweep)

	var s_vuln := _VulnerableState.new()
	s_vuln.name = "Vulnerable"
	fsm.add_child(s_vuln)

	fsm.setup(self, "Sweep")

func _physics_process(delta: float) -> void:
	if fsm != null:
		fsm.physics_update(delta)

func _on_damaged(info: DamageInfo) -> void:
	if is_immune:
		AudioManager.play_sfx("shield", 0.06, -4.0)
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -34), "INMUNE", Color(0.95, 0.85, 0.45), 13)
		return
	super._on_damaged(info)

func _draw() -> void:
	var c := Color(0.10, 0.12, 0.14).lerp(Color.WHITE, _flash)
	var aura := accent_color if is_immune else Color(0.95, 0.85, 0.45, 0.95)
	# Cuerpo rasante estilo cuña/escobilla (poligono convexo valido para ambas direcciones)
	var h_right: float = -12.0 if dir >= 0.0 else -4.0
	var h_left: float = -4.0 if dir >= 0.0 else -12.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, 16), Vector2(22, 16), Vector2(14, h_right), Vector2(-14, h_left)
	]), c)
	draw_rect(Rect2(-24, 10, 48, 8), aura)
	if is_immune:
		draw_arc(Vector2(0, 2), 26.0, PI, TAU, 16, Color(0.45, 0.92, 1.0, 0.8), 3.0, true)
	else:
		draw_circle(Vector2(0, -14), 5.0 + sin(_t * 10.0) * 1.5, aura)

class _SweepState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as SweeperEnemy
		e.is_immune = true
		e.state_timer = e.sweep_duration
		if e.contact_hb != null:
			e.contact_hb.active = true

	func physics_update(delta: float) -> void:
		var e := actor as SweeperEnemy
		e.state_timer -= delta
		e.global_position.x += e.dir * e.sweep_speed * delta
		if e.global_position.x > e.origin_x + e.patrol_right_offset:
			e.dir = -1.0
		elif e.global_position.x < e.origin_x + e.patrol_left_offset:
			e.dir = 1.0
		if e.state_timer <= 0.0:
			state_machine.transition_to("Vulnerable")

class _VulnerableState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as SweeperEnemy
		e.is_immune = false
		e.state_timer = e.vulnerable_duration
		if e.contact_hb != null:
			e.contact_hb.active = false

	func physics_update(delta: float) -> void:
		var e := actor as SweeperEnemy
		e.state_timer -= delta
		if e.state_timer <= 0.0:
			e.dir = -e.dir
			state_machine.transition_to("Sweep")
