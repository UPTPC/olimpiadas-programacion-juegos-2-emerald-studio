class_name EndScreen
extends CanvasLayer
## Pantalla de Fin de partida: Victoria / Derrota / Empate con estadisticas basicas.

var _root: Control
var _title: Label
var _stats: Label
var _btn_next: Button

func _ready() -> void:
	layer = 70
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.035, 0.035, 0.80)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.GOLD))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	_title = UIStyle.add_title(vb, "VICTORIA", 36, UIStyle.EMERALD)

	_stats = Label.new()
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats.add_theme_font_size_override("font_size", 16)
	_stats.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	vb.add_child(_stats)

	_btn_next = Button.new()
	_btn_next.text = "Siguiente Nivel"
	UIStyle.style_button(_btn_next, UIStyle.EMERALD, 17)
	_btn_next.pressed.connect(func() -> void:
		get_tree().paused = false
		GameManager.start_next_campaign_level()
	)
	vb.add_child(_btn_next)

	var b_retry := Button.new()
	b_retry.text = "Reintentar"
	UIStyle.style_button(b_retry, UIStyle.GOLD, 16)
	b_retry.pressed.connect(func() -> void:
		get_tree().paused = false
		GameManager.restart_current()
	)
	vb.add_child(b_retry)

	var b_menu := Button.new()
	b_menu.text = "Volver al Menú"
	UIStyle.style_button(b_menu, UIStyle.CRIMSON, 16)
	b_menu.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.go_main_menu()
	)
	vb.add_child(b_menu)

func show_result(outcome: GameManager.MatchOutcome, heading: String) -> void:
	_title.text = heading
	var col: Color = UIStyle.EMERALD
	if outcome == GameManager.MatchOutcome.DEFEAT:
		col = UIStyle.CRIMSON
	elif outcome == GameManager.MatchOutcome.DRAW:
		col = UIStyle.GOLD
	_title.add_theme_color_override("font_color", col)

	var extra: String = ""
	if GameManager.current_mode != GameManager.GameMode.CAMPAIGN:
		extra = "Marcador Final: %d — %d\n" % [GameManager.p1_score, GameManager.p2_score]
	_stats.text = "%sTiempo: %.1fs\nTiros realizados: %d\nAtajadas: %d\nContraataques: %d\nEnemigos derrotados: %d" % [
		extra,
		GameManager.elapsed_time,
		GameManager.shots_fired,
		GameManager.saves_made,
		GameManager.counters_landed,
		GameManager.enemies_defeated,
	]
	_btn_next.visible = (outcome == GameManager.MatchOutcome.VICTORY and GameManager.has_next_campaign_level())
	_root.visible = true
	get_tree().paused = true
