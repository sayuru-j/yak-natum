shader_type spatial;
render_mode cull_front, unshaded, fog_disabled;
uniform float outline_width = 0.018;
uniform vec3 ink : source_color = vec3(0.012, 0.005, 0.024);
#include "res://assets/shaders/whip.gdshaderinc"
void vertex() {
	VERTEX = whip_position(VERTEX);
	VERTEX += NORMAL * outline_width;
}
void fragment() {
	ALBEDO = ink;
}