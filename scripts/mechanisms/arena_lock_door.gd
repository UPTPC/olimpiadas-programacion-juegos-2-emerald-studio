class_name ArenaLockDoor
extends StaticBody2D
## Puerta de cierre contigua que se sella detras del jugador al entrar en la Arena del Jefe.

@export var gate_size: Vector2 = Vector2(32, 320)
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)

var is_locked: bool = false
var _col: CollisionShape2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_col = CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = gate_size
	_col.shape = sh
	_col.disabled = true
	add_child(_col)
	queue_redraw()

func lock_door() -> void:
	if is_locked:
		return
	is_locked = true
	_col.disabled = false
	AudioManager.play_sfx("shield", 0.04, 0.0)
	GameFeel.shake(get_tree(), 6.5, 0.25)
	GameFeel.spawn_ring(get_parent(), global_position, accent_color, 80.0, 0.35)
	queue_redraw()

func _draw() -> void:
	var r := Rect2(-gate_size * 0.5, gate_size)
	if not is_locked:
		draw_rect(r, Color(accent_color.r, accent_color.g, accent_color.b, 0.12))
		draw_rect(r, Color(accent_color.r, accent_color.g, accent_color.b, 0.35), false, 1.5)
		return
	draw_rect(r, Color(0.06, 0.11, 0.11, 0.96))
	draw_rect(r, accent_color, false, 3.0)
	for i in range(6):
		var y: float = r.position.y + 26.0 + float(i) * (gate_size.y / 6.2)
		draw_line(Vector2(r.position.x + 5, y), Vector2(r.end.x - 5, y), accent_color * Color(1, 1, 1, 0.55), 2.5)
