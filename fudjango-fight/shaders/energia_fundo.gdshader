shader_type canvas_item;
// Fundo da abertura: cenário escurecido, raios saindo do lutador e energia girando na cor do poder.
uniform sampler2D cena : filter_linear_mipmap, repeat_disable;
uniform sampler2D ruido : filter_linear, repeat_enable;
uniform vec4 cor : source_color = vec4(1.0, 0.5, 0.1, 1.0);
uniform vec2 centro = vec2(0.3, 0.5);
uniform float forca = 0.0;     // 0 parado, 1 carregado, 2 explodindo
uniform float prop = 2.2;
uniform float tt = 0.0;

void fragment() {
	vec2 d = (UV - centro) * vec2(prop, 1.0);
	float r = length(d);
	float a = atan(d.y, d.x) / 6.28318;
	vec2 cuv = vec2(0.28, 0.36) + (UV - 0.5) * vec2(0.44, 0.52) + vec2(0.22, 0.14);
	vec3 c = textureLod(cena, cuv, 1.5).rgb;
	float l = dot(c, vec3(0.3, 0.6, 0.1));
	vec3 fundo = mix(vec3(0.03, 0.01, 0.08), mix(cor.rgb, vec3(0.42, 0.18, 0.95), 0.62) * 0.8 + vec3(0.05, 0.02, 0.14), l) * (1.0 - 0.25 * min(forca, 1.0));
	// energia: ruído puxado para o centro (carga) ou para fora (explosão)
	float ir = forca > 1.0 ? -1.6 : 0.55;
	float n1 = texture(ruido, vec2(a * 2.0, log(r + 0.05) * 0.55 + tt * ir)).r;
	float n2 = texture(ruido, vec2(a * 3.0 + 0.37 + r * 0.2, log(r + 0.05) * 0.9 + tt * ir * 1.7)).r;
	float e = smoothstep(0.42, 0.95, n1 * 0.6 + n2 * 0.6) * smoothstep(1.7, 0.2, r);
	float raio = pow(0.5 + 0.5 * sin(a * 6.28318 * 9.0 + tt * 0.5), 5.0) * 0.5 + pow(0.5 + 0.5 * sin(a * 6.28318 * 14.0 - tt * 0.35), 9.0) * 0.6;
	float f = min(forca, 1.4);
	vec3 o = fundo;
	o += cor.rgb * e * (0.15 + 1.05 * f);
	o += cor.rgb * raio * smoothstep(1.6, 0.1, r) * (0.08 + 0.34 * f);
	o += mix(cor.rgb, vec3(1.0), 0.45) * exp(-r * (4.6 - 1.6 * f)) * (0.12 + 0.75 * f);
	o *= 1.0 - 0.45 * smoothstep(0.5, 1.4, length((UV - 0.5) * vec2(1.6, 1.5)));
	COLOR = vec4(o, 1.0);
}
