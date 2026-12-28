extends Node
## Abertura dos superpoderes (pedido do Sanka em 27/12/2026; em teste por cima da 5.10.57): cada lutador entra em destaque,
## carrega a energia na cor do poder dele, explode na forma de poder e solta o poder na direção da tela.
## Usa as artes originais grandes, sem esqueleto: o corpo fica na pose do desenho e quem se mexe é a
## câmera, a aura e a energia. São 8 lutadores por vez; a vez seguinte (parado na tela do título ou
## abrindo o jogo de novo) mostra os próximos, até passarem os 24. O Fudjango não aparece: é o chefão.
## Um toque em qualquer momento pula tudo (vale depois de meio segundo de relógio de verdade).

const POR_VEZ := 8
const T_LUTADOR := 4.6     # segundos de cada um
const T_CARGA := 0.45      # começa a carregar
const T_EXPLODE := 2.0     # vira a forma de poder e solta
const CORTINA := 0.24
const ARQ_VEZ := "user://abertura.cfg"   # só guarda de quem é a vez (não é o progresso do jogo)
## segundos na tela do título antes da abertura passar de novo, e troca dos lutadores do lado do logo
const TITULO_ESPERA := 16.0
const TROCA_TITULO := 5.0
## cenário de fundo (escurecido na cor do poder)
const CENARIOS := ["templo_mata", "vulcao", "telhados_luar", "cachoeira", "ponte_abismo", "farol_ventania", "geleira_azul", "cume_tempestade"]

## a fila dos 24, com cores de poder bem diferentes de um para o outro
const ORDEM := ["mathias", "jurema", "roqueiro", "carneiro", "alexandre", "touro", "leo", "sanka",
	"milly", "kelvin", "nikoloco", "puma", "fabio", "evilasio", "pantera", "jacare",
	"barolo", "lucas", "jaguar", "mamacadela", "gaston", "raposa", "macaco", "ze"]

var args := {}
var t := 0.0
var saiu := false
var t0_ms := 0
var root: Control
var tinta: Tinta
var cortina: Tinta        # por cima de tudo: só a cortina da troca
var palco: Control
var flash: ColorRect
var pular: Label
var blink: Label
var faixa: Control
var faixa_w := 0.0
var cena_t0 := 0.0
var roteiro := []         # [segundo, Callable]
var ev_i := 0
var shake := 0.0
var no_titulo := false
var tex := {}             # imagens da tela do título, já carregadas
var ordem: Array = []     # a fila (ORDEM), conferida com o elenco
var vez := 0              # posição de quem abre esta volta
var vistos := {}          # quem já apareceu (testes)

# cena do lutador
var id_atual := ""
var fundo: ColorRect
var fundo_mat: ShaderMaterial
var heroi: TextureRect
var heroi_mat: ShaderMaterial
var enxame: Enxame
var barra: Barra
var lado := 1             # 1 = lutador na esquerda, -1 = na direita
var luta_t := -1.0
var explodiu := false
var tique := 0.0
var pedidos := {}         # caminho -> true: imagens sendo lidas em segundo plano
var guardadas := {}       # caminho -> imagem pronta


