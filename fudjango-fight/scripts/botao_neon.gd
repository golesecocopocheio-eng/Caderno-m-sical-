class_name BotaoNeon
extends Button
## Botão moderno do menu: placa inclinada de vidro com degradê na cor da opção, filete de luz e
## ícone desenhado. destaque = placa cheia de cor (jogar, história, arcade).

const FONTE := preload("res://assets/fonts/Anton-Regular.ttf")
const INC := 0.20          # inclinação das laterais

var cor_a := Color(1, 0.4, 0.2)
var cor_b := Color(1, 0.1, 0.4)
var icone := ""
var destaque := false
var tam := 34
var toque := 0.0           # 0 solto, 1 apertado
var brilho_t := 0.0
var placa: Control


static func novo(texto: String, ic: String, a: Color, b: Color, forte := false, letra := 34) -> BotaoNeon:
	var n := BotaoNeon.new()
	n.text = texto; n.icone = ic; n.cor_a = a; n.cor_b = b; n.destaque = forte; n.tam = maxi(letra, UI.MIN_LETRA)
	return n


func _ready() -> void:
	var fv := FontVariation.new(); fv.base_font = FONTE
	fv.variation_transform = Transform2D(Vector2(1, 0.17), Vector2(0, 1), Vector2.ZERO)
	fv.spacing_glyph = 1
	add_theme_font_override("font", fv)
	add_theme_font_size_override("font_size", tam)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(c, Color.WHITE)
	add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.22, 0.9))
	add_theme_constant_override("outline_size", 7)
	add_theme_constant_override("line_spacing", -8)
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var v := StyleBoxEmpty.new()
		if icone != "":
			v.content_margin_left = 134; v.content_margin_right = 26
		add_theme_stylebox_override(st, v)
	alignment = HORIZONTAL_ALIGNMENT_LEFT if icone != "" else HORIZONTAL_ALIGNMENT_CENTER
	placa = Control.new(); placa.show_behind_parent = true; placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.full_rect(placa); add_child(placa)
	placa.draw.connect(_desenha)
	pressed.connect(func(): Sfx.play("click"))
	brilho_t = randf() * 3.0


func _process(delta: float) -> void:
	toque = move_toward(toque, 1.0 if button_pressed or is_pressed() else 0.0, delta * 9.0)
	brilho_t += delta
	placa.queue_redraw()


func _forma(m := 0.0) -> PackedVector2Array:
	var s := size; var i := s.y * INC
	return PackedVector2Array([Vector2(i - m, -m), Vector2(s.x + m, -m), Vector2(s.x - i + m, s.y + m), Vector2(-m, s.y + m)])


func _desenha() -> void:
	var s := size; var i := s.y * INC
	var p := _forma()
	# sombra macia
	for k in 3:
		var sb := _forma(2.0 + k * 3.0)
		for q in 4: sb[q] += Vector2(0, 6)
		placa.draw_colored_polygon(sb, Color(0.06, 0.0, 0.16, 0.16))
	var a := cor_a; var b := cor_b
	if destaque:
		placa.draw_polygon(p, PackedColorArray([a, b, b.darkened(0.22), a.darkened(0.12)]))
	else:
		var v := Color(0.13, 0.06, 0.34, 0.62)     # vidro: a paisagem aparece por trás
		placa.draw_polygon(p, PackedColorArray([v.lerp(Color(b, 0.72), 0.55), v.lerp(Color(b, 0.6), 0.25), v, v.lerp(Color(b, 0.72), 0.35)]))
	# metade de cima mais clara
	var h := s.y * 0.48
	placa.draw_polygon(PackedVector2Array([Vector2(i, 0), Vector2(s.x, 0), Vector2(s.x - INC * h, h), Vector2(i - INC * h, h)]),
		PackedColorArray([Color(1, 1, 1, 0.26), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.02), Color(1, 1, 1, 0.05)]))
	# luz que passa de tempo em tempo
	if destaque:
		var u := fposmod(brilho_t, 4.2) / 0.8
		if u < 1.0:
			var x := lerpf(0.0, s.x - 60.0 - i, u)
			placa.draw_colored_polygon(PackedVector2Array([Vector2(x + i, 0), Vector2(x + i + 60, 0), Vector2(x + 60, s.y), Vector2(x, s.y)]), Color(1, 1, 1, 0.22 * sin(u * PI)))
	if toque > 0.0:
		placa.draw_colored_polygon(p, Color(1, 1, 1, 0.45 * toque))
	# filetes
	var luz := Color.WHITE if destaque else a.lightened(0.35)
	placa.draw_polyline(PackedVector2Array([p[0], p[1], p[2], p[3], p[0], p[1]]), Color(luz, 0.9 if destaque else 0.75), 2.5, true)
	placa.draw_line(Vector2(0, s.y), Vector2(s.x * 0.36, s.y), a.lightened(0.45), 6.0)
	if icone != "":
		_icone(Vector2(58 + i * 0.5, s.y * 0.5), minf(s.y * 0.30, 34.0))


