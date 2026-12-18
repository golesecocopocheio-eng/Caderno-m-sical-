shader_type spatial;
render_mode cull_disabled;
uniform vec3 col : source_color = vec3(1.0, 0.2, 0.2);
uniform float phase = 0.0;
void vertex() {
	float w = sin(TIME * 3.0 + phase + VERTEX.y * 6.0) * 0.06 * (0.5 - VERTEX.y);
	VERTEX.z += w;
}
void fragment() { ALBEDO = col; ROUGHNESS = 0.8; EMISSION = col * 0.12; }
