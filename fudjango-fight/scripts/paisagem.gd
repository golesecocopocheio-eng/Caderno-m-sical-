class_name Paisagem
extends Control
## Paisagem viva do menu e da tela de título: praia no pôr do sol, com o farol girando, o mar e os
## coqueiros se mexendo, pássaros e luzes no ar. Imagens: tools/make_paisagem.py.

const PROP := 2200.0 / 990.0
const FAROL := Vector2(0.135, 0.1417)    # lâmpada do farol, na imagem (0 a 1)

var t := 0.0
var fundo: TextureRect
var palmas: Array = []
var vivos: Vivos
var coqueiros := true


func _init(com_coqueiros := true) -> void:
	coqueiros = com_coqueiros


func _ready() -> void:
	UI.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo = TextureRect.new(); fundo.texture = load("res://assets/img/paisagem.jpg")
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fundo.stretch_mode = TextureRect.STRETCH_SCALE
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/paisagem.gdshader"); fundo.material = m
	add_child(fundo)
	vivos = Vivos.new(); vivos.dono = self; vivos.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(vivos)
	if coqueiros:
		for k in 2:
			var p := TextureRect.new(); p.texture = load("res://assets/img/coqueiro.png")
			p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.flip_h = k == 1
			p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var pm := ShaderMaterial.new(); pm.shader = preload("res://shaders/coqueiro.gdshader")
			pm.set_shader_parameter("fase", k * 2.1); p.material = pm
			add_child(p); palmas.append(p)
	resized.connect(_arruma)
	_arruma()


## cobre a tela inteira em qualquer formato, sem esticar
func _arruma() -> void:
	var s := size
	var w := maxf(s.x, s.y * PROP) * 1.03
	fundo.size = Vector2(w, w / PROP)
	fundo.position = Vector2((s.x - w) * 0.5, (s.y - w / PROP) * 0.5)
	if palmas.size() == 2:
		var h := s.y * 1.02
		palmas[0].size = Vector2(h * 0.768, h); palmas[0].position = Vector2(-h * 0.43, s.y * 0.20)
		palmas[1].size = Vector2(h * 0.768, h); palmas[1].position = Vector2(s.x - h * 0.47, s.y * 0.04)


func ponto(p: Vector2) -> Vector2:
	return fundo.position + p * fundo.size


func _process(delta: float) -> void:
	t += delta
	vivos.queue_redraw()


class Vivos extends Control:
	var dono: Paisagem

	func _draw() -> void:
		var t := dono.t
		var s := dono.size
		# facho do farol: gira, abre quando vem para a frente
		var f := dono.ponto(Paisagem.FAROL)
		var g := t * 0.55
		for k in 2:
			var c := cos(g + PI * k)
			var forca := 0.10 + 0.16 * absf(c)
			var comp := s.x * 0.62 * absf(c)
			var alvo := f + Vector2(signf(c) * comp, 26.0 + 18.0 * sin(g))
			var ab := 16.0 + 46.0 * absf(c)
			if comp > 30.0:
				draw_polygon(PackedVector2Array([f + Vector2(0, -4), alvo + Vector2(0, -ab), alvo + Vector2(0, ab), f + Vector2(0, 4)]),
					PackedColorArray([Color(1, 0.95, 0.75, forca * 2.0), Color(1, 0.9, 0.8, 0), Color(1, 0.9, 0.8, 0), Color(1, 0.95, 0.75, forca * 2.0)]))
		var br := 0.55 + 0.45 * absf(sin(g))
		for r in [22.0, 13.0, 6.0]:
			draw_circle(f, r * (0.8 + 0.4 * br), Color(1, 0.95, 0.7, 0.20 * br))
		# pássaros
		for i in 7:
			var vel := 26.0 + 5.0 * (i % 3)
			var x := fposmod(t * vel + i * 47.0 + (i % 2) * 23.0, s.x + 500.0) - 250.0
			var y := s.y * 0.17 + absf(i - 3) * 13.0 + sin(t * 0.7 + i) * 7.0
			var a := sin(t * 7.0 + i * 1.7) * 5.0
			var e := 7.5 + (i % 3) * 1.5
			draw_polyline(PackedVector2Array([Vector2(x - e, y - a), Vector2(x - e * 0.4, y - 2.0), Vector2(x, y + 1.0), Vector2(x + e * 0.4, y - 2.0), Vector2(x + e, y - a)]), Color(0.12, 0.05, 0.25, 0.85), 2.4, true)
		# luzinhas no ar
		for i in 26:
			var q := fposmod(i * 0.381966 + t * (0.010 + 0.004 * (i % 4)), 1.0)
			var px := fposmod(i * 0.7548 + sin(t * 0.3 + i) * 0.02, 1.0) * s.x
			var al := sin(q * PI) * (0.35 + 0.3 * sin(t * 2.0 + i))
			var c2 := Color(1.0, 0.85, 0.55, maxf(al, 0.0)) if i % 3 else Color(1.0, 0.6, 0.9, maxf(al, 0.0))
			draw_circle(Vector2(px, s.y * (1.02 - q * 0.75)), 1.6 + (i % 3) * 0.9, c2)
