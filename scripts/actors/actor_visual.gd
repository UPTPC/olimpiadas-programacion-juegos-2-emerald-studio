class_name ActorVisual
extends Node2D
## Renderizado procedural de siluetas de alto contraste estilo Hollow Knight: Silksong.
## Soporta los 8 estados obligatorios y permite reemplazar por AnimatedSprite2D facilmente.

@export var role: String = "shooter" # "shooter", "goalie", "boss"
@export var body_color: Color = Color(0.05, 0.07, 0.075, 1.0)
@export var cloak_color: Color = Color(0.11, 0.36, 0.29, 1.0)
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)
@export var mask_color: Color = Color(0.94, 0.96, 0.92, 1.0)
@export var use_procedural: bool = true

var anim_state: String = "Idle"
var facing: float = 1.0
var move_speed_ratio: float = 0.0
var charge_ratio: float = 0.0
var shield_active: bool = false
var flash_amount: float = 0.0
var visual_scale: Vector2 = Vector2.ONE
var body_tilt: float = 0.0
var aim_angle: float = 0.0
var phase_level: int = 1
var _time: float = 0.0
var _cape_wave: float = 0.0

func _process(delta: float) -> void:
	_time += delta
	_cape_wave += delta * (4.0 + move_speed_ratio * 10.0)
	flash_amount = maxf(0.0, flash_amount - delta * 5.2)
	visual_scale = visual_scale.lerp(Vector2.ONE, minf(1.0, delta * 14.0))
	queue_redraw()

func trigger_squash(s: Vector2) -> void:
	visual_scale = s

func trigger_flash(strength: float = 1.0) -> void:
	flash_amount = clampf(strength, 0.0, 1.0)

