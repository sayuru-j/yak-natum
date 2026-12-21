shader_type spatial;
render_mode specular_disabled, ambient_light_disabled, fog_disabled;

uniform sampler2D albedo_tex : source_color, hint_default_white;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float shadow_threshold = 0.05;
uniform float shadow_softness : hint_range(0.001, 0.1) = 0.02;
uniform vec3 shadow_tint : source_color = vec3(0.29, 0.17, 0.52);
uniform vec3 key_tint : source_color = vec3(1.0, 0.29, 0.57);
uniform float neon : hint_range(0.0, 1.0) = 1.0;
uniform vec3 rim_color : source_color = vec3(0.58, 0.89, 1.0);
uniform float rim_threshold = 0.67;
uniform float rim_strength = 0.75;
uniform float steel = 0.0;
#include "res://assets/shaders/stage_surface.gdshaderinc"
uniform vec3 self_light : source_color = vec3(0.0);
uniform float hit_flash = 0.0;

#include "res://assets/shaders/whip.gdshaderinc"
void vertex() {
	VERTEX = whip_position(VERTEX);
}

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb * albedo_color.rgb;
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX,1.)).xyz;
	if (surface_kind!=0) {
		base = stage_surface(base,world,UV);
	}
	float value = dot(base, vec3(0.30, 0.59, 0.11));
	// Retain local costume colour while letting the key light colour skin and steel.
	vec3 pigment = mix(base, vec3(value), 0.58 * neon);
	float facing = max(dot(NORMAL, VIEW), 0.0);
	float ink = 1.0 - smoothstep(0.10, 0.17, facing);
	if (surface_kind!=0) ink *= .45;
	float crease = smoothstep(0.55, 1.15, length(fwidth(NORMAL)));
	ink = max(ink, crease * 0.88);
	ALBEDO = pigment * (1.0 - ink);
	// Keep a thin black contour outside the reflected light.
	float rim = smoothstep(rim_threshold - 0.02, rim_threshold + 0.02, 1.0 - facing);
	rim *= smoothstep(-0.2, 0.25, dot(NORMAL, normalize(vec3(-0.8, 0.6, 0.0))));
	EMISSION = mix(self_light + rim_color * rim_strength * rim * (1.0 - ink), vec3(1.0), hit_flash);
	if (surface_kind!=0) {
		float haze = smoothstep(3.4,17.,-world.z);
		EMISSION += .105*base + haze*haze_color*.78;
		ALBEDO *= 1.-.62*haze;
	}
}

void light() {
	float n = dot(NORMAL, LIGHT);
	float band = smoothstep(shadow_threshold - shadow_softness, shadow_threshold + shadow_softness, n);
	float lit = smoothstep(0.54 - shadow_softness, 0.54 + shadow_softness, n);
	vec3 key = mix(vec3(1.0), key_tint * 2.45, neon);
	vec3 mid = mix(vec3(0.60, 0.53, 0.72), vec3(0.82, 0.048, 0.30), neon);
	// A cool bounce from the opposite side separates the far arm and jaw.
	float bounce = smoothstep(0.28, 0.34, -NORMAL.x) * neon;
	vec3 shade = mix(shadow_tint, mix(mid, key, lit), band);
	shade = mix(shade, vec3(.32,.18,1.18), bounce * (1.0 - lit) * .76);
	shade = mix(shade, vec3(.7,.66,1.3), steel * (.38 + .42 * lit) * neon);
	if (!LIGHT_IS_DIRECTIONAL) {
		shade = vec3(.16 + .84 * max(n, 0.0));
	}
	DIFFUSE_LIGHT += shade * LIGHT_COLOR * ATTENUATION / PI;
}