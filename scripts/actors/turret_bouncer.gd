class_name TurretBouncer
extends EnemyBase
## Enemigo 1: Torreta fija que dispara pulsos hacia el Lanzador y puede rebotar/recibir el balon.

@export var fire_interval: float = 2.6
@export var fire_range: float = 520.0

var _fire_timer: float = 1.2

func _ready() -> void:
	max_hp = 2
	super._ready()

func _physics_process(delta: float) -> void:
	_fire_timer += delta
	if _fire_timer >= fire_interval:
		var shooter := get_tree().get_first_node_in_group("shooter") as Node2D
		if shooter != null and global_position.distance_to(shooter.global_position) <= fire_range:
			_fire_timer = 0.0
			var dir: Vector2 = (shooter.global_position - global_position).normalized()
			var orb := HazardOrb.new()
			orb.global_position = global_position + dir * 20.0
			orb.direction = dir
			orb.speed = 320.0
			orb.orb_color = accent_color
			get_parent().add_child(orb)
			AudioManager.play_sfx("shoot", 0.1, -8.0)

func _draw() -> void:
	var c := Color(0.11, 0.12, 0.14).lerp(Color.WHITE, _flash)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18, 22), Vector2(18, 22), Vector2(12, -14), Vector2(-12, -14)
	]), c)
	draw_circle(Vector2(0, -14), 14.0, c)
	draw_arc(Vector2(0, -14), 14.0, 0.0, TAU, 20, accent_color, 2.5, true)
	draw_circle(Vector2(0, -14), 5.0 + sin(_t * 6.0) * 1.2, accent_color)
