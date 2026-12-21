shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never;

void fragment() {
	float radius = length(UV * 2.0 - 1.0);
	ALBEDO = vec3(.006, .003, .014);
	ALPHA = .55 * (1.0 - smoothstep(.22, 1.0, radius));
}
