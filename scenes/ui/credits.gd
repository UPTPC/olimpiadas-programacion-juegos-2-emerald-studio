extends Control
## Pantalla de Creditos — Emerald Studio.

func _ready() -> void:
	UIStyle.add_backdrop(self)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 420)
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.GOLD))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)

	UIStyle.add_title(vb, "CRÉDITOS", 34, UIStyle.GOLD)
	var body := Label.new()
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.text = "Goalie Simulator - Smaragdus\n\nDesarrollado por Emerald Studio\nMotor: Godot 4.7.2-stable (GDScript / GL Compatibility)\n\nArte vectorial y audio ambiental: síntesis procedural interna\nLista para reemplazo modular en res://assets/"
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	vb.add_child(body)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(row)
	var back := Button.new()
	back.text = "Volver al Menú"
	back.custom_minimum_size = Vector2(220, 44)
	UIStyle.style_button(back, UIStyle.EMERALD, 17)
	back.pressed.connect(func() -> void: SceneManager.go_main_menu())
	row.add_child(back)
