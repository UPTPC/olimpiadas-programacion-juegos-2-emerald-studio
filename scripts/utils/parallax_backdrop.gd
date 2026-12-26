class_name ParallaxBackdrop
extends Node2D
## Fondo atmosferico procedural inspirado en Silksong: cielo degradado,
## siluetas arquitectonicas/industriales/ciberneticas, particulas y vitrales.

var palette: PaletteData = null
var _t: float = 0.0
var _motes: Array[Vector2] = []

func _ready() -> void:
	z_index = -50
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in range(44):
		_motes.append(Vector2(rng.randf_range(0.0, 1280.0), rng.randf_range(0.0, 720.0)))

func apply_palette(p: PaletteData) -> void:
	palette = p
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	for i in range(_motes.size()):
		_motes[i].y -= (14.0 + float(i % 5) * 4.0) * delta
		_motes[i].x += sin(_t * 0.7 + float(i)) * 8.0 * delta
		if _motes[i].y < -12.0:
			_motes[i].y = 732.0
	queue_redraw()

func _draw() -> void:
	if palette == null:
		palette = load("res://resources/palettes/emerald_citadel.tres") as PaletteData
	var vp := Vector2(1280, 720)
	# Degradado de cielo
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(vp.x, 0), Vector2(vp.x, vp.y), Vector2(0, vp.y)
	]), palette.sky_top)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, vp.y * 0.36), Vector2(vp.x, vp.y * 0.36), Vector2(vp.x, vp.y), Vector2(0, vp.y)
	]), palette.sky_bottom)

	# Siluetas lejanas
	match palette.music_theme_id:
		0: # Ciudadela Esmeralda: arcos y agujas goticas
			for i in range(7):
				var x: float = float(i) * 200.0 - 40.0
				draw_rect(Rect2(x, 120.0 + float((i * 37) % 120), 120, 600), palette.far_silhouette)
				draw_colored_polygon(PackedVector2Array([
					Vector2(x + 12, 160), Vector2(x + 60, 40), Vector2(x + 108, 160)
				]), palette.far_silhouette)
				# Vitral esmeralda brillante
				var vc := palette.accent_primary
				vc.a = 0.16 + 0.05 * sin(_t * 1.4 + float(i))
				draw_rect(Rect2(x + 48, 220 + float((i % 3) * 40), 24, 150), vc)
		1: # Forja Cobalto: engranajes gigantes y chimeneas
			for i in range(5):
				var cx: float = 160.0 + float(i) * 260.0
				var cy: float = 260.0 + float((i % 2) * 140)
				var r: float = 110.0 if i % 2 == 0 else 76.0
				draw_arc(Vector2(cx, cy), r, 0.0, TAU, 24, palette.far_silhouette, 22.0, true)
				for t_idx in range(10):
					var ang: float = _t * (0.22 if i % 2 == 0 else -0.3) + float(t_idx) * TAU / 10.0
					var p0 := Vector2(cx, cy) + Vector2(cos(ang), sin(ang)) * (r - 12.0)
					var p1 := Vector2(cx, cy) + Vector2(cos(ang), sin(ang)) * (r + 18.0)
					draw_line(p0, p1, palette.mid_silhouette, 10.0)
		_: # Nexo Cibernetico Carmesi: grilla en perspectiva y nodos
			var gc := palette.accent_primary
			gc.a = 0.13
			for i in range(14):
				var x: float = float(i) * 100.0
				draw_line(Vector2(x, 0), Vector2(x, vp.y), gc, 1.0)
			for j in range(9):
				var y: float = float(j) * 90.0
				draw_line(Vector2(0, y), Vector2(vp.x, y), gc, 1.0)

	# Siluetas medias
	for i in range(9):
		var bx: float = float(i) * 155.0 - 20.0
		var bh: float = 160.0 + float((i * 53) % 180)
		draw_rect(Rect2(bx, vp.y - bh, 118, bh), palette.mid_silhouette)

	# Particulas ambientales flotantes
	for m in _motes:
		draw_circle(m, 2.3, palette.ambient_particle_color)
