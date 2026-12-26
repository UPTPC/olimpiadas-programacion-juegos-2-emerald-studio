class_name CrumblingPlatform
extends StaticBody2D
## Plataforma efimera (Nexo Carmesi): tiembla, desaparece y reaparece tras unos segundos.

@export var size: Vector2 = Vector2(140, 22)
@export var crumble_delay: float = 0.7
@export var respawn_delay: float = 2.6
@export var accent_color: Color = Color(0.96, 0.28, 0.44, 1.0)

var _col: CollisionShape2D
var _state: String = "solid" # solid, shaking, gone
var _timer: float = 0.0

func _ready() -> void:
	collision_layer = 1
	_col = CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	_col.shape = sh
	add_child(_col)

	var det := Area2D.new()
	det.collision_layer = 0
	det.collision_mask = 4 | 8
	var dcol := CollisionShape2D.new()
	var dsh := RectangleShape2D.new()
	dsh.size = Vector2(size.x - 8, 12)
	dcol.shape = dsh
	dcol.position = Vector2(0, -size.y * 0.5 - 4)
	det.add_child(dcol)
	add_child(det)
	det.body_entered.connect(func(_b: Node) -> void:
		if _state == "solid":
			_state = "shaking"
			_timer = 0.0
	)

func _process(delta: float) -> void:
	if _state == "shaking":
		_timer += delta
		if _timer >= crumble_delay:
			_state = "gone"
			_timer = 0.0
			_col.disabled = true
			GameFeel.spawn_burst(get_parent(), global_position, accent_color, 10, 140.0, 3.0)
	elif _state == "gone":
		_timer += delta
		if _timer >= respawn_delay:
			_state = "solid"
			_col.disabled = false
	queue_redraw()

func _draw() -> void:
	if _state == "gone":
		draw_rect(Rect2(-size * 0.5, size), Color(accent_color.r, accent_color.g, accent_color.b, 0.16), false, 1.5)
		return
	var jitter: Vector2 = Vector2(randf_range(-2.5, 2.5), randf_range(-1.5, 1.5)) if _state == "shaking" else Vector2.ZERO
	var r := Rect2(-size * 0.5 + jitter, size)
	draw_rect(r, Color(0.11, 0.07, 0.12, 1.0))
	draw_rect(Rect2(r.position, Vector2(size.x, 4)), accent_color)
