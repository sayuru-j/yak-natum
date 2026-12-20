shader_type spatial;
render_mode cull_front, unshaded, fog_disabled;
uniform float outline_width = 0.012;
uniform vec3 ink : source_color = vec3(0.039216, 0.031373, 0.062745);
void vertex() {
	VERTEX += NORMAL * outline_width;
}
void fragment() {
	ALBEDO = ink;
}