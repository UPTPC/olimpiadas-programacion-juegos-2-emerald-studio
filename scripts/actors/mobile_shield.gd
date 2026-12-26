class_name MobileShield
extends EnemyBase
## Enemigo 3: Guardian con escudo frontal. Vulnerado por tiro cargado o por la espalda.

@export var patrol_distance: float = 85.0
@export var patrol_speed: float = 75.0

var _origin: Vector2 = Vector2.ZERO
var _dir: float = -1.0

func _ready() -> void:
	max_hp = 3
	_origin = global_position
	super._ready()

func _physics_process(delta: float) -> void:
	global_position.x += _dir * patrol_speed * delta
	if global_position.x > _origin.x + patrol_distance:
		_dir = -1.0
	elif global_position.x < _origin.x - patrol_distance:
		_dir = 1.0

func _on_damaged(info: DamageInfo) -> void:
	var from_front: bool = signf(info.impact_pos.x - global_position.x) == signf(_dir)
	if from_front and info.hit_type != "charged":
		AudioManager.play_sfx("shield")
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -36), "ESCUDO", Color(0.95, 0.85, 0.45), 14)
		return
	super._on_damaged(info)

func _draw() -> void:
	var c := Color(0.09, 0.11, 0.14).lerp(Color.WHITE, _flash)
	draw_rect(Rect2(-14, -22, 28, 44), c)
	draw_circle(Vector2(0, -24), 10.0, c)
	draw_circle(Vector2(_dir * 4.0, -24), 3.0, accent_color)
	# Escudo frontal brillante
	var sx: float = _dir * 19.0
	draw_line(Vector2(sx, -26), Vector2(sx, 22), accent_color, 6.0, true)
	draw_line(Vector2(sx, -22), Vector2(sx, 18), Color.WHITE, 2.0, true)
