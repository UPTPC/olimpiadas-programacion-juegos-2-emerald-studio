class_name TankEnemy
extends EnemyBase
## Enemigo Nivel 1 — Tank (FSM con StateMachine).
## Embestida de ~4.0 s con cambio de direccion si se esquiva; derrota en 2 disparos (1ro desorienta, 2do derrota).

@export var patrol_left_offset: float = -160.0
@export var patrol_right_offset: float = 160.0
@export var charge_speed: float = 245.0
@export var charge_duration: float = 4.0
@export var disorient_duration: float = 2.6

var fsm: StateMachine
var origin_x: float = 0.0
var dir: float = -1.0
var state_timer: float = 0.0
var disoriented: bool = false
var contact_hb: Hitbox2D

func _ready() -> void:
	max_hp = 2
	origin_x = global_position.x
	super._ready()
	contact_hb = get_node_or_null("ContactHitbox") as Hitbox2D
	_setup_fsm()

func _setup_fsm() -> void:
	fsm = StateMachine.new()
	fsm.name = "StateMachine"
	add_child(fsm)

	var s_charge := _ChargeState.new()
	s_charge.name = "Charge"
	fsm.add_child(s_charge)

	var s_disorient := _DisorientState.new()
	s_disorient.name = "Disoriented"
	fsm.add_child(s_disorient)

	fsm.setup(self, "Charge")

func _physics_process(delta: float) -> void:
	if fsm != null:
		fsm.physics_update(delta)

func _on_damaged(info: DamageInfo) -> void:
	# 1er disparo desorienta (forzado a 1 dano para cumplir 2 golpes exactos)
	if hp > 1:
		hp = 1
		_flash = 1.0
		AudioManager.play_sfx("stun", 0.05)
		GameFeel.spawn_burst(get_parent(), global_position, Color(0.95, 0.85, 0.45), 14, 240.0, 3.8)
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -42), "¡DESORIENTADO!", Color(0.95, 0.85, 0.45), 15)
		GameFeel.hitstop(get_tree(), 0.05)
		fsm.transition_to("Disoriented")
		return
	var kill_info := DamageInfo.create(hp, info.knockback, info.source_team, info.hit_type, 0.0, info.impact_pos)
	super._on_damaged(kill_info)

func _draw() -> void:
	var c := Color(0.11, 0.10, 0.13).lerp(Color.WHITE, _flash)
	var edge := Color(0.95, 0.85, 0.45) if disoriented else accent_color
	draw_rect(Rect2(-26, -24, 52, 48), c)
	draw_rect(Rect2(-26, -24, 52, 48), edge, false, 3.0)
	# Ariete frontal
	draw_colored_polygon(PackedVector2Array([
		Vector2(dir * 26, -16), Vector2(dir * 38, 0), Vector2(dir * 26, 16)
	]), edge)
	# Ojos / visor
	draw_circle(Vector2(dir * 10, -8), 4.5, edge)
	# Indicador de HP (2 placas)
	for i in range(max_hp):
		var col := edge if i < hp else Color(0.25, 0.25, 0.25, 0.6)
		draw_rect(Rect2(-14 + float(i) * 16, -34, 12, 5), col)
	if disoriented:
		for i in range(3):
			var ang: float = _t * 6.0 + float(i) * TAU / 3.0
			draw_circle(Vector2(cos(ang) * 18.0, -42.0 + sin(ang) * 4.0), 3.0, Color(0.95, 0.85, 0.45))

class _ChargeState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as TankEnemy
		e.disoriented = false
		e.state_timer = e.charge_duration
		if e.contact_hb != null:
			e.contact_hb.active = true

	func physics_update(delta: float) -> void:
		var e := actor as TankEnemy
		e.state_timer -= delta
		e.global_position.x += e.dir * e.charge_speed * delta
		if e.global_position.x > e.origin_x + e.patrol_right_offset:
			e.dir = -1.0
		elif e.global_position.x < e.origin_x + e.patrol_left_offset:
			e.dir = 1.0
		# Cambio de direccion si el jugador lo esquivo detras y sigue embistiendo
		if e.state_timer <= 0.0:
			var shooter := e.get_tree().get_first_node_in_group("shooter") as Node2D
			if shooter != null and absf(shooter.global_position.x - e.global_position.x) > 40.0:
				e.dir = signf(shooter.global_position.x - e.global_position.x)
			else:
				e.dir = -e.dir
			e.state_timer = e.charge_duration

class _DisorientState extends State:
	func enter(_data: Dictionary = {}) -> void:
		var e := actor as TankEnemy
		e.disoriented = true
		e.state_timer = e.disorient_duration
		if e.contact_hb != null:
			e.contact_hb.active = false

	func physics_update(delta: float) -> void:
		var e := actor as TankEnemy
		e.state_timer -= delta
		if e.state_timer <= 0.0:
			state_machine.transition_to("Charge")
