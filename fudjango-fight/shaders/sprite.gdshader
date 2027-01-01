shader_type spatial;
// Lutador 2D: o desenho do pôster num plano subdividido, deformado por um
// "esqueleto 2D" (14 ossos) — braços, pernas, tronco e cabeça se mexem.
// Também: inclinação (shear), espelho, flash e rastro.
render_mode unshaded, cull_disabled, blend_mix, depth_prepass_alpha;

uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;   // sem repetir: a borda de cima aparecia como um risco solto embaixo da peça
// peça recortada: a imagem cobre só este retângulo do desenho inteiro (x, y, largura, altura)
uniform vec4 crop = vec4(0.0, 0.0, 1.0, 1.0);
// pesos dos ossos, 3 por imagem (RGB):
uniform sampler2D wtex0 : filter_linear, repeat_disable;   // quadril, tronco, cabeça
uniform sampler2D wtex1 : filter_linear, repeat_disable;   // braço frente, antebraço frente, braço trás
uniform sampler2D wtex2 : filter_linear, repeat_disable;   // antebraço trás, coxa frente, canela frente
uniform sampler2D wtex3 : filter_linear, repeat_disable;   // coxa trás, canela trás, pé frente
uniform sampler2D wtex4 : filter_linear, repeat_disable;   // pé trás, partes soltas (rabo, saia, acessórios)
uniform float rigged = 0.0;
// peça recortada: pesos próprios (só os ossos da peça), um osso por canal
uniform float use_lw = 0.0;
uniform sampler2D lwtex : filter_linear, repeat_disable;
uniform ivec3 lw_bones = ivec3(0, 0, 0);
// desenho em camadas: cada peça (braço, perna, rabo, corpo) só obedece aos seus ossos
uniform vec4 bmask0 = vec4(1.0);
uniform vec4 bmask1 = vec4(1.0);
uniform vec4 bmask2 = vec4(1.0);
uniform vec2 bmask3 = vec2(1.0);
uniform int main_bone = 1;
// cada osso como "quatérnio duplo" 2D: (cos(ang/2), sin(ang/2), dx, dy).
// Misturar ossos assim mantém o desenho rígido nas juntas: o joelho, o cotovelo e o
// quadril dobram sem afinar, sem "cortar" a perna e sem esticar o pé.
uniform vec4 bone_q[14];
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
uniform float negro = 0.0;   // forma negra (Gato Negro): pelo e partes sem cor escurecem, listras ficam
// boca que acompanha a voz: posições da boca empilhadas numa imagem; boca_q = posição (-1 = sem boca móvel)
uniform sampler2D boca_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 boca_caixa = vec4(0.0);
uniform vec2 boca_margem = vec2(0.0);
uniform float boca_n = 1.0;
uniform float boca_q = -1.0;
uniform vec3 ghost_color : source_color = vec3(1.0, 0.6, 0.2);
// Volume (etapa 3, corpo mais realista): cada peça (braço, perna, tronco) ganha luz de um lado e sombra do
// outro, pelo contorno dela, como um corpo redondo. O rosto quase não muda (peso da cabeça). 0 = desligado.
uniform float volume = 0.0;
uniform vec2 luz_dir = vec2(-0.55, 0.83);   // de onde vem a luz, na tela (esquerda e de cima)
uniform vec3 luz_cor : source_color = vec3(1.0, 0.95, 0.86);
uniform vec3 sombra_cor : source_color = vec3(0.5, 0.54, 0.7);
// contorno borrado do desenho inteiro (tools/make_encaixes.py): xy = para fora do corpo, 0 no meio. Um só por lutador;
// usando o contorno de cada peça, as emendas de dentro do corpo viravam manchas na roupa (5.10.68)
uniform sampler2D vol_tex : hint_default_black, filter_linear, repeat_disable;
uniform float tem_vol = 0.0;
varying float peso_cabeca;
varying vec2 giro_osso;

vec2 dq_apply(vec4 d, vec2 q) {
	// d já normalizado: rotação (c, s) da metade do ângulo + parte dupla (dx, dy)
	float c = d.x; float sn = d.y;
	float co = c * c - sn * sn; float si = 2.0 * c * sn;
	vec2 t = 2.0 * vec2(c * d.z - sn * d.w, c * d.w + sn * d.z);
	return vec2(co * q.x - si * q.y, si * q.x + co * q.y) + t;
}

