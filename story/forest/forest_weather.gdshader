shader_type canvas_item;
render_mode unshaded;
uniform float rainfall = 1.0;

float speck(vec2 cell) {
	return fract(sin(dot(cell, vec2(34.8, 99.7))) * 43758.0);
}

void fragment() {
	vec2 p = floor(FRAGCOORD.xy / 2.0);
	float lane = floor((p.x + p.y * 0.25) / 7.0);
	float offset = speck(vec2(lane, 2.0));
	float fall = p.y - TIME * (124.0 + 74.0 * offset);
	vec2 grid = vec2(lane, floor(fall / 49.0));
	float across = mod(p.x + p.y * 0.25, 7.0);
	float down = fract(fall / 49.0);
	float rain = step(across, 0.65) * step(0.62, speck(grid)) * smoothstep(0.66, 0.86, down) * step(down, 0.95);
	float fog = sin(UV.x * 6.0 + sin(UV.y * 4.0) - TIME * 0.22) * 0.5 + 0.5;
	COLOR = vec4(0.65, 0.73, 0.78, rain * 0.25 * rainfall + max(0.0, fog - 0.24) * 0.07);
}
