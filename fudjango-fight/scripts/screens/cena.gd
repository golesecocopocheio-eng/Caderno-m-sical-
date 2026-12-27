extends Node
## CENA DE ANIME do modo história: quadros grandes com fundo em movimento, close, linhas de velocidade, fala com o
## nome de quem fala e botão PRÓXIMA. As figuras são as artes aprovadas dos lutadores, sem nenhuma mudança.
## args: quadros (Roteiro), theme, me, boss, title, next, next_args

var args := {}
var quadros: Array = []
var idx := -1
var t := 0.0          # tempo no quadro
var done := false
var plano := "aberto"
var quem := ""
var cor := Color(1.0, 0.62, 0.12)
var fundo_nome := ""
var palco: Control
var fundo: TextureRect
var meio: TextureRect
var linhas: Linhas
var figs := {}        # "eu"/"boss"/id -> TextureRect
var faixa: ColorRect
var caixa: PanelContainer
var placa: PanelContainer
var placa_txt: Label
var texto: Label
var clarao: ColorRect
var prox: Button


func _ready() -> void:
	quadros = args.get("quadros", [])
	Sfx.music("music_menu")
	var layer := CanvasLayer.new(); add_child(layer)
	palco = Control.new(); UI.full_rect(palco); palco.clip_contents = true; palco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(palco)
	fundo = _tex(palco); meio = _tex(palco)
	linhas = Linhas.new(); UI.full_rect(linhas); linhas.mouse_filter = Control.MOUSE_FILTER_IGNORE; palco.add_child(linhas)
	clarao = ColorRect.new(); clarao.color = Color(1, 1, 1, 0); UI.full_rect(clarao); clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# faixas pretas de cinema
	var topo := ColorRect.new(); topo.color = Color.BLACK; topo.anchor_right = 1.0; topo.offset_bottom = 46; topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa = ColorRect.new(); faixa.color = Color.BLACK; faixa.anchor_top = 1.0; faixa.anchor_bottom = 1.0; faixa.anchor_right = 1.0; faixa.offset_top = -46; faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var root := Control.new(); UI.full_rect(root); layer.add_child(root)
	root.add_child(topo); root.add_child(faixa)
	caixa = PanelContainer.new()
	var sb := UI.box_style(Color(0.04, 0.03, 0.05, 0.9), Color(1, 1, 1, 0.9), 10, 3); sb.skew = Vector2(0.06, 0); sb.content_margin_left = 44; sb.content_margin_right = 44
	caixa.add_theme_stylebox_override("panel", sb); caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.anchor_left = 0.05; caixa.anchor_right = 0.95; caixa.anchor_top = 1.0; caixa.anchor_bottom = 1.0
	caixa.offset_top = -206; caixa.offset_bottom = -26
	root.add_child(caixa)
	texto = UI.label("", 32, Color.WHITE); texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caixa.add_child(texto)
	placa = PanelContainer.new(); placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.anchor_top = 1.0; placa.anchor_bottom = 1.0; placa.offset_top = -256; placa.offset_bottom = -200
	root.add_child(placa)
	placa_txt = UI.label("", 28, Color.WHITE, true); placa.add_child(placa_txt)
	if String(args.get("title", "")) != "":
		var tt := UI.label(String(args.title), 24, UI.ORANGE, true)
		tt.anchor_right = 1.0; tt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tt.offset_top = 6; tt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(tt)
	root.add_child(clarao)
	UI.tap_catcher(root, _avancar)
	var back := UI.button("◀ Voltar", 24, 170); back.position = Vector2(16, 56); back.pressed.connect(voltar); root.add_child(back)
	var pular := UI.button("Pular ▶▶", 24, 170)
	pular.anchor_left = 1.0; pular.anchor_right = 1.0; pular.offset_left = -190; pular.offset_right = -16; pular.offset_top = 56; pular.offset_bottom = 102
	pular.pressed.connect(_finish); root.add_child(pular)
	prox = UI.button("PRÓXIMA ▶", 28, 220, UI.RED)
	prox.anchor_left = 1.0; prox.anchor_right = 1.0; prox.anchor_top = 1.0; prox.anchor_bottom = 1.0
	prox.offset_left = -270; prox.offset_right = -40; prox.offset_top = -272; prox.offset_bottom = -212
	prox.pressed.connect(_avancar); root.add_child(prox)
	_proximo()


func _tex(pai: Control) -> TextureRect:
	var r := TextureRect.new(); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(r)
	return r


func _id(q: String) -> String:
	return String(args.get("me", "")) if q == "eu" else (String(args.get("boss", "")) if q == "boss" else q)


