class_name DynamicCamera
extends Camera2D
## Camara dinamica con suavizado, screen shake y encuadre de combate/versus.

var _shake_intensity: float = 0.0
var _shake_duration: float = 0.0
var _shake_timer: float = 0.0
var follow_target: Node2D = null
var secondary_target: Node2D = null
var fixed_arena_mode: bool = false
var fixed_center: Vector2 = Vector2(640, 360)

func _ready() -> void:
	add_to_group("game_camera")
	make_current()
	position_smoothing_enabled = false

func add_shake(intensity: float, duration: float) -> void:
	_shake_intensity = maxf(_shake_intensity, intensity)
	_shake_duration = maxf(0.01, duration)
	_shake_timer = _shake_duration

func _process(delta: float) -> void:
	var target_pos: Vector2 = fixed_center
	if not fixed_arena_mode and follow_target != null and is_instance_valid(follow_target):
		target_pos = follow_target.global_position + Vector2(90, -50)
		if secondary_target != null and is_instance_valid(secondary_target):
			target_pos = target_pos.lerp(secondary_target.global_position, 0.28)
		target_pos.x = clampf(target_pos.x, float(limit_left) + 640.0, float(limit_right) - 640.0)
		target_pos.y = clampf(target_pos.y, float(limit_top) + 360.0, float(limit_bottom) - 360.0)

	global_position = global_position.lerp(target_pos, minf(1.0, delta * 7.5))

	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
		var falloff: float = _shake_timer / _shake_duration
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * (_shake_intensity * falloff)
		if _shake_timer <= 0.0:
			_shake_intensity = 0.0
			offset = Vector2.ZERO
	else:
		offset = Vector2.ZERO
