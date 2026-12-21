shader_type canvas_item;
render_mode unshaded;
uniform bool blue_moon = false;
uniform bool moonlit = true;
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 q=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1)),f.x),f.y);
}
float clouds(vec2 p){
	return .52*noise(p)+.27*noise(p*2.17)+.14*noise(p*4.41)+.07*noise(p*9.02);
}
void fragment(){
	vec2 uv=UV;
	vec2 p=uv-vec2(.52,.46);
	float vignette=smoothstep(.29,.69,length(p*vec2(1.14,.92)));
	float n=clouds(uv*vec2(5.,26.)+vec2(TIME*.009,0.));
	float haze=clouds(uv*vec2(9.,43.)-vec2(TIME*.017,0.));
	float rays=noise(vec2(atan(p.x,p.y+.00001)*22.,.8))*smoothstep(.08,.21,length(p));
	float d=length(p*vec2(1.78,1.));
	float a=(.25*n+.21*rays)*(1.-smoothstep(.23,.56,d));
	a+=smoothstep(.43,.83,haze)*(.19+.28*smoothstep(.47,.69,uv.y));
	a*=1.-smoothstep(.72,.84,uv.y);
	a+=.032*hash(FRAGCOORD.xy);
	vec3 light=mix(vec3(1.,.42,.24),vec3(1.,.91,.61),smoothstep(.12,.7,n));
	if(moonlit){
		light=mix(vec3(.33,.12,.81),vec3(1.,.37,.75),n);
		a+=.24*smoothstep(.31,.66,uv.y)*(1.-smoothstep(.72,.82,uv.y))*haze;
	}
	if(blue_moon) light=mix(vec3(.13,.31,.34),vec3(.74,.93,.91),n);
	COLOR=vec4(mix(light,vec3(.044,.012,.086),vignette),a+.59*vignette);
}