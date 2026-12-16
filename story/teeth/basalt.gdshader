shader_type canvas_item;
uniform bool gate_closed = false;
uniform int room = 9;
uniform float clock = 0.0;
varying vec2 pos;
void vertex(){pos=VERTEX;}
float hash(vec2 v){
	vec3 p=fract(v.xyx*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float noise(vec2 v){
	vec2 a=floor(v),b=smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}
// Cell identity, edge distance, oriented plane. Quantise before shading.
vec3 slab(vec2 p){
	vec2 a=floor(p), f=fract(p);
	float first=5.,second=5.,id=0.,slope=0.;
	for(int i=-1;i<=1;i++){
		for(int j=-1;j<=1;j++){
			vec2 off=vec2(float(i),float(j));
			float n=hash(a+off);
			vec2 d=off+0.14+0.72*vec2(n,hash(a+off+45.))-f;
			float dist=dot(d,d);
			if(dist<first){
				second=first;first=dist;id=n;slope=d.y*0.7+d.x*0.3;
			}else{second=min(second,dist);}
		}
	}
	return vec3(id,second-first,slope);
}
void fragment(){
	vec2 p=floor(pos*0.5)*2.;
	vec2 q=p+float(room)*126.;
	float t=clock;
	float fine=hash(p);
	float rough=noise(q/8.);
	float n=noise(q/31.);
	vec2 a=abs(p-vec2(520.,286.));
	float d=max(a.x-470.,a.y-188.)+max(0.,a.x+a.y-533.)*.44;
	if(room==8){d=max(d,42.-abs(p.x-550.));}
	if(room<6){d=max(a.x-496.,a.y-196.);}
	d+=(n-.5)*39.+(rough-.5)*12.+(fine-.5)*4.;
	vec3 c;
	if(d>34.){
		vec2 water=p*vec2(.024,.068);
		float swell=noise(water+vec2(t*.23,t*.74))*.65+noise(water*2.-vec2(t*.4,t*1.3))*.35;
		float foam=d-51.+sin(t*1.45+p.x*.014)*9.+(swell-.5)*51.+(fine-.5)*9.;
		c=mix(vec3(.025,.063,.106),vec3(.16,.305,.365),floor(swell*8.)/8.);
		if(foam<5. || (swell>.72 && d<95.)){c=vec3(.28,.435,.52);}
		if(foam< -3.){c=vec3(.53,.66,.71);}
		if(foam< -12.){c=vec3(.74,.82,.85);}
		if(d<42.){c*=.61;}
	}else{
		vec2 v=q+vec2(rough,n)*6.;
		bool edge=d> -24.;
		vec3 stone=slab(v/(edge?vec2(31.,38.):vec2(49.,29.)));
		float light=.78+.28*stone.x+stone.z*.22+.24*(rough-.5)+.21*(fine-.5);
		if(stone.y<.055){light*=.62;}
		else if(stone.y<.12 && stone.z<0.){light+=.34;}
		c=vec3(.202,.226,.292)*floor(light*14.)/14.;
		if(edge){
			if(d>0.){c*=.31+.42*hash(floor(p.xx/vec2(9.,29.)));}
			else if(d > -5.){c+=vec3(.19,.23,.26)*rough;}
			if(n>.62 && fine>.56 && d<10.){c=vec3(.55,.414,.21)*rough;}
		}else{
			float wet=noise(q/vec2(83.,36.))*.67+.23*n+.1*rough;
			if(wet>.55){
				float wave=noise(p/vec2(18.,3.)+vec2(.14*t,.44*t));
				c=mix(c,vec3(.083,.122,.166),.67);
				if(wave>.65 || wet<.563){c+=vec3(.095,.136,.17)*(.5+rough);}
				if(wave>.81){c+=vec3(.13,.16,.19);}
			}

		}
	}
	if(room<6){
		c*=vec3(.76,1.,.93);
		if(p.y<107.+n*32. || d>0.){
			vec3 wall=slab(q/vec2(41.,77.));
			c=vec3(.094,.154,.185)*(.5+wall.x+wall.z*.51);
			if(wall.y<.08){c*=.48;}
			if(rough>.67 && fine>.81 && p.y>88.){c=vec3(.19,.57,.52);}
		}
	}
	// A narrow fast current across the threshold. Broken foam follows both lips.
	if (room == 10 && gate_closed && abs(p.x - 811.) < 74. && p.y > 113. && p.y < 451.) {
		vec2 drift = vec2(p.x, p.y - t * 73.);
		float bank = abs(p.x - 811. + 6.*sin(p.y*.047) + (n-.5)*16.);
		float eddy = noise(drift/vec2(9.,24.));
		float margin = bank - (16. + 16.*rough + 7.*eddy);
		float stream = noise(drift/vec2(5.,19.));
		c *= .59 + .41*smoothstep(-1.,13.,margin);
		if (margin < 0.) {
			c = vec3(.056,.14,.21) + vec3(.095,.19,.23)*floor(eddy*5.)/5.;
			if (stream>.64 || margin> -6.) c+=vec3(.12,.20,.23);
			if ((margin> -8. && eddy+fine>1.) || stream>.82) c=vec3(.56,.76,.8);
		}
	}
	c*=1.-.72*smoothstep(.73,1.42,length(a/vec2(592.,338.)));
	COLOR=vec4(c,1.);
}