func _ready() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	root = Control.new(); UI.full_rect(root); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(root)
	tinta = Tinta.new(); UI.full_rect(tinta); tinta.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(tinta)
	palco = Control.new(); UI.full_rect(palco); palco.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(palco)
	cortina = Tinta.new(); UI.full_rect(cortina); cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(cortina)
	pular = UI.label("toque para pular", 22, Color(1, 1, 1, 0.55), false, 4)
	pular.anchor_left = 1.0; pular.anchor_right = 1.0
	pular.offset_left = -240; pular.offset_top = 14; root.add_child(pular)
	flash = ColorRect.new(); flash.color = Color(1, 0.95, 0.85, 0.0); UI.full_rect(flash)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(flash)
	Sfx.music("music_title")
	var cfg := ConfigFile.new(); cfg.load(ARQ_VEZ)
	vez = int(cfg.get_value("abertura", "vez", 0))
	ordem = ORDEM.filter(func(x): return Elenco.OPPONENTS.has(x))
	for x in Elenco.OPPONENTS:
		if not ordem.has(x): ordem.append(x)   # lutador novo entra no fim da fila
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
	_pede(_quem(0))
	var s := 0.0
	roteiro.append([s, _frase.bind("%d GUERREIROS" % ordem.size(), UI.CREAM, 0)]); s += 1.4
	roteiro.append([s, _frase.bind("CADA UM COM O SEU PODER", UI.ORANGE, 1)]); s += 1.7
	for i in POR_VEZ:
		roteiro.append([s, _entra.bind(i)])
		s += T_LUTADOR
		roteiro.append([s - CORTINA, _fecha_cortina])
	roteiro.append([s, _titulo])
	s += TITULO_ESPERA
	roteiro.append([s, _monta_roteiro])


func _quem(i: int) -> String:
	return String(ordem[(vez + i) % ordem.size()])


func _passa_a_vez() -> void:
	vez = (vez + POR_VEZ) % ordem.size()
	var cfg := ConfigFile.new(); cfg.set_value("abertura", "vez", vez); cfg.save(ARQ_VEZ)


## começa uma cena nova: limpa a anterior (e os tweens dela) e zera o relógio da tinta
func _cena(modo: String, cor := UI.ORANGE, cor2 := UI.RED) -> Control:
	for c in palco.get_children():
		c.queue_free()
	luta_t = -1.0
	var cena := Control.new(); UI.full_rect(cena); cena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.add_child(cena)
	cena_t0 = t
	tinta.modo = modo; tinta.cor = cor; tinta.cor2 = cor2
	cortina.cor = cor; cortina.cor2 = cor2; cortina.fecha = -1.0
	tinta.semente = randi(); cortina.anel = -1.0
	return cena


## frase de impacto no escuro
func _frase(texto: String, cor: Color, n: int) -> void:
	var cena := _cena("frase", cor)
	var sz := _tela()
	var l := _forte(texto, mini(110, int(sz.x * 0.92 / (texto.length() * 0.46))), cor, Vector2(sz.x * 0.5, sz.y * 0.5), sz.x * 0.98)
	cena.add_child(l)
	_bate(cena, l, 2.2, 0.16)
	Sfx.play("punch" if n == 0 else "kick", 0.85 + 0.1 * n, 0.9)
	_pancada(0.4, 0.22)


# ---------------------------------------------------------------- imagens lidas antes da hora

func _arquivos(id: String) -> Array:
	var l := ["res://assets/sprites/%s.png" % id, "res://assets/mundos/%s_far.jpg" % _cenario(id)]
	var fo := PoderesAbertura.forma(id)
	if fo != id: l.append("res://assets/sprites/%s.png" % fo)
	for p in PoderesAbertura.imagens(id):
		if not l.has(p): l.append(p)
	return l


func _cenario(id: String) -> String:
	return String(CENARIOS[ordem.find(id) % CENARIOS.size()])


func _pede(id: String) -> void:
	for p in _arquivos(id):
		if not pedidos.has(p) and not guardadas.has(p) and ResourceLoader.exists(p):
			ResourceLoader.load_threaded_request(p)
			pedidos[p] = true


## imagens de um lutador; as dos anteriores saem da memória
func _pega(id: String) -> void:
	var novas := {}
	for p in _arquivos(id):
		if guardadas.has(p):
			novas[p] = guardadas[p]
		elif pedidos.has(p):
			novas[p] = ResourceLoader.load_threaded_get(p); pedidos.erase(p)
		elif ResourceLoader.exists(p):
			novas[p] = load(p)
	guardadas = novas


func _exit_tree() -> void:
	# recolhe o que ainda estava sendo lido (senão fica preso na memória)
	for p in pedidos:
		ResourceLoader.load_threaded_get(p)
	pedidos.clear()


# ---------------------------------------------------------------- um lutador e o poder dele

