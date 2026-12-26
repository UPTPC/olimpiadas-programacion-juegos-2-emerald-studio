class_name InputProvider
extends RefCounted
## Abstraccion de entrada para P1 (teclado + raton + pad 0), P2 (teclado compartido + pad 1) o CPU.

var player_slot: String = "p1" # "p1", "p2", "cpu"
var allow_mouse_aim: bool = true
var using_mouse: bool = true
var last_mouse_pos: Vector2 = Vector2.ZERO
var last_aim_dir: Vector2 = Vector2.RIGHT

func update_mouse_state(owner_node: Node2D) -> void:
	if player_slot != "p1" or not allow_mouse_aim or OS.has_feature("headless"):
		using_mouse = false
		return
	var mp: Vector2 = owner_node.get_global_mouse_position()
	if mp.distance_squared_to(last_mouse_pos) > 9.0:
		using_mouse = true
		last_mouse_pos = mp
	var stick_x: float = Input.get_axis(player_slot + "_left", player_slot + "_right")
	var stick_y: float = Input.get_axis(player_slot + "_up", player_slot + "_down")
	if Input.is_action_pressed("p1_special") and (absf(stick_x) > 0.2 or absf(stick_y) > 0.2):
		using_mouse = false

func get_move_x() -> float:
	if player_slot == "cpu":
		return 0.0
	return Input.get_axis(player_slot + "_left", player_slot + "_right")

func get_move_y() -> float:
	if player_slot == "cpu":
		return 0.0
	return Input.get_axis(player_slot + "_up", player_slot + "_down")

func is_jump_just_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_just_pressed(player_slot + "_jump")

func is_jump_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_pressed(player_slot + "_jump")

func is_action_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_pressed(player_slot + "_action")

func is_action_just_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_just_pressed(player_slot + "_action")

func is_action_just_released() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_just_released(player_slot + "_action")

func is_secondary_just_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_just_pressed(player_slot + "_secondary")

func is_secondary_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_pressed(player_slot + "_secondary")

func is_special_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_pressed(player_slot + "_special")

func is_special_just_pressed() -> bool:
	if player_slot == "cpu":
		return false
	return Input.is_action_just_pressed(player_slot + "_special")

func get_aim_direction(origin: Vector2, facing: float) -> Vector2:
	if player_slot == "p1" and allow_mouse_aim and using_mouse and not OS.has_feature("headless"):
		var dir: Vector2 = last_mouse_pos - origin
		if dir.length_squared() > 16.0:
			last_aim_dir = dir.normalized()
			return last_aim_dir
	var dx: float = get_move_x()
	var dy: float = get_move_y()
	var v := Vector2(dx, dy)
	if v.length_squared() > 0.08:
		last_aim_dir = v.normalized()
		return last_aim_dir
	last_aim_dir = Vector2(facing, -0.22).normalized()
	return last_aim_dir
