shader_type canvas_item;
uniform float advance = 0.0;
uniform float seconds = 0.0;
uniform float motion = 1.0;
void fragment(){
	vec2 p = floor(UV * vec2(596.,175.));
	// The waterline is lower than the player collision edge.
	vec2 uv = vec2(UV.x, UV.y * 1.038 + .012);
	float t = seconds * motion;
	float depth = smoothstep(134.,144.,p.y);
	float crest = sin(p.x * .14 + p.y * 1.4 + t*2.2) + sin(p.x*.39 + p.y*.77 + t*3.);
	uv.x += depth * (.006 * sin(t + p.y*.4) + .002*crest);
	uv.y += .003 * floor(crest) * depth;
	uv.x += .0025 * (1. - smoothstep(22.,51.,p.y)) * floor(sin(p.x*.057 + t) + sin(t*1.6 + p.y*.052));
	if (uv.y > .99) {
		uv.y = 1.98 - uv.y;
	}
	vec3 ground = texture(TEXTURE,uv).rgb * COLOR.rgb;
	ground += vec3(.16,.26,.3) * depth * step(1.75,crest);
	ground = mix(ground,vec3(.38,.53,.67),advance*.14);
	float veil = smoothstep(119.,149.,p.y) * (.14 + .09*sin(p.y*.37 + sin(p.x*.04+t*.4) + t*.42));
	COLOR = vec4(mix(ground,vec3(.48,.62,.69),veil),1.);
}