func _entra(i: int) -> void:
	var id := _quem(i)
	_pega(id)
	id_atual = id; vistos[id] = true
	var ci: Dictionary = CharDB.get_char(id)
	var cor := PoderesAbertura.cor(id)
	var cena := _cena("poder", cor, cor.lightened(0.4))
	cortina.abre = 0.0
	luta_t = 0.0; explodiu = false; tique = 0.0
	# o lutador fica do lado que deixa ele olhando para o meio da tela (a arte nunca é espelhada)
	lado = int(ci.get("face", 1))
	var sz := _tela()
	fundo = ColorRect.new(); UI.full_rect(fundo); fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.anchor_left = -0.03; fundo.anchor_right = 1.03; fundo.anchor_top = -0.05; fundo.anchor_bottom = 1.05
	fundo_mat = ShaderMaterial.new(); fundo_mat.shader = preload("res://shaders/energia_fundo.gdshader")
	fundo_mat.set_shader_parameter("cena", guardadas.get("res://assets/mundos/%s_far.jpg" % _cenario(id)))
	fundo_mat.set_shader_parameter("ruido", preload("res://assets/img/poder/ruido.png"))
	fundo_mat.set_shader_parameter("cor", cor); fundo_mat.set_shader_parameter("prop", sz.x / sz.y)
	fundo.material = fundo_mat; cena.add_child(fundo)
	enxame = Enxame.new(); UI.full_rect(enxame); enxame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enxame.cor = cor
	for p in PoderesAbertura.imagens(id):
		if guardadas.has(p): enxame.figuras.append(guardadas[p])
	cena.add_child(enxame)
	heroi = _figura("res://assets/sprites/%s.png" % id, cor)
	heroi_mat = heroi.material
	cena.add_child(heroi)
	var frente := Frente.new(); UI.full_rect(frente); frente.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frente.dono = enxame; enxame.frente = frente; cena.add_child(frente)
	# nome, apelido e a barra do poder, do lado livre
	var larg := sz.x * 0.46
	var cx := sz.x * (0.5 + 0.23 * lado)
	var nome := String(ci.get("name", id)).to_upper()
	var tn := clampi(int(larg / (nome.length() * 0.47)), 54, 112)
	var nl := _forte(nome, tn, Color.WHITE, Vector2(cx, sz.y * 0.40), larg * 1.1)
	var ap := _texto(String(ci.get("title", "")).to_upper(), 30, cor.lightened(0.55), false, Vector2(cx, sz.y * 0.40 + tn * 0.80), larg, 10)
	cena.add_child(nl); cena.add_child(ap)
	barra = Barra.new(); barra.cor = cor; barra.size = Vector2(larg * 0.86, 30)
	barra.position = Vector2(cx - larg * 0.43, sz.y * 0.70); barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.modulate.a = 0.0; cena.add_child(barra)
	var pod := PoderesAbertura.nome(id)
	var tp := clampi(int(larg / (maxf(pod.length(), 1.0) * 0.47)), 40, 84)
	var pl := _forte(pod, tp, cor.lightened(0.35), Vector2(cx, sz.y * 0.70), larg * 1.1)
	pl.name = "Poder"; pl.modulate.a = 0.0; cena.add_child(pl)
	for k in 2:
		var l: Control = [nl, ap][k]
		var x := l.position.x
		l.position.x += 380.0 * lado; l.modulate.a = 0.0
		var tw := l.create_tween()
		tw.tween_interval(0.18 + 0.12 * k)
		tw.tween_property(l, "position:x", x, 0.35).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(l, "modulate:a", 1.0, 0.2)
	_heroi_lugar()
	Sfx.play("whoosh", 0.7, 0.6)
	if i + 1 < POR_VEZ: _pede(_quem(i + 1))


