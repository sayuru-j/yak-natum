// All scenery uses the character light bands. World-space grain stays fixed
// to the static geometry when the camera tracks a fighter.
uniform int surface_kind = 0;
uniform sampler2D weather : repeat_enable, filter_linear_mipmap;
uniform vec3 haze_color : source_color = vec3(.37,.43,.52);

float grain_at(vec2 p) {
	return texture(weather,p).r;
}

vec3 stage_surface(vec3 base, vec3 p, vec2 uv) {
	float coarse = grain_at((p.xz + p.y*vec2(.53,.81))*.065);
	float fine = grain_at((p.xz + p.y*vec2(.24,.76))*3.7);
	float mottle = .5 + coarse*.65 + fine*.31;
	if (surface_kind==2) {
		float grain = grain_at(vec2(p.x*1.19+.021*coarse,p.z*.023));
		float cut = grain_at(vec2(p.x*4.1+.054*grain,p.z*.057));
		float edge = min(fract(uv.x*3.), 1.-fract(uv.x*3.));
		mottle *= .04 + grain*1.12 + cut*.64 + .28*(1.-smoothstep(.0,.044,edge));
	} else if (surface_kind==3) {
		mottle *= .14+fine*.88+coarse*.83;
		mottle *= .33+grain_at(p.xz*.74)*1.2;
	} else if (surface_kind==4) {
		float node = fract(p.y*1.42+p.x*.031+p.z*.13);
		mottle *= .37 + grain_at(vec2(uv.x*1.3,p.y*.017))*.93;
		mottle *= 1.0-.47*step(node,.047)+.32*step(.955,node);
	}
	float pool = 1.0 - smoothstep(.0,6.6,abs(p.x-.8));
	float edge = smoothstep(.2,5.6,p.z);
	float canopy = grain_at(p.xz*.037+vec2(.013,.002)*p.y);
	float dappling = mix(.51,1.22,smoothstep(.35,.64,canopy));
	float contact = mix(.35,1.,max(smoothstep(.0,1.45,p.y),smoothstep(-3.4,-.2,p.z)));
	return base*mottle*(.28+.76*pool)*(1.-.82*edge)*dappling*contact;
}
