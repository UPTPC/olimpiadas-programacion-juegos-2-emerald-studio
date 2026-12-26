class_name DiegeticHint
extends Node2D
## Cartel de tutorial contextual no intrusivo dentro del mundo (usado en Nivel 1).

@export var hint_text: String = "F / Clic: Cargar tiro"
@export var accent_color: Color = Color(0.17, 0.90, 0.61, 1.0)
@export var show_radius: float = 280.0

var _alpha: float = 0.25

func _process(delta: float) -> void:
	var shooter := get_tree().get_first_node_in_group("shooter") as Node2D
	var target: float = 0.18
	if shooter != null:
		var d: float = global_position.distance_to(shooter.global_position)
		if d < show_radius:
			target = 1.0
	_alpha = lerpf(_alpha, target, minf(1.0, delta * 6.0))
	queue_redraw()

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var w: float = float(hint_text.length()) * 7.8 + 26.0
	var r := Rect2(-w * 0.5, -18, w, 34)
	draw_rect(r, Color(0.05, 0.09, 0.09, 0.78 * _alpha))
	draw_rect(r, Color(accent_color.r, accent_color.g, accent_color.b, 0.75 * _alpha), false, 1.6)
	draw_string(font, Vector2(-w * 0.5 + 13, 4), hint_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.93, 0.97, 0.95, _alpha))
