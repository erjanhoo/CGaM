shader_type canvas_item;
render_mode unshaded;

uniform bool settings_layout = false;
uniform bool about_layout = false;

const vec2 ART_SIZE = vec2(1672.0, 941.0);
const vec4 MAIN_CUTOUTS[2] = vec4[2](
	vec4(994.0, 81.0, 1534.0, 235.0), vec4(1060.0, 332.0, 1473.0, 772.0)
);
const vec4 ABOUT_CUTOUTS[2] = vec4[2](
	vec4(878.0, 29.0, 1459.0, 78.0), vec4(1013.0, 828.0, 1297.0, 889.0)
);
const vec4 SETTINGS_CUTOUTS[15] = vec4[15](
	vec4(1030.0, 54.0, 1491.0, 127.0), vec4(988.0, 204.0, 1201.0, 234.0),
	vec4(988.0, 279.0, 1201.0, 309.0), vec4(988.0, 353.0, 1201.0, 383.0),
	vec4(1244.0, 205.0, 1527.0, 239.0), vec4(1244.0, 280.0, 1527.0, 314.0),
	vec4(1244.0, 354.0, 1527.0, 388.0), vec4(988.0, 431.0, 1171.0, 462.0),
	vec4(988.0, 507.0, 1171.0, 540.0), vec4(988.0, 585.0, 1174.0, 618.0),
	vec4(1259.0, 511.0, 1523.0, 541.0), vec4(1260.0, 592.0, 1524.0, 621.0),
	vec4(1473.0, 428.0, 1520.0, 472.0),
	vec4(969.0, 660.0, 1552.0, 726.0), vec4(1093.0, 803.0, 1416.0, 868.0)
);

float noise_cell(vec2 cell) {
	return fract(sin(dot(cell, vec2(41.71, 269.13))) * 43758.5453);
}

// Centerlines of the painted rain in the approved left panel.
const vec4 STATIC_STREAKS[24] = vec4[24](
	vec4(463.0, 53.0, 447.0, 106.0),
	vec4(506.0, 49.0, 473.0, 151.0),
	vec4(510.0, 88.0, 478.0, 192.0),
	vec4(549.0, 44.0, 510.0, 163.0),
	vec4(665.0, 27.0, 625.0, 160.0),
	vec4(742.0, 23.0, 699.0, 152.0),
	vec4(538.0, 150.0, 513.0, 230.0),
	vec4(660.0, 174.0, 619.0, 302.0),
	vec4(761.0, 171.0, 711.0, 324.0),
	vec4(808.0, 132.0, 766.0, 257.0),
	vec4(464.0, 295.0, 438.0, 380.0),
	vec4(633.0, 306.0, 591.0, 441.0),
	vec4(723.0, 328.0, 686.0, 431.0),
	vec4(772.0, 323.0, 727.0, 460.0),
	vec4(667.0, 375.0, 631.0, 477.0),
	vec4(591.0, 451.0, 580.0, 491.0),
	vec4(641.0, 494.0, 605.0, 600.0),
	vec4(243.0, 551.0, 214.0, 645.0),
	vec4(567.0, 588.0, 536.0, 684.0),
	vec4(232.0, 651.0, 200.0, 763.0),
	vec4(382.0, 673.0, 343.0, 807.0),
	vec4(566.0, 693.0, 547.0, 746.0),
	vec4(192.0, 786.0, 179.0, 823.0),
	vec4(356.0, 822.0, 341.0, 866.0)
);

float static_streak_mask(vec2 pixel) {
	float mask = 0.0;
	for (int i = 0; i < 24; i++) {
		vec4 span = STATIC_STREAKS[i];
		if (pixel.y < span.y - 5.0 || pixel.y > span.w + 5.0
				|| pixel.x < span.z - 7.0 || pixel.x > span.x + 7.0) {
			continue;
		}
		float t = (pixel.y - span.y) / (span.w - span.y);
		float distance = abs(pixel.x - mix(span.x, span.z, t));
		float core = 1.0 - smoothstep(4.0, 6.5, distance);
		float ends = smoothstep(span.y - 5.0, span.y, pixel.y)
				* (1.0 - smoothstep(span.w, span.w + 5.0, pixel.y));
		mask = max(mask, core * ends);
	}
	return mask;
}

float rain_layer(vec2 pixel, vec2 spacing, float speed, float slant, float width, float salt) {
	float crosswind = (pixel.x + pixel.y * slant) / spacing.x;
	float lane = floor(crosswind);
	float stagger = noise_cell(vec2(lane + 4.0, salt));
	float lane_speed = speed * mix(0.74, 1.31, noise_cell(vec2(lane + 17.0, salt + 2.0)));
	float fall = (pixel.y - TIME * lane_speed) / spacing.y + stagger;
	vec2 cell = mod(vec2(lane + salt, floor(fall)), 1021.0);
	float seed = noise_cell(cell + vec2(8.0, 13.0));
	float length = mix(0.12, 0.40, noise_cell(cell + vec2(29.0, 12.4)));
	float head_at = mix(length + 0.04, 0.94, noise_cell(cell + vec2(17.0, 30.0)));
	vec2 drop = fract(vec2(crosswind, fall)) - vec2(mix(0.07, 0.93, seed), head_at);
	float w = width * mix(0.69, 1.4, seed);
	float across = 1.0 - smoothstep(w * 0.30, w, abs(drop.x * spacing.x));
	float tail = smoothstep(-length, -length * 0.12, drop.y);
	float head = 1.0 - smoothstep(-0.013, 0.014, drop.y);
	return across * tail * head * step(0.39, seed) * mix(0.58, 1.0, seed);
}

