class_name SpikeHazard
extends Area2D
## Fosa de pinchos letales para Nivel 1 — Campo Base.
## Quita 1 HP y teletransporta al jugador inmediatamente al ultimo checkpoint (sin softlocks).

signal player_spiked(shooter: ShooterActor)

@export var width: float = 200.0
@export var height: float = 28.0
@export var hazard_color: Color = Color(0.95, 0.25, 0.36, 1.0)

var _cooldown: float = 0.0

func _ready() -> void:
	collision_layer = 128
	collision_mask = 4
	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(width, height)
	col.shape = sh
	add_child(col)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0:
		for body in get_overlapping_bodies():
			if body is ShooterActor:
				_trigger_spike(body as ShooterActor)
				break

func _on_body_entered(body: Node) -> void:
	if _cooldown <= 0.0 and body is ShooterActor:
		_trigger_spike(body as ShooterActor)

func _trigger_spike(shooter: ShooterActor) -> void:
	if shooter.locked_outcome:
		return
	_cooldown = 0.65
	var info := DamageInfo.create(1, Vector2(0, -260), "hazard", "spike", 0.0, global_position)
	shooter.take_damage(info)
	if shooter.hp > 0:
		shooter.global_position = shooter.spawn_pos
		shooter.velocity = Vector2.ZERO
		if shooter.ball != null and not shooter.ball.is_held:
			shooter.ball.reset_to(shooter.spawn_pos + Vector2(42, -16))
		GameFeel.spawn_ring(get_parent(), shooter.spawn_pos, Color(0.17, 0.90, 0.61), 54.0, 0.3)
		GameFeel.spawn_popup(get_parent(), shooter.spawn_pos + Vector2(0, -44), "CHECKPOINT", Color(0.95, 0.85, 0.45), 14)
	player_spiked.emit(shooter)

func _draw() -> void:
	var count: int = maxi(2, int(width / 22.0))
	var step: float = width / float(count)
	var x0: float = -width * 0.5
	var base_y: float = height * 0.5
	var tip_y: float = -height * 0.5
	# Base oscura
	draw_rect(Rect2(x0, base_y - 6.0, width, 10.0), Color(0.09, 0.04, 0.06, 1.0))
	for i in range(count):
		var sx: float = x0 + float(i) * step
		draw_colored_polygon(PackedVector2Array([
			Vector2(sx + 1.0, base_y - 4.0),
			Vector2(sx + step * 0.5, tip_y),
			Vector2(sx + step - 1.0, base_y - 4.0),
		]), Color(0.16, 0.06, 0.09, 1.0))
		draw_polyline(PackedVector2Array([
			Vector2(sx + 1.0, base_y - 4.0),
			Vector2(sx + step * 0.5, tip_y),
			Vector2(sx + step - 1.0, base_y - 4.0),
		]), hazard_color, 1.8, true)