## arte do lutador com o material da aura
func _figura(path: String, cor: Color) -> TextureRect:
	var sp := TextureRect.new()
	sp.texture = guardadas[path] if guardadas.has(path) else _img(path)
	sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sp.stretch_mode = TextureRect.STRETCH_SCALE
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/aura_lutador.gdshader")
	m.set_shader_parameter("ruido", preload("res://assets/img/poder/ruido.png"))
	m.set_shader_parameter("cor", cor)
	var r := float(sp.texture.get_height()) / float(sp.texture.get_width())
	m.set_shader_parameter("px", Vector2(0.016 * r, 0.016))
	sp.material = m
	return sp


## enquadra a arte: h = altura do corpo na tela, pe = onde ficam os pés, cx = meio do corpo
func _enquadra(sp: TextureRect, h: float, pe: float, cx: float) -> void:
	var w := h * float(sp.texture.get_width()) / float(sp.texture.get_height())
	sp.size = Vector2(w, h) * 1.5
	sp.position = Vector2(cx - w * 0.75, pe - h * 1.25)


## movimento de câmera: chega perto durante a carga, abre com tranco na explosão e segue devagar
func _heroi_lugar() -> void:
	var sz := _tela()
	var h: float; var pe: float
	if not explodiu:
		var u := clampf(luta_t / T_EXPLODE, 0.0, 1.0); u = u * u * (3.0 - 2.0 * u)
		h = lerpf(1.16, 1.46, u); pe = h + 0.05
	else:
		var v := luta_t - T_EXPLODE
		var k := exp(-v * 5.0)
		h = lerpf(0.92, 1.70, k) + v * 0.012; pe = lerpf(0.985, 1.76, k)
	var cx := 0.5 - 0.245 * lado
	# artes largas (capa, rabo, kite) não saem da tela
	var w := h * sz.y * float(heroi.texture.get_width()) / float(heroi.texture.get_height())
	if explodiu and w > sz.x * 0.56:
		h *= sz.x * 0.56 / w
	var tr := Vector2.ZERO
	var carga := clampf((luta_t - T_CARGA) / (T_EXPLODE - T_CARGA), 0.0, 1.0) if not explodiu else 0.0
	tr = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 3.0 * carga * carga
	_enquadra(heroi, h * sz.y, pe * sz.y + tr.y, cx * sz.x + tr.x)
	var meio := Vector2(cx, clampf(pe - h * 0.58, 0.3, 0.75))
	fundo_mat.set_shader_parameter("centro", meio)
	enxame.origem = meio * sz


func _anda_lutador(delta: float) -> void:
	luta_t += delta
	var carga := clampf((luta_t - T_CARGA) / (T_EXPLODE - T_CARGA), 0.0, 1.0)
	if not explodiu:
		if luta_t >= T_CARGA:
			barra.modulate.a = minf(barra.modulate.a + delta * 6.0, 1.0)
			enxame.sugando = 0.35 + 0.65 * carga
			tique -= delta
			if tique <= 0.0:
				tique = 0.42 - 0.22 * carga
				Sfx.play("special", 0.55 + 0.75 * carga, 0.16 + 0.24 * carga)
				shake = maxf(shake, 0.05 + 0.10 * carga)
		barra.valor = carga
		if luta_t >= T_EXPLODE: _explode()
	var v := luta_t - T_EXPLODE
	var f := carga if not explodiu else 1.0 + 0.6 * exp(-v * 1.6)
	fundo_mat.set_shader_parameter("forca", f if explodiu else f * 0.95)
	fundo_mat.set_shader_parameter("tt", luta_t)
	heroi_mat.set_shader_parameter("tt", luta_t)
	heroi_mat.set_shader_parameter("forca", (0.15 + 0.85 * carga) if luta_t > T_CARGA else 0.0)
	heroi_mat.set_shader_parameter("clarao", maxf(0.0, 1.0 - v * 4.0) if explodiu else 0.18 * carga * (0.5 + 0.5 * sin(luta_t * 26.0)))
	_heroi_lugar()
	enxame.anda(delta)


