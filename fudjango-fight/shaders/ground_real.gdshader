shader_type spatial;
// Chão dos mundos realistas: textura de verdade (cor, relevo e brilho feitos no Blender),
// variação grande para não ver repetição, névoa da distância igual à do fundo,
// ondinhas nas poças (chuva fina / umidade) e anéis de água onde os lutadores pisam.
uniform sampler2D tex_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_brilho : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float tile = 8.0;              // metros que a textura cobre
uniform vec3 tint = vec3(1.0);
uniform vec3 haze_color : source_color = vec3(0.6, 0.65, 0.6);
uniform float haze_start = 14.0;
uniform float haze_end = 58.0;
uniform float haze_max = 0.85;
uniform float ripples = 1.0;           // ondinhas nas poças (0 = desligado)
uniform float wet = 1.0;               // quanto as poças brilham
uniform vec4 pe0 = vec4(0.0, 0.0, 0.0, -9.0);   // pé do lutador 1: x, força, z, tempo do último passo
uniform vec4 pe1 = vec4(0.0, 0.0, 0.0, -9.0);
uniform float t_now = 0.0;
uniform vec4 marca0 = vec4(0.0, 0.0, -99.0, 0.5);   // marca no chão onde alguém caiu: x, z, tempo, raio
uniform vec4 marca1 = vec4(0.0, 0.0, -99.0, 0.5);
varying vec3 wpos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// anel de onda: devolve a inclinação (para o relevo) num ponto, a partir do centro e da idade
vec2 ring(vec2 d, float age, float speed, float life) {
	if (age < 0.0 || age > life) return vec2(0.0);
	float r = age * speed;
	float dist = length(d);
	float w = 0.035 + age * 0.04;
	float k = (dist - r) / w;
	float a = exp(-k * k) * (1.0 - age / life);
	return normalize(d + 1e-4) * a * sin(k * 3.0);
}

float marca(vec4 m) {
	float age = t_now - m.z;
	if (age < 0.0 || age > 8.0) return 0.0;
	float d = length(wpos.xz - m.xy) / m.w;
	float borda = vnoise(wpos.xz * 9.0) * 0.35;
	return (1.0 - smoothstep(0.55 - borda, 1.0 - borda, d)) * (1.0 - age / 8.0) * min(age * 8.0, 1.0);
}

void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 uv = wpos.xz / tile;
	vec3 c = texture(tex_cor, uv).rgb;
	vec3 nm = texture(tex_normal, uv).rgb;
	float r = texture(tex_brilho, uv).r;
	// variação grande: manchas mais claras/escuras e mais/menos úmidas (esconde a repetição)
	float m1 = vnoise(wpos.xz * 0.07);
	float m2 = vnoise(wpos.xz * 0.23 + 7.3);
	c *= tint * (0.82 + 0.3 * m1) * (0.9 + 0.15 * m2);
	float mk = max(marca(marca0), marca(marca1));
	float puddle = max((1.0 - smoothstep(0.12, 0.32, r)) * wet, mk * 0.8);
	c *= 1.0 - mk * 0.45;
	vec2 slope = vec2(0.0);
	// ondinhas nas poças: gotas caindo em lugares sorteados
	if (ripples > 0.0) {
		vec2 g = wpos.xz * 1.6;
		vec2 cell = floor(g);
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec2 cc = cell + vec2(float(i), float(j));
				float h = hash(cc);
				float ph = fract(t_now * (0.35 + h * 0.3) + h * 7.0);
				vec2 ctr = cc + vec2(hash(cc + 3.1), hash(cc + 5.7));
				slope += ring((g - ctr) / 1.6, ph * 1.4, 0.32, 1.4) * 0.8;
			}
		}
		slope *= puddle * ripples;
	}
	// passos dos lutadores: anel que abre na água onde pisaram
	vec2 s0 = ring(wpos.xz - pe0.xz, t_now - pe0.w, 0.7, 1.1) * pe0.y;
	vec2 s1 = ring(wpos.xz - pe1.xz, t_now - pe1.w, 0.7, 1.1) * pe1.y;
	slope += (s0 + s1) * (0.35 + puddle * 0.9);
	nm.xy += slope * 0.5;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = mix(r, 0.04, puddle * 0.6);
	SPECULAR = 0.2 + puddle * 0.35;
	c *= 1.0 - puddle * 0.25;
	// névoa da distância (o fundo pintado no Blender tem a mesma névoa)
	float d = length(wpos - CAMERA_POSITION_WORLD);
	float hz = smoothstep(haze_start, haze_end, d) * haze_max;
	ALBEDO = c * (1.0 - hz);
	EMISSION = haze_color * hz;
}
