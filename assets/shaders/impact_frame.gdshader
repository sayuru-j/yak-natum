shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D fighters : filter_linear, repeat_disable;
uniform int mode = 0;
uniform vec2 impact_uv = vec2(.5);
uniform float burst_intensity = 0.;

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 p = (uv-impact_uv) * vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.);
	float r = length(p);
	float a = atan(p.y,p.x+0.000001)/TAU+.5;
	float grit = hash(floor(FRAGCOORD.xy*.65))-.5;
	float lines = 0.;
	for (int j=0;j<2;j++){
		float spoke = a*(j==0 ? 89. : 179.) + grit*.034;
		float seed = hash(vec2(floor(spoke),float(j)));
		float start = .075 + seed*seed*.43;
		float width = clamp((r-start)*(.058+.25*seed),0.,.134);
		if (width<=0.) {continue;}
		float dist = abs(fract(spoke)-.27-.42*seed);
		lines = max(lines,1.-smoothstep(width,width+.029,dist));
	}
	lines *= burst_intensity*smoothstep(.07,.31,r);
	vec3 ink = mode==1 ? vec3(0.) : vec3(1.);
	vec3 paper = mode==1 ? vec3(1.) : vec3(0.);
	if (mode==3) paper=texture(screen_tex,uv).rgb;
	if (mode==0) {
		COLOR=vec4(.94,.79,.61,lines*.32);
	} else {
		float actor=smoothstep(.32,.66,texture(fighters,uv).a+grit*.09);
		vec3 speed = mode==3 ? vec3(1.,.025,.09) : ink;
		COLOR=vec4(mix(mix(paper,speed,lines),ink,actor),1.);
	}
}
