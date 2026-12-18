shader_type spatial;
// Personagens v2: cor por vértice (RGB) + tipo de material (A),
// listras e pelo calculados na posição de repouso (UV/UV2) para não "escorregar" na animação.

uniform vec3 stripe_color : source_color = vec3(0.12, 0.12, 0.14);
uniform float stripe_freq = 6.0;
uniform float stripe_on = 1.0;
uniform vec3 cloth_stripe_color : source_color = vec3(0.1, 0.22, 0.65);
uniform float cloth_freq = 9.0;
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);
uniform float shell = 0.0;        // 0 = corpo; >0 = camada de pelo
uniform float shell_len = 0.018;
uniform float fur_density = 140.0;

varying vec3 rest;
varying flat float kind;
varying vec3 vcol;

float hash3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

void vertex() {
	rest = vec3(UV.x, UV2.x, 1.0 - UV.y);
	kind = COLOR.a;
	vcol = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2));
	if (shell > 0.0) {
		float furry = step(0.8, kind);
		VERTEX += NORMAL * shell * shell_len * furry;
	}
}

void fragment() {
	vec3 c = vcol;
	float k = kind;
	float rough = 0.85;
	float metal = 0.0;
	float spec = 0.3;
	if (k > 0.93 && stripe_on > 0.5) {
		float ang = atan(rest.x, rest.z);
		float wob = sin(ang * 3.0 + rest.y * 4.0) * 0.035 + sin(rest.x * 23.0 + rest.z * 17.0) * 0.012;
		float s = sin((rest.y + wob) * stripe_freq * 6.2831);
		float m = smoothstep(0.42, 0.62, s) * smoothstep(-0.2, 0.25, sin(ang * 5.0 + rest.y * 9.0) + 0.6);
		c = mix(c, stripe_color, m * 0.92);
	} else if (k > 0.62 && k < 0.78) {
		float s = sin(rest.y * cloth_freq * 6.2831);
		c = mix(c, cloth_stripe_color, smoothstep(0.2, 0.35, s));
		rough = 0.9;
	} else if (k > 0.47 && k < 0.62) {
		rough = 0.92;
	} else if (k > 0.32 && k <= 0.47) {
		rough = 0.42; spec = 0.5;
	} else if (k > 0.17 && k <= 0.32) {
		rough = 0.6; spec = 0.35;
	} else if (k <= 0.17) {
		rough = 0.12; spec = 0.7; metal = 0.15;
	}
	if (shell > 0.0) {
		if (k < 0.8) { discard; }
		float n = hash3(floor(rest * fur_density));
		if (n < shell * 0.95) { discard; }
		c *= mix(0.75, 1.08, shell);
	} else if (k >= 0.8) {
		c *= 0.9; // base do pelo um pouco mais escura (oclusão)
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = c * rim * (k >= 0.8 ? 0.45 : 0.2) + flash_color * flash;
}