void vertex() {
	// coordenada da imagem mostrada neste vértice (já espelhada)
	giro_osso = vec2(1.0, 0.0);
	vec2 uv = UV;
	if (flip > 0.5) { uv.x = 1.0 - uv.x; }
	// a malha de uma peça cobre só o retângulo dela; uf = ponto no desenho inteiro
	vec2 uf = crop.xy + uv * crop.zw;
	if (rigged > 0.5) {
		vec2 q = vec2((uf.x - 0.5) * size.x, (1.0 - uf.y) * size.y);
		vec3 a0 = textureLod(wtex0, uf, 0.0).rgb;
		vec3 a1 = textureLod(wtex1, uf, 0.0).rgb;
		vec3 a2 = textureLod(wtex2, uf, 0.0).rgb;
		vec3 a3 = textureLod(wtex3, uf, 0.0).rgb;
		vec2 a4 = textureLod(wtex4, uf, 0.0).rg;
		float w[14] = float[14](a0.x * bmask0.x, a0.y * bmask0.y, a0.z * bmask0.z, a1.x * bmask0.w,
			a1.y * bmask1.x, a1.z * bmask1.y, a2.x * bmask1.z, a2.y * bmask1.w,
			a2.z * bmask2.x, a3.x * bmask2.y, a3.y * bmask2.z, a3.z * bmask2.w,
			a4.x * bmask3.x, a4.y * bmask3.y);
		if (use_lw > 0.5) {
			for (int i = 0; i < 14; i++) { w[i] = 0.0; }
			vec3 lw = textureLod(lwtex, uf, 0.0).rgb;
			w[lw_bones.x] += lw.x; w[lw_bones.y] += lw.y; w[lw_bones.z] += lw.z;
		}
		peso_cabeca = w[2];
		float tot = 0.0;
		vec4 acc = vec4(0.0);
		for (int i = 0; i < 14; i++) {
			if (w[i] > 0.0005) {
				vec4 b = bone_q[i];
				// mesmo "hemisfério" que o acumulado (senão a mistura dá a volta pelo lado errado)
				if (tot > 0.0 && dot(acc.xy, b.xy) < 0.0) { b = -b; }
				acc += b * w[i];
				tot += w[i];
			}
		}
		vec4 d = bone_q[main_bone];
		if (tot >= 0.01) {
			float n = length(acc.xy);
			d = acc / max(n, 1e-5);
		}
		giro_osso = vec2(d.x * d.x - d.y * d.y, 2.0 * d.x * d.y);   // a luz vem sempre do mesmo lado, com o membro girado
		vec2 p = dq_apply(d, q);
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
	if (boca_q >= 0.0) {
		vec2 m = (crop.xy + UV * crop.zw - boca_caixa.xy) / boca_caixa.zw;
		vec2 esc = (1.0 - 2.0 * boca_margem) * vec2(1.0, 1.0 / boca_n);
		vec2 bu = vec2(boca_margem.x + m.x * (1.0 - 2.0 * boca_margem.x), (boca_q + boca_margem.y + m.y * (1.0 - 2.0 * boca_margem.y)) / boca_n);
		vec2 gx = dFdx(UV) * crop.zw / boca_caixa.zw * esc; vec2 gy = dFdy(UV) * crop.zw / boca_caixa.zw * esc;
		if (m.x > 0.0 && m.x < 1.0 && m.y > 0.0 && m.y < 1.0) { c = textureGrad(boca_tex, bu, gx, gy); }
	}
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
	if (negro > 0.001) {
		// 5.10.30: o que é "sem cor" é decidido pela cor média da vizinhança (5 pontos), e não
		// pixel a pixel: antes o pelo bege/cinza ficava salpicado de manchas escuras (cara de camuflado)
		vec2 px = 3.0 / vec2(textureSize(tex, 0));
		vec3 med = (base + texture(tex, UV + vec2(px.x, 0.0)).rgb + texture(tex, UV - vec2(px.x, 0.0)).rgb
			+ texture(tex, UV + vec2(0.0, px.y)).rgb + texture(tex, UV - vec2(0.0, px.y)).rgb) * 0.2;
		vec3 hn = rgb2hsv(med);
		float semcor = 1.0 - smoothstep(0.16, 0.42, hn.y);
		float ln = dot(base, vec3(0.3, 0.55, 0.15));
		// 5.10.30: escurece em linha reta (a curva forte de antes realçava os quadradinhos da imagem
		// comprimida e as faixas de cor no rosto e no peito)
		vec3 escuro = vec3(ln * ln * 0.22 + ln * 0.1) + vec3(0.015, 0.01, 0.035);
		base = mix(base, escuro, semcor * negro);
	}
	if (volume > 0.001 && tem_vol > 0.5) {
		vec2 nv = texture(vol_tex, clamp(crop.xy + UV * crop.zw, 0.0, 1.0)).rg * 2.0 - 1.0;
		vec2 gi = normalize(giro_osso);
		vec2 nrm = vec2(gi.x * nv.x - gi.y * nv.y, gi.y * nv.x + gi.x * nv.y);
		if (flip > 0.5) { nrm.x = -nrm.x; }
		float borda = clamp(length(nrm) * 1.15 - 0.06, 0.0, 1.0);
		vec2 n2 = nrm / max(length(nrm), 1e-4);
		float ndl = dot(n2, normalize(luz_dir)) * borda;   // -1 sombra .. 1 luz, só perto da borda
		float k = volume * (1.0 - 0.85 * clamp(peso_cabeca, 0.0, 1.0));
		vec3 claro = base * mix(vec3(1.0), luz_cor * 1.3, clamp(ndl, 0.0, 1.0));
		vec3 escuro = base * mix(vec3(1.0), sombra_cor, clamp(-ndl, 0.0, 1.0));
		vec3 lit = ndl >= 0.0 ? claro : escuro;
		// contraluz fina do lado da sombra (separa o corpo do cenário)
		float rim = smoothstep(0.55, 0.95, borda) * clamp(-dot(n2, normalize(luz_dir)), 0.0, 1.0);
		lit += vec3(0.55, 0.65, 0.85) * rim * 0.25;
		base = mix(base, lit, k);
	}
	vec3 col = base * tint;
	col = mix(col, flash_color, flash);
	col = mix(col, ghost_color, ghost);
	ALBEDO = col;
	ALPHA = c.a * alpha_mul;
}
