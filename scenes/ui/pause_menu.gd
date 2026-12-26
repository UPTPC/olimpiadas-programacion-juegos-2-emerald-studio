class_name PauseMenu
extends CanvasLayer
## Menu de Pausa: Reanudar, Reiniciar, Ayuda Rapida (modal), Ajustes (modal), Volver al Menu.

signal resumed

var _root: Control

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.04, 0.04, 0.72)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 0)
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.EMERALD))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	UIStyle.add_title(vb, "PAUSA", 30, UIStyle.EMERALD)

	var b_resume := Button.new()
	b_resume.text = "Reanudar"
	UIStyle.style_button(b_resume, UIStyle.EMERALD, 17)
	b_resume.pressed.connect(close_pause)
	vb.add_child(b_resume)

	var b_restart := Button.new()
	b_restart.text = "Reiniciar Nivel / Ronda"
	UIStyle.style_button(b_restart, UIStyle.GOLD, 16)
	b_restart.pressed.connect(func() -> void:
		get_tree().paused = false
		GameManager.restart_current()
	)
	vb.add_child(b_restart)

	var b_help := Button.new()
	b_help.text = "Ayuda Rápida"
	UIStyle.style_button(b_help, UIStyle.EMERALD, 16)
	b_help.pressed.connect(func() -> void: SceneManager.open_modal(SceneManager.SCENE_HELP))
	vb.add_child(b_help)

	var b_settings := Button.new()
	b_settings.text = "Ajustes"
	UIStyle.style_button(b_settings, UIStyle.EMERALD, 16)
	b_settings.pressed.connect(func() -> void: SceneManager.open_modal(SceneManager.SCENE_SETTINGS))
	vb.add_child(b_settings)

	var b_menu := Button.new()
	b_menu.text = "Volver al Menú"
	UIStyle.style_button(b_menu, UIStyle.CRIMSON, 16)
	b_menu.pressed.connect(func() -> void:
		get_tree().paused = false
		SceneManager.go_main_menu()
	)
	vb.add_child(b_menu)

func toggle_pause() -> void:
	if SceneManager.has_open_modal():
		SceneManager.close_top_modal()
		return
	if _root.visible:
		close_pause()
	else:
		open_pause()

func open_pause() -> void:
	_root.visible = true
	get_tree().paused = true
	AudioManager.play_sfx("ui_confirm", 0.02, -8.0)

func close_pause() -> void:
	_root.visible = false
	get_tree().paused = false
	AudioManager.play_sfx("ui_back", 0.02, -8.0)
	resumed.emit()