func _icone(c: Vector2, r: float) -> void:
	var w := Color.WHITE
	var d := placa
	# medalhão
	d.draw_circle(c, r * 1.32, Color(1, 1, 1, 0.16))
	d.draw_arc(c, r * 1.32, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.0, true)
	var e := r * 0.13
	match icone:
		"jogar":
			d.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.5, -0.75) * r, c + Vector2(0.85, 0) * r, c + Vector2(-0.5, 0.75) * r]), w)
		"historia":   # livro aberto
			for k in [-1.0, 1.0]:
				d.draw_colored_polygon(PackedVector2Array([c + Vector2(k * 0.08, -0.45) * r, c + Vector2(k * 0.9, -0.65) * r, c + Vector2(k * 0.9, 0.45) * r, c + Vector2(k * 0.08, 0.68) * r]), w)
		"arcade":     # alavanca de fliperama
			d.draw_line(c + Vector2(0, 0.4) * r, c + Vector2(0.22, -0.4) * r, w, e * 1.6)
			d.draw_circle(c + Vector2(0.24, -0.5) * r, r * 0.32, w)
			d.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.65, 0.32) * r, c + Vector2(0.65, 0.32) * r, c + Vector2(0.85, 0.75) * r, c + Vector2(-0.85, 0.75) * r]), w)
		"wifi":
			d.draw_circle(c + Vector2(0, 0.55) * r, r * 0.17, w)
			for k in [0.5, 0.88, 1.26]:
				d.draw_arc(c + Vector2(0, 0.55) * r, r * k, -PI * 0.76, -PI * 0.24, 20, w, e * 1.5, true)
		"torneio":    # taça
			d.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.5, -0.7) * r, c + Vector2(0.5, -0.7) * r, c + Vector2(0.4, 0.0) * r, c + Vector2(0.12, 0.25) * r, c + Vector2(-0.12, 0.25) * r, c + Vector2(-0.4, 0.0) * r]), w)
			for k in [-1.0, 1.0]:
				d.draw_arc(c + Vector2(k * 0.5, -0.38) * r, r * 0.26, 0, TAU, 18, w, e, true)
			d.draw_rect(Rect2(c + Vector2(-0.07, 0.2) * r, Vector2(0.14, 0.35) * r), w)
			d.draw_rect(Rect2(c + Vector2(-0.4, 0.52) * r, Vector2(0.8, 0.2) * r), w)
		"treino":     # haltere
			d.draw_rect(Rect2(c + Vector2(-0.5, -0.09) * r, Vector2(1.0, 0.18) * r), w)
			for k in [-1.0, 1.0]:
				d.draw_rect(Rect2(c + Vector2(k * 0.52 - 0.12, -0.55) * r, Vector2(0.24, 1.1) * r), w)
				d.draw_rect(Rect2(c + Vector2(k * 0.80 - 0.10, -0.36) * r, Vector2(0.20, 0.72) * r), w)
		"lutadores":
			for k in [-0.42, 0.42]:
				d.draw_circle(c + Vector2(k, -0.36) * r, r * 0.27, w)
				var o := PackedVector2Array()
				for j in 13: o.append(c + Vector2(k, 0.6) * r + Vector2.from_angle(PI + PI * j / 12.0) * Vector2(0.4, 0.6) * r)
				d.draw_colored_polygon(o, w)
		"trailer":    # claquete
			d.draw_rect(Rect2(c + Vector2(-0.78, -0.2) * r, Vector2(1.56, 0.88) * r), w)
			for k in 4:
				var x := -0.78 + k * 0.42
				d.draw_colored_polygon(PackedVector2Array([c + Vector2(x, -0.32) * r, c + Vector2(x + 0.12, -0.62) * r, c + Vector2(x + 0.38, -0.62) * r, c + Vector2(x + 0.26, -0.32) * r]), w)
		"config":     # engrenagem
			for k in 8:
				var v := Vector2.from_angle(TAU * k / 8.0)
				d.draw_line(c + v * r * 0.4, c + v * r * 0.86, w, r * 0.26)
			d.draw_arc(c, r * 0.46, 0, TAU, 32, w, r * 0.34, true)
