shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_mix;

uniform float phase;
uniform vec2 drift;
uniform float flare;

#include "res://assets/shaders/fire_noise.gdshaderinc"

void vertex() {
	// Anchor the base to the brazier while convection stays vertical.
	MODELVIEW_MATRIX = mat4(vec4(1,0,0,0),vec4(0,1,0,0),vec4(0,0,1,0),MODELVIEW_MATRIX[3]);
	VERTEX.y += .32;
	VERTEX.z += .055;
}

void fragment() {
	float t = TIME + phase;
	vec2 p = (vec2(UV.x,1.0-UV.y)-.5)*1.6 + vec2(0,.32);
	float h = max(p.y,0.0);
	float sway = noise(vec2(t*2.7,h*4.0-t*2.0))-.5;
	p.x -= drift.x*h + sway*(.035+.29*h);
	p.y /= 1.0 + drift.y + .15*flare;
	vec2 flow = vec2(p.x*8.5,p.y*4.0-t*3.5);
	float eddy = noise(flow + vec2(sway,phase));
	float turbulence = .58*eddy + .29*noise(flow*2.21 + eddy) + .13*noise(flow*4.67);
	float shape = 1.03 - length(vec2(p.x*5.5,max(p.y,0.0)*1.68));
	float heat = shape + (turbulence-.5)*(.58+1.55*h);
	float base = smoothstep(-.083,.022,p.y);
	base *= 1.0-smoothstep(.078,.144+smoothstep(0.0,.16,h)*.16,abs(p.x));
	float flame = smoothstep(.035,.18,heat)*base;
	vec3 fire = mix(vec3(1.24,.041,.002),vec3(1.9,.49,.018),smoothstep(.12,.54,heat));
	fire = mix(fire,vec3(2.8,1.85,.61),smoothstep(.47,.89,heat));
	float glow = exp(-13.0*length(vec2(p.x,p.y*.76-.105)))*(.65+.38*eddy);
	float smoke = .126*smoothstep(.33,.68,h)*(1.0-smoothstep(.035,.29,abs(p.x)))
		*smoothstep(.25,.72,turbulence);
	float opacity = flame + (glow+smoke)*(1.0-flame);
	ALBEDO = (fire*flame + (vec3(1.45,.22,.022)*glow+vec3(.13,.09,.12)*smoke)*(1.0-flame))/max(.001,opacity);
	ALPHA = min(opacity,1.0) * smoothstep(-.47,-.25,p.y) * (1.0-smoothstep(.76,1.01,h)) * (1.0-smoothstep(.63,.79,abs(UV.x-.5)*1.6));
}