## a energia estoura: entra a forma de poder e o poder voa para a tela
func _explode() -> void:
	explodiu = true
	var fo := PoderesAbertura.forma(id_atual)
	var cor := PoderesAbertura.cor(id_atual)
	if fo != id_atual:
		var p := "res://assets/sprites/%s.png" % fo
		if guardadas.has(p):
			heroi.texture = guardadas[p]
			var r := float(heroi.texture.get_height()) / float(heroi.texture.get_width())
			heroi_mat.set_shader_parameter("px", Vector2(0.016 * r, 0.016))
	enxame.sugando = 0.0
	enxame.solta(46)
	cortina.anel = 0.0; cortina.anel_p = enxame.origem; cortina.cor = cor
	flash.color = Color(cor.lightened(0.7), 0.0)
	_pancada(1.0, 0.55)
	Sfx.play("thunder", 1.0, 0.8); Sfx.play("special", 0.75, 0.7)
	Sfx.voice(id_atual, "transforma", 1.0)
	var pl: Label = barra.get_parent().get_node("Poder")
	var tw := pl.create_tween()
	tw.tween_property(barra, "modulate:a", 0.0, 0.08)
	pl.scale = Vector2.ONE * 2.4
	tw.parallel().tween_property(pl, "modulate:a", 1.0, 0.10)
	tw.parallel().tween_property(pl, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(pl, "scale", Vector2.ONE * 1.07, 2.4)


func _fecha_cortina() -> void:
	cortina.fecha = 0.0
	Sfx.play("whoosh", 1.1, 0.5)


# ---------------------------------------------------------------- título

## o logo chega em pedaços (FUDJANGO, FIGHT 3D e o estouro), com um lutador de cada lado
func _titulo() -> void:
	_passa_a_vez()
	var cena := _cena("titulo")
	no_titulo = true
	pular.visible = false
	cena.add_child(Paisagem.new(false))
	var sz := _tela()
	var base := ColorRect.new(); base.color = Color(0.14, 0.04, 0.34, 0.55); base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.position = Vector2(-60, sz.y * 0.69); base.size = Vector2(sz.x + 120, sz.y * 0.4); cena.add_child(base)
	var lados := Control.new(); lados.mouse_filter = Control.MOUSE_FILTER_IGNORE; cena.add_child(lados)
	_lados(lados, 0)
	var troca := lados.create_tween().set_loops()
	troca.tween_interval(TROCA_TITULO)
	troca.tween_property(lados, "modulate:a", 0.0, 0.25)
	troca.tween_callback(func(): _lados(lados, int(lados.get_meta("n", 0)) + 1))
	troca.tween_property(lados, "modulate:a", 1.0, 0.25)
	var lh := sz.y * 0.70
	var lw := lh * 2.0
	var pecas := []
	for n in ["impacto", "fudjango", "fight"]:
		var p := TextureRect.new(); p.name = "Logo_" + n
		p.texture = _img("res://assets/img/logo_%s.png" % n)
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p.size = Vector2(lw, lh); p.position = Vector2((sz.x - lw) * 0.5, -sz.y * 0.035)
		p.pivot_offset = p.size * 0.5; p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.modulate.a = 0.0
		cena.add_child(p); pecas.append(p)
	var t3 := _texto("O DESAFIO DOS GUERREIROS", 34, UI.CREAM, false, Vector2(sz.x * 0.5, sz.y * 0.655), sz.x * 0.9, 12)
	t3.modulate.a = 0.0; cena.add_child(t3)
	faixa = _faixa(sz)
	faixa.modulate.a = 0.0
	cena.add_child(faixa)
	blink = _texto("TOQUE PARA COMEÇAR", 44, Color(1, 0.92, 0.5), false, Vector2(sz.x * 0.5, sz.y * 0.925), sz.x * 0.9, 14)
	blink.modulate.a = 0.0
	cena.add_child(blink)
	var ver := UI.label("v" + str(ProjectSettings.get_setting("application/config/version")), 18, Color(1, 1, 1, 0.5), false, 4)
	ver.position = Vector2(14, sz.y - 34); cena.add_child(ver)
	var tw := cena.create_tween()
	for k in [1, 2]:
		var p: TextureRect = pecas[k]
		p.scale = Vector2.ONE * 3.2
		tw.tween_property(p, "modulate:a", 1.0, 0.06)
		tw.parallel().tween_property(p, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			Sfx.play("punch" if k == 1 else "kick", 0.72, 1.0)
			if k == 2:
				Sfx.play("bell", 1.0, 0.6); Sfx.play("thunder", 0.9, 0.7)
				tinta.anel = 0.0
			_pancada(0.8 if k == 1 else 1.0, 0.35 if k == 1 else 0.5))
		tw.tween_interval(0.1)
	var im: TextureRect = pecas[0]
	im.scale = Vector2.ONE * 0.3
	tw.tween_property(im, "modulate:a", 1.0, 0.04)
	tw.parallel().tween_property(im, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(t3, "modulate:a", 1.0, 0.25)
	tw.tween_property(faixa, "modulate:a", 1.0, 0.3)
	tw.tween_property(blink, "modulate:a", 1.0, 0.25)
	# o estouro respira devagar atrás das letras
	tw.tween_callback(func():
		var r := im.create_tween().set_loops()
		r.tween_property(im, "scale", Vector2.ONE * 1.05, 0.9).set_trans(Tween.TRANS_SINE)
		r.tween_property(im, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE))


## dois lutadores com a aura acesa, um de cada lado do logo, olhando para o meio
func _lados(dono: Control, n: int) -> void:
	dono.set_meta("n", n)
	for c in dono.get_children(): c.queue_free()
	var sz := _tela()
	var esq := ordem.filter(func(x): return int(CharDB.get_char(x).get("face", 1)) == 1 and _estreito(x))
	var dir := ordem.filter(func(x): return int(CharDB.get_char(x).get("face", 1)) == -1 and _estreito(x))
	for k in 2:
		var l: Array = esq if k == 0 else dir
		var id := String(l[(vez + n) % l.size()])
		var sp := _figura("res://assets/sprites/%s.png" % id, PoderesAbertura.cor(id))
		(sp.material as ShaderMaterial).set_shader_parameter("forca", 0.6)
		_enquadra(sp, sz.y * 0.56, sz.y * 0.685, sz.x * (0.105 if k == 0 else 0.895))
		dono.add_child(sp)


func _estreito(id: String) -> bool:
	return id not in ["ze", "jaguar", "touro", "evilasio", "barolo", "mathias", "roqueiro"]


## faixa com os lutadores passando (duas cópias seguidas para não ter emenda)
func _faixa(sz: Vector2) -> Control:
	var f := Control.new(); f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lado := 104.0
	var passo := lado + 14.0
	var ids: Array = Elenco.OPPONENTS   # sem o Fudjango
	faixa_w = passo * ids.size()
	f.position = Vector2(0, sz.y * 0.705)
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

## letra forte e inclinada, a mesma dos botões do menu
func _forte(texto: String, tam: int, cor: Color, centro: Vector2, largura: float) -> Label:
	var l := _texto(texto, tam, cor, false, centro, largura, maxi(14, int(tam * 0.18)))
	var fv := FontVariation.new(); fv.base_font = BotaoNeon.FONTE
	fv.variation_transform = Transform2D(Vector2(1, 0.17), Vector2(0, 1), Vector2.ZERO)
	l.add_theme_font_override("font", fv)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.12))
	return l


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


