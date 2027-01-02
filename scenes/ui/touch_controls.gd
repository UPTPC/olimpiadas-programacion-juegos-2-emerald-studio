class_name TouchControls
extends CanvasLayer
## Controles tactiles multitouch para dispositivos moviles / GitHub Pages (HTML5).
## Izquierda: joystick virtual. Derecha: Salto, Disparo/Carga (arrastrar para apuntar), Recall y Efecto.

signal pause_pressed

static var enabled: bool = false
static var move_vec: Vector2 = Vector2.ZERO
static var aim_override: Vector2 = Vector2.ZERO
static var jump_pressed: bool = false
static var jump_just_pressed: bool = false
static var action_pressed: bool = false
static var action_just_pressed: bool = false
static var action_just_released: bool = false
static var secondary_pressed: bool = false
static var secondary_just_pressed: bool = false
static var special_pressed: bool = false
static var special_just_pressed: bool = false

var _canvas: _TouchOverlay
var _joy_center := Vector2(150, 560)
var _joy_radius: float = 78.0
var _joy_knob := Vector2.ZERO
var _joy_finger: int = -1

var _btn_shoot_center := Vector2(1135, 560)
var _btn_shoot_r: float = 56.0
var _shoot_finger: int = -1
var _shoot_drag_origin := Vector2.ZERO

var _btn_jump_center := Vector2(1005, 605)
var _btn_jump_r: float = 44.0
var _jump_finger: int = -1

var _btn_recall_center := Vector2(1025, 470)
var _btn_recall_r: float = 38.0
var _recall_finger: int = -1

var _btn_special_center := Vector2(1155, 435)
var _btn_special_r: float = 38.0
var _special_finger: int = -1

var _btn_pause_rect := Rect2(1196, 98, 56, 40)

func _ready() -> void:
	layer = 35
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = _TouchOverlay.new()
	_canvas.owner_tc = self
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)
	SaveManager.settings_changed.connect(_sync_visibility)
	_sync_visibility()

func _exit_tree() -> void:
	reset_inputs()
	enabled = false

static func reset_inputs() -> void:
	move_vec = Vector2.ZERO
	aim_override = Vector2.ZERO
	jump_pressed = false
	jump_just_pressed = false
	action_pressed = false
	action_just_pressed = false
	action_just_released = false
	secondary_pressed = false
	secondary_just_pressed = false
	special_pressed = false
	special_just_pressed = false

func _sync_visibility() -> void:
	var show_it: bool = SaveManager.should_show_touch_controls()
	enabled = show_it
	visible = show_it
	if not show_it:
		reset_inputs()
	_canvas.queue_redraw()

func _physics_process(_delta: float) -> void:
	# Limpiar pulsos just_pressed / just_released al final de cada tick fisico (en diferido al siguiente)
	call_deferred("_clear_edges")

func _clear_edges() -> void:
	jump_just_pressed = false
	action_just_pressed = false
	action_just_released = false
	secondary_just_pressed = false
	special_just_pressed = false

func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		var p: Vector2 = _to_canvas(ev.position)
		if ev.pressed:
			if _btn_pause_rect.has_point(p):
				pause_pressed.emit()
				return
			if _joy_finger == -1 and p.distance_to(_joy_center) <= _joy_radius * 1.45:
				_joy_finger = ev.index
				_update_joy(p)
			elif _shoot_finger == -1 and p.distance_to(_btn_shoot_center) <= _btn_shoot_r * 1.25:
				_shoot_finger = ev.index
				_shoot_drag_origin = p
				action_pressed = true
				action_just_pressed = true
				aim_override = Vector2.ZERO
			elif _jump_finger == -1 and p.distance_to(_btn_jump_center) <= _btn_jump_r * 1.25:
				_jump_finger = ev.index
				jump_pressed = true
				jump_just_pressed = true
			elif _recall_finger == -1 and p.distance_to(_btn_recall_center) <= _btn_recall_r * 1.28:
				_recall_finger = ev.index
				secondary_pressed = true
				secondary_just_pressed = true
			elif _special_finger == -1 and p.distance_to(_btn_special_center) <= _btn_special_r * 1.28:
				_special_finger = ev.index
				special_pressed = true
				special_just_pressed = true
		else:
			if ev.index == _joy_finger:
				_joy_finger = -1
				_joy_knob = Vector2.ZERO
				move_vec = Vector2.ZERO
			elif ev.index == _shoot_finger:
				_shoot_finger = -1
				action_pressed = false
				action_just_released = true
				aim_override = Vector2.ZERO
			elif ev.index == _jump_finger:
				_jump_finger = -1
				jump_pressed = false
			elif ev.index == _recall_finger:
				_recall_finger = -1
				secondary_pressed = false
			elif ev.index == _special_finger:
				_special_finger = -1
				special_pressed = false
		_canvas.queue_redraw()
	elif event is InputEventScreenDrag:
		var evd := event as InputEventScreenDrag
		var pd: Vector2 = _to_canvas(evd.position)
		if evd.index == _joy_finger:
			_update_joy(pd)
			_canvas.queue_redraw()
		elif evd.index == _shoot_finger:
			var delta_aim: Vector2 = pd - _shoot_drag_origin
			if delta_aim.length() > 14.0:
				aim_override = delta_aim.normalized()
			_canvas.queue_redraw()