float puddle_impact(vec2 pixel, vec2 center, float offset) {
	float cycle = TIME * 2.15 + offset;
	float progress = fract(cycle);
	float seed = noise_cell(vec2(floor(cycle), offset * 71.0));
	vec2 impact = center + vec2((seed - 0.5) * 54.0, (fract(seed * 7.1) - 0.5) * 12.0);
	vec2 delta = (pixel - impact) * vec2(1.0, 2.8);
	float distance_to_impact = length(delta);
	float radius = 3.0 + progress * 24.0;
	float ring = 1.0 - smoothstep(0.8, 2.9, abs(distance_to_impact - radius));
	float splash = (1.0 - smoothstep(1.5, 4.0, distance_to_impact))
			* (1.0 - smoothstep(0.0, 0.16, progress));
	return ring * smoothstep(0.0, 0.11, progress) * (1.0 - progress) + splash * 0.55;
}

// Reconstruct blank panel pixels beneath the native buttons.
float panel_mask(vec2 p, vec4 bounds) {
	return smoothstep(bounds.x - 8.0, bounds.x, p.x)
			* (1.0 - smoothstep(bounds.z, bounds.z + 8.0, p.x))
			* smoothstep(bounds.y - 7.0, bounds.y, p.y)
			* (1.0 - smoothstep(bounds.w, bounds.w + 7.0, p.y));
}

void fragment() {
	vec2 p = UV * ART_SIZE;
	vec3 art = texture(TEXTURE, UV).rgb;
	if (about_layout) {
		if (p.x < 652.0) {
			discard;
		}
		float inset = step(743.0, p.x) * step(p.x, 1566.0)
				* step(126.0, p.y) * step(p.y, 795.0);
		art = mix(art, vec3(0.062, 0.054, 0.062), inset);
	} else if (settings_layout) {
		// Only the settings panel overlays the menu. The same live rainy scene and
		// its gold divider stay visible underneath, with no animation restart.
		if (p.x < 860.0) {
			discard;
		}
	}
	for (int i = 0; i < 15; i++) {
		if ((!settings_layout || about_layout) && i >= 2) {
			break;
		}
		vec4 bounds;
		if (about_layout) {
			bounds = i == 0 ? ABOUT_CUTOUTS[0] : ABOUT_CUTOUTS[1];
		} else if (settings_layout) {
			bounds = SETTINGS_CUTOUTS[i];
		} else {
			bounds = i == 0 ? MAIN_CUTOUTS[0] : MAIN_CUTOUTS[1];
		}
		float mask = panel_mask(p, bounds);
		if (mask > 0.0) {
			vec2 left_uv = vec2((bounds.x - 12.0) / ART_SIZE.x, UV.y);
			vec2 right_uv = vec2((bounds.z + 12.0) / ART_SIZE.x, UV.y);
			vec3 panel = mix(texture(TEXTURE, left_uv).rgb, texture(TEXTURE, right_uv).rgb,
					smoothstep(bounds.x, bounds.z, p.x));
			art = mix(art, panel, mask);
		}
	}

	if (!settings_layout && !about_layout && p.x > 27.0 && p.x < 853.0
			&& p.y > 22.0 && p.y < 910.0) {
		float mask = static_streak_mask(p);
		if (mask > 0.0) {
			vec2 offset = vec2(9.0, 2.8);
			vec3 before = texture(TEXTURE, (p - offset) / ART_SIZE).rgb;
			vec3 after = texture(TEXTURE, (p + offset) / ART_SIZE).rgb;
			art = mix(art, (before + after) * 0.5, mask);
		}
		float scene_mask = smoothstep(27.0, 44.0, p.x) * (1.0 - smoothstep(826.0, 853.0, p.x))
				* smoothstep(22.0, 46.0, p.y) * (1.0 - smoothstep(890.0, 910.0, p.y));
		vec2 rain_pixel = floor(p);
		float distant = rain_layer(rain_pixel, vec2(37.0, 179.0), 475.0, 0.24, 1.6, 6.0);
		float foreground = rain_layer(rain_pixel, vec2(76.0, 241.0), 820.0, 0.31, 2.4, 21.0);
		float long_streaks = rain_layer(rain_pixel, vec2(108.0, 378.0), 1010.0, 0.34, 3.1, 42.0);
		float ripple = puddle_impact(rain_pixel, vec2(627.0, 155.0), 0.10)
				+ puddle_impact(rain_pixel, vec2(580.0, 311.0), 0.48)
				+ puddle_impact(rain_pixel, vec2(611.0, 445.0), 0.77);
		float rain = distant * 0.105 + foreground * 0.20 + long_streaks * 0.24 + ripple * 0.10;

		vec2 lantern = (p - vec2(447.0, 524.0)) / vec2(119.0, 103.0);
		float flicker = 0.055 * sin(TIME * 5.1) + 0.028 * sin(TIME * 8.4 + 1.7);
		art += scene_mask * (vec3(0.62, 0.70, 0.85) * rain
				+ exp(-2.0 * dot(lantern, lantern)) * flicker * vec3(0.64, 0.34, 0.14));
	}
	COLOR = vec4(art, 1.0);
}
