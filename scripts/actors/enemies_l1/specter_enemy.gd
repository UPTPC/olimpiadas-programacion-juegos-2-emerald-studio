class_name SpecterEnemy
extends EnemyBase
## Enemigo Nivel 1 — Espectro (FSM con StateMachine).
## Patrulla en el aire; detecta al jugador debajo -> picada; si se esquiva queda 3.0 s anclado en tierra vulnerable al balon.

@export var patrol_range: float = 110.0
@export var hover_speed: float = 110.0
@export var dive_speed: float = 520.0
@export var grounded_vuln_duration: float = 3.0
@export var ground_y: float = 610.0

var fsm: StateMachine
var origin: Vector2 = Vector2.ZERO
var dir: float = 1.0
var is_vulnerable: bool = false
var state_timer: float = 0.0
var dive_target_x: float = 0.0
var contact_hb: Hitbox2D

func _ready() -> void:
	max_hp = 1
	origin = global_position
	super._ready()
	contact_hb = get_node_or_null("ContactHitbox") as Hitbox2D
	_setup_fsm()

func _setup_fsm() -> void:
	fsm = StateMachine.new()
	fsm.name = "StateMachine"
	add_child(fsm)

	var s_hover := _HoverState.new()
	s_hover.name = "Hover"
	fsm.add_child(s_hover)

	var s_dive := _DiveState.new()
	s_dive.name = "Dive"
	fsm.add_child(s_dive)

	var s_grounded := _GroundedState.new()
	s_grounded.name = "Grounded"
	fsm.add_child(s_grounded)

	var s_rise := _RiseState.new()
	s_rise.name = "Rise"
	fsm.add_child(s_rise)

	fsm.setup(self, "Hover")

func _physics_process(delta: float) -> void:
	if fsm != null:
		fsm.physics_update(delta)

func _on_damaged(info: DamageInfo) -> void:
	if not is_vulnerable:
		AudioManager.play_sfx("shield", 0.08, -6.0)
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -34), "ETÉREO", Color(0.62, 0.85, 1.0), 13)
		return
	super._on_damaged(info)

func _draw() -> void:
	var c := Color(0.14, 0.10, 0.24, 0.88 if not is_vulnerable else 1.0).lerp(Color.WHITE, _flash)
	var edge := Color(0.95, 0.85, 0.45) if is_vulnerable else accent_color
	# Manto espectral
	var sway: float = sin(_t * 8.0) * 4.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -24), Vector2(18, -4), Vector2(14 + sway, 20),
		Vector2(0, 12), Vector2(-14 + sway, 20), Vector2(-18, -4)
	]), c)
	draw_polyline(PackedVector2Array([
		Vector2(0, -24), Vector2(18, -4), Vector2(14 + sway, 20),
		Vector2(0, 12), Vector2(-14 + sway, 20), Vector2(-18, -4), Vector2(0, -24)
	]), edge, 2.2, true)
	draw_circle(Vector2(-5, -6), 3.0, edge)
	draw_circle(Vector2(5, -6), 3.0, edge)
	if is_vulnerable:
		draw_arc(Vector2(0, -28), 10.0, 0.0, TAU, 16, Color(0.95, 0.85, 0.45), 2.0, true)

class _HoverState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as SpecterEnemy
		e.is_vulnerable = false
		if e.contact_hb != null:
			e.contact_hb.active = true

	func physics_update(delta: float) -> void:
		var e := actor as SpecterEnemy
		e.global_position.x += e.dir * e.hover_speed * delta
		e.global_position.y = e.origin.y + sin(e._t * 3.8) * 14.0
		if e.global_position.x > e.origin.x + e.patrol_range:
			e.dir = -1.0
		elif e.global_position.x < e.origin.x - e.patrol_range:
			e.dir = 1.0
		var shooter := e.get_tree().get_first_node_in_group("shooter") as Node2D
		if shooter != null:
			if absf(shooter.global_position.x - e.global_position.x) < 62.0 and shooter.global_position.y > e.global_position.y + 40.0:
				e.dive_target_x = shooter.global_position.x
				state_machine.transition_to("Dive")

class _DiveState extends State:
	func enter(_data: Dictionary = {}) -> void:
		AudioManager.play_sfx("shoot_curve", 0.08, -6.0)

	func physics_update(delta: float) -> void:
		var e := actor as SpecterEnemy
		var dx: float = e.dive_target_x - e.global_position.x
		e.global_position.x += clampf(dx * 3.5, -180.0, 180.0) * delta
		e.global_position.y += e.dive_speed * delta
		if e.global_position.y >= e.ground_y:
			e.global_position.y = e.ground_y
			GameFeel.spawn_burst(e.get_parent(), e.global_position, e.accent_color, 10, 180.0, 3.0)
			state_machine.transition_to("Grounded")

class _GroundedState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as SpecterEnemy
		e.is_vulnerable = true
		e.state_timer = e.grounded_vuln_duration
		if e.contact_hb != null:
			e.contact_hb.active = false
		GameFeel.spawn_popup(e.get_parent(), e.global_position + Vector2(0, -34), "¡VULNERABLE!", Color(0.95, 0.85, 0.45), 14)

	func physics_update(delta: float) -> void:
		var e := actor as SpecterEnemy
		e.state_timer -= delta
		if e.state_timer <= 0.0:
			state_machine.transition_to("Rise")

class _RiseState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as SpecterEnemy
		e.is_vulnerable = false
		if e.contact_hb != null:
			e.contact_hb.active = true

	func physics_update(delta: float) -> void:
		var e := actor as SpecterEnemy
		e.global_position.y = move_toward(e.global_position.y, e.origin.y, 240.0 * delta)
		if absf(e.global_position.y - e.origin.y) < 4.0:
			state_machine.transition_to("Hover")
