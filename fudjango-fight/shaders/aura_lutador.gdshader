shader_type canvas_item;
// Arte original do lutador com aura: chamas na cor do poder em volta do corpo, luz na beirada e uma
// respiração bem leve. O desenho (rosto, roupa) não muda.
uniform sampler2D ruido : filter_linear, repeat_enable;
uniform vec4 cor : source_color = vec4(1.0, 0.5, 0.1, 1.0);
uniform float forca = 0.0;
uniform float clarao = 0.0;
uniform float folga = 1.5;     // a área é maior que o desenho, para caber a aura
uniform vec2 px = vec2(0.02, 0.012);
uniform float tt = 0.0;

float al(sampler2D t, vec2 u) {
	vec2 b = step(vec2(0.0), u) * step(u, vec2(1.0));
	return texture(t, clamp(u, 0.0, 1.0)).a * b.x * b.y;
}

void fragment() {
	vec2 u = (UV - 0.5) * folga + 0.5;
	u.y += sin(tt * 1.9) * 0.0035 * (1.0 - clamp(u.y, 0.0, 1.0));
	u.x += sin(tt * 1.3 + u.y * 2.5) * 0.0022 * (1.0 - clamp(u.y, 0.0, 1.0));
	vec4 b = texture(TEXTURE, clamp(u, 0.0, 1.0)); b.a = al(TEXTURE, u);
	float n = texture(ruido, vec2(u.x * 1.3, u.y * 0.7 + tt * 0.75)).r;
	float g = 0.0; float perto = 0.0;
	if (forca > 0.01) {
		vec2 q = u + vec2((n - 0.5) * px.x * 2.2, 0.0);
		for (int i = 0; i < 10; i++) {
			float a = float(i) * 0.62832;
			vec2 o = vec2(cos(a), sin(a)) * px;
			o.y += px.y * (0.4 + 3.2 * n);          // a chama sobe
			g += al(TEXTURE, q + o * 1.5);
			perto += al(TEXTURE, u + vec2(cos(a), sin(a)) * px * 0.42);
		}
		g /= 10.0; perto /= 10.0;
	}
	float ch = clamp(g * (0.55 + 0.9 * n), 0.0, 1.0) * forca;
	float bei = smoothstep(0.0, 0.5, perto) * forca;
	vec3 fora = mix(cor.rgb, vec3(1.0, 0.98, 0.9), clamp(bei * 0.75 + ch * 0.15, 0.0, 1.0));
	float fa = clamp(ch * 0.85 + bei * 0.8, 0.0, 1.0) * (1.0 - b.a);
	vec3 dentro = b.rgb + cor.rgb * (1.0 - smoothstep(0.55, 1.0, perto)) * forca * 0.75;
	dentro = mix(dentro, vec3(1.0, 0.97, 0.9), clarao);
	float at = b.a + fa;
	COLOR = vec4(mix(fora, dentro, b.a / max(at, 0.001)), at);
}
