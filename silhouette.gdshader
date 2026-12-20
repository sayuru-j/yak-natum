shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float rim_strength = 1.0;
uniform float warmth = 0.0;
void fragment(){
	vec3 n=normalize(NORMAL);
	float edge=1.0-clamp(abs(dot(n,VIEW)),0.0,1.0);
	float key=max(0.0,dot(n,normalize(vec3(-.68,.74,.06))));
	float bounce=max(0.0,dot(n,normalize(vec3(.95,-.32,.1))));
	vec3 sky=mix(vec3(.28,.57,.92),vec3(1.0,.48,.13),warmth);
	vec3 glow=sky*(.70*pow(edge,3.)+.038*edge)*key;
	glow+=vec3(.54,.17,.055)*pow(edge,4.)*bounce*.49;
	ALBEDO=vec3(.002,.0024,.0045)+rim_strength*(glow+vec3(.004,.006,.01)*key*key);
}