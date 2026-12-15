shader_type canvas_item;
render_mode unshaded;

uniform float seconds;
uniform vec2 extent;
uniform float density = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(17.31, 75.23))) * 4789.74);
}
float noise(vec2 p) {
	vec2 a = floor(p);
	vec2 f = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(hash(a),hash(a+vec2(1.,0.)),f.x),
		mix(hash(a+vec2(0.,1.)),hash(a+vec2(1.)),f.x),f.y);
}

void fragment() {
	vec2 pixel = floor(UV * extent / 3.) * 3.;
	vec2 drift = (pixel + vec2(seconds * 12., 0.)) / vec2(180., 29.);
	drift.y += noise(drift*.65 + seconds * .05)*1.6;
	float clouds = noise(drift) * .75 + noise(drift*2.8 + seconds * .14) * .25;
	float veil = smoothstep(.46,.91,clouds);
	float edge = smoothstep(.08,.38,abs(UV.y-.5));
	COLOR = vec4(.58,.72,.79, floor(veil * 8.) * .018 * density * (.52+edge*.65));
}
