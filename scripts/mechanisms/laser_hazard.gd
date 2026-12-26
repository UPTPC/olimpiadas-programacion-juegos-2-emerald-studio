class_name LaserHazard
extends Area2D
## Laser ciclico (Nexo Carmesi) con aviso previo antes de activarse.

@export var length: float = 220.0
@export var horizontal: bool = false
@export var on_duration: float = 1.6
@export var off_duration: float = 1.8
@export var hazard_color: Color = Color(1.0, 0.22, 0.38, 1.0)

var _t: float = 0.0
var _active: bool = false
var _hb: Hitbox2D

func _ready() -> void:
	_hb = Hitbox2D.new()
	_hb.team = "hazard"
	_hb.damage = 1
	_hb.hit_type = "hazard"
	_hb.knockback_force = 300.0
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(length, 16) if horizontal else Vector2(16, length)
	col.shape = sh
	_hb.add_child(col)
	add_child(_hb)

func _physics_process(delta: float) -> void:
	_t += delta
	var period: float = on_duration + off_duration
	var phase: float = fmod(_t, period)
	_active = phase < on_duration
	_hb.active = _active
	queue_redraw()

func _draw() -> void:
	var a := Vector2(-length * 0.5, 0) if horizontal else Vector2(0, -length * 0.5)
	var b := Vector2(length * 0.5, 0) if horizontal else Vector2(0, length * 0.5)
	draw_circle(a, 10.0, Color(0.16, 0.08, 0.12))
	draw_circle(b, 10.0, Color(0.16, 0.08, 0.12))
	if _active:
		draw_line(a, b, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.35), 18.0, true)
		draw_line(a, b, hazard_color, 7.0, true)
		draw_line(a, b, Color.WHITE, 2.5, true)
	else:
		draw_line(a, b, Color(hazard_color.r, hazard_color.g, hazard_color.b, 0.28), 2.0, true)
