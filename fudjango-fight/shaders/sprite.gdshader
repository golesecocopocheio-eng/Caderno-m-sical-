shader_type spatial;
// Lutador 2D: o desenho do pôster num plano subdividido, deformado por um
// "esqueleto 2D" (14 ossos) — braços, pernas, tronco e cabeça se mexem.
// Também: inclinação (shear), espelho, flash e rastro.
render_mode unshaded, cull_disabled, blend_mix, depth_prepass_alpha;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D wtex0 : filter_linear, repeat_disable;   // quadril, tronco, cabeça, braço frente
uniform sampler2D wtex1 : filter_linear, repeat_disable;   // antebraço frente, braço trás, antebraço trás, coxa frente
uniform sampler2D wtex2 : filter_linear, repeat_disable;   // canela frente, coxa trás, canela trás, pé frente
uniform sampler2D wtex3 : filter_linear, repeat_disable;   // pé trás, partes soltas (rabo, saia, acessórios)
uniform float rigged = 0.0;
// desenho em camadas: cada peça (braço, perna, rabo, corpo) só obedece aos seus ossos
uniform vec4 bmask0 = vec4(1.0);
uniform vec4 bmask1 = vec4(1.0);
uniform vec4 bmask2 = vec4(1.0);
uniform vec2 bmask3 = vec2(1.0);
uniform int main_bone = 1;
uniform vec4 bone_m[14];     // matriz 2x2 de cada osso (a, b, c, d)
uniform vec2 bone_t[14];      // translação de cada osso
uniform vec2 size = vec2(1.0, 1.9);
uniform float flip = 0.0;
uniform float shear = 0.0;
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);
uniform float alpha_mul = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float ghost = 0.0;
// "Supremo": troca o pelo laranja por listras cinza e pretas (o resto do desenho fica igual)
uniform float stripes = 0.0;
uniform vec3 ghost_color : source_color = vec3(1.0, 0.6, 0.2);

vec2 bone(int i, vec2 q) {
	vec4 m = bone_m[i];
	return vec2(m.x * q.x + m.y * q.y, m.z * q.x + m.w * q.y) + bone_t[i];
}

void vertex() {
	// coordenada da imagem mostrada neste vértice (já espelhada)
	vec2 uv = UV;
	if (flip > 0.5) { uv.x = 1.0 - uv.x; }
	if (rigged > 0.5) {
		vec2 q = vec2((uv.x - 0.5) * size.x, (1.0 - uv.y) * size.y);
		vec4 w0 = textureLod(wtex0, uv, 0.0);
		vec4 w1 = textureLod(wtex1, uv, 0.0);
		vec4 w2 = textureLod(wtex2, uv, 0.0);
		vec2 w3 = textureLod(wtex3, uv, 0.0).rg;
		w0 *= bmask0; w1 *= bmask1; w2 *= bmask2; w3 *= bmask3;
		float tot = w0.x + w0.y + w0.z + w0.w + w1.x + w1.y + w1.z + w1.w + w2.x + w2.y + w2.z + w2.w + w3.x + w3.y;
		vec2 p = vec2(0.0);
		if (tot < 0.01) {
			p = bone(main_bone, q);
		} else {
			p = (bone(0, q) * w0.x + bone(1, q) * w0.y + bone(2, q) * w0.z + bone(3, q) * w0.w
				+ bone(4, q) * w1.x + bone(5, q) * w1.y + bone(6, q) * w1.z + bone(7, q) * w1.w
				+ bone(8, q) * w2.x + bone(9, q) * w2.y + bone(10, q) * w2.z + bone(11, q) * w2.w
				+ bone(12, q) * w3.x + bone(13, q) * w3.y) / tot;
		}
		VERTEX.x = (flip > 0.5) ? -p.x : p.x;
		VERTEX.y = p.y;
	}
	VERTEX.x += shear * VERTEX.y;
	UV = uv;
}

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}

void fragment() {
	vec4 c = texture(tex, UV);
	vec3 base = c.rgb;
	if (stripes > 0.001) {
		vec3 h = rgb2hsv(base);
		// laranja/dourado do pelo: matiz entre ~10 e ~48 graus, bem saturado
		float fur = smoothstep(0.02, 0.045, h.x) * (1.0 - smoothstep(0.12, 0.15, h.x)) * smoothstep(0.35, 0.55, h.y) * smoothstep(0.15, 0.3, h.z);
		float lum = dot(base, vec3(0.3, 0.55, 0.15));
		float g = smoothstep(0.18, 0.75, lum);
		vec3 grey = vec3(mix(0.04, 0.92, g * g * (3.0 - 2.0 * g)));
		base = mix(base, grey, fur * stripes);
	}
	vec3 col = base * tint;
	col = mix(col, flash_color, flash);
	col = mix(col, ghost_color, ghost);
	ALBEDO = col;
	ALPHA = c.a * alpha_mul;
}
