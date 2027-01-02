class_name EmocaoFX
extends ColorRect
## Emoção na tela (5.10.70): cena mais escura nas bordas, cor que some, batida do coração e o "quadro de impacto"
## do golpe decisivo. Um só por luta, e só gasta quando está ligado (fora da cena fica escondido).

const CODIGO := """
shader_type canvas_item;
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear;
uniform float cinza = 0.0;
uniform float vinheta = 0.0;
uniform float corte = 0.0;
uniform float pulso = 0.0;
void fragment() {
	vec2 p = SCREEN_UV - vec2(0.5);
	vec3 c = texture(tela, vec2(0.5) + p * (1.0 - pulso * 0.035)).rgb;
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, vec3(l) * vec3(1.02, 1.0, 0.96), cinza);
	c = mix(c, vec3(smoothstep(0.2, 0.85, l) * 0.78), corte);
	float r = length(p * vec2(1.15, 1.0));
	c *= 1.0 - clamp(vinheta + pulso * 0.25, 0.0, 1.0) * smoothstep(0.24, 0.74, r);
	COLOR = vec4(c, 1.0);
}
"""
var cinza := 0.0; var vinheta := 0.0      # para onde vão
var v := {"cinza": 0.0, "vinheta": 0.0, "corte": 0.0, "pulso": 0.0}
var quadros := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new(); sh.code = CODIGO
	var m := ShaderMaterial.new(); m.shader = sh; material = m
	visible = false


func clima(cor_some: float, bordas: float) -> void:
	cinza = cor_some; vinheta = bordas


func bate_coracao(forca := 1.0) -> void:
	v.pulso = forca
	Sfx.play("em_coracao", 1.0, 0.7 + 0.3 * forca)


## o instante da pancada: um piscar em preto e branco bem contrastado
func impacto(dur := 0.07) -> void:
	quadros = dur


func _process(_dt: float) -> void:
	var dt := minf(_dt / maxf(Engine.time_scale, 0.05), 0.05)   # anda no relógio de verdade, mesmo em câmera lenta
	quadros = maxf(quadros - dt, 0.0)
	v.corte = 0.8 if quadros > 0.0 else move_toward(float(v.corte), 0.0, dt * 9.0)
	v.pulso = lerpf(float(v.pulso), 0.0, 1.0 - exp(-6.0 * dt))
	v.cinza = move_toward(float(v.cinza), cinza, dt * 2.5)
	v.vinheta = move_toward(float(v.vinheta), vinheta, dt * 2.5)
	visible = float(v.cinza) + float(v.vinheta) + float(v.corte) + float(v.pulso) > 0.02
	if visible:
		for k in v: material.set_shader_parameter(k, v[k])
