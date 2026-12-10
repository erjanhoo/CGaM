shader_type canvas_item;

void fragment() {
	vec4 front = COLOR;
	float gold = smoothstep(0.06, 0.24, front.g - front.b)
		* smoothstep(0.04, 0.22, front.r - front.b)
		* smoothstep(0.38, 0.62, front.r);
	vec3 crimson = vec3(front.r * 0.79, front.g * 0.21, front.b * 0.37 + 0.07);
	COLOR = vec4(mix(front.rgb, crimson, gold), front.a);
}
