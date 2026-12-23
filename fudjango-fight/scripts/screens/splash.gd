extends Node
## Abertura em estilo fliperama de luta, feita do zero só com as artes, sons e música do próprio jogo:
## frases de impacto, cortes rápidos com os lutadores, um confronto "VS", o chefão Fudjango
## surgindo no escuro entre relâmpagos e o logotipo chegando com impacto.
## Depois fica a tela "TOQUE PARA COMEÇAR"; parada, a abertura volta a passar como num fliperama.
## Um toque em qualquer momento pula tudo (vale depois de meio segundo de relógio de verdade).

## lutadores dos cortes rápidos (a ordem é sorteada a cada volta)
const CORTES := ["curumim", "mathias", "milly", "fabio", "jurema", "gaston", "leo", "jacare",
	"roqueiro", "kelvin", "pantera", "nikoloco", "alexandre", "barolo", "evilasio", "touro"]
## quantos cortes e quanto tempo cada um fica (vai acelerando)
const RITMO := [0.62, 0.58, 0.52, 0.47, 0.43, 0.40, 0.38, 0.36, 0.52]
## confrontos do "VS" (um por volta)
const DUELOS := [["curumim", "mathias"], ["milly", "gaston"], ["fabio", "jacare"], ["leo", "jurema"],
	["kelvin", "roqueiro"], ["alexandre", "pantera"], ["nikoloco", "barolo"]]
const CHEFE := "fujango"
## segundos na tela do título antes da abertura passar de novo
const TITULO_ESPERA := 16.0

var args := {}
var t := 0.0
var saiu := false
var t0_ms := 0
var volta := 0
var root: Control
var tinta: Tinta
var palco: Control
var flash: ColorRect
var pular: Label
var blink: Label
var faixa: Control
var faixa_w := 0.0
var cena_t0 := 0.0
var roteiro := []       # [segundo, Callable]
var ev_i := 0
var shake := 0.0
var no_titulo := false
var tex := {}           # imagens já carregadas


func _ready() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	root = Control.new(); UI.full_rect(root); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(root)
	var black := ColorRect.new(); black.color = Color.BLACK; UI.full_rect(black)
	black.anchor_left = -0.05; black.anchor_right = 1.05; black.anchor_top = -0.05; black.anchor_bottom = 1.05
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(black)
	tinta = Tinta.new(); UI.full_rect(tinta); tinta.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(tinta)
	palco = Control.new(); UI.full_rect(palco); palco.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(palco)
	pular = UI.label("toque para pular", 22, Color(1, 1, 1, 0.55), false, 4)
	pular.anchor_left = 1.0; pular.anchor_right = 1.0; pular.anchor_top = 1.0; pular.anchor_bottom = 1.0
	pular.offset_left = -240; pular.offset_top = -52; root.add_child(pular)
	flash = ColorRect.new(); flash.color = Color(1, 0.95, 0.85, 0.0); UI.full_rect(flash)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(flash)
	Sfx.music("music_title")
	_monta_roteiro()
	UI.tap_catcher(root, _comecar)
	t0_ms = Time.get_ticks_msec()


func _tela() -> Vector2:
	return get_viewport().get_visible_rect().size


func _img(path: String) -> Texture2D:
	if not tex.has(path):
		tex[path] = load(path) if ResourceLoader.exists(path) else null
	return tex[path]


# ---------------------------------------------------------------- roteiro

func _monta_roteiro() -> void:
	roteiro.clear(); ev_i = 0; t = 0.0
	no_titulo = false
	pular.visible = true
	var s := 0.0
	roteiro.append([s, _frase.bind("27 GUERREIROS", UI.CREAM, 0)]); s += 0.85
	roteiro.append([s, _frase.bind("UM SÓ CAMPEÃO", UI.ORANGE, 1)]); s += 0.95
	var lista := CORTES.duplicate()
	lista.shuffle()
	for i in RITMO.size():
		roteiro.append([s, _corte.bind(String(lista[i % lista.size()]), 1 if i % 2 == 0 else -1)])
		s += float(RITMO[i])
	var d: Array = DUELOS[volta % DUELOS.size()]
	roteiro.append([s, _versus.bind(String(d[0]), String(d[1]))]); s += 1.9
	roteiro.append([s, _chefe]); s += 2.7
	roteiro.append([s, _titulo]); s += TITULO_ESPERA
	roteiro.append([s, _de_novo])
	volta += 1


