class_name BouncePad
extends StaticBody2D
## Plataforma de rebote para el Balon y el Lanzador.

@export var pad_width: float = 96.0
@export var boost_velocity: float = -760.0
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)

var _squish: float = 0.0

func _ready() -> void:
	add_to_group("bounce_pad")
	collision_layer = 1
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(pad_width, 18)
	col.shape = sh
	add_child(col)

	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 4 | 8 | 32
	var acol := CollisionShape2D.new()
	var ash := RectangleShape2D.new()
	ash.size = Vector2(pad_width, 16)
	acol.shape = ash
	acol.position = Vector2(0, -10)
	area.add_child(acol)
	add_child(area)
	area.body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_squish = maxf(0.0, _squish - delta * 5.0)
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body is CharacterBody2D:
		var cb := body as CharacterBody2D
		cb.velocity.y = boost_velocity
		_squish = 1.0
		AudioManager.play_sfx("bounce", 0.08)
		GameFeel.spawn_ring(get_parent(), global_position, accent_color, 44.0, 0.22)

func _draw() -> void:
	var h: float = 16.0 - _squish * 6.0
	draw_rect(Rect2(-pad_width * 0.5, -h * 0.5, pad_width, h), Color(0.08, 0.14, 0.14))
	draw_rect(Rect2(-pad_width * 0.5, -h * 0.5, pad_width, 5.0), accent_color)