func _process(delta: float) -> void:
	# celular lento carregando imagem: o roteiro não dá um salto por cima de ninguém
	delta = minf(delta, 0.1)
	t += delta
	if ev_i < roteiro.size() and t >= float(roteiro[ev_i][0]):
		var cb: Callable = roteiro[ev_i][1]
		ev_i += 1
		cb.call()
	if luta_t >= 0.0: _anda_lutador(delta)
	tinta.tt = t - cena_t0
	cortina.tt = tinta.tt
	if cortina.anel >= 0.0:
		cortina.anel += delta * 2000.0
		if cortina.anel > _tela().x * 1.2:
			cortina.anel = -1.0
	if cortina.abre >= 0.0:
		cortina.abre += delta / 0.30
		if cortina.abre > 1.0: cortina.abre = -1.0
	if cortina.fecha >= 0.0:
		cortina.fecha = minf(cortina.fecha + delta / CORTINA, 1.0)
	cortina.queue_redraw(); tinta.queue_redraw()
	if flash.color.a > 0.0:
		flash.color.a = maxf(flash.color.a - delta * 2.6, 0.0)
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
	Game.goto("menu")   # o trailer antigo (com o gato) não passa mais sozinho: fica só no menu


## Desenhos simples por cima e por trás: frases, onda de choque e a cortina da troca.
class Tinta extends Control:
	var modo := ""
	var cor := Color.ORANGE
	var cor2 := Color.RED
	var tt := 0.0
	var anel := -1.0
	var anel_p := Vector2.ZERO
	var abre := -1.0        # cortina abrindo (0 a 1)
	var fecha := -1.0       # cortina fechando (0 a 1)
	var semente := 0

	func _draw() -> void:
		var s := size
		if modo == "frase":
			draw_rect(Rect2(Vector2(-60, -60), s + Vector2(120, 120)), Color(0.04, 0.01, 0.09))
			_linhas(s, 18, cor, -1.0, 420.0, 0.08, 0.30)
		if anel >= 0.0:
			var al := clampf(1.0 - anel / (s.x * 0.9), 0.0, 1.0)
			draw_arc(anel_p, anel, 0.0, TAU, 80, Color(1, 1, 1, al * 0.9), 6.0 + 30.0 * al)
			draw_arc(anel_p, anel * 0.86, 0.0, TAU, 80, Color(cor, al * 0.8), 10.0 + 50.0 * al)
		if fecha >= 0.0:
			_cortina(s, -1.0 + fecha * fecha)
		elif abre >= 0.0:
			_cortina(s, 1.0 - (1.0 - abre) * (1.0 - abre))

	## cortina inclinada nas duas cores, que varre a tela da esquerda para a direita (0 = cobre tudo)
	func _cortina(s: Vector2, k: float) -> void:
		var inc := s.y * 0.35
		var w := s.x + inc * 2.0 + 200.0
		var x := k * (w + 60.0) - inc - 100.0
		for f in [[cor2.darkened(0.2), 60.0], [cor.darkened(0.2), 28.0], [Color(0.03, 0.005, 0.02), 0.0]]:
			var m: float = f[1]
			draw_colored_polygon(PackedVector2Array([Vector2(x + inc - m, -60), Vector2(x + w + inc + m, -60), Vector2(x + w - inc + m, s.y + 60), Vector2(x - inc - m, s.y + 60)]), f[0])

	func _linhas(s: Vector2, n: int, c: Color, dir: float, vel: float, a_min: float, a_max: float) -> void:
		var r := RandomNumberGenerator.new(); r.seed = semente
		for i in n:
			var y := r.randf() * s.y
			var comp := r.randf_range(140.0, 520.0)
			var base := r.randf() * (s.x + comp)
			var x := fposmod(base + dir * vel * r.randf_range(0.7, 1.3) * tt, s.x + comp) - comp
			draw_line(Vector2(x, y), Vector2(x + comp, y), Color(c, r.randf_range(a_min, a_max)), r.randf_range(2.0, 7.0))


