extends Node
## SaveManager: persistencia local en user://save.cfg (ajustes, desbloqueos, records y rebinds).
## Tambien inicializa de forma determinista el InputMap para P1, P2 y gamepads.

signal settings_changed
signal progress_changed

const SAVE_PATH: String = "user://save.cfg"

var master_volume: float = 0.85
var music_volume: float = 0.65
var sfx_volume: float = 0.85
var fullscreen: bool = false
var vsync_enabled: bool = true
var touch_controls_mode: String = "auto" # "auto", "on", "off"
var unlocked_level_index: int = 0
var best_times: Dictionary = {}
var key_rebinds: Dictionary = {}

# Mapeo base de acciones configurables (se muestra y permite reasignar en Ajustes)
const DEFAULT_KEYS: Dictionary = {
	"p1_left": [KEY_A],
	"p1_right": [KEY_D],
	"p1_up": [KEY_W],
	"p1_down": [KEY_S],
	"p1_jump": [KEY_W, KEY_SPACE],
	"p1_action": [KEY_F],
	"p1_secondary": [KEY_G],
	"p1_special": [KEY_E, KEY_SHIFT],
	"p2_left": [KEY_LEFT],
	"p2_right": [KEY_RIGHT],
	"p2_up": [KEY_UP],
	"p2_down": [KEY_DOWN],
	"p2_jump": [KEY_UP, KEY_KP_0],
	"p2_action": [KEY_J],
	"p2_secondary": [KEY_K],
	"p2_special": [KEY_L],
	"pause": [KEY_ESCAPE, KEY_P],
}

const REBINDABLE_ACTIONS: Array[String] = [
	"p1_left", "p1_right", "p1_jump", "p1_action", "p1_secondary", "p1_special",
	"p2_left", "p2_right", "p2_jump", "p2_action", "p2_secondary", "p2_special",
]

func _ready() -> void:
	load_data()
	setup_input_map()
	apply_display_settings()

func setup_input_map() -> void:
	for action_name in DEFAULT_KEYS.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		else:
			InputMap.action_erase_events(action_name)

		var keys_list: Array = DEFAULT_KEYS[action_name]
		if key_rebinds.has(action_name):
			keys_list = [int(key_rebinds[action_name])]

		for k in keys_list:
			var ev := InputEventKey.new()
			ev.physical_keycode = int(k)
			InputMap.action_add_event(action_name, ev)

	# Soporte raton para P1 (apuntado libre + disparo/recall en 1J)
	_add_mouse_button("p1_action", MOUSE_BUTTON_LEFT)
	_add_mouse_button("p1_secondary", MOUSE_BUTTON_RIGHT)

	# Soporte gamepad nativo (Device 0 -> P1, Device 1 -> P2)
	_add_joy_bindings("p1", 0)
	_add_joy_bindings("p2", 1)
	_add_joy_button("pause", 0, JOY_BUTTON_START)
	_add_joy_button("pause", 1, JOY_BUTTON_START)

func _add_mouse_button(action_name: String, btn: MouseButton) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = btn
	InputMap.action_add_event(action_name, ev)

func _add_joy_bindings(prefix: String, device_id: int) -> void:
	_add_joy_axis(prefix + "_left", device_id, JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis(prefix + "_right", device_id, JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis(prefix + "_up", device_id, JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis(prefix + "_down", device_id, JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_button(prefix + "_left", device_id, JOY_BUTTON_DPAD_LEFT)
	_add_joy_button(prefix + "_right", device_id, JOY_BUTTON_DPAD_RIGHT)
	_add_joy_button(prefix + "_up", device_id, JOY_BUTTON_DPAD_UP)
	_add_joy_button(prefix + "_down", device_id, JOY_BUTTON_DPAD_DOWN)
	_add_joy_button(prefix + "_jump", device_id, JOY_BUTTON_A)
	_add_joy_button(prefix + "_action", device_id, JOY_BUTTON_X)
	_add_joy_axis(prefix + "_action", device_id, JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_add_joy_button(prefix + "_secondary", device_id, JOY_BUTTON_B)
	_add_joy_axis(prefix + "_secondary", device_id, JOY_AXIS_TRIGGER_LEFT, 1.0)
	_add_joy_button(prefix + "_special", device_id, JOY_BUTTON_Y)
	_add_joy_button(prefix + "_special", device_id, JOY_BUTTON_RIGHT_SHOULDER)

func _add_joy_button(action_name: String, device_id: int, btn: JoyButton) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = device_id
	ev.button_index = btn
	InputMap.action_add_event(action_name, ev)

func _add_joy_axis(action_name: String, device_id: int, axis: JoyAxis, axis_value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.device = device_id
	ev.axis = axis
	ev.axis_value = axis_value
	InputMap.action_add_event(action_name, ev)

func rebind_action(action_name: String, keycode: Key) -> void:
	if action_name not in REBINDABLE_ACTIONS:
		return
	key_rebinds[action_name] = int(keycode)
	setup_input_map()
	save_data()
	settings_changed.emit()

func reset_rebinds() -> void:
	key_rebinds.clear()
	setup_input_map()
	save_data()
	settings_changed.emit()

func get_action_key_label(action_name: String) -> String:
	if key_rebinds.has(action_name):
		return OS.get_keycode_string(int(key_rebinds[action_name]))
	if DEFAULT_KEYS.has(action_name):
		var keys: Array = DEFAULT_KEYS[action_name]
		var names: Array[String] = []
		for k in keys:
			names.append(OS.get_keycode_string(int(k)))
		return " / ".join(names)
	return "—"

func apply_display_settings() -> void:
	if OS.has_feature("headless"):
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED
	)

func unlock_level(index: int) -> void:
	if index > unlocked_level_index:
		unlocked_level_index = index
		save_data()
		progress_changed.emit()

func record_best_time(level_id: String, seconds: float) -> void:
	if not best_times.has(level_id) or seconds < float(best_times[level_id]):
		best_times[level_id] = seconds
		save_data()
		progress_changed.emit()

func get_best_time(level_id: String) -> float:
	return float(best_times.get(level_id, -1.0))

func should_show_touch_controls() -> bool:
	if touch_controls_mode == "on":
		return true
	if touch_controls_mode == "off":
		return false
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	if not OS.has_feature("headless"):
		return DisplayServer.is_touchscreen_available()
	return false

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("display", "vsync", vsync_enabled)
	cfg.set_value("controls", "touch_mode", touch_controls_mode)
	cfg.set_value("progress", "unlocked_level_index", unlocked_level_index)
	cfg.set_value("progress", "best_times", best_times)
	cfg.set_value("controls", "rebinds", key_rebinds)
	cfg.save(SAVE_PATH)

func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master_volume = clampf(float(cfg.get_value("audio", "master", 0.85)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music", 0.65)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx", 0.85)), 0.0, 1.0)
	fullscreen = bool(cfg.get_value("display", "fullscreen", false))
	vsync_enabled = bool(cfg.get_value("display", "vsync", true))
	touch_controls_mode = str(cfg.get_value("controls", "touch_mode", "auto"))
	unlocked_level_index = maxi(0, int(cfg.get_value("progress", "unlocked_level_index", 0)))
	var bt: Variant = cfg.get_value("progress", "best_times", {})
	if bt is Dictionary:
		best_times = bt
	var rb: Variant = cfg.get_value("controls", "rebinds", {})
	if rb is Dictionary:
		key_rebinds = rb
