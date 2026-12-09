shader_type canvas_item;

uniform sampler2D canvas_screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float intensity : hint_range(0.0, 1.0) = 0.86;
uniform float motion_scale : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 from_middle = uv - vec2(0.5);
	float radial = dot(from_middle, from_middle);
	float pulse = 0.5 + sin(TIME * 1.9) * 0.5 * motion_scale;
	float band = sin(uv.y * 14.0 - TIME * 1.7) * 0.0015 * intensity;
	vec2 warped = clamp(uv + (from_middle * radial * 0.014 * intensity + vec2(band, 0.0)) * motion_scale,
		vec2(0.0), vec2(1.0));
	vec3 original = texture(canvas_screen, warped).rgb;
	vec3 tint = original * vec3(1.16, 0.79, 0.89) + vec3(0.035, 0.001, 0.015);
	float vignette = smoothstep(0.16, 0.52, radial) * (0.24 + 0.14 * pulse);
	COLOR = vec4(mix(original, tint * (1.0 - vignette), intensity), 1.0);
}
