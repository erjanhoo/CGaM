shader_type canvas_item;
render_mode unshaded;

uniform float seconds;
uniform bool clearing = false;
uniform bool gully = false;

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// Give each column its own speed and each passing drop a fresh offset.
float streaks(vec2 p, float layer) {
	float width = 13.0 + 10.0*layer;
	float depth = 64.0 + 34.0*layer;
	float across = p.x + p.y * (.17 + .06*layer) + 4.0*sin(.9*seconds + layer);
	float lane = floor(across / width);
	float speed = 310.0 + layer*195.0 + 180.0*hash(vec2(lane,layer));
	float down = p.y - seconds*speed;
	vec2 cell = vec2(lane,floor(down/depth));
	float x = mod(across,width) - 2.0 - (width-4.0)*hash(cell);
	float trail = mod(down,depth);
	float length_px = 5.0 + 5.0*layer + 5.0*hash(cell+37.0);
	float density = hash(cell+17.0);
	float line = max(0., 1.0 - abs(x)/1.6);
	return line * smoothstep(.0,length_px,trail) * step(trail,length_px) * density;
}

// Expanding, foreshortened rings on the paving and road.
float ripple(vec2 p) {
	vec2 size = vec2(45.,22.);
	vec2 cell = floor(p/size);
	float tick = seconds * (1.3 + hash(cell)) + hash(cell+12.);
	vec2 id = cell + floor(tick)*13.;
	vec2 center = vec2(10.,5.) + vec2(hash(id),hash(id+49.))*vec2(25.,12.);
	vec2 d = (mod(p,size) - center)*vec2(1.,1.35);
	float age = fract(tick);
	float ring = abs(length(d) - 1. - 6.*age);
	return max(0.,1.0-ring/1.7) * (1.-age) * step(.61,hash(id+3.));
}

void fragment() {
	vec2 p = floor(UV*(gully ? vec2(1152.,384.) : vec2(522.,294.)))*2.;
	float rain = .32*streaks(p,0.) + .44*streaks(p,1.);
	float pavement = 0.;
	bool sidewalk = p.x > 52. && p.y > 229. && p.y < 510.;
	bool road = p.x > 492.;
	bool sedan = p.x > 535. && p.x < 624. && p.y > 249. && p.y < 474.;
	bool wet = (road || sidewalk) && !sedan;
	if (gully) {
		// World-space pools along the trail, independent of the camera pan.
		wet = length((UV-vec2(.105,.39))*vec2(32.,34.)) < 1.
		   || length((UV-vec2(.194,.72))*vec2(35.,40.)) < 1.
		   || length((UV-vec2(.29,.26))*vec2(32.,33.)) < 1.
		   || length((UV-vec2(.50,.32))*vec2(30.,33.)) < 1.
		   || length((UV-vec2(.71,.42))*vec2(33.,33.)) < 1.
		   || length((UV-vec2(.867,.35))*vec2(35.,30.)) < 1.
		   || length((UV-vec2(.916,.55))*vec2(30.,34.)) < 1.;
	} else if (clearing) {
		// Footprints of the shallow pools in the clearing's ground texture.
		wet = length((UV-vec2(.33,.37))*vec2(20.,25.)) < 1.
		   || length((UV-vec2(.46,.83))*vec2(16.,34.)) < 1.
		   || length((UV-vec2(.73,.54))*vec2(21.,27.)) < 1.
		   || length((UV-vec2(.88,.33))*vec2(22.,36.)) < 1.;
	}
	if (wet) {
		pavement = .28*ripple(p);
	}
	float light = (clearing || gully) ? 0.0 : 1.0 - smoothstep(4.,97.,distance(p,vec2(145.,450.)));
	vec3 tint = mix(vec3(.60,.78,.99), vec3(1.,.81,.51), light);
	COLOR = vec4(tint, rain*(1.0+light*.7) + pavement);
}
