shader_type spatial;
render_mode specular_disabled, fog_disabled;

uniform sampler2D albedo_tex : source_color, hint_default_white;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float shadow_threshold = 0.05;
uniform float shadow_softness : hint_range(0.001, 0.1) = 0.02;
uniform vec3 shadow_tint : source_color = vec3(0.32, 0.25, 0.48);
uniform vec3 rim_color : source_color = vec3(0.58, 0.89, 1.0);
uniform float rim_threshold = 0.67;
uniform float rim_strength = 0.75;
uniform float hit_flash = 0.0;

void fragment() {
	ALBEDO = texture(albedo_tex, UV).rgb * albedo_color.rgb;
	float fresnel = 1.0 - max(dot(NORMAL, VIEW), 0.0);
	float edge = smoothstep(rim_threshold - 0.025, rim_threshold + 0.025, fresnel);
	EMISSION = mix(rim_color * rim_strength * edge, vec3(1.0), hit_flash);
}

void light() {
	float band = smoothstep(shadow_threshold - shadow_softness,
		shadow_threshold + shadow_softness, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += mix(shadow_tint, vec3(1.0), band) * LIGHT_COLOR * ATTENUATION / PI;
}