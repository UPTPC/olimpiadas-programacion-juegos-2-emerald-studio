class_name SwitchTarget
extends Area2D
## Interruptor/diana activable por el balon para abrir puertas o puentes.

signal activated(switch_id: String)

@export var switch_id: String = "gate_a"
@export var one_shot: bool = true
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)

var is_active: bool = false
var _t: float = 0.0

func _ready() -> void:
	collision_layer = 64
	collision_mask = 32
	body_entered.connect(_on_body_entered)
	var hb := Hurtbox2D.new()
	hb.team = "mechanism"
	var col := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 22.0
	col.shape = sh
	hb.add_child(col)
	add_child(hb)
	hb.damaged.connect(func(_i: DamageInfo) -> void: trigger())

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body is BallActor:
		trigger()

func trigger() -> void:
	if is_active and one_shot:
		return
	is_active = not is_active if not one_shot else true
	AudioManager.play_sfx("switch")
	GameFeel.spawn_ring(get_parent(), global_position, accent_color, 58.0, 0.3)
	GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -34), "ACTIVADO", accent_color, 15)
	activated.emit(switch_id)
	for g in get_tree().get_nodes_in_group("gate_" + switch_id):
		if g.has_method("open_gate"):
			g.call("open_gate")

func _draw() -> void:
	var c: Color = accent_color if is_active else Color(0.91, 0.82, 0.61, 0.9)
	draw_circle(Vector2.ZERO, 22.0, Color(0.06, 0.09, 0.09, 0.9))
	draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 24, c, 3.0, true)
	draw_arc(Vector2.ZERO, 12.0 + sin(_t * 4.0) * 1.5, 0.0, TAU, 16, c, 2.0, true)
	draw_circle(Vector2.ZERO, 6.0, c if is_active else Color(0.25, 0.25, 0.25))