func _fig(q: String) -> TextureRect:
	if not figs.has(q):
		var r := _tex(palco)
		palco.move_child(r, linhas.get_index() + 1)
		r.texture = load("res://assets/sprites/%s.png" % _id(q))
		figs[q] = r
	return figs[q]


## o lutador escolhido fica à esquerda e o outro à direita, um olhando para o outro
func _lado(q: String) -> int:
	return -1 if q == "eu" else 1


func _troca_fundo(nome: String) -> void:
	if nome == fundo_nome: return
	fundo_nome = nome
	var a := "res://assets/mundos/%s_far.jpg" % nome
	var b := "res://assets/mundos/%s_mid.png" % nome
	if not ResourceLoader.exists(a):
		a = "res://assets/arenas/%s_far.png" % nome; b = "res://assets/arenas/%s_mid.png" % nome
	fundo.texture = load(a) if ResourceLoader.exists(a) else null
	meio.texture = load(b) if ResourceLoader.exists(b) else null


func _proximo() -> void:
	idx += 1
	if idx >= quadros.size():
		_finish(); return
	var q: Array = quadros[idx]
	quem = String(q[0]); plano = String(q[2]) if q.size() > 2 else ("aberto" if quem == "" else "close")
	_troca_fundo(String(q[3]) if q.size() > 3 else String(args.get("theme", "cidade_barro")))
	if quem != "" and not CharDB.ESCOLHA.has(_id(quem)) and not ResourceLoader.exists("res://assets/sprites/%s.png" % _id(quem)):
		quem = ""
	texto.text = String(q[1])
	texto.add_theme_font_size_override("font_size", 32 if texto.text.length() < 120 else 27)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if quem == "" else HORIZONTAL_ALIGNMENT_LEFT
	texto.visible_ratio = 0.0
	t = 0.0
	placa.visible = quem != ""
	cor = Color(0.55, 0.7, 0.95)
	if quem != "":
		var d := CharDB.get_char(_id(quem)); cor = d.color
		placa_txt.text = String(d.name)
		var sb := UI.box_style(cor.darkened(0.35), Color.WHITE, 6, 3); sb.skew = Vector2(0.18, 0)
		placa.add_theme_stylebox_override("panel", sb)
		var esq := _lado(quem) < 0
		placa.anchor_left = 0.07 if esq else 0.42; placa.anchor_right = placa.anchor_left
		placa.offset_left = 0; placa.offset_right = 0
		var v := Roteiro.voz(_id(quem), texto.text)
		if v != "": Sfx.voice(_id(quem), v, 1.0, true)
	linhas.cor = cor; linhas.modo = plano if (quem != "" or plano == "impacto") else ""
	# quem aparece: no aberto os dois da cena; no close só quem fala; na narração, as figuras em silhueta
	for k in figs: figs[k].visible = false
	if plano == "aberto":
		for k in _presentes(): _fig(k).visible = true
	if quem != "": _fig(quem).visible = true
	if plano == "impacto":
		clarao.color.a = 0.75; Sfx.play("thunder", 1.3, 0.55)
	elif idx > 0:
		clarao.color.a = 0.25; Sfx.play("whoosh", 1.3, 0.4)
	prox.text = "PRÓXIMA ▶" if idx + 1 < quadros.size() else String(args.get("fim", "LUTAR ▶"))
	_posiciona()


## quem já falou até aqui aparece no plano aberto
func _presentes() -> Array:
	var r := []
	for k in idx + 1:
		var q := String(quadros[k][0])
		if q != "" and not r.has(q): r.append(q)
	return r.slice(-2)


