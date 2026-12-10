shader_type canvas_item;
render_mode unshaded;

uniform float visibility = 1.0;

float noise(vec2 cell) {
	return fract(sin(dot(cell, vec2(62.31, 182.73))) * 43758.543);
}

float rain(vec2 px, float width, float speed, float slant) {
	float lane = floor((px.x + px.y * slant) / width);
	float offset = noise(vec2(lane, width)) * 307.0;
	float track = px.y - TIME * (speed + offset * 0.53) + offset;
	float travel_id = floor(track / 150.0);
	float scatter = noise(vec2(lane, travel_id));
	float stroke = mod(px.x + px.y * slant, width);
	float distance_to_lane = abs(stroke - mix(2.0, width - 2.0, scatter));
	float segment = mod(track, 150.0);
	float head = smoothstep(0.0, 5.0, segment);
	float tail = 1.0 - smoothstep(8.0, 13.0 + 30.0 * scatter, segment);
	return (1.0 - smoothstep(0.2, 1.6, distance_to_lane)) * head * tail * scatter;
}

void fragment() {
	vec2 px = floor(FRAGCOORD.xy * vec2(1.0, -1.0));
	float small = rain(px, 31.0, 380.0, 0.17);
	float large = rain(px + vec2(40.0, 0.0), 53.0, 715.0, 0.24);
	COLOR = vec4(0.59, 0.68, 0.76, (small * 0.12 + large * 0.20) * visibility);
}
