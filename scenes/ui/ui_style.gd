class_name UIStyle
extends RefCounted
## Paleta y constructor de estilos consistentes Smaragdus / Emerald Studio para toda la UI.

const BG_DARK: Color = Color(0.045, 0.072, 0.07, 1.0)
const BG_PANEL: Color = Color(0.075, 0.118, 0.112, 0.94)
const EMERALD: Color = Color(0.17, 0.90, 0.61, 1.0)
const JADE: Color = Color(0.08, 0.25, 0.21, 1.0)
const GOLD: Color = Color(0.91, 0.82, 0.61, 1.0)
const CRIMSON: Color = Color(0.94, 0.29, 0.40, 1.0)
const TEXT_MAIN: Color = Color(0.93, 0.97, 0.95, 1.0)
const TEXT_MUTED: Color = Color(0.62, 0.72, 0.69, 1.0)

static func make_panel_style(border_color: Color = EMERALD, bg_color: Color = BG_PANEL) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	return sb

static func style_button(btn: Button, accent: Color = EMERALD, font_size: int = 18) -> void:
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", TEXT_MAIN)
	btn.add_theme_color_override("font_hover_color", Color(0.03, 0.07, 0.06))
	btn.add_theme_color_override("font_pressed_color", Color(0.03, 0.07, 0.06))
	btn.custom_minimum_size = Vector2(btn.custom_minimum_size.x, 42)
	btn.focus_mode = Control.FOCUS_ALL

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.145, 0.135, 0.92)
	normal.border_color = accent * Color(1, 1, 1, 0.55)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)
	normal.content_margin_left = 18
	normal.content_margin_right = 18

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = accent
	hover.border_color = Color(0.92, 1.0, 0.96)

	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = accent.darkened(0.18)

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.08, 0.1, 0.1, 0.55)
	disabled.border_color = Color(0.28, 0.34, 0.33, 0.45)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_move", 0.04, -10.0))
	btn.pressed.connect(func() -> void: AudioManager.play_sfx("ui_confirm", 0.03, -6.0))

static func add_title(parent: Control, text: String, size: int = 34, col: Color = EMERALD) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.04))
	lbl.add_theme_constant_override("outline_size", 4)
	parent.add_child(lbl)
	return lbl

static func add_backdrop(root: Control) -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = BG_DARK
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var bd := ParallaxBackdrop.new()
	bd.z_index = 0
	root.add_child(bd)
	root.move_child(bd, 1)