func _posiciona() -> void:
	var tam := palco.size
	if tam.y < 10.0: return
	# fundo: cobre a tela, desliza devagar e aproxima; no close fica mais perto
	var z := (1.12 if plano == "aberto" else 1.45) + 0.02 * t
	for r in [fundo, meio]:
		if r.texture == null: r.visible = false; continue
		r.visible = true
		var rz: float = float(r.texture.get_width()) / r.texture.get_height()
		var h: float = tam.y * z * (1.0 if r == fundo else 0.8)
		if h * rz < tam.x * 1.05: h = tam.x * 1.05 / rz
		var w := h * rz
		var sobra := w - tam.x
		var anda := clampf(0.5 + (0.035 if r == fundo else 0.06) * t * (1.0 if idx % 2 == 0 else -1.0), 0.02, 0.98)
		r.size = Vector2(w, h)
		r.position = Vector2(-sobra * anda, (tam.y - h) * (0.55 if r == fundo else 1.0) + (tam.y * 0.06 if r == meio else 0.0))
		r.modulate = Color(1, 1, 1) if plano == "aberto" else Color(0.45, 0.42, 0.5)
	var e := 1.0 - pow(1.0 - clampf(t / 0.32, 0.0, 1.0), 3.0)
	for k in figs:
		var f: TextureRect = figs[k]
		if not f.visible: continue
		var ld := _lado(k)
		var rf: float = float(f.texture.get_width()) / f.texture.get_height()
		var d := CharDB.get_char(_id(k))
		f.flip_h = int(d.get("face", 1)) != -ld
		if plano == "aberto":
			var h2 := tam.y * 0.74 * clampf(float(d.get("height", 1.8)) / 1.85, 0.8, 1.12)
			f.size = Vector2(h2 * rf, h2)
			f.position = Vector2(tam.x * (0.5 + 0.24 * ld) - f.size.x * 0.5 + ld * 90.0 * (1.0 - e), tam.y - h2 - 70.0 + 3.0 * sin(t * 2.0 + ld))
			f.modulate = Color(1, 1, 1) if (quem == k or quem == "") else Color(0.45, 0.45, 0.55)
		else:
			# close: o rosto e o peito enchem a tela, com um leve avanço
			var h3 := tam.y * (2.05 if plano == "close" else 2.35) * (1.0 + 0.015 * t)
			f.size = Vector2(h3 * rf, h3)
			f.position = Vector2(tam.x * (0.5 + 0.13 * ld) - f.size.x * 0.5 + ld * tam.x * 0.35 * (1.0 - e), tam.y * 0.1 - h3 * 0.01)
			f.modulate = Color.WHITE
			if plano == "impacto" and t < 0.4:
				f.position += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 16.0 * (1.0 - t / 0.4)


func _process(dt: float) -> void:
	t += dt
	clarao.color.a = maxf(clarao.color.a - dt * 2.6, 0.0)
	texto.visible_ratio = minf(1.0, texto.visible_ratio + dt * 46.0 / maxf(texto.text.length(), 1.0))
	prox.modulate.a = 0.8 + 0.2 * sin(t * 5.0)
	linhas.t = t; linhas.queue_redraw()
	_posiciona()


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode != KEY_ESCAPE:
		_avancar()


## um toque completa a frase; o seguinte passa para o próximo quadro
func _avancar() -> void:
	if done: return
	Sfx.play("click")
	if texto.visible_ratio < 1.0: texto.visible_ratio = 1.0
	else: _proximo()


func _cala() -> void:
	for id in [String(args.get("me", "")), String(args.get("boss", ""))]:
		var p = Sfx.voice_players.get(id)
		if p and p.playing: p.stop()


## voltar: sai da cena sem começar a luta (depois da luta, vai para o mapa com a vitória contada)
func voltar() -> void:
	if done: return
	done = true; _cala()
	Game.goto("story_map", args.get("volta_args", {}))


func _finish() -> void:
	if done: return
	done = true; _cala()
	Game.goto(String(args.get("next", "story_map")), args.get("next_args", {}))


## linhas de velocidade (close: na horizontal; impacto: saindo do centro) e pontinhos de quadrinho
class Linhas extends Control:
	var cor := Color.WHITE
	var modo := ""
	var t := 0.0

	func _draw() -> void:
		if modo == "close":
			draw_rect(Rect2(Vector2.ZERO, size), Color(cor.darkened(0.55), 0.55))
			for k in 46:
				var y := fmod(k * 61.7, size.y); var v := 900.0 + fmod(k * 377.0, 1100.0)
				var c := fmod(k * 131.0, 420.0) + 160.0
				var x := fmod(k * 293.0 + t * v, size.x + c * 2.0) - c
				draw_line(Vector2(x, y), Vector2(x + c, y), Color(cor.lightened(0.55), 0.16 + 0.2 * fmod(k * 0.37, 1.0)), 2.0 + fmod(k * 1.7, 5.0))
		elif modo == "impacto":
			draw_rect(Rect2(Vector2.ZERO, size), Color(cor.darkened(0.7), 0.62))
			var ce := size * Vector2(0.5, 0.42); var q := int(t * 14.0)
			for k in 72:
				var a := TAU * (k + 0.5 * fmod(sin(k * 12.9 + q * 78.2) * 43758.5, 1.0)) / 72.0
				var r0 := size.y * (0.42 + 0.2 * absf(fmod(sin(k * 7.3 + q * 3.1) * 9631.7, 1.0)))
				var d := Vector2(cos(a), sin(a)); var n := Vector2(-d.y, d.x) * (5.0 + 9.0 * absf(sin(k * 5.1)))
				draw_colored_polygon(PackedVector2Array([ce + d * r0, ce + d * size.x + n * 3.0, ce + d * size.x - n * 3.0]), Color(1, 1, 1, 0.5) if k % 3 else Color(cor, 0.75))
