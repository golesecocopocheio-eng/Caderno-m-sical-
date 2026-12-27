shader_type canvas_item;
// Coqueiro no vento: a base fica firme, a copa balança e as pontas das folhas tremem.
uniform float fase = 0.0;

void fragment() {
	float alto = 1.0 - UV.y;
	vec2 uv = UV;
	uv.x += (sin(TIME * 0.8 + fase) * 0.012 + sin(TIME * 1.9 + fase) * 0.004) * alto * alto;
	uv.y += sin(TIME * 2.3 + UV.x * 9.0 + fase) * 0.0035 * smoothstep(0.25, 0.6, alto);
	COLOR = texture(TEXTURE, uv) * COLOR;
}
