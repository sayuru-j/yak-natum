shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D cloth : source_color,filter_linear_mipmap;
void fragment(){
	vec3 n=normalize(NORMAL);
	vec3 paint=texture(cloth,UV).rgb;
	float sun=smoothstep(-.32,.44,dot(n,normalize(vec3(-.65,.7,.38))));
	float edge=pow(1.-abs(dot(n,VIEW)),3.);
	vec3 shade=mix(vec3(.44,.48,.65),vec3(1.21,1.08,.94),sun);
	ALBEDO=paint*shade+vec3(.013,.014,.026)+edge*sun*vec3(.63,.55,.38);
}