func _draw() -> void:
	if not use_procedural:
		return

	var base_scale: float = 1.28 if role == "boss" else (1.08 if role == "goalie" else 1.0)
	draw_set_transform(Vector2.ZERO, body_tilt, Vector2(visual_scale.x * facing, visual_scale.y) * base_scale)

	var breathe: float = sin(_time * 3.8) * 1.6
	var run_bob: float = absf(sin(_time * 13.0)) * 3.2 * move_speed_ratio
	var offset_y: float = -run_bob + (breathe if anim_state == "Idle" else 0.0)
	if anim_state == "ChargeShot":
		offset_y += 4.0 + sin(_time * 36.0) * 1.2
	elif anim_state == "VictoryDefeat":
		offset_y += sin(_time * 6.0) * 2.0

	var flash_mix: Color = Color.WHITE
	var b_col: Color = body_color.lerp(flash_mix, flash_amount)
	var c_col: Color = cloak_color.lerp(flash_mix, flash_amount)
	var a_col: Color = accent_color.lerp(flash_mix, flash_amount * 0.7)
	var m_col: Color = mask_color.lerp(flash_mix, flash_amount * 0.5)

	# Sombra suave en pies
	draw_shadow_ellipse(Vector2(0, 26), 16.0, 4.5, Color(0, 0, 0, 0.35))

	# Capa dinamica tipo Silksong
	var flare: float = 10.0 + move_speed_ratio * 16.0 + (8.0 if anim_state == "JumpFall" else 0.0)
	var sway: float = sin(_cape_wave) * (4.0 + move_speed_ratio * 5.0)
	var cape := PackedVector2Array([
		Vector2(-8, -14 + offset_y),
		Vector2(8, -14 + offset_y),
		Vector2(12 + move_speed_ratio * 3.0, 12 + offset_y),
		Vector2(2, 16 + offset_y),
		Vector2(-flare - sway * 0.5, 19 + offset_y * 0.6),
		Vector2(-flare - 5.0 - sway, 6 + offset_y * 0.5),
	])
	draw_colored_polygon(cape, c_col)
	draw_polyline(cape, a_col * Color(1, 1, 1, 0.45), 1.4, true)

	# Piernas articuladas
	var leg_swing: float = sin(_time * 13.0) * 8.0 * move_speed_ratio
	if anim_state == "JumpFall":
		leg_swing = 6.0
	draw_line(Vector2(-3, 12 + offset_y), Vector2(-4 - leg_swing, 26), b_col, 4.2, true)
	draw_line(Vector2(4, 12 + offset_y), Vector2(5 + leg_swing, 26), b_col, 4.2, true)

	# Torso estilizado
	var torso := PackedVector2Array([
		Vector2(-9, -12 + offset_y),
		Vector2(9, -12 + offset_y),
		Vector2(11, 12 + offset_y),
		Vector2(-10, 12 + offset_y),
	])
	draw_colored_polygon(torso, b_col)

	# Emblema de pecho
	if role == "boss":
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, -6 + offset_y),
			Vector2(6, 2 + offset_y),
			Vector2(0, 9 + offset_y),
			Vector2(-6, 2 + offset_y),
		]), a_col)
	else:
		draw_circle(Vector2(2, 1 + offset_y), 3.6, a_col)

	# Cabeza / Mascara / Cuernos
	var head_y: float = -22.0 + offset_y
	if anim_state == "Hurt":
		head_y += 2.0
	draw_circle(Vector2(0, head_y), 11.0, m_col)
	if role == "shooter":
		# Cresta elegante tipo aguja/aleta
		draw_colored_polygon(PackedVector2Array([
			Vector2(-6, head_y - 6),
			Vector2(-18, head_y - 18),
			Vector2(-1, head_y - 11),
		]), m_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(1, head_y - 10),
			Vector2(10, head_y - 20),
			Vector2(8, head_y - 7),
		]), m_col)
	else:
		# Corona/yelmo de Portero o Jefe
		var horn_h: float = 22.0 if role == "boss" else 16.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(-10, head_y - 3),
			Vector2(-14, head_y - horn_h),
			Vector2(-3, head_y - 9),
		]), m_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(3, head_y - 9),
			Vector2(14, head_y - horn_h),
			Vector2(10, head_y - 3),
		]), m_col)
		if role == "boss":
			draw_colored_polygon(PackedVector2Array([
				Vector2(-4, head_y - 10),
				Vector2(0, head_y - 27),
				Vector2(4, head_y - 10),
			]), a_col)

	# Ojos / visor expresivo
	var eye_col: Color = a_col if role == "boss" else Color(0.06, 0.08, 0.09, 1.0)
	if anim_state == "StunRecover":
		draw_line(Vector2(1, head_y - 3), Vector2(7, head_y + 2), eye_col, 2.0, true)
		draw_line(Vector2(7, head_y - 3), Vector2(1, head_y + 2), eye_col, 2.0, true)
	elif anim_state == "Hurt":
		draw_line(Vector2(1, head_y), Vector2(8, head_y - 2), eye_col, 2.4, true)
	else:
		draw_circle(Vector2(5, head_y - 1), 3.1, eye_col)
		draw_circle(Vector2(-2, head_y - 1), 2.0, eye_col)

	# Guantelete / bota / brazo de accion
	var hand_pos := Vector2(13, -1 + offset_y)
	if anim_state == "ChargeShot":
		hand_pos = Vector2(-6 - charge_ratio * 6.0, 2 + offset_y)
	elif anim_state == "ShootSave":
		hand_pos = Vector2(21, -4 + offset_y)
	draw_circle(hand_pos, 5.2 if role != "shooter" else 4.2, a_col)

	# Aro de carga
	if charge_ratio > 0.05:
		var r: float = 16.0 + charge_ratio * 22.0
		var ring_c: Color = a_col
		ring_c.a = 0.45 + charge_ratio * 0.5
		draw_arc(Vector2(0, offset_y), r, -PI * 0.5, -PI * 0.5 + TAU * charge_ratio, 28, ring_c, 3.0, true)

	# Escudo frontal del Portero
	if shield_active:
		var sc: Color = a_col
		sc.a = 0.85
		draw_arc(Vector2(14, -2 + offset_y), 26.0, -PI * 0.46, PI * 0.46, 20, sc, 5.5, true)
		draw_arc(Vector2(16, -2 + offset_y), 22.0, -PI * 0.42, PI * 0.42, 16, Color(1, 1, 1, 0.55), 2.0, true)

	# Arco de golpe/atajada en ShootSave
	if anim_state == "ShootSave":
		var slash_c: Color = a_col
		slash_c.a = 0.78
		draw_arc(Vector2(10, -2 + offset_y), 30.0, -PI * 0.45, PI * 0.35, 18, slash_c, 4.0, true)

	# Estrellas de aturdimiento
	if anim_state == "StunRecover":
		for i in range(3):
			var ang: float = _time * 6.5 + float(i) * TAU / 3.0
			var sp := Vector2(cos(ang) * 16.0, head_y - 16.0 + sin(ang) * 4.5)
			draw_circle(sp, 3.2, Color(0.95, 0.85, 0.45, 0.95))

	# Aura de fase 2/3 para Jefe
	if role == "boss" and phase_level >= 2:
		var aura_a: float = 0.25 + 0.14 * sin(_time * (8.0 if phase_level == 3 else 5.0))
		var aura_c: Color = accent_color
		aura_c.a = aura_a
		draw_arc(Vector2(0, -4 + offset_y), 34.0 + sin(_time * 7.0) * 3.0, 0.0, TAU, 28, aura_c, 2.5, true)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_shadow_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(16):
		var a: float = TAU * float(i) / 16.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
