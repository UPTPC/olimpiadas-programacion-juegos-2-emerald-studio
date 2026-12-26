class_name MovingGear
extends AnimatableBody2D
## Plataforma movil tematica (Forja Cobalto): se mueve en vaiven suave entre origen y offset.

@export var size: Vector2 = Vector2(140, 24)
@export var move_offset: Vector2 = Vector2(0, -140)
@export var cycle_speed: float = 1.4
@export var accent_color: Color = Color(0.28, 0.84, 0.98, 1.0)

var _origin: Vector2 = Vector2.ZERO
var _t: float = 0.0

func _ready() -> void:
	_origin = position
	collision_layer = 1
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	col.shape = sh
	add_child(col)

func _physics_process(delta: float) -> void:
	_t += delta * cycle_speed
	var u: float = 0.5 + 0.5 * sin(_t)
	position = _origin + move_offset * u
	queue_redraw()

func _draw() -> void:
	var r := Rect2(-size * 0.5, size)
	draw_rect(r, Color(0.14, 0.12, 0.10, 1.0))
	draw_rect(r, accent_color, false, 2.2)
	draw_circle(Vector2(-size.x * 0.35, 0), 7.0, accent_color)
	draw_circle(Vector2(size.x * 0.35, 0), 7.0, accent_color)