## O poder: antes da explosão, faíscas são sugadas para o lutador; depois, as figuras do poder dele
## (garras, corações, pizza...) saem dele em todas as direções e crescem na direção da tela.
class Enxame extends Control:
	var figuras: Array = []
	var cor := Color.ORANGE
	var origem := Vector2.ZERO
	var sugando := 0.0
	var faiscas: Array = []
	var voo: Array = []
	var frente: Control        # as que já passaram do lutador são desenhadas na frente dele
	var resto := 0.0

	func solta(n: int) -> void:
		if figuras.is_empty(): return
		for i in n:
			var a := TAU * i / n * 5.0 + randf() * 0.7
			voo.append({"d": Vector2(cos(a) * 1.5, sin(a)) * randf_range(0.35, 1.15), "z": randf_range(1.0, 1.25), "esp": randf() * 1.5 if i > 14 else randf() * 0.12,
				"v": randf_range(0.42, 0.62), "g": randf() * TAU * 0.12 - 0.35, "vg": randf_range(-1.6, 1.6), "f": figuras[i % figuras.size()], "t": randf_range(0.75, 1.25)})

	func anda(dt: float) -> void:
		if sugando > 0.0:
			resto += dt * 110.0 * sugando
			while resto > 1.0:
				resto -= 1.0
				faiscas.append({"a": randf() * TAU, "r": randf_range(0.55, 1.0) * size.y, "v": randf_range(0.7, 1.3), "l": randf_range(2.0, 5.5)})
		for f in faiscas: f.r -= dt * f.v * (260.0 + (size.y - f.r) * 1.5)
		faiscas = faiscas.filter(func(f): return f.r > size.y * 0.10 and sugando > 0.0)
		for p in voo:
			if p.esp > 0.0: p.esp -= dt; continue
			p.z -= dt * p.v * (0.55 + 0.75 * (1.25 - p.z)); p.g += p.vg * dt
		voo = voo.filter(func(p): return p.z > 0.10)
		queue_redraw()
		if frente: frente.queue_redraw()

	func _draw() -> void:
		for f in faiscas:
			var d := Vector2.from_angle(f.a)
			var k: float = clampf(1.0 - f.r / size.y, 0.1, 1.0)
			draw_line(origem + d * f.r, origem + d * (f.r + 26.0 + 90.0 * k * k), Color(cor.lightened(0.45), k), f.l)
		_figuras(self, false)

	func _figuras(em: Control, na_frente: bool) -> void:
		var h := size.y
		voo.sort_custom(func(a, b): return a.z > b.z)
		for p in voo:
			if p.esp > 0.0 or (p.z < 0.62) != na_frente: continue
			var z: float = p.z
			var pos: Vector2 = origem + p.d * h * 0.52 * (1.25 / z - 0.92)
			var tam: float = h * 0.105 * float(p.t) / z
			var tx: Texture2D = p.f
			var ts := tx.get_size(); ts *= tam / maxf(ts.x, ts.y)
			var al: float = clampf((1.27 - z) * 9.0, 0.0, 1.0) * clampf((z - 0.10) * 7.0, 0.0, 1.0)
			em.draw_set_transform(pos, p.g, Vector2.ONE)
			em.draw_texture_rect(tx, Rect2(-ts * 0.5, ts), false, Color(1, 1, 1, al))
			em.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class Frente extends Control:
	var dono: Enxame

	func _draw() -> void:
		dono._figuras(self, true)


## barra de energia inclinada, enchendo
class Barra extends Control:
	var valor := 0.0
	var cor := Color.ORANGE

	func _p(x0: float, x1: float, m: float) -> PackedVector2Array:
		var i := size.y * 0.5
		return PackedVector2Array([Vector2(x0 + i - m, -m), Vector2(x1 + i + m, -m), Vector2(x1 - m * 0.0 + m, size.y + m), Vector2(x0 - m, size.y + m)])

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_colored_polygon(_p(0, size.x, 5.0), Color(0.05, 0.0, 0.12, 0.9))
		if valor > 0.01:
			draw_polygon(_p(0, size.x * valor, 0.0), PackedColorArray([cor, cor.lightened(0.7), cor.lightened(0.5), cor.darkened(0.25)]))
		var b := _p(0, size.x, 5.0); b.append(b[0])
		draw_polyline(b, Color(1, 1, 1, 0.9), 2.5, true)
		var f := BotaoNeon.FONTE
		draw_string_outline(f, Vector2(6, -14), "CARREGANDO PODER", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 8, Color(0.05, 0.0, 0.12))
		draw_string(f, Vector2(6, -14), "CARREGANDO PODER", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
