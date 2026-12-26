class_name GateDoor
extends StaticBody2D
## Puerta/barrera que se abre al activarse el SwitchTarget correspondiente.

@export var gate_id: String = "gate_a"
@export var gate_size: Vector2 = Vector2(28, 170)
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)

var is_open: bool = false
var _closed_y: float = 0.0

func _ready() -> void:
	_closed_y = position.y
	add_to_group("gate_" + gate_id)
	collision_layer = 1
	collision_mask = 0
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = gate_size
	col.shape = sh
	add_child(col)

func open_gate() -> void:
	if is_open:
		return
	is_open = true
	var tw := create_tween()
	tw.tween_property(self, "position:y", _closed_y - gate_size.y - 12.0, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	GameFeel.shake(get_tree(), 5.0, 0.2)

func _draw() -> void:
	var r := Rect2(-gate_size * 0.5, gate_size)
	draw_rect(r, Color(0.08, 0.12, 0.12, 1.0))
	draw_rect(r, accent_color, false, 2.5)
	for i in range(4):
		var y: float = r.position.y + 24.0 + float(i) * (gate_size.y / 4.2)
		draw_line(Vector2(r.position.x + 4, y), Vector2(r.end.x - 4, y), accent_color * Color(1, 1, 1, 0.45), 2.0)
