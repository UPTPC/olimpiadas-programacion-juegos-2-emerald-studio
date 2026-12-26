class_name PatrolDrone
extends EnemyBase
## Enemigo 2: Dron patrulla aereo que oscila entre dos puntos horizontales.

@export var patrol_distance: float = 130.0
@export var patrol_speed: float = 115.0

var _origin: Vector2 = Vector2.ZERO
var _dir: float = 1.0

func _ready() -> void:
	max_hp = 1
	_origin = global_position
	super._ready()

func _physics_process(delta: float) -> void:
	global_position.x += _dir * patrol_speed * delta
	global_position.y = _origin.y + sin(_t * 4.2) * 14.0
	if global_position.x > _origin.x + patrol_distance:
		_dir = -1.0
	elif global_position.x < _origin.x - patrol_distance:
		_dir = 1.0

func _draw() -> void:
	var c := Color(0.08, 0.11, 0.13).lerp(Color.WHITE, _flash)
	var wing: float = sin(_t * 22.0) * 7.0
	draw_line(Vector2(-24, -6 + wing), Vector2(-6, 0), accent_color, 3.0, true)
	draw_line(Vector2(24, -6 + wing), Vector2(6, 0), accent_color, 3.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -16), Vector2(18, 0), Vector2(0, 16), Vector2(-18, 0)
	]), c)
	draw_circle(Vector2(_dir * 5.0, -1), 4.5, accent_color)
