extends Control
## Panel de Ajustes: Audio (Master, Musica, SFX), Pantalla (Ventana/Completa, VSync) y Controles (consulta + rebind).

var _waiting_action: String = ""
var _rebind_buttons: Dictionary = {}
var _lbl_hint: Label

func _ready() -> void:
	var is_modal: bool = bool(get_meta("is_modal", false))
	if is_modal:
		var dim := ColorRect.new()
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		dim.color = Color(0.01, 0.02, 0.02, 0.78)
		add_child(dim)
	else:
		UIStyle.add_backdrop(self)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 96)
	margin.add_theme_constant_override("margin_right", 96)
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.EMERALD))
	margin.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	panel.add_child(root)

	UIStyle.add_title(root, "AJUSTES", 28, UIStyle.EMERALD)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 28)
	root.add_child(cols)

	# Audio y pantalla
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 12)
	cols.add_child(left)

	_add_head(left, "AUDIO")
	_add_slider(left, "Master", SaveManager.master_volume, func(v: float) -> void:
		SaveManager.master_volume = v
		AudioManager.apply_volumes()
		SaveManager.save_data()
	)
	_add_slider(left, "Música", SaveManager.music_volume, func(v: float) -> void:
		SaveManager.music_volume = v
		AudioManager.apply_volumes()
		SaveManager.save_data()
	)
	_add_slider(left, "SFX", SaveManager.sfx_volume, func(v: float) -> void:
		SaveManager.sfx_volume = v
		AudioManager.apply_volumes()
		AudioManager.play_sfx("ui_move", 0.03, -6.0)
		SaveManager.save_data()
	)

	_add_head(left, "PANTALLA")
	var chk_fs := CheckButton.new()
	chk_fs.text = "Pantalla Completa"
	chk_fs.button_pressed = SaveManager.fullscreen
	chk_fs.toggled.connect(func(on: bool) -> void:
		SaveManager.fullscreen = on
		SaveManager.apply_display_settings()
		SaveManager.save_data()
	)
	left.add_child(chk_fs)

	var chk_vs := CheckButton.new()
	chk_vs.text = "VSync"
	chk_vs.button_pressed = SaveManager.vsync_enabled
	chk_vs.toggled.connect(func(on: bool) -> void:
		SaveManager.vsync_enabled = on
		SaveManager.apply_display_settings()
		SaveManager.save_data()
	)
	left.add_child(chk_vs)

	var t_row := HBoxContainer.new()
	t_row.add_theme_constant_override("separation", 10)
	left.add_child(t_row)
	var t_lbl := Label.new()
	t_lbl.text = "Controles táctiles"
	t_row.add_child(t_lbl)
	var t_opt := OptionButton.new()
	t_opt.add_item("Auto (móvil)", 0)
	t_opt.add_item("Siempre visibles", 1)
	t_opt.add_item("Ocultos", 2)
	var modes: Array[String] = ["auto", "on", "off"]
	t_opt.selected = maxi(0, modes.find(SaveManager.touch_controls_mode))
	t_opt.item_selected.connect(func(idx: int) -> void:
		SaveManager.touch_controls_mode = modes[clampi(idx, 0, 2)]
		SaveManager.save_data()
		SaveManager.settings_changed.emit()
	)
	t_row.add_child(t_opt)

	# Controles / Rebind
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	cols.add_child(right)

	_add_head(right, "CONTROLES (Clic para reasignar tecla)")
	_lbl_hint = Label.new()
	_lbl_hint.text = "El soporte de ratón (P1) y gamepads (0/1) permanece activo."
	_lbl_hint.add_theme_font_size_override("font_size", 12)
	_lbl_hint.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	right.add_child(_lbl_hint)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)

	var pretty: Dictionary = {
		"p1_left": "P1 Izquierda", "p1_right": "P1 Derecha", "p1_jump": "P1 Saltar",
		"p1_action": "P1 Disparo / Atajar", "p1_secondary": "P1 Recall / Escudo", "p1_special": "P1 Efecto / Dash",
		"p2_left": "P2 Izquierda", "p2_right": "P2 Derecha", "p2_jump": "P2 Saltar",
		"p2_action": "P2 Disparo / Atajar", "p2_secondary": "P2 Recall / Escudo", "p2_special": "P2 Efecto / Dash",
	}
	for act in SaveManager.REBINDABLE_ACTIONS:
		var l := Label.new()
		l.text = str(pretty.get(act, act))
		l.add_theme_font_size_override("font_size", 13)
		grid.add_child(l)
		var b := Button.new()
		b.text = SaveManager.get_action_key_label(act)
		b.custom_minimum_size = Vector2(140, 32)
		UIStyle.style_button(b, UIStyle.GOLD, 13)
		var action_key: String = act
		b.pressed.connect(func() -> void:
			_waiting_action = action_key
			_lbl_hint.text = "Pulsa la nueva tecla para: %s (Esc cancela)" % str(pretty.get(action_key, action_key))
		)
		grid.add_child(b)
		_rebind_buttons[act] = b

	var btn_reset := Button.new()
	btn_reset.text = "Restablecer controles"
	UIStyle.style_button(btn_reset, UIStyle.CRIMSON, 14)
	btn_reset.pressed.connect(func() -> void:
		SaveManager.reset_rebinds()
		_refresh_rebinds()
	)
	right.add_child(btn_reset)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(footer)
	var btn_close := Button.new()
	btn_close.text = "Cerrar" if is_modal else "Guardar y Volver"
	btn_close.custom_minimum_size = Vector2(220, 44)
	UIStyle.style_button(btn_close, UIStyle.EMERALD, 17)
	btn_close.pressed.connect(func() -> void:
		SaveManager.save_data()
		if is_modal:
			SceneManager.close_top_modal()
		else:
			SceneManager.go_main_menu()
	)
	footer.add_child(btn_close)

func _unhandled_input(event: InputEvent) -> void:
	if _waiting_action.is_empty():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		if kev.physical_keycode != KEY_ESCAPE:
			SaveManager.rebind_action(_waiting_action, kev.physical_keycode)
		_waiting_action = ""
		_lbl_hint.text = "Control actualizado. El ratón y gamepads siguen activos."
		_refresh_rebinds()
		get_viewport().set_input_as_handled()

func _refresh_rebinds() -> void:
	for act in _rebind_buttons.keys():
		(_rebind_buttons[act] as Button).text = SaveManager.get_action_key_label(act)

func _add_head(parent: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", UIStyle.GOLD)
	parent.add_child(l)

func _add_slider(parent: Control, label_txt: String, initial: float, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var l := Label.new()
	l.text = label_txt
	l.custom_minimum_size = Vector2(90, 0)
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = initial
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sl)
	var val := Label.new()
	val.text = "%d%%" % int(round(initial * 100.0))
	val.custom_minimum_size = Vector2(46, 0)
	row.add_child(val)
	sl.value_changed.connect(func(v: float) -> void:
		val.text = "%d%%" % int(round(v * 100.0))
		on_change.call(v)
	)
