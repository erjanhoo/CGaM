shader_type canvas_item;
uniform float seconds;

float noise_at(vec2 p) {
	return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453);
}

void fragment() {
	vec2 p = floor(UV * vec2(768.,512.)) * 2.;
	vec3 rgb = COLOR.rgb;
	// Two depths of rain between the window frame and the city.
	if (p.x > 965. && p.x < 1168. && p.y > 86. && p.y < 218.
			&& abs(p.x-1062.) > 6. && abs(p.y-143.) > 5.
			&& p.y > 104. - (p.x-960.) * 0.19) {
		for (int layer=0; layer<2; layer++) {
			float l = float(layer);
			float col = floor((p.x + p.y*0.12) / 12.);
			float seed = noise_at(vec2(col, l+3.));
			float y = p.y - seconds * (190. + seed*165. + l*190.) + 152.*seed;
			float phase = floor(y/86.);
			float x = mod(p.x + p.y*0.12, 12.) - 1. - 9.*noise_at(vec2(col,phase+l));
			float trail = mod(y,86.);
			if (abs(x)<1. && trail<9.+l*7.) {
				rgb += vec3(0.19,0.31,0.41) * (trail+2.) / (12.+l*7.);
			}
		}
	}
	float lamp = 1. - smoothstep(0.,190.,distance(p,vec2(338.,213.)));
	float pulse = sin(seconds*2.3)+0.6*sin(seconds*5.1)+0.28*sin(seconds*8.7);
	// Cool the room while keeping local light around the phone and the window.
	float desk = 1. - smoothstep(40., 170., distance(p,vec2(365.,226.)));
	float window = 1. - smoothstep(94., 295., distance(p, vec2(1067.,150.)));
	vec3 night = mix(rgb, vec3(dot(rgb,vec3(.28,.55,.17))), .27);
	night *= vec3(.42,.56,.78);
	night += vec3(.002,.009,.022);
	float edge = smoothstep(.38,.73,length(UV-.5));
	float door = 1. - smoothstep(30., 140., distance(p,vec2(122.,165.)));
	rgb = mix(night, rgb, max(.68*desk + .27*door, .55*window)) * (1.-.28*edge);
	rgb *= 1. + lamp * 0.035 * pulse;
	// Sparse floating motes in the two illuminated areas.
	if (lamp>0. || (p.x>805. && p.x<1130. && p.y>256. && p.y<435.)) {
		vec2 pos = p + vec2(5.*sin(seconds*0.6+p.y*0.018),seconds*7.);
		vec2 cell = floor(pos/55.);
		float seed = noise_at(cell);
		vec2 dust = mod(pos,55.) - 49.*vec2(seed, noise_at(cell.yx+7.));
		if (length(dust)<1.4) {
			rgb += vec3(0.27,0.24,0.18) * (0.52+0.48*sin(seconds*1.7+seed*32.));
		}
	}
	COLOR.rgb = rgb;
}
