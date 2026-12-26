class_name GameFeel
extends RefCounted
## Utilidades de game feel: hitstop, screen shake, chispas de particulas y textos flotantes.

static var _hitstop_active: bool = false

static func hitstop(tree: SceneTree, duration: float = 0.055, time_scale: float = 0.06) -> void:
	if tree == null or _hitstop_active or duration <= 0.0:
		return
	_hitstop_active = true
	var prev_scale: float = Engine.time_scale
	Engine.time_scale = time_scale
	await tree.create_timer(duration, true, false, true).timeout
	if not tree.paused:
		Engine.time_scale = prev_scale
	else:
		Engine.time_scale = 1.0
	_hitstop_active = false

static func shake(tree: SceneTree, intensity: float = 8.0, duration: float = 0.18) -> void:
	if tree == null:
		return
	var cam: Node = tree.get_first_node_in_group("game_camera")
	if cam != null and cam.has_method("add_shake"):
		cam.call("add_shake", intensity, duration)

static func spawn_burst(parent: Node, pos: Vector2, color: Color, count: int = 12, speed: float = 240.0, size: float = 4.0) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = count
	p.lifetime = 0.38
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 420.0)
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size * 1.25
	p.color = color
	parent.add_child(p)
	p.emitting = true
	var t := parent.get_tree().create_timer(0.65)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)

static func spawn_ring(parent: Node, pos: Vector2, color: Color, radius_end: float = 64.0, duration: float = 0.25) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var ring := _ShockRing.new()
	ring.position = pos
	ring.ring_color = color
	ring.radius_end = radius_end
	ring.duration = duration
	parent.add_child(ring)

static func spawn_popup(parent: Node, pos: Vector2, text: String, color: Color = Color.WHITE, font_size: int = 18) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos + Vector2(-48, -24)
	lbl.custom_minimum_size = Vector2(96, 24)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.05, 0.95))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.z_index = 40
	parent.add_child(lbl)
	var tw := parent.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 46.0, 0.65).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65).set_delay(0.12)
	tw.finished.connect(func() -> void:
		if is_instance_valid(lbl):
			lbl.queue_free()
	)

class _ShockRing extends Node2D:
	var ring_color: Color = Color.WHITE
	var radius_end: float = 64.0
	var duration: float = 0.25
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		if _t >= duration:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var u: float = clampf(_t / duration, 0.0, 1.0)
		var r: float = lerpf(8.0, radius_end, 1.0 - pow(1.0 - u, 3.0))
		var c: Color = ring_color
		c.a = (1.0 - u) * 0.9
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, c, lerpf(5.0, 1.0, u), true)
