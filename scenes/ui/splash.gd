extends Control
## Splash / Logo animado de Emerald Studio (saltable con tecla o clic).

var _t: float = 0.0
var _done: bool = false

func _ready() -> void:
	AudioManager.play_music(-1)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.055, 0.052, 1.0)
	add_child(bg)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.offset_left = -300
	vbox.offset_right = 300
	vbox.offset_top = 80
	vbox.offset_bottom = 220
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)

	UIStyle.add_title(vbox, "EMERALD STUDIO", 40, UIStyle.EMERALD)
	var sub := Label.new()
	sub.text = "PRESENTA  •  Pulsa cualquier tecla para saltar"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	vbox.add_child(sub)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= 2.6 and not _done:
		_finish()

func _input(event: InputEvent) -> void:
	if _done:
		return
	if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventJoypadButton and event.pressed):
		_finish()

func _finish() -> void:
	_done = true
	AudioManager.play_sfx("ui_confirm", 0.02, -6.0)
	SceneManager.go_main_menu()

func _draw() -> void:
	var c := Vector2(640, 290)
	var s: float = clampf(_t * 1.6, 0.0, 1.0)
	var r: float = lerpf(10.0, 88.0, 1.0 - pow(1.0 - s, 3.0))
	draw_arc(c, r + 18.0, 0.0, TAU, 48, Color(0.17, 0.90, 0.61, 0.25 * s), 2.5, true)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -r),
		c + Vector2(r * 0.72, 0),
		c + Vector2(0, r),
		c + Vector2(-r * 0.72, 0),
	]), Color(0.08, 0.24, 0.20, 0.95))
	draw_polyline(PackedVector2Array([
		c + Vector2(0, -r),
		c + Vector2(r * 0.72, 0),
		c + Vector2(0, r),
		c + Vector2(-r * 0.72, 0),
		c + Vector2(0, -r),
	]), UIStyle.EMERALD, 4.0, true)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -r * 0.68),
		c + Vector2(r * 0.44, 0),
		c + Vector2(0, r * 0.68),
		c + Vector2(-r * 0.44, 0),
	]), UIStyle.EMERALD)
	draw_circle(c, r * 0.16, Color(0.05, 0.08, 0.08))
	draw_arc(c, r * 0.16, 0.0, TAU, 20, UIStyle.GOLD, 2.5, true)