func _update_joy(pos: Vector2) -> void:
	var offset: Vector2 = pos - _joy_center
	if offset.length() > _joy_radius:
		offset = offset.normalized() * _joy_radius
	_joy_knob = offset
	var norm: Vector2 = offset / maxf(1.0, _joy_radius)
	move_vec = Vector2.ZERO if norm.length() < 0.14 else norm

func _to_canvas(screen_pos: Vector2) -> Vector2:
	var vp := get_viewport()
	if vp == null:
		return screen_pos
	var xform := vp.get_final_transform().affine_inverse()
	return xform * screen_pos

class _TouchOverlay extends Control:
	var owner_tc: TouchControls

	func _draw() -> void:
		if owner_tc == null or not TouchControls.enabled:
			return
		var em := UIStyle.EMERALD
		var gold := UIStyle.GOLD
		var cyan := Color(0.32, 0.88, 1.0)
		var font := ThemeDB.fallback_font

		# Joystick virtual
		draw_circle(owner_tc._joy_center, owner_tc._joy_radius, Color(0.05, 0.09, 0.09, 0.42))
		draw_arc(owner_tc._joy_center, owner_tc._joy_radius, 0.0, TAU, 32, Color(em.r, em.g, em.b, 0.65), 3.0, true)
		var knob_pos: Vector2 = owner_tc._joy_center + owner_tc._joy_knob
		draw_circle(knob_pos, 30.0, Color(em.r, em.g, em.b, 0.48 if owner_tc._joy_finger != -1 else 0.30))
		draw_arc(knob_pos, 30.0, 0.0, TAU, 24, em, 2.5, true)

		# Boton Disparo / Carga (arrastrar para apuntar)
		_draw_btn(owner_tc._btn_shoot_center, owner_tc._btn_shoot_r, gold, "TIRO", TouchControls.action_pressed, font)
		if TouchControls.aim_override.length_squared() > 0.1:
			var tip := owner_tc._btn_shoot_center + TouchControls.aim_override * (owner_tc._btn_shoot_r + 34.0)
			draw_line(owner_tc._btn_shoot_center, tip, gold, 4.0, true)

		# Boton Salto
		_draw_btn(owner_tc._btn_jump_center, owner_tc._btn_jump_r, em, "SALTO", TouchControls.jump_pressed, font)
		# Boton Recall / Escudo
		_draw_btn(owner_tc._btn_recall_center, owner_tc._btn_recall_r, cyan, "RECALL", TouchControls.secondary_pressed, font)
		# Boton Efecto / Dash
		_draw_btn(owner_tc._btn_special_center, owner_tc._btn_special_r, UIStyle.CRIMSON, "CURVA", TouchControls.special_pressed, font)

		# Boton Pausa
		draw_rect(owner_tc._btn_pause_rect, Color(0.05, 0.09, 0.09, 0.6))
		draw_rect(owner_tc._btn_pause_rect, Color(gold.r, gold.g, gold.b, 0.7), false, 2.0)
		draw_string(font, owner_tc._btn_pause_rect.position + Vector2(18, 26), "||", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, gold)

	func _draw_btn(center: Vector2, r: float, col: Color, label_txt: String, pressed: bool, font: Font) -> void:
		var fill := Color(col.r, col.g, col.b, 0.42 if pressed else 0.18)
		draw_circle(center, r, fill)
		draw_arc(center, r, 0.0, TAU, 28, col, 3.0 if pressed else 2.2, true)
		var tw: float = float(label_txt.length()) * 7.2
		draw_string(font, center + Vector2(-tw * 0.5, 5), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.99, 0.97, 0.95))
