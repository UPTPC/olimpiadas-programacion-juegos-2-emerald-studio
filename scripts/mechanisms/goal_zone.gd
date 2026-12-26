class_name GoalZone
extends Area2D
## Volumen de porteria que detecta goles del balon y notifica al nivel.

signal goal_scored(scorer_team: String)

@export var zone_size: Vector2 = Vector2(68, 220)
@export var defending_team: String = "goalie"
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)

var _cooldown: float = 0.0
var _t: float = 0.0

func _ready() -> void:
	collision_layer = 256
	collision_mask = 32
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = zone_size
	col.shape = sh
	add_child(col)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_t += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if _cooldown > 0.0:
		return
	if body is BallActor:
		var ball := body as BallActor
		if ball.is_held or ball.is_recalling:
			return
		_cooldown = 1.1
		AudioManager.play_sfx("goal")
		GameFeel.hitstop(get_tree(), 0.08)
		GameFeel.shake(get_tree(), 13.0, 0.35)
		GameFeel.spawn_burst(get_parent(), ball.global_position, accent_color, 26, 360.0, 5.0)
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -zone_size.y * 0.45), "¡GOL!", accent_color, 30)
		goal_scored.emit("shooter" if defending_team == "goalie" else "goalie")

func _draw() -> void:
	var r := Rect2(-zone_size * 0.5, zone_size)
	var fill := accent_color
	fill.a = 0.12 + 0.04 * sin(_t * 4.0)
	draw_rect(r, fill)
	# Red geometrica de porteria
	for i in range(6):
		var y: float = r.position.y + float(i) * (zone_size.y / 5.0)
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(accent_color.r, accent_color.g, accent_color.b, 0.25), 1.0)
	for j in range(4):
		var x: float = r.position.x + float(j) * (zone_size.x / 3.0)
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color(accent_color.r, accent_color.g, accent_color.b, 0.25), 1.0)
	draw_rect(r, accent_color, false, 3.0)
