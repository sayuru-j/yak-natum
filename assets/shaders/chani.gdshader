shader_type canvas_item;
render_mode unshaded;
#include "res://assets/shaders/fire_noise.gdshaderinc"

void fragment() {
	vec3 paint = COLOR.rgb;
	float value = dot(paint, vec3(.3,.59,.11));
	float mist = value * value;
	vec3 night = mix(vec3(.015,.015,.082), vec3(.14,.21,.48), mist);
	night += vec3(.12,.22,.22) * pow(value, 8.0);
	night += .28 * (paint - value);
	vec2 p = (SCREEN_UV - vec2(.709,.213)) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	float d = length(p);
	vec2 grid = p * 71.0;
	float star = random_value(floor(grid));
	vec2 offset = vec2(random_value(floor(grid)+2.0), random_value(floor(grid)-3.0));
	float sparkle = 1.0 - smoothstep(.0,.115,length(fract(grid)-.24-.52*offset));
	night += sparkle * smoothstep(.925,1.0,star) * (1.0-smoothstep(.25,.49,SCREEN_UV.y));
	night += vec3(.41,.7,.87) * exp(-d*10.0);
	if (d < .087) {
		float maria = noise(p*37.0) * .13 + noise(p*110.0) * .075;
		vec3 moon = vec3(.97,1.,1.) - vec3(1.,.64,.22)*maria;
		night = mix(night, moon, 1.0-smoothstep(.083,.085,d));
	}
	COLOR.rgb = night;
}
