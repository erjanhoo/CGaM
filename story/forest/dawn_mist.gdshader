shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 p = floor(UV * vec2(576.0, 324.0)) / vec2(576.0, 324.0);
	float ribbon = sin(p.x * 5.4 - TIME * 0.23 + sin(p.y * 21.0)) * 0.5 + 0.5;
	float high = (1.0 - p.y) * 0.19;
	float glancing = smoothstep(0.08, 0.80, p.x) * 0.10;
	float alpha = high + ribbon * 0.11 + glancing;
	vec3 sky = mix(vec3(0.28, 0.38, 0.52), vec3(0.63, 0.74, 0.81), 1.0 - p.y);
	COLOR = vec4(sky, alpha);
}
