shader_type spatial;

uniform vec3 albedo : source_color = vec3(0.6);
uniform vec3 stripe_color : source_color = vec3(0.2);
uniform float stripe_amount = 0.0;
uniform float stripe_freq = 7.0;
uniform vec3 belly_color : source_color = vec3(0.85);
uniform float belly_amount = 0.0;
uniform float rough = 0.75;
uniform float metal = 0.0;
uniform vec3 emit : source_color = vec3(0.0);
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);

varying vec3 opos;

void vertex() {
	opos = VERTEX;
}

void fragment() {
	vec3 c = albedo;
	if (stripe_amount > 0.0) {
		float wob = sin(opos.x * 11.0 + opos.z * 7.0) * 0.06 + sin(opos.z * 17.0) * 0.02;
		float s = sin((opos.y + wob) * stripe_freq * 6.2831);
		float m = smoothstep(0.45, 0.7, s);
		c = mix(c, stripe_color, m * stripe_amount);
	}
	if (belly_amount > 0.0) {
		float b = smoothstep(0.06, 0.2, opos.z);
		c = mix(c, belly_color, b * belly_amount);
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.35;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = emit + c * rim * 0.18 + flash_color * flash;
}
