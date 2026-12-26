extends Node
## SceneManager: transiciones suaves esmeralda/obsidiana, cambio de escenas y pila de modales.

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _is_transitioning: bool = false
var _modal_layer: CanvasLayer
var _modal_stack: Array[Control] = []

const SCENE_MAIN_MENU: String = "res://scenes/ui/main_menu.tscn"
const SCENE_LEVEL_SELECT: String = "res://scenes/ui/level_select.tscn"
const SCENE_VERSUS_SETUP: String = "res://scenes/ui/versus_setup.tscn"
const SCENE_HELP: String = "res://scenes/ui/help_panel.tscn"
const SCENE_SETTINGS: String = "res://scenes/ui/settings_panel.tscn"
const SCENE_CREDITS: String = "res://scenes/ui/credits.tscn"
const SCENE_TEST_GYM: String = "res://scenes/levels/test_gym.tscn"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 120
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.035, 0.055, 0.052, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)

	_modal_layer = CanvasLayer.new()
	_modal_layer.layer = 100
	add_child(_modal_layer)

func change_scene(path: String, instant: bool = false) -> void:
	if _is_transitioning:
		return
	clear_modals()
	get_tree().paused = false
	Engine.time_scale = 1.0
	if instant or OS.has_feature("headless"):
		get_tree().change_scene_to_file(path)
		return
	_is_transitioning = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw_out := create_tween()
	tw_out.tween_property(_fade_rect, "color:a", 1.0, 0.22).set_ease(Tween.EASE_IN)
	await tw_out.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	var tw_in := create_tween()
	tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.28).set_ease(Tween.EASE_OUT)
	await tw_in.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false

func open_modal(scene_path: String) -> Control:
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate() as Control
	if inst == null:
		return null
	inst.process_mode = Node.PROCESS_MODE_ALWAYS
	inst.set_meta("is_modal", true)
	_modal_layer.add_child(inst)
	_modal_stack.append(inst)
	return inst

func close_top_modal() -> void:
	if _modal_stack.is_empty():
		return
	var top: Control = _modal_stack.pop_back()
	if is_instance_valid(top):
		top.queue_free()

func has_open_modal() -> bool:
	_modal_stack = _modal_stack.filter(func(n: Control) -> bool: return is_instance_valid(n))
	return not _modal_stack.is_empty()

func clear_modals() -> void:
	for m in _modal_stack:
		if is_instance_valid(m):
			m.queue_free()
	_modal_stack.clear()

func go_main_menu() -> void:
	AudioManager.play_music(-1)
	change_scene(SCENE_MAIN_MENU)
