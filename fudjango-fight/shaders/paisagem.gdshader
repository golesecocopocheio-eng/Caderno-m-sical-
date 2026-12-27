shader_type canvas_item;
// Paisagem do menu: o mar ondula e brilha, o reflexo na areia treme de leve e o sol pulsa.
uniform float hz = 0.45;      // horizonte (0 a 1 da imagem)
uniform float praia = 0.60;   // beira do mar
uniform vec2 sol = vec2(0.735, 0.387);

void fragment() {
	vec2 uv = UV;
	float mar = smoothstep(hz + 0.004, hz + 0.03, uv.y) * (1.0 - smoothstep(praia - 0.02, praia + 0.02, uv.y));
	float areia = smoothstep(praia + 0.01, praia + 0.08, uv.y);
	float prof = max(uv.y - hz, 0.001);
	float f = 7.0 / (prof + 0.03);
	float o = sin(uv.x * 90.0 + TIME * 1.3 + f) * 0.6 + sin(uv.x * 47.0 - TIME * 0.9 + f * 1.7) * 0.4;
	uv.x += mar * o * (0.0006 + prof * 0.012);
	uv.y += mar * sin(f * 1.3 - TIME * 1.6 + uv.x * 22.0) * prof * 0.022;
	uv.x += areia * sin(uv.y * 60.0 + TIME * 0.8) * 0.0010;
	vec3 c = texture(TEXTURE, uv).rgb;
	// brilhos que piscam no caminho do sol
	float l = max(max(c.r, c.g), c.b);
	float pisca = 0.5 + 0.5 * sin(TIME * 3.0 + uv.x * 260.0 + f * 5.0);
	c += mar * smoothstep(0.80, 1.0, c.g) * pisca * 0.22;
	float d = distance(vec2(UV.x * 2.22, UV.y), vec2(sol.x * 2.22, sol.y));
	c += vec3(0.16, 0.09, 0.03) * exp(-d * 5.0) * (0.5 + 0.5 * sin(TIME * 0.9));
	COLOR = vec4(c, 1.0);
}
