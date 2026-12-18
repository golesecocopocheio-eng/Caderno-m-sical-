shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_back;
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);
void fragment() {
	ALBEDO = flash_color * flash;
}
