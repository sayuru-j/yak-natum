shader_type canvas_item;
render_mode unshaded;
#include "res://assets/shaders/moon.gdshaderinc"

uniform bool daylight = false;
const vec3 LUMA = vec3(.30,.59,.11);

// The summit is painted, so use local contrast in place of mesh normals.
vec3 cel_landscape(vec3 paint, float left, float right, float up, float down) {
	float value = dot(paint,LUMA);
	float local = .5*value + .125*(left+right+up+down);
	float contrast = length(vec2(left-right,up-down));
	float ink = smoothstep(.18,.42,contrast) * (1.-smoothstep(.58,.88,value));
	float shade = 1.-smoothstep(.41,.46,local);
	float highlight = smoothstep(.64,.68,local);
	vec3 tone = paint * mix(vec3(1.),vec3(.57,.54,.81),shade);
	tone += vec3(.1,.087,.054)*highlight;
	// Preserve cloud gradients and distant peaks.
	float foreground = 1.-smoothstep(.60,.84,local);
	tone = mix(paint,tone,foreground);
	return mix(tone,vec3(.032,.02,.074),.82*ink);
}

vec3 moonlight(vec3 paint, vec2 screen, float aspect) {
	float value = dot(paint,LUMA);
	float mist = value * value;
	vec3 night = mix(vec3(.015,.015,.082), vec3(.14,.21,.48), mist);
	night += vec3(.12,.22,.22) * pow(value, 8.0);
	night += .28 * (paint - value);
	vec2 p = (screen - vec2(.709,.213)) * vec2(aspect, 1.0);
	float d = length(p);
	vec2 grid = p * 71.0;
	float star = random_value(floor(grid));
	vec2 offset = vec2(random_value(floor(grid)+2.0), random_value(floor(grid)-3.0));
	float sparkle = 1.0 - smoothstep(.0,.115,length(fract(grid)-.24-.52*offset));
	night += sparkle * smoothstep(.925,1.0,star) * (1.0-smoothstep(.25,.49,screen.y));
	night += vec3(.41,.7,.87) * exp(-d*10.0);
	if (d < .087) {
		vec3 moon = chani(sphere_normal(p/.085),vec3(.12,.26,.56),vec3(.96,1.,1.));
		night = mix(night, moon, 1.0-smoothstep(.083,.085,d));
	}
	return night;
}

void fragment() {
	vec2 pixel = fwidth(UV);
	float left = dot(texture(TEXTURE,UV-vec2(pixel.x,0.)).rgb,LUMA);
	float right = dot(texture(TEXTURE,UV+vec2(pixel.x,0.)).rgb,LUMA);
	float up = dot(texture(TEXTURE,UV-vec2(0.,pixel.y)).rgb,LUMA);
	float down = dot(texture(TEXTURE,UV+vec2(0.,pixel.y)).rgb,LUMA);
	vec3 paint = cel_landscape(COLOR.rgb,left,right,up,down);
	COLOR.rgb = daylight ? paint : moonlight(paint, SCREEN_UV, SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x);
}
