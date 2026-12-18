shader_type spatial;
uniform vec3 sand_a : source_color = vec3(0.80, 0.58, 0.33);
uniform vec3 sand_b : source_color = vec3(0.66, 0.43, 0.22);
uniform vec3 path_c : source_color = vec3(0.86, 0.68, 0.45);
varying vec3 wpos;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = vnoise(wpos.xz * 0.7) * 0.6 + vnoise(wpos.xz * 3.1) * 0.3 + vnoise(wpos.xz * 13.0) * 0.1;
	vec3 c = mix(sand_b, sand_a, n);
	float path = 1.0 - smoothstep(1.6, 3.2, abs(wpos.z));
	c = mix(c, path_c, path * 0.55);
	float pebble = step(0.975, hash(floor(wpos.xz * 9.0)));
	c *= 1.0 - pebble * 0.12;
	ALBEDO = c * 0.85;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
