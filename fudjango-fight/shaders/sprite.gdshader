shader_type spatial;
// Lutador 2D: o desenho do pôster num plano, com inclinação (shear), espelho, flash e rastro.
render_mode unshaded, cull_disabled, blend_mix, depth_prepass_alpha;

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform float flip = 0.0;
uniform float shear = 0.0;
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0);
uniform float alpha_mul = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float ghost = 0.0;
uniform vec3 ghost_color : source_color = vec3(1.0, 0.6, 0.2);

void vertex() {
	VERTEX.x += shear * VERTEX.y;
	if (flip > 0.5) { UV.x = 1.0 - UV.x; }
}

void fragment() {
	vec4 c = texture(tex, UV);
	vec3 col = c.rgb * tint;
	col = mix(col, flash_color, flash);
	col = mix(col, ghost_color, ghost);
	ALBEDO = col;
	ALPHA = c.a * alpha_mul;
}
