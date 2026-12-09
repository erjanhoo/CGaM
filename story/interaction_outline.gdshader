shader_type canvas_item;

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	float near_alpha = 0.0;
	float far_alpha = 0.0;
	for (int i = 0; i < 8; i++) {
		float angle = TAU * float(i) / 8.0;
		vec2 direction = vec2(cos(angle), sin(angle)) * TEXTURE_PIXEL_SIZE;
		near_alpha = max(near_alpha, texture(TEXTURE, UV + direction * 2.0).a);
		far_alpha = max(far_alpha, texture(TEXTURE, UV + direction * 5.0).a);
	}
	COLOR = mix(vec4(1.0, 1.0, 1.0, max(near_alpha, far_alpha * 0.22)), sprite, sprite.a);
}
