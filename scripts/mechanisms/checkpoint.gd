class_name CheckpointFlag
extends Area2D
## Checkpoint anti-softlock para niveles de Campana.

@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)
var activated: bool = false
var _t: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(40, 120)
	col.shape = sh
	add_child(col)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body is ShooterActor and not activated:
		activated = true
		(body as ShooterActor).spawn_pos = global_position + Vector2(0, -16)
		AudioManager.play_sfx("switch", 0.05, -4.0)
		GameFeel.spawn_ring(get_parent(), global_position, accent_color, 54.0, 0.3)
		GameFeel.spawn_popup(get_parent(), global_position + Vector2(0, -64), "CHECKPOINT", accent_color, 14)

func _draw() -> void:
	draw_line(Vector2(0, 34), Vector2(0, -42), Color(0.85, 0.88, 0.86), 3.0)
	var col: Color = accent_color if activated else Color(0.5, 0.55, 0.54, 0.7)
	var wave: float = sin(_t * 5.0) * 4.0 if activated else 0.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(2, -40), Vector2(30, -28 + wave), Vector2(2, -16)
	]), col)
