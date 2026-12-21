#include "res://assets/shaders/fire_noise.gdshaderinc"

// Orthographic sphere intersection. The front hemisphere curves the markings
// and compresses the craters towards the limb, even on the menu canvas.
vec3 sphere_normal(vec2 p) {
	return normalize(vec3(p, sqrt(max(0.0, 1.0 - dot(p,p)))));
}

float crater(vec3 n, vec2 center, float radius) {
	vec3 delta = (n - sphere_normal(center)) / radius;
	float r = length(delta);
	float lip = smoothstep(.76,.94,r) * (1.0-smoothstep(.94,1.15,r));
	float bowl = 1.0-smoothstep(.69,.91,r);
	return (bowl-lip)*(.075*clamp(delta.x+delta.y,-1.,1.)-.04);
}

vec3 chani(vec3 n, vec3 shade, vec3 light) {
	vec2 q = n.xy + n.z*vec2(.21,-.13);
	float rock = noise(q*4.1)*.52 + noise(q*11.0)*.29 + noise(q*32.0)*.19;
	float maria = smoothstep(.46,.55,rock);
	float relief = crater(n,vec2(-.43,.18),.176) + crater(n,vec2(-.63,.38),.076)
		+ crater(n,vec2(.32,-.43),.124) + crater(n,vec2(.12,.58),.086)
		+ crater(n,vec2(.66,.06),.18) + crater(n,vec2(-.19,-.62),.062);
	float sun = dot(n,normalize(vec3(-.66,-.51,.69))) + .16*(rock-.5);
	float band = .58*smoothstep(-.15,.93,sun) + .28*smoothstep(.11,.16,sun)
		+ .14*smoothstep(.55,.59,sun);
	vec3 color = mix(shade,light,band);
	color *= 1.05 - .135*maria - .105*rock + relief;
	float rim = 1.0-smoothstep(.0,.38,n.z);
	return mix(color, light, .8*rim);
}
