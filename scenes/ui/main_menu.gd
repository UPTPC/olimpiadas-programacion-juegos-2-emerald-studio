extends Control
## Menu principal de Goalie Simulator - Smaragdus.

func _ready() -> void:
	AudioManager.play_music(-1)
	UIStyle.add_backdrop(self)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 72)
	margin.add_theme_constant_override("margin_top", 44)
	margin.add_theme_constant_override("margin_right", 72)
	margin.add_theme_constant_override("margin_bottom", 44)
	add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 40)
	margin.add_child(hbox)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(400, 0)
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 10)
	hbox.add_child(left)

	var brand := Label.new()
	brand.text = "EMERALD STUDIO"
	brand.add_theme_font_size_override("font_size", 14)
	brand.add_theme_color_override("font_color", UIStyle.GOLD)
	left.add_child(brand)

	var title := Label.new()
	title.text = "GOALIE SIMULATOR\nSMARAGDUS"
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", UIStyle.EMERALD)
	title.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.04))
	title.add_theme_constant_override("outline_size", 5)
	left.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	left.add_child(spacer)

	var btn_campaign := _make_btn(left, "Campaña (1J)", UIStyle.EMERALD)
	btn_campaign.pressed.connect(func() -> void: GameManager.start_campaign(0))

	var btn_versus := _make_btn(left, "Versus Local (CPU / 2J)", UIStyle.GOLD)
	btn_versus.pressed.connect(func() -> void: SceneManager.change_scene(SceneManager.SCENE_VERSUS_SETUP))

	var btn_select := _make_btn(left, "Selección de Nivel / Arena", UIStyle.EMERALD)
	btn_select.pressed.connect(func() -> void: SceneManager.change_scene(SceneManager.SCENE_LEVEL_SELECT))

	var btn_gym := _make_btn(left, "Gimnasio de Pruebas", Color(0.32, 0.84, 0.98))
	btn_gym.pressed.connect(func() -> void:
		GameManager.current_mode = GameManager.GameMode.CAMPAIGN
		GameManager.reset_match_stats()
		SceneManager.change_scene(SceneManager.SCENE_TEST_GYM)
	)

	var btn_help := _make_btn(left, "Ayuda / Cómo Jugar", UIStyle.EMERALD)
	btn_help.pressed.connect(func() -> void: SceneManager.change_scene(SceneManager.SCENE_HELP))

	var btn_settings := _make_btn(left, "Ajustes", UIStyle.EMERALD)
	btn_settings.pressed.connect(func() -> void: SceneManager.change_scene(SceneManager.SCENE_SETTINGS))

	var btn_credits := _make_btn(left, "Créditos", UIStyle.GOLD)
	btn_credits.pressed.connect(func() -> void: SceneManager.change_scene(SceneManager.SCENE_CREDITS))

	var btn_quit := _make_btn(left, "Salir", UIStyle.CRIMSON)
	btn_quit.pressed.connect(func() -> void: get_tree().quit())

	btn_campaign.grab_focus()

	# Panel derecho informativo
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_child(right)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.EMERALD * Color(1, 1, 1, 0.5)))
	right.add_child(card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	card.add_child(cv)

	var ct := Label.new()
	ct.text = "Tres Mundos • Un Solo Balón"
	ct.add_theme_font_size_override("font_size", 22)
	ct.add_theme_color_override("font_color", UIStyle.GOLD)
	cv.add_child(ct)

	var desc := Label.new()
	desc.text = "• Ciudadela Esmeralda — vitrales, piedra y plataformas.\n• Forja Cobalto — engranajes móviles y escudos.\n• Nexo Cibernético Carmesí — láseres y plataformas efímeras.\n\nProgreso guardado automáticamente.\nNiveles desbloqueados: %d / 3" % (SaveManager.unlocked_level_index + 1)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 15)
	desc.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	cv.add_child(desc)

func _make_btn(parent: Control, label: String, accent: Color) -> Button:
	var b := Button.new()
	b.text = label
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	UIStyle.style_button(b, accent, 17)
	parent.add_child(b)
	return b
