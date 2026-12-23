shader_type spatial;
render_mode cull_disabled, unshaded;
// bandeirinhas dos cenários pintados: uma só malha para todas (MultiMesh), cada uma com a sua cor e balanço
void vertex() {
	float ph = float(INSTANCE_ID) * 0.7;
	VERTEX.z += sin(TIME * 3.0 + ph + VERTEX.y * 6.0) * 0.06 * (0.5 - VERTEX.y);
}
void fragment() { ALBEDO = COLOR.rgb; }
