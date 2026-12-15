shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene_color : hint_screen_texture, repeat_disable, filter_linear;
uniform float strain : hint_range(0.0, 1.0) = 0.0;
uniform float motion_scale : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 center = SCREEN_UV * 2.0 - 1.0;
	float fringe = smoothstep(0.44, 1.32, length(center));
	float pulse = sin(TIME * 2.7 + SCREEN_UV.y * 15.0);
	vec2 displaced = clamp(SCREEN_UV + vec2(pulse * strain * motion_scale * 0.0038, 0.0), vec2(0.0), vec2(1.0));
	vec3 color = texture(scene_color, displaced).rgb;
	// Let a faint afterimage slip at the edge of vision in the lowest tier.
	float drift = smoothstep(.7, .98, strain) * fringe * motion_scale;
	vec2 lag = vec2(.013 * sin(TIME*1.7), .004) * drift;
	color = mix(color, texture(scene_color, displaced + lag).rgb, .24 * drift);
	float gray = dot(color, vec3(0.30, 0.59, 0.11));
	color = mix(color, vec3(gray), strain * 0.22);
	color = mix(color, vec3(color.r + 0.12, color.g * 0.71, color.b * 0.73), strain * 0.33);
	COLOR = vec4(color * (1.0 - fringe * strain * 0.49), 1.0);
}
