shader_type canvas_item;
render_mode unshaded;
#include "res://assets/shaders/fire_noise.gdshaderinc"

void fragment() {
	vec2 flow = vec2(UV.x*23.0-TIME*5.0, UV.y*3.0);
	float n = noise(flow)*.6 + noise(flow*2.31)*.27 + noise(flow*4.7)*.13;
	float distance_to_core = abs(UV.y-.5+.22*(n-.5));
	float heat = .93 - 2.8*distance_to_core + (n-.5)*1.27;
	heat *= smoothstep(.0,.45,UV.x)*(1.0-smoothstep(.94,1.,UV.x));
	vec3 fire = mix(vec3(.98,.085,.012),vec3(1.,.61,.045),smoothstep(.1,.72,heat));
	fire = mix(fire,vec3(1.,.97,.62),smoothstep(.7,1.18,heat));
	COLOR = vec4(fire, COLOR.a*smoothstep(.02,.52,heat));
}