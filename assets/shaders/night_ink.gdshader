shader_type canvas_item;
render_mode unshaded;

// Grade the painted layers before the fighters, effects and interface are drawn.
void fragment() {
	vec3 c = COLOR.rgb;
	float v = dot(c, vec3(.30,.59,.11));
	vec3 dusk = mix(vec3(.013,.006,.04), vec3(.29,.15,.66), smoothstep(.08,.68,v));
	dusk = mix(dusk, vec3(.98,.59,.89), smoothstep(.60,1.,v));
	float fire = smoothstep(.08,.28,c.r-c.b);
	COLOR.rgb = mix(dusk, vec3(c.r,c.g*.54,c.r*.41),fire);
}