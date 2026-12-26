class_name HazardOrb
extends Area2D
## Proyectil circular simple disparado por torretas o Fase 3 del Jefe.

var direction: Vector2 = Vector2.LEFT
var speed: float = 340.0
var lifetime: float = 3.6
var orb_color: Color = Color(0.96, 0.28, 0.44, 1.0)
var damage: int = 1
var source_team: String = "enemy"
var _t: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	var col := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 10.0
	col.shape = sh
	add_child(col)
	var hb := Hitbox2D.new()
	hb.team = source_team
	hb.damage = damage
	hb.knockback_force = 260.0
	hb.hit_type = "hazard"
	var hcol := CollisionShape2D.new()
	var hsh := CircleShape2D.new()
	hsh.radius = 11.0
	hcol.shape = hsh
	hb.add_child(hcol)
	add_child(hb)
	hb.landed_hit.connect(func(_x: Hurtbox2D) -> void: queue_free())

func _physics_process(delta: float) -> void:
	_t += delta
	if _t >= lifetime:
		queue_free()
		return
	global_position += direction * speed * delta
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 12.0, Color(orb_color.r, orb_color.g, orb_color.b, 0.3))
	draw_circle(Vector2.ZERO, 8.5, orb_color)
	draw_circle(Vector2.ZERO, 4.0, Color.WHITE)