func _de_novo() -> void:
	_monta_roteiro()


## começa uma cena nova: limpa a anterior (e os tweens dela) e zera o relógio da tinta
func _cena(modo: String, cor := UI.ORANGE, cor2 := UI.RED, lado := 1) -> Control:
	for c in palco.get_children():
		c.queue_free()
	var cena := Control.new(); UI.full_rect(cena); cena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.add_child(cena)
	cena_t0 = t
	tinta.modo = modo; tinta.cor = cor; tinta.cor2 = cor2; tinta.lado = lado
	tinta.anel = -1.0; tinta.raio = 0.0; tinta.semente = randi()
	return cena


## frase de impacto no escuro
func _frase(texto: String, cor: Color, n: int) -> void:
	var cena := _cena("frase", cor)
	var sz := _tela()
	var l := _texto(texto, 96, cor, true, Vector2(sz.x * 0.5, sz.y * 0.5), sz.x * 0.95)
	cena.add_child(l)
	_bate(cena, l, 2.6, 0.13)
	Sfx.play("punch" if n == 0 else "kick", 0.85 + 0.1 * n, 0.9)
	_pancada(0.5, 0.22)


## corte rápido: um lutador entra de um lado, o nome bate do outro
func _corte(id: String, lado: int) -> void:
	var ci: Dictionary = CharDB.get_char(id)
	var cor: Color = ci.get("color", UI.ORANGE)
	var cena := _cena("corte", cor, UI.RED, lado)
	var sz := _tela()
	var esq := lado == 1
	var r := Rect2(sz.x * (0.0 if esq else 0.5), sz.y * 0.03, sz.x * 0.5, sz.y * 1.0)
	var sp := _lutador(id, esq, r)
	cena.add_child(sp)
	var cx := sz.x * (0.72 if esq else 0.28)
	var nome := String(ci.get("name", id)).to_upper()
	var nl := _texto(nome, _tam(nome, sz.x * 0.46, 104), UI.CREAM, true, Vector2(cx, sz.y * 0.46), sz.x * 0.5)
	var tl := _texto(String(ci.get("title", "")).to_upper(), 34, cor.lerp(Color(1, 0.92, 0.7), 0.6), false, Vector2(cx, sz.y * 0.60), sz.x * 0.5)
	cena.add_child(nl); cena.add_child(tl)
	var tw := cena.create_tween()
	sp.position.x -= 320.0 * lado; sp.scale = Vector2.ONE * 1.25; sp.modulate.a = 0.0
	tw.tween_property(sp, "position:x", r.position.x, 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sp, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sp, "modulate:a", 1.0, 0.08)
	var nx := nl.position.x
	nl.position.x += 420.0 * lado; nl.modulate.a = 0.0; tl.modulate.a = 0.0
	tw.tween_property(nl, "position:x", nx, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(nl, "modulate:a", 1.0, 0.06)
	tw.tween_property(tl, "modulate:a", 1.0, 0.08)
	# deriva lenta enquanto fica na tela
	tw.parallel().tween_property(sp, "position:x", r.position.x + 22.0 * lado, 0.6)
	Sfx.play("punch" if randi() % 2 == 0 else "kick", randf_range(0.9, 1.15), 0.75)
	Sfx.play("whoosh", 1.2, 0.4)
	_pancada(0.35, 0.12)


## confronto: dois lutadores, tela partida na diagonal e o "VS" batendo no meio
func _versus(a: String, b: String) -> void:
	var ca: Dictionary = CharDB.get_char(a)
	var cb: Dictionary = CharDB.get_char(b)
	var cena := _cena("vs", ca.get("color", UI.ORANGE), cb.get("color", UI.RED))
	var sz := _tela()
	var ra := Rect2(sz.x * 0.0, sz.y * 0.05, sz.x * 0.48, sz.y * 0.98)
	var rb := Rect2(sz.x * 0.52, sz.y * 0.05, sz.x * 0.48, sz.y * 0.98)
	var sa := _lutador(a, true, ra)
	var sb := _lutador(b, false, rb)
	cena.add_child(sa); cena.add_child(sb)
	var na_txt := String(ca.get("name", a)).to_upper()
	var nb_txt := String(cb.get("name", b)).to_upper()
	var na := _texto(na_txt, _tam(na_txt, sz.x * 0.4, 58), UI.CREAM, true, Vector2(sz.x * 0.24, sz.y * 0.88), sz.x * 0.46)
	var nb := _texto(nb_txt, _tam(nb_txt, sz.x * 0.4, 58), UI.CREAM, true, Vector2(sz.x * 0.76, sz.y * 0.88), sz.x * 0.46)
	cena.add_child(na); cena.add_child(nb)
	var vs := _texto("VS", 190, UI.ORANGE, true, Vector2(sz.x * 0.5, sz.y * 0.47), 420, 26)
	vs.add_theme_color_override("font_outline_color", Color(0.45, 0.02, 0.0))
	cena.add_child(vs)
	var tw := cena.create_tween()
	sa.position.x = -sz.x * 0.5; sb.position.x = sz.x
	na.modulate.a = 0.0; nb.modulate.a = 0.0; vs.modulate.a = 0.0
	tw.tween_property(sa, "position:x", ra.position.x, 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sb, "position:x", rb.position.x, 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(na, "modulate:a", 1.0, 0.1)
	tw.parallel().tween_property(nb, "modulate:a", 1.0, 0.1)
	tw.tween_callback(func():
		Sfx.play("thunder", 1.0, 0.8); Sfx.play("punch", 0.7, 1.0)
		tinta.anel = 0.0
		_pancada(0.85, 0.4))
	tw.tween_property(vs, "modulate:a", 1.0, 0.01)
	vs.scale = Vector2.ONE * 3.0
	tw.parallel().tween_property(vs, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	# os dois avançam um pouco um contra o outro
	tw.tween_property(sa, "position:x", ra.position.x + 26.0, 1.2)
	tw.parallel().tween_property(sb, "position:x", rb.position.x - 26.0, 1.2)
	tw.parallel().tween_property(vs, "scale", Vector2.ONE * 1.08, 1.2)
	Sfx.play("whoosh", 0.8, 0.7)


## o chefão: silhueta no escuro, relâmpagos e a revelação
func _chefe() -> void:
	var ci: Dictionary = CharDB.get_char(CHEFE)
	var cena := _cena("chefe", Color(0.75, 0.06, 0.02), Color(1.0, 0.45, 0.1))
	var sz := _tela()
	var r := Rect2(sz.x * 0.26, sz.y * 0.02, sz.x * 0.48, sz.y * 1.0)
	var sp := _lutador(CHEFE, false, r)
	sp.modulate = Color(0, 0, 0, 0)
	cena.add_child(sp)
	var topo := _texto("O CHEFÃO FINAL", 44, Color(1, 0.85, 0.7), false, Vector2(sz.x * 0.5, sz.y * 0.10), sz.x * 0.9)
	var nome := _texto(String(ci.get("name", "FUDJANGO")).to_upper(), 150, UI.RED, true, Vector2(sz.x * 0.5, sz.y * 0.80), sz.x * 0.95, 24)
	nome.add_theme_color_override("font_outline_color", Color(0.1, 0.0, 0.0))
	var apelido := _texto(String(ci.get("title", "")).to_upper(), 34, UI.ORANGE, false, Vector2(sz.x * 0.5, sz.y * 0.93), sz.x * 0.9)
	topo.modulate.a = 0.0; nome.modulate.a = 0.0; apelido.modulate.a = 0.0
	cena.add_child(topo); cena.add_child(nome); cena.add_child(apelido)
	sp.pivot_offset = Vector2(r.size.x * 0.5, r.size.y)
	var tw := cena.create_tween()
	tw.tween_property(sp, "modulate", Color(0, 0, 0, 1), 0.35)
	tw.parallel().tween_property(topo, "modulate:a", 1.0, 0.35)
	tw.tween_callback(func(): _relampago(0.9); Sfx.play("thunder", 0.85, 0.9))
	tw.tween_interval(0.5)
	tw.tween_callback(func():
		_relampago(1.0); Sfx.play("thunder", 0.7, 1.0); Sfx.play("special", 0.8, 0.7)
		_pancada(0.9, 0.5)
		Sfx.voice(CHEFE, "provoca", 1.0, true))
	tw.tween_property(sp, "modulate", Color(1.0, 0.55, 0.45, 1), 0.08)
	tw.tween_property(sp, "modulate", Color.WHITE, 0.5)
	tw.parallel().tween_property(nome, "modulate:a", 1.0, 0.05)
	nome.scale = Vector2.ONE * 2.6
	tw.parallel().tween_property(nome, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(apelido, "modulate:a", 1.0, 0.25)
	# o chefão cresce devagar na tela o tempo todo
	var tw2 := cena.create_tween()
	tw2.tween_property(sp, "scale", Vector2.ONE * 1.1, 2.7)


## logotipo e tela "TOQUE PARA COMEÇAR"
func _titulo() -> void:
	var cena := _cena("titulo")
	no_titulo = true
	pular.visible = false
	var sz := _tela()
	var t1 := _texto("FUDJANGO", 132, UI.ORANGE, true, Vector2(sz.x * 0.5, sz.y * 0.20), sz.x * 0.98, 24)
	var t2 := _texto("FIGHT", 112, UI.RED, true, Vector2(sz.x * 0.5, sz.y * 0.40), sz.x * 0.9, 22)
	var t3 := _texto("O DESAFIO DOS GUERREIROS", 34, UI.CREAM, false, Vector2(sz.x * 0.5, sz.y * 0.535), sz.x * 0.9, 10)
	for l in [t1, t2, t3]:
		l.modulate.a = 0.0; cena.add_child(l)
	faixa = _faixa(sz)
	faixa.modulate.a = 0.0
	cena.add_child(faixa)
	blink = _texto("TOQUE PARA COMEÇAR", 44, Color(1, 0.92, 0.5), true, Vector2(sz.x * 0.5, sz.y * 0.89), sz.x * 0.9, 12)
	blink.modulate.a = 0.0
	cena.add_child(blink)
	var ver := UI.label("v" + str(ProjectSettings.get_setting("application/config/version")), 18, Color(1, 1, 1, 0.5), false, 4)
	ver.position = Vector2(14, sz.y - 34); cena.add_child(ver)
	var tw := cena.create_tween()
	t1.scale = Vector2.ONE * 3.6; t2.scale = Vector2.ONE * 3.6
	tw.tween_property(t1, "modulate:a", 1.0, 0.06)
	tw.parallel().tween_property(t1, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): Sfx.play("punch", 0.75, 1.0); _pancada(0.8, 0.35))
	tw.tween_interval(0.12)
	tw.tween_property(t2, "modulate:a", 1.0, 0.06)
	tw.parallel().tween_property(t2, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		Sfx.play("kick", 0.7, 1.0); Sfx.play("bell", 1.0, 0.6)
		tinta.anel = 0.0
		_pancada(0.95, 0.5))
	tw.tween_property(t3, "modulate:a", 1.0, 0.3)
	tw.tween_property(faixa, "modulate:a", 1.0, 0.35)
	tw.tween_property(blink, "modulate:a", 1.0, 0.3)


## faixa com os 27 lutadores passando (duas cópias seguidas para não ter emenda)
func _faixa(sz: Vector2) -> Control:
	var f := Control.new(); f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lado := 104.0
	var passo := lado + 14.0
	var ids: Array = Elenco.ROSTER
	faixa_w = passo * ids.size()
	f.position = Vector2(0, sz.y * 0.63)
	for k in 2:
		for i in ids.size():
			var id := String(ids[i])
			var ci: Dictionary = CharDB.get_char(id)
			var x := k * faixa_w + i * passo
			var moldura := ColorRect.new(); moldura.color = Color(ci.get("color", UI.ORANGE)).darkened(0.1)
			moldura.position = Vector2(x, 0); moldura.size = Vector2(lado, lado); moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f.add_child(moldura)
			var fundo := ColorRect.new(); fundo.color = Color(0.1, 0.05, 0.02)
			fundo.position = Vector2(x + 4, 4); fundo.size = Vector2(lado - 8, lado - 8); fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f.add_child(fundo)
			var p := TextureRect.new(); p.texture = _img("res://assets/img/portrait_%s.png" % id)
			p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			p.position = Vector2(x + 4, 4); p.size = Vector2(lado - 8, lado - 8); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f.add_child(p)
	return f


# ---------------------------------------------------------------- ajudantes

func _texto(texto: String, tam: int, cor: Color, titulo: bool, centro: Vector2, largura: float, contorno := 14) -> Label:
	var l := UI.label(texto, tam, cor, titulo, contorno)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(largura, tam * 1.7)
	l.position = centro - l.size * 0.5
	l.pivot_offset = l.size * 0.5
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## tamanho da letra para o nome caber na largura
func _tam(texto: String, largura: float, maximo: int) -> int:
	return clampi(int(largura / (maxf(texto.length(), 1) * 0.66)), 40, maximo)


## arte do lutador (o desenho aprovado, sem mudar nada), olhando para o lado pedido
func _lutador(id: String, olha_direita: bool, r: Rect2) -> TextureRect:
	var sp := TextureRect.new()
	sp.texture = _img("res://assets/sprites/%s.png" % id)
	sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var face := int(CharDB.get_char(id).get("face", 1))
	sp.flip_h = (face == 1) != olha_direita
	sp.position = r.position; sp.size = r.size
	sp.pivot_offset = Vector2(r.size.x * 0.5, r.size.y)
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sp


func _bate(dono: Node, l: Control, de: float, dur: float) -> void:
	l.scale = Vector2.ONE * de; l.modulate.a = 0.0
	var tw := dono.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, dur * 0.5)
	tw.parallel().tween_property(l, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector2.ONE * 1.06, 0.7)


## clarão + tremida de tela
func _pancada(clarao: float, tremor: float) -> void:
	flash.color.a = maxf(flash.color.a, clarao * 0.7)
	shake = maxf(shake, tremor)


func _relampago(forca: float) -> void:
	tinta.raio = forca
	tinta.semente = randi()
	flash.color.a = maxf(flash.color.a, forca * 0.6)


func _process(delta: float) -> void:
	t += delta
	while ev_i < roteiro.size() and t >= float(roteiro[ev_i][0]):
		var cb: Callable = roteiro[ev_i][1]
		ev_i += 1
		cb.call()
	tinta.tt = t - cena_t0
	if tinta.anel >= 0.0:
		tinta.anel += delta * 2600.0
		if tinta.anel > _tela().x * 1.2:
			tinta.anel = -1.0
	tinta.raio = maxf(tinta.raio - delta * 3.5, 0.0)
	tinta.queue_redraw()
	if flash.color.a > 0.0:
		flash.color.a = maxf(flash.color.a - delta * 3.0, 0.0)
	if no_titulo:
		if is_instance_valid(faixa) and faixa_w > 0.0:
			faixa.position.x = -fposmod(tinta.tt * 70.0, faixa_w)
		if is_instance_valid(blink):
			blink.scale = Vector2.ONE * (1.0 + 0.04 * sin(t * 5.0))
	if shake > 0.0:
		shake = maxf(shake - delta, 0.0)
		root.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 22.0 * shake
	else:
		root.position = Vector2.ZERO


func _input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed) or (e is InputEventMouseButton and e.pressed):
		_comecar()


## toque em qualquer lugar (vale depois de meio segundo de relógio de verdade,
## mesmo que o celular esteja lento carregando as imagens)
func _comecar() -> void:
	if saiu or Time.get_ticks_msec() - t0_ms < 500:
		return
	saiu = true
	Sfx.play("click")
	Game.goto("menu" if Game.progress.get("trailer_seen", false) else "trailer")


## Fundo desenhado da abertura: faixas de cor, linhas de velocidade, raios de sol,
## relâmpago e a onda de choque. Tudo em código, sem imagem nova.
class Tinta extends Control:
	var modo := ""
	var cor := Color.ORANGE
	var cor2 := Color.RED
	var lado := 1
	var tt := 0.0
	var anel := -1.0
	var raio := 0.0
	var semente := 0

	func _draw() -> void:
		var s := size
		match modo:
			"frase":
				draw_rect(Rect2(Vector2.ZERO, s), Color(0.03, 0.01, 0.0))
				_linhas(s, 22, cor, -1.0, 900.0, 0.08, 0.3)
			"corte":
				draw_rect(Rect2(Vector2.ZERO, s), cor.darkened(0.82))
				_linhas(s, 30, cor.lightened(0.2), -float(lado), 1500.0, 0.12, 0.4)
				var a := s.x * 0.60; var b := s.x * 0.44
				var faixa := PackedVector2Array()
				if lado == 1:
					faixa = PackedVector2Array([Vector2(0, 0), Vector2(a, 0), Vector2(b, s.y), Vector2(0, s.y)])
				else:
					faixa = PackedVector2Array([Vector2(s.x - a, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(s.x - b, s.y)])
				draw_colored_polygon(faixa, Color(cor.darkened(0.35), 0.92))
				var x0 := a if lado == 1 else s.x - a
				var x1 := b if lado == 1 else s.x - b
				draw_line(Vector2(x0, 0), Vector2(x1, s.y), Color(1, 0.95, 0.8, 0.9), 10.0)
				draw_line(Vector2(x0 + 22 * lado, 0), Vector2(x1 + 22 * lado, s.y), Color(cor.lightened(0.4), 0.7), 4.0)
			"vs":
				var a2 := s.x * 0.56; var b2 := s.x * 0.44
				draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(a2, 0), Vector2(b2, s.y), Vector2(0, s.y)]), cor.darkened(0.55))
				draw_colored_polygon(PackedVector2Array([Vector2(a2, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(b2, s.y)]), cor2.darkened(0.55))
				_linhas(s, 34, Color(1, 0.9, 0.7), 1.0, 1300.0, 0.08, 0.3)
				draw_line(Vector2(a2, 0), Vector2(b2, s.y), Color(1, 0.97, 0.85), 14.0)
			"chefe":
				draw_rect(Rect2(Vector2.ZERO, s), Color(0.06, 0.0, 0.0))
				var c := Vector2(s.x * 0.5, s.y * 0.55)
				var pulso := 0.75 + 0.25 * sin(tt * 6.0)
				for i in 12:
					var rr := s.y * (0.95 - i * 0.07)
					draw_circle(c, rr, Color(cor, 0.05 * pulso))
				_linhas(s, 18, cor2, 1.0, 120.0, 0.04, 0.12)
				if raio > 0.05:
					_relampago(s, Vector2(s.x * 0.18, 0), 1.0)
					_relampago(s, Vector2(s.x * 0.84, 0), -1.0)
			"titulo":
				draw_rect(Rect2(Vector2.ZERO, s), Color(0.11, 0.04, 0.01))
				var c2 := Vector2(s.x * 0.5, s.y * 0.32)
				var n := 20
				var giro := tt * 0.12
				var big := s.length()
				for i in n:
					if i % 2 == 1:
						continue
					var a0 := giro + TAU * i / n
					var a1 := giro + TAU * (i + 1) / n
					draw_colored_polygon(PackedVector2Array([c2, c2 + Vector2.from_angle(a0) * big, c2 + Vector2.from_angle(a1) * big]), Color(1.0, 0.5, 0.08, 0.10))
				for i in 6:
					draw_circle(c2, s.y * (0.5 - i * 0.07), Color(1.0, 0.6, 0.15, 0.045))
		if anel >= 0.0:
			var al := clampf(1.0 - anel / (s.x * 1.1), 0.0, 1.0)
			var centro := Vector2(s.x * 0.5, s.y * (0.30 if modo == "titulo" else 0.47))
			draw_arc(centro, anel, 0.0, TAU, 72, Color(1, 0.9, 0.6, al), 4.0 + 22.0 * al)

	## linhas de velocidade (sempre as mesmas dentro de uma cena, andando com o tempo)
	func _linhas(s: Vector2, n: int, c: Color, dir: float, vel: float, a_min: float, a_max: float) -> void:
		var r := RandomNumberGenerator.new(); r.seed = semente
		for i in n:
			var y := r.randf() * s.y
			var comp := r.randf_range(140.0, 520.0)
			var base := r.randf() * (s.x + comp)
			var x := fposmod(base + dir * vel * r.randf_range(0.7, 1.3) * tt, s.x + comp) - comp
			draw_line(Vector2(x, y), Vector2(x + comp, y), Color(c, r.randf_range(a_min, a_max)), r.randf_range(2.0, 7.0))

	func _relampago(s: Vector2, de: Vector2, inclina: float) -> void:
		var r := RandomNumberGenerator.new(); r.seed = semente + int(de.x)
		var pts := PackedVector2Array([de])
		var p := de
		while p.y < s.y * 0.75:
			p += Vector2(r.randf_range(-40.0, 40.0) + 18.0 * inclina, r.randf_range(40.0, 80.0))
			pts.append(p)
		draw_polyline(pts, Color(1.0, 0.9, 1.0, raio), 9.0 * raio + 2.0)
		draw_polyline(pts, Color(1, 1, 1, raio), 3.0)
