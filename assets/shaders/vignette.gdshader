shader_type canvas_item;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.42;
uniform vec4 vignette_color : source_color = vec4(0.02, 0.04, 0.04, 1.0);

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv) * 1.48;
	float v = smoothstep(0.45, 1.15, dist) * vignette_strength;
	COLOR = vec4(vignette_color.rgb, v);
}
