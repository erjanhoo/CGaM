shader_type canvas_item;
render_mode unshaded;

uniform vec4 crop;
uniform bool baked_highlight = false;
uniform int tone = 0;
uniform bool frame_only = false;

void fragment() {
	vec3 original = texture(TEXTURE, UV).rgb;
	vec2 local = (UV - crop.xy) / crop.zw;
	float edge = min(min(local.x * 5.5, (1.0 - local.x) * 5.5), min(local.y, 1.0 - local.y));
	bool border = edge < 0.15;
	float base = baked_highlight ? 0.35 : 0.095;
	float alpha = smoothstep(base, 0.64, original.r);
	if (frame_only && !border) { alpha = 0.0; }
	vec3 ink = border ? vec3(0.76, 0.56, 0.29) : vec3(0.90, 0.82, 0.70);
	if (tone == 1 || tone == 2) {
		ink = border ? vec3(0.96, 0.74, 0.39) : vec3(1.0, 0.93, 0.80);
	} else if (tone == 3) {
		ink = border ? vec3(0.43, 0.33, 0.23) : vec3(0.56, 0.50, 0.42);
	}
	COLOR = vec4(ink, alpha);
}
