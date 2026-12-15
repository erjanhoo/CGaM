shader_type canvas_item;
uniform float clock;
void fragment(){
	vec2 p=UV;
	vec2 a=abs(p-.5);
	float edge=smoothstep(.46,.53,length(a*vec2(1.,.85)));
	float water=edge*smoothstep(.065,.15,a.y);
	float wave=sin(clock*1.9+p.x*39.+p.y*12.)+sin(clock*2.7+p.y*48.);
	p.y+=floor(wave*water*2.)*TEXTURE_PIXEL_SIZE.y;
	p.x+=round(sin(p.y*146.+clock*2.)*water*2.)*TEXTURE_PIXEL_SIZE.x;
	vec3 tex=texture(TEXTURE,p).rgb;
	float light=1.+.15*water*wave;
	COLOR=vec4(tex*light,1.);
}
