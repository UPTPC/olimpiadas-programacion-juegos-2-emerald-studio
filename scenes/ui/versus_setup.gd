extends Control
## Selector de modo Versus Local (P1 vs CPU / P1 vs P2), rol de P1 (Lanzador/Portero) y arena.

var selected_mode: GameManager.GameMode = GameManager.GameMode.VERSUS_CPU
var selected_role: GameManager.PlayerRole = GameManager.PlayerRole.SHOOTER
var selected_arena: int = 0

var _lbl_summary: Label
var _preview_rect: ColorRect
var _preview_label: Label
var _btn_cpu: Button
var _btn_p2: Button
var _btn_shooter: Button
var _btn_goalie: Button
var _arena_buttons: Array[Button] = []

func _ready() -> void:
	UIStyle.add_backdrop(self)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 68)
	margin.add_theme_constant_override("margin_right", 68)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 38)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 18)
	margin.add_child(root)

	UIStyle.add_title(root, "VERSUS LOCAL", 34, UIStyle.GOLD)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 28)
	root.add_child(cols)

	# Columna de opciones
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.GOLD))
	cols.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	_add_section_label(vb, "1. Oponente")
	var m_row := HBoxContainer.new()
	m_row.add_theme_constant_override("separation", 12)
	vb.add_child(m_row)
	_btn_cpu = Button.new()
	_btn_cpu.text = "P1 vs CPU"
	_btn_cpu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_button(_btn_cpu, UIStyle.EMERALD, 16)
	_btn_cpu.pressed.connect(func() -> void:
		selected_mode = GameManager.GameMode.VERSUS_CPU
		_refresh_ui()
	)
	m_row.add_child(_btn_cpu)
	_btn_p2 = Button.new()
	_btn_p2.text = "P1 vs P2 (Local)"
	_btn_p2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_button(_btn_p2, UIStyle.GOLD, 16)
	_btn_p2.pressed.connect(func() -> void:
		selected_mode = GameManager.GameMode.VERSUS_P2
		_refresh_ui()
	)
	m_row.add_child(_btn_p2)

	_add_section_label(vb, "2. Rol de Jugador 1 (el rival toma el otro)")
	var r_row := HBoxContainer.new()
	r_row.add_theme_constant_override("separation", 12)
	vb.add_child(r_row)
	_btn_shooter = Button.new()
	_btn_shooter.text = "Lanzador"
	_btn_shooter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_button(_btn_shooter, UIStyle.EMERALD, 16)
	_btn_shooter.pressed.connect(func() -> void:
		selected_role = GameManager.PlayerRole.SHOOTER
		_refresh_ui()
	)
	r_row.add_child(_btn_shooter)
	_btn_goalie = Button.new()
	_btn_goalie.text = "Portero"
	_btn_goalie.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_button(_btn_goalie, UIStyle.GOLD, 16)
	_btn_goalie.pressed.connect(func() -> void:
		selected_role = GameManager.PlayerRole.GOALIE
		_refresh_ui()
	)
	r_row.add_child(_btn_goalie)

	_add_section_label(vb, "3. Arena Temática")
	for i in range(GameManager.versus_arenas.size()):
		var data := GameManager.get_versus_arena_data(i)
		var b := Button.new()
		b.text = data.title if data != null else "Arena %d" % (i + 1)
		UIStyle.style_button(b, data.palette.accent_primary if data and data.palette else UIStyle.EMERALD, 15)
		var idx: int = i
		b.pressed.connect(func() -> void:
			selected_arena = idx
			_refresh_ui()
		)
		vb.add_child(b)
		_arena_buttons.append(b)

	# Columna vista previa
	var prev_panel := PanelContainer.new()
	prev_panel.custom_minimum_size = Vector2(440, 0)
	prev_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.EMERALD))
	cols.add_child(prev_panel)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 14)
	prev_panel.add_child(pv)

	_add_section_label(pv, "Vista Previa de Arena")
	_preview_rect = ColorRect.new()
	_preview_rect.custom_minimum_size = Vector2(0, 190)
	pv.add_child(_preview_rect)

	_preview_label = Label.new()
	_preview_label.set_anchors_preset(Control.PRESET_CENTER)
	_preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preview_label.add_theme_font_size_override("font_size", 22)
	_preview_rect.add_child(_preview_label)

	_lbl_summary = Label.new()
	_lbl_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_summary.add_theme_font_size_override("font_size", 15)
	_lbl_summary.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	pv.add_child(_lbl_summary)

	var rules := Label.new()
	rules.text = "Reglas: Al mejor de 5 rondas (primero en 3 puntos).\nReloj: 60s por ronda. Empate si termina igualado.\nDespeje de contraataque del Portero daña al Lanzador."
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.add_theme_font_size_override("font_size", 13)
	rules.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	pv.add_child(rules)

	# Botones inferiores
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 20)
	root.add_child(footer)

	var back := Button.new()
	back.text = "Volver"
	back.custom_minimum_size = Vector2(180, 46)
	UIStyle.style_button(back, UIStyle.CRIMSON, 17)
	back.pressed.connect(func() -> void: SceneManager.go_main_menu())
	footer.add_child(back)

	var play := Button.new()
	play.text = "¡COMENZAR PARTIDO!"
	play.custom_minimum_size = Vector2(260, 46)
	UIStyle.style_button(play, UIStyle.EMERALD, 18)
	play.pressed.connect(func() -> void: GameManager.start_versus(selected_mode, selected_arena, selected_role))
	footer.add_child(play)

	_refresh_ui()

func _add_section_label(parent: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", UIStyle.GOLD)
	parent.add_child(l)

func _refresh_ui() -> void:
	var arena := GameManager.get_versus_arena_data(selected_arena)
	if arena != null and arena.palette != null:
		_preview_rect.color = arena.palette.sky_bottom
		_preview_label.text = arena.title
		_preview_label.add_theme_color_override("font_color", arena.palette.accent_primary)
	var mode_txt: String = "P1 vs CPU" if selected_mode == GameManager.GameMode.VERSUS_CPU else "P1 vs P2 (Teclado compartido / Gamepads)"
	var r1: String = "Lanzador" if selected_role == GameManager.PlayerRole.SHOOTER else "Portero"
	var r2: String = "Portero" if selected_role == GameManager.PlayerRole.SHOOTER else "Lanzador"
	var opp_lbl: String = "CPU" if selected_mode == GameManager.GameMode.VERSUS_CPU else "P2"
	_lbl_summary.text = "Modo: %s\nP1: %s  |  %s: %s\nArena: %s" % [mode_txt, r1, opp_lbl, r2, arena.title if arena else "—"]
	_btn_cpu.modulate = Color.WHITE if selected_mode == GameManager.GameMode.VERSUS_CPU else Color(0.65, 0.72, 0.7)
	_btn_p2.modulate = Color.WHITE if selected_mode == GameManager.GameMode.VERSUS_P2 else Color(0.65, 0.72, 0.7)
	_btn_shooter.modulate = Color.WHITE if selected_role == GameManager.PlayerRole.SHOOTER else Color(0.65, 0.72, 0.7)
	_btn_goalie.modulate = Color.WHITE if selected_role == GameManager.PlayerRole.GOALIE else Color(0.65, 0.72, 0.7)
	for i in range(_arena_buttons.size()):
		_arena_buttons[i].modulate = Color.WHITE if i == selected_arena else Color(0.65, 0.72, 0.7)
