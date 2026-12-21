shader_type canvas_item;
render_mode unshaded;
#include "res://assets/shaders/moon.gdshaderinc"

uniform bool solar = false;
uniform bool captive = false;
uniform bool eclipse = false;
uniform bool blood = false;
uniform bool violet = false;

vec3 rivi(vec3 n) {
	vec2 uv = n.xy + n.z*vec2(.29,.06);
	float flow = noise(uv*6.0 + TIME*.12);
	float fire = .62*flow + .38*noise(uv*21.0+flow*2.0-TIME*.18);
	float heat = dot(n,normalize(vec3(-.32,-.4,1.)))+.43*(fire-.5);
	vec3 gold = mix(vec3(1.,.31,.04),vec3(1.,.84,.22),smoothstep(.03,.68,heat));
	gold = mix(gold,vec3(1.,1.,.82),smoothstep(.61,1.,heat));
	if (captive) {
		float crust = smoothstep(.27,.42,n.z+.57*(fire-.5));
		gold = mix(gold,vec3(.075,.019,.104)+vec3(.47,.068,.01)*fire*fire,crust);
	}
	return gold;
}

void fragment() {
	vec2 p = (UV-.5)*3.6;
	float d = length(p);
	vec3 edge = solar ? vec3(1.,.56,.08) : vec3(.65,.83,1.);
	if (blood) edge = vec3(1.,.15,.055);
	float halo = max(d-1.,0.);
	float alpha = (.54*exp(-halo*6.)+.38*exp(-halo*29.))*(1.-smoothstep(.5,.8,halo));
	if (solar && d>.94) {
		vec2 dir = p/d;
		float flare = noise(dir*13.+TIME*.37)*.15 + noise(dir*38.-TIME*.52)*.06;
		alpha = max(alpha,1.-smoothstep(.0,.065,d-.94-flare));
	}
	vec3 color = edge;
	if (d<1.015) {
		vec3 n = sphere_normal(p);
		vec3 shade = violet ? vec3(.28,.15,.53) : vec3(.16,.21,.52);
		vec3 light = violet ? vec3(1.,.87,1.) : vec3(.88,.98,1.);
		vec3 surface = solar ? rivi(n) : chani(n,shade,light);
		if (eclipse) {
			vec2 offset = (p-vec2(.085,-.095))/.82;
			vec3 dark = vec3(.055,.027,.106) + vec3(.22,.07,.05)*pow(1.-sphere_normal(offset).z,3.);
			surface = mix(surface,dark,1.-smoothstep(.985,1.,length(offset)));
		}
		color = mix(surface,edge,smoothstep(.93,1.,d));
		alpha = mix(1.,alpha,smoothstep(.995,1.014,d));
	}
	COLOR.rgb = color * COLOR.rgb;
	COLOR.a *= alpha;
}
