class_name GameHUD
extends CanvasLayer
## HUD en partida: vida/escudo, energia de carga, indicador Recall,
## marcador/rondas/reloj (Versus) y barra/fase del jefe (Campana).

var _hp_bar: ProgressBar
var _hp_label: Label
var _charge_bar: ProgressBar
var _recall_bar: ProgressBar
var _center_label: Label
var _boss_box: VBoxContainer
var _boss_label: Label
var _boss_bar: ProgressBar
var _banner_label: Label
var _mode_label: Label
var _timer_label: Label
var _p2_bar: ProgressBar
var _critical_box: PanelContainer
var _critical_label: Label
var _critical_sub: Label

func _ready() -> void:
	layer = 20
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Panel superior izquierdo (Jugador / Lanzador)
	var left_panel := PanelContainer.new()
	left_panel.position = Vector2(20, 16)
	left_panel.custom_minimum_size = Vector2(250, 0)
	left_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.EMERALD * Color(1, 1, 1, 0.7), Color(0.04, 0.08, 0.08, 0.76)))
	root.add_child(left_panel)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 5)
	left_panel.add_child(lv)

	_hp_label = Label.new()
	_hp_label.text = "VIDA  5 / 5"
	_hp_label.add_theme_font_size_override("font_size", 13)
	_hp_label.add_theme_color_override("font_color", UIStyle.EMERALD)
	lv.add_child(_hp_label)
	_hp_bar = _make_bar(UIStyle.EMERALD, 14)
	lv.add_child(_hp_bar)

	var cl := Label.new()
	cl.text = "CARGA / ENERGÍA"
	cl.add_theme_font_size_override("font_size", 11)
	cl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	lv.add_child(cl)
	_charge_bar = _make_bar(UIStyle.GOLD, 9)
	_charge_bar.value = 0.0
	lv.add_child(_charge_bar)

	var rl := Label.new()
	rl.text = "RECALL (G / Clic Der.)"
	rl.add_theme_font_size_override("font_size", 11)
	rl.add_theme_color_override("font_color", UIStyle.TEXT_MUTED)
	lv.add_child(rl)
	_recall_bar = _make_bar(Color(0.32, 0.88, 1.0), 6)
	_recall_bar.value = 100.0
	lv.add_child(_recall_bar)

	# Centro superior (Titulo de nivel o marcador Versus)
	var center_box := VBoxContainer.new()
	center_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	center_box.offset_left = -220
	center_box.offset_right = 220
	center_box.offset_top = 14
	center_box.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(center_box)

	_mode_label = Label.new()
	_mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_label.add_theme_font_size_override("font_size", 13)
	_mode_label.add_theme_color_override("font_color", UIStyle.GOLD)
	center_box.add_child(_mode_label)

	_center_label = Label.new()
	_center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center_label.add_theme_font_size_override("font_size", 24)
	_center_label.add_theme_color_override("font_color", UIStyle.TEXT_MAIN)
	_center_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.04))
	_center_label.add_theme_constant_override("outline_size", 4)
	center_box.add_child(_center_label)

	_timer_label = Label.new()
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.add_theme_font_size_override("font_size", 15)
	_timer_label.add_theme_color_override("font_color", UIStyle.EMERALD)
	center_box.add_child(_timer_label)

	# Barra superior derecha (Escudo Portero / Rival en Versus)
	var right_panel := PanelContainer.new()
	right_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right_panel.offset_left = -250
	right_panel.offset_right = -20
	right_panel.offset_top = 16
	right_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.GOLD * Color(1, 1, 1, 0.65), Color(0.04, 0.08, 0.08, 0.72)))
	root.add_child(right_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 5)
	right_panel.add_child(rv)
	var p2l := Label.new()
	p2l.text = "ESCUDO GUARDIÁN  •  [Esc] Pausa"
	p2l.add_theme_font_size_override("font_size", 11)
	p2l.add_theme_color_override("font_color", UIStyle.GOLD)
	rv.add_child(p2l)
	_p2_bar = _make_bar(UIStyle.GOLD, 10)
	_p2_bar.value = 100.0
	rv.add_child(_p2_bar)

	# Barra inferior del Jefe (solo visible al activarse combate)
	_boss_box = VBoxContainer.new()
	_boss_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_boss_box.offset_left = -310
	_boss_box.offset_right = 310
	_boss_box.offset_bottom = -20
	_boss_box.offset_top = -76
	_boss_box.visible = false
	root.add_child(_boss_box)

	_boss_label = Label.new()
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_label.add_theme_font_size_override("font_size", 16)
	_boss_label.add_theme_color_override("font_color", UIStyle.GOLD)
	_boss_box.add_child(_boss_label)
	_boss_bar = _make_bar(UIStyle.CRIMSON, 18)
	_boss_box.add_child(_boss_bar)

	# Banner temporal central
	_banner_label = Label.new()
	_banner_label.set_anchors_preset(Control.PRESET_CENTER)
	_banner_label.offset_left = -320
	_banner_label.offset_right = 320
	_banner_label.offset_top = -60
	_banner_label.offset_bottom = 0
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 36)
	_banner_label.add_theme_color_override("font_color", UIStyle.GOLD)
	_banner_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.04))
	_banner_label.add_theme_constant_override("outline_size", 6)
	_banner_label.modulate.a = 0.0
	root.add_child(_banner_label)

	# Panel de contador critico de 10 s (prueba toggleable con F10)
	_critical_box = PanelContainer.new()
	_critical_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_critical_box.offset_left = -190
	_critical_box.offset_right = 190
	_critical_box.offset_top = 86
	_critical_box.add_theme_stylebox_override("panel", UIStyle.make_panel_style(UIStyle.CRIMSON, Color(0.14, 0.03, 0.05, 0.9)))
	_critical_box.visible = false
	root.add_child(_critical_box)

	var crit_v := VBoxContainer.new()
	crit_v.alignment = BoxContainer.ALIGNMENT_CENTER
	crit_v.add_theme_constant_override("separation", 2)
	_critical_box.add_child(crit_v)

	_critical_label = Label.new()
	_critical_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_critical_label.add_theme_font_size_override("font_size", 24)
	_critical_label.add_theme_color_override("font_color", UIStyle.CRIMSON)
	crit_v.add_child(_critical_label)

	_critical_sub = Label.new()
	_critical_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_critical_sub.add_theme_font_size_override("font_size", 11)
	_critical_sub.add_theme_color_override("font_color", UIStyle.GOLD)
	_critical_sub.text = "¡RECUPERA EL BALÓN O REGRESAS AL CHECKPOINT! [F10]"
	crit_v.add_child(_critical_sub)

func set_mode_info(mode_txt: String, title_txt: String) -> void:
	_mode_label.text = mode_txt
	_center_label.text = title_txt

func set_timer(seconds: float) -> void:
	_timer_label.text = "%.1fs" % maxf(0.0, seconds)

func set_player_hp(cur: int, max_v: int) -> void:
	_hp_bar.max_value = max_v
	_hp_bar.value = cur
	_hp_label.text = "VIDA  %d / %d" % [cur, max_v]

func set_charge(ratio: float) -> void:
	_charge_bar.value = clampf(ratio * 100.0, 0.0, 100.0)

func set_recall(ratio: float) -> void:
	_recall_bar.value = clampf(ratio * 100.0, 0.0, 100.0)

func set_goalie_shield(cur: float, max_v: float) -> void:
	_p2_bar.max_value = max_v
	_p2_bar.value = cur

func set_versus_score(p1: int, p2: int, rnd: int) -> void:
	_center_label.text = "%d  —  %d" % [p1, p2]
	_mode_label.text = "VERSUS • RONDA %d / %d" % [mini(rnd, GameManager.VERSUS_MAX_ROUNDS), GameManager.VERSUS_MAX_ROUNDS]

func show_boss(name_txt: String, phase: int, cur_hp: int, max_hp: int) -> void:
	_boss_box.visible = true
	_boss_label.text = "%s  •  FASE %d" % [name_txt, phase]
	_boss_bar.max_value = max_hp
	_boss_bar.value = cur_hp

func update_boss_hp(cur_hp: int, max_hp: int) -> void:
	_boss_bar.max_value = max_hp
	_boss_bar.value = cur_hp

func show_banner(text: String, col: Color = UIStyle.GOLD) -> void:
	_banner_label.text = text
	_banner_label.add_theme_color_override("font_color", col)
	_banner_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(_banner_label, "modulate:a", 0.0, 1.4).set_delay(0.55)

func set_critical_countdown(active: bool, seconds_left: float, rule_enabled: bool = true) -> void:
	if _critical_box == null:
		return
	_critical_box.visible = active and rule_enabled
	if _critical_box.visible:
		_critical_label.text = "RECUPERA: %.1fs" % maxf(0.0, seconds_left)
		_critical_label.add_theme_color_override("font_color", Color(1.0, 0.25, 0.35) if seconds_left <= 3.5 else UIStyle.GOLD)

func _make_bar(fill_color: Color, height_px: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height_px)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.09, 0.09, 0.9)
	bg.set_corner_radius_all(3)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_color
	fg.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	bar.value = 100.0
	return bar
