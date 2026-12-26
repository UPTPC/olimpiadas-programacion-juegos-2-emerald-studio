extends Control
## Selector de Nivel de Campana (con desbloqueos y record) y Arenas de Versus.

func _ready() -> void:
	UIStyle.add_backdrop(self)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 38)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	margin.add_child(root)

	UIStyle.add_title(root, "SELECCIÓN DE NIVEL Y ARENA", 32, UIStyle.EMERALD)

	var lbl_c := Label.new()
	lbl_c.text = "CAMPAÑA (1 JUGADOR — POV LANZADOR)"
	lbl_c.add_theme_font_size_override("font_size", 16)
	lbl_c.add_theme_color_override("font_color", UIStyle.GOLD)
	root.add_child(lbl_c)

	var row_c := HBoxContainer.new()
	row_c.add_theme_constant_override("separation", 18)
	root.add_child(row_c)

	for i in range(GameManager.campaign_levels.size()):
		var data := GameManager.get_campaign_level_data(i)
		if data == null:
			continue
		var unlocked: bool = i <= SaveManager.unlocked_level_index
		var accent: Color = data.palette.accent_primary if data.palette != null else UIStyle.EMERALD
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(accent if unlocked else Color(0.3, 0.35, 0.35)))
		row_c.add_child(panel)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		panel.add_child(vb)

		var t := Label.new()
		t.text = "%d. %s" % [i + 1, data.title]
		t.add_theme_font_size_override("font_size", 20)
		t.add_theme_color_override("font_color", accent if unlocked else UIStyle.TEXT_MUTED)
		vb.add_child(t)

		var sub := Label.new()
		sub.text = data.subtitle
		sub.add_theme_font_size_override("font_size", 14)
		sub.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
		vb.add_child(sub)

		var bt: float = SaveManager.get_best_time(data.id)
		var rec := Label.new()
		rec.text = ("Mejor tiempo: %.1fs" % bt) if bt > 0.0 else "Sin completar"
		rec.add_theme_font_size_override("font_size", 13)
		rec.add_theme_color_override("font_color", UIStyle.GOLD if bt > 0.0 else UIStyle.TEXT_MUTED)
		vb.add_child(rec)

		var btn := Button.new()
		btn.text = "Jugar Nivel" if unlocked else "Bloqueado"
		btn.disabled = not unlocked
		UIStyle.style_button(btn, accent, 16)
		var level_idx: int = i
		btn.pressed.connect(func() -> void: GameManager.start_campaign(level_idx))
		vb.add_child(btn)

	var lbl_v := Label.new()
	lbl_v.text = "ARENAS VERSUS (ACCESO DIRECTO P1 VS CPU)"
	lbl_v.add_theme_font_size_override("font_size", 16)
	lbl_v.add_theme_color_override("font_color", UIStyle.GOLD)
	root.add_child(lbl_v)

	var row_v := HBoxContainer.new()
	row_v.add_theme_constant_override("separation", 18)
	root.add_child(row_v)

	for i in range(GameManager.versus_arenas.size()):
		var data := GameManager.get_versus_arena_data(i)
		if data == null:
			continue
		var accent: Color = data.palette.accent_primary if data.palette != null else UIStyle.GOLD
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "Arena: %s" % data.title
		UIStyle.style_button(b, accent, 16)
		var a_idx: int = i
		b.pressed.connect(func() -> void:
			GameManager.start_versus(GameManager.GameMode.VERSUS_CPU, a_idx, GameManager.PlayerRole.SHOOTER)
		)
		row_v.add_child(b)

	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(back_row)
	var back := Button.new()
	back.text = "Volver al Menú"
	back.custom_minimum_size = Vector2(220, 44)
	UIStyle.style_button(back, UIStyle.GOLD, 17)
	back.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_back")
		SceneManager.go_main_menu()
	)
	back_row.add_child(back)
