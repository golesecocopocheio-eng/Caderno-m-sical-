extends Node
## Abertura em batalha (5.10.36, pedido do Sanka em 27/12/2026): os 24 lutadores aparecem brigando de
## verdade, em 12 duplas sorteadas (os bonecos, golpes e cenários do próprio jogo), cada um com o nome
## na tela, e no fim o logo de luta chega com impacto. O Fudjango não aparece: ele é o chefão surpresa.
## Depois fica "TOQUE PARA COMEÇAR", com lutadores dos dois lados; parada, a abertura volta a passar.
## Um toque em qualquer momento pula tudo (vale depois de meio segundo de relógio de verdade).

## cenários da abertura: um a cada 3 duplas, 4 por volta
const CENARIOS := ["telhados_luar", "vulcao", "templo_mata", "arena_terra", "porto_carga", "canion", "mosteiro_nuvens", "campo_lava"]
const POR_CENARIO := 3
## 5.10.39 (pedido do Sanka): ritmo calmo, para dar tempo de ver quem é cada um.
## segundos de cada dupla: 0,8 s parados com os nomes, chegam andando, três golpes bem separados
const DUPLA_T := 4.3
const VELOC := 0.72        # velocidade dos bonecos (1 = igual à luta de verdade)
const ESPERA := 0.8
const FOLGA := 0.75        # espaço entre os dois quando ninguém está batendo
## o que acontece em cada luta: [segundo, quem bate (0 esquerda, 1 direita), golpe]; os dois sempre batem
const COREOS := [
	[[1.45, 0, "p1"], [2.25, 1, "k1"], [3.10, 0, "k2"]],
	[[1.45, 1, "k1"], [2.25, 0, "p1"], [3.10, 1, "hp"]],
	[[1.45, 0, "k1"], [2.25, 1, "p1"], [3.10, 0, "hp"]],
	[[1.45, 1, "p1"], [2.25, 0, "k1"], [3.10, 1, "k2"]],
]
## segundos na tela do título antes da abertura passar de novo, e troca dos lutadores do lado do logo
const TITULO_ESPERA := 16.0
const TROCA_TITULO := 7.0
const CORTINA := 0.24      # tempo da cortina fechar (a troca de lutadores acontece debaixo dela)

var args := {}
var t := 0.0
var saiu := false
var t0_ms := 0
var volta := 0
var root: Control
var tinta: Tinta
var cortina: Tinta        # a mesma tinta, por cima dos nomes: só a cortina da troca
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

# luta em 3D
var mundo: Node3D
var arena: Arena
var cam: Camera3D
var dupla: Array[Fighter] = []
var luta_t := 0.0
var luta_i := 0
var coreo: Array = []
var co_i := 0
var parada := 0.0       # congela um instante na pancada
var lento := 0.0        # câmera lenta depois do golpe final
var ordem: Array = []   # os 24 em ordem sorteada: a dupla n é [2n, 2n+1]
var cen_atual := ""
var pedidos := {}       # caminho -> true: imagens sendo lidas em segundo plano
var guardadas := {}     # id -> imagens prontas (seguras na memória só enquanto precisa)
var vistos := {}        # quem já apareceu (testes)
var acertos := 0        # pancadas que pegaram (testes)
var titulo_i := 0
var telao: MeshInstance3D   # fundo da tela de título: a mesma paisagem do menu
var telao_vp: SubViewport
var env_titulo: Environment


func _ready() -> void:
	mundo = Node3D.new(); add_child(mundo)
	cam = Camera3D.new(); cam.fov = 36; mundo.add_child(cam); cam.current = true
	# título: a paisagem é desenhada à parte e vai num telão bem atrás dos lutadores
	telao_vp = SubViewport.new(); telao_vp.size = Vector2i(1280, int(1280.0 * _tela().y / _tela().x))
	telao_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(telao_vp)
	telao_vp.add_child(Paisagem.new(false))
	telao = MeshInstance3D.new(); telao.mesh = QuadMesh.new(); telao.position = Vector3(0, 0, -30); telao.visible = false
	var tm := StandardMaterial3D.new(); tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.albedo_texture = telao_vp.get_texture(); tm.disable_fog = true
	telao.material_override = tm; telao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(telao)
	env_titulo = Environment.new(); env_titulo.background_mode = Environment.BG_COLOR
	env_titulo.background_color = Color(0.2, 0.08, 0.4)
	env_titulo.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_titulo.ambient_light_color = Color(1.0, 0.9, 0.95); env_titulo.ambient_light_energy = 0.9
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
	ordem = Elenco.OPPONENTS.duplicate(); ordem.shuffle()
	_pede_dupla(0); _pede_cenario(_cenario(0))
	var s := 0.0
	roteiro.append([s, _frase.bind("%d GUERREIROS" % ordem.size(), UI.CREAM, 0)]); s += 1.5
	roteiro.append([s, _frase.bind("UM SÓ CAMPEÃO", UI.ORANGE, 1)]); s += 1.6
	for i in ordem.size() / 2:
		roteiro.append([s, _luta.bind(i, true)])
		s += DUPLA_T
		roteiro.append([s - CORTINA, _fecha_cortina])
	roteiro.append([s, _titulo])
	var k := TROCA_TITULO
	while k < TITULO_ESPERA - 2.0:
		roteiro.append([s + k - CORTINA, _apaga_luta])
		roteiro.append([s + k, _luta_do_titulo])
		k += TROCA_TITULO
	s += TITULO_ESPERA
	roteiro.append([s, _de_novo])
	volta += 1


func _de_novo() -> void:
	_solta_dupla()
	_mostra_paisagem(false)
	_monta_roteiro()


func _mostra_paisagem(sim: bool) -> void:
	telao.visible = sim
	telao_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if sim else SubViewport.UPDATE_DISABLED
	var alt := 2.0 * 30.0 * tan(deg_to_rad(cam.fov * 0.5)) * 1.03
	(telao.mesh as QuadMesh).size = Vector2(alt * _tela().x / _tela().y, alt)
	cam.environment = env_titulo if sim else null
	if arena:
		for c in arena.get_children():
			if c is VisualInstance3D and not c is Light3D:
				c.visible = not sim
		arena.set_process(not sim)


func _cenario(i: int) -> String:
	var por_volta := ceili(ordem.size() / 2.0 / POR_CENARIO)
	return String(CENARIOS[(maxi(volta - 1, 0) * por_volta + i / POR_CENARIO) % CENARIOS.size()])


## começa uma cena nova: limpa a anterior (e os tweens dela) e zera o relógio da tinta
func _cena(modo: String, cor := UI.ORANGE, cor2 := UI.RED) -> Control:
	for c in palco.get_children():
		c.queue_free()
	var cena := Control.new(); UI.full_rect(cena); cena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palco.add_child(cena)
	cena_t0 = t
	tinta.modo = modo; tinta.cor = cor; tinta.cor2 = cor2
	cortina.cor = cor; cortina.cor2 = cor2
	tinta.anel = -1.0; tinta.semente = randi(); cortina.fecha = -1.0; tinta.impactos.clear()
	return cena


## frase de impacto no escuro
func _frase(texto: String, cor: Color, n: int) -> void:
	var cena := _cena("frase", cor)
	var sz := _tela()
	var l := _texto(texto, 96, cor, false, Vector2(sz.x * 0.5, sz.y * 0.5), sz.x * 0.95)
	cena.add_child(l)
	_bate(cena, l, 2.6, 0.13)
	Sfx.play("punch" if n == 0 else "kick", 0.85 + 0.1 * n, 0.9)
	_pancada(0.5, 0.22)


# ---------------------------------------------------------------- imagens lidas antes da hora

## tudo que o boneco usa em pé e lutando (as artes das transformações ficam de fora)
func _arquivos(id: String) -> Array:
	var l := ["res://assets/sprites/%s.png" % id]
	for i in 5:
		l.append("res://assets/rigs/%s_w%d.png" % [id, i])
	for pc in ["body", "fua", "ffa", "bua", "bfa", "fleg", "bleg"]:
		l.append("res://assets/rigs/%s_L%s.png" % [id, pc])
		l.append("res://assets/rigs/%s_L%s_w.png" % [id, pc])
	return l


func _pede(lista: Array) -> void:
	for p in lista:
		if not pedidos.has(p) and ResourceLoader.exists(p):
			ResourceLoader.load_threaded_request(p)
			pedidos[p] = true


func _pega(chave: String, lista: Array) -> void:
	var prontas := []
	for p in lista:
		if pedidos.has(p):
			prontas.append(ResourceLoader.load_threaded_get(p))
			pedidos.erase(p)
	if not prontas.is_empty():
		guardadas[chave] = prontas


func _pede_dupla(i: int) -> void:
	for k in 2:
		_pede(_arquivos(String(ordem[(i * 2 + k) % ordem.size()])))


func _arq_cenario(c: String) -> Array:
	var l := []
	for f in ["far.jpg", "mid.png", "chao_cor.png", "chao_normal.png", "chao_brilho.png"]:
		l.append(Arena.REAL_DIR + c + "_" + f)
	return l


func _pede_cenario(c: String) -> void:
	if c != cen_atual:
		_pede(_arq_cenario(c))


func _exit_tree() -> void:
	# recolhe o que ainda estava sendo lido (senão fica preso na memória)
	for p in pedidos:
		ResourceLoader.load_threaded_get(p)
	pedidos.clear()


# ---------------------------------------------------------------- lutas

func _solta_dupla() -> void:
	for f in dupla:
		guardadas.erase(f.char_id)
		f.queue_free()
	dupla.clear()


func _monta_cenario(c: String) -> void:
	if c == cen_atual:
		return
	_pega("cenario", _arq_cenario(c))
	if arena: arena.queue_free()
	arena = Arena.new(); mundo.add_child(arena)
	arena.build(false, c)
	cen_atual = c
	guardadas.erase("cenario")


## uma dupla nova brigando; com_nome = placas com o nome dos dois
func _luta(i: int, com_nome: bool) -> void:
	_solta_dupla()
	if not no_titulo: _monta_cenario(_cenario(i))
	luta_t = 0.0; luta_i = i; co_i = 0; parada = 0.0; lento = 0.0
	coreo = COREOS[(i + volta) % COREOS.size()]
	for k in 2:
		var id := String(ordem[(i * 2 + k) % ordem.size()])
		_pega(id, _arquivos(id))
		var f := Fighter.new(); mundo.add_child(f); f.setup(id)
		f.is_cpu = k == 1
		f.reset_round(-1.65 if k == 0 else 1.65)
		f.set_state("idle")
		f.struck.connect(_pegou)
		dupla.append(f)
		vistos[id] = true
	dupla[0].opponent = dupla[1]; dupla[1].opponent = dupla[0]
	for f in dupla:
		f.step(0.0)
	_camera(0.0)
	# já pede a próxima dupla (e o próximo cenário), lidos em segundo plano enquanto esta briga
	_pede_dupla(i + 1)
	if not no_titulo and (i + 1) % POR_CENARIO == 0 and i + 1 < ordem.size() / 2:
		_pede_cenario(_cenario(i + 1))
	if com_nome:
		_placas()


## placas inclinadas com o nome e o apelido, na cor de cada um
func _placas() -> void:
	var a: Dictionary = dupla[0].data
	var b: Dictionary = dupla[1].data
	var cena := _cena("luta", a.get("color", UI.ORANGE), b.get("color", UI.RED))
	var sz := _tela()
	cortina.abre = 0.0
	for k in 2:
		var ci: Dictionary = [a, b][k]
		var lado := -1.0 if k == 0 else 1.0
		var g := Control.new(); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; cena.add_child(g)
		var larg := sz.x * 0.44
		var x0 := 0.0 if k == 0 else sz.x - larg
		var y0 := sz.y * 0.79
		var h := sz.y * 0.165
		var inc := h * 0.45
		var cor: Color = ci.get("color", UI.ORANGE)
		for q in [[8.0, Color(0, 0, 0, 0.9)], [0.0, cor.darkened(0.45)]]:
			var pl := Polygon2D.new(); var m: float = q[0]
			pl.color = q[1]
			if k == 0:
				pl.polygon = PackedVector2Array([Vector2(x0 - 60, y0 - m), Vector2(x0 + larg + inc + m, y0 - m), Vector2(x0 + larg + m, y0 + h + m), Vector2(x0 - 60, y0 + h + m)])
			else:
				pl.polygon = PackedVector2Array([Vector2(x0 - m, y0 - m), Vector2(sz.x + 60, y0 - m), Vector2(sz.x + 60, y0 + h + m), Vector2(x0 - inc - m, y0 + h + m)])
			g.add_child(pl)
		var fio := Line2D.new(); fio.width = 6.0; fio.default_color = cor.lightened(0.45)
		fio.points = PackedVector2Array([Vector2(x0 - 60, y0), Vector2(x0 + larg + inc, y0)]) if k == 0 else PackedVector2Array([Vector2(x0, y0), Vector2(sz.x + 60, y0)])
		g.add_child(fio)
		var nome := String(ci.get("name", "")).to_upper()
		var cx := x0 + larg * 0.5
		g.add_child(_texto(nome, _tam(nome, larg * 0.92, 64), Color.WHITE, false, Vector2(cx, y0 + h * 0.38), larg, 12))
		var ap := String(ci.get("title", "")).to_upper()
		g.add_child(_texto(ap, clampi(int(larg / (maxf(ap.length(), 1.0) * 0.56)), UI.MIN_LETRA, 28), cor.lerp(Color(1, 0.95, 0.8), 0.7), false, Vector2(cx, y0 + h * 0.79), larg, 8))
		g.position.x = lado * larg * 1.3
		var tw := g.create_tween()
		tw.tween_interval(0.10 + 0.18 * k)
		tw.tween_property(g, "position:x", 0.0, 0.32).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	Sfx.play("whoosh", 0.8, 0.6)


func _fecha_cortina() -> void:
	cortina.fecha = 0.0
	Sfx.play("whoosh", 1.2, 0.5)


func _apaga_luta() -> void:
	flash.color.a = maxf(flash.color.a, 0.45)


func _luta_do_titulo() -> void:
	titulo_i += 1
	flash.color.a = 0.6
	_luta(titulo_i % (ordem.size() / 2), false)
	_poe_titulo()


## o golpe pegou: congela um instante, estouro na cor de quem bateu e tremida
func _pegou(quem: Fighter, alvo: Fighter, res: String, a: Dictionary, ponto: Vector3) -> void:
	acertos += 1
	var final := co_i >= coreo.size()
	Sfx.play(String(a.get("sound", "punch")), 0.8 if final else 1.0)
	if res != "hit" and res != "block":
		return
	alvo.flash_t = 0.0   # sem virar silhueta branca: aqui o que conta é ver quem é
	alvo.model.set_flash(0.3, Color(1, 0.9, 0.7))
	parada = 0.14 if final else 0.08
	if final: lento = 0.7
	var p2 := cam.unproject_position(ponto)
	tinta.impactos.append({"p": p2, "t": 0.0, "g": 1.5 if final else 0.85, "cor": Color(quem.data.get("color", UI.ORANGE)), "s": randi()})
	_pancada(0.45 if final else 0.14, 0.38 if final else 0.16)
	if final:
		Sfx.play("thunder", 1.1, 0.45)
		Sfx.voice(quem.char_id, "golpe", 0.8)


func _anda_luta(delta: float) -> void:
	if dupla.is_empty():
		return
	if parada > 0.0:
		parada -= delta
		_camera(delta)
		return
	var dt := minf(delta, 0.04)
	if lento > 0.0:
		lento -= delta
		dt *= 0.45
	luta_t += dt
	dt *= VELOC
	if no_titulo:
		_anda_titulo(dt)
		return
	var a := dupla[0]; var b := dupla[1]
	var perto := (a.model.body_radius() + b.model.body_radius()) + 0.42
	while co_i < coreo.size() and luta_t >= float(coreo[co_i][0]):
		var f: Fighter = dupla[int(coreo[co_i][1])]
		co_i += 1
		f.vel = Vector2.ZERO; f.pos.y = 0.0
		f._start_attack(String(coreo[co_i - 1][2]))
	# chegam andando; quem bate dá um passo à frente e, depois do golpe, os dois abrem espaço de novo
	var dist := b.pos.x - a.pos.x
	var livres := a.state in ["idle", "walk"] and b.state in ["idle", "walk"]
	for f in dupla:
		f.inp.x = 0
		if f.state == "attack" and f.hits_done == 0 and dist > perto:
			f.pos.x += f.facing * minf(5.5 * dt, dist - perto)
		elif livres and luta_t > ESPERA and co_i < coreo.size():
			if dist > perto + FOLGA + 0.12: f.inp.x = f.facing
			elif dist < perto + FOLGA - 0.12: f.inp.x = -f.facing
	for f in dupla:
		f.hp = Fighter.MAX_HP   # ninguém é nocauteado na abertura
		f.inp.clear_presses()
		f.step(dt)
	_camera(delta)


## no título, um de cada lado do logo, soltando golpes no ar
func _anda_titulo(dt: float) -> void:
	if luta_t > 4.2:
		luta_t = 0.05; co_i = 0
	while co_i < 2 and luta_t >= 1.0 + 1.9 * co_i:
		var f: Fighter = dupla[co_i]
		co_i += 1
		if f.state == "idle":
			f._start_attack(["p1", "k1", "hp", "k2"][randi() % 4])
	for k in 2:
		var f: Fighter = dupla[k]
		f.inp.clear_presses()
		f.step(dt)
		f.vel = Vector2.ZERO
		f.pos = Vector2(_x_titulo() * (-1.0 if k == 0 else 1.0), 0.0)
		f.position.x = f.pos.x


## onde ficar para aparecer no espaço livre ao lado do logo, em tela larga ou estreita
func _x_titulo() -> float:
	var sz := _tela()
	var meia := 5.6 * tan(deg_to_rad(cam.fov * 0.5)) * sz.x / sz.y   # metade da largura vista
	return meia * (1.0 - 0.21 * (16.0 / 9.0) / (sz.x / sz.y) * 0.98)


func _poe_titulo() -> void:
	for k in 2:
		dupla[k].reset_round(_x_titulo() * (-1.0 if k == 0 else 1.0))
		dupla[k].set_state("idle"); dupla[k].hp = Fighter.MAX_HP
	luta_t = 0.05; co_i = 0; lento = 0.0; parada = 0.0
	cam.position = Vector3(0, 0.62, 5.6)
	cam.look_at(Vector3(0, 0.62, 0), Vector3.UP)


## câmera baixa e perto, que acompanha os dois, com um ângulo diferente em cada luta
func _camera(delta: float) -> void:
	if dupla.is_empty():
		return
	var a := dupla[0].pos; var b := dupla[1].pos
	var meio := clampf((a.x + b.x) * 0.5, -3.0, 3.0)
	var lado := 1.0 if luta_i % 2 == 0 else -1.0
	var ang := lado * (0.20 - 0.10 * minf(luta_t, 2.0))
	var alvo := Vector3(meio, 0.86, 0.0)
	var d := 4.15 + 1.0 * maxf(0.0, 0.5 - luta_t * 0.6) - (0.5 if lento > 0.0 else 0.0)
	d += clampf((absf(b.x - a.x) - 2.4) * 0.5, 0.0, 1.2)
	# quem voa no golpe final continua inteiro na tela
	var alto := maxf(a.y, b.y)
	alvo.y += alto * 0.32; d += alto * 1.15
	var pos := alvo + Vector3(sin(ang) * d, -0.12, cos(ang) * d)
	cam.position = pos if luta_t < 0.05 else cam.position.lerp(pos, clampf(delta * (11.0 if alto > 0.05 else 4.5), 0.0, 1.0))
	cam.look_at(alvo if luta_t < 0.05 else Vector3(cam.position.x - sin(ang) * d, cam.position.y + 0.12, 0.0), Vector3.UP)


# ---------------------------------------------------------------- título

## o logo chega em pedaços (FUDJANGO, FIGHT 3D e o estouro), com um lutador de cada lado
func _titulo() -> void:
	var cena := _cena("titulo")
	no_titulo = true
	_mostra_paisagem(true)
	pular.visible = false
	titulo_i = randi() % (ordem.size() / 2)
	# a última dupla fica ao lado do logo, sem buscar imagem nova nesta hora
	if dupla.is_empty(): _luta(titulo_i, false)
	_poe_titulo()
	_pede_dupla(titulo_i + 1)
	var sz := _tela()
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
	# celular lento carregando imagem: o roteiro não dá um salto por cima das lutas
	delta = minf(delta, 0.1)
	t += delta
	if ev_i < roteiro.size() and t >= float(roteiro[ev_i][0]):
		var cb: Callable = roteiro[ev_i][1]
		ev_i += 1
		cb.call()
	_anda_luta(delta)
	tinta.tt = t - cena_t0
	if tinta.anel >= 0.0:
		tinta.anel += delta * 2600.0
		if tinta.anel > _tela().x * 1.2:
			tinta.anel = -1.0
	if cortina.abre >= 0.0:
		cortina.abre += delta / 0.30
		if cortina.abre > 1.0: cortina.abre = -1.0
	if cortina.fecha >= 0.0:
		cortina.fecha = minf(cortina.fecha + delta / CORTINA, 1.0)
	cortina.queue_redraw()
	for e in tinta.impactos:
		e.t += delta
	tinta.impactos = tinta.impactos.filter(func(e): return e.t < 0.32)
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
		cam.h_offset = randf_range(-1, 1) * 0.12 * shake; cam.v_offset = randf_range(-1, 1) * 0.12 * shake
	else:
		root.position = Vector2.ZERO
		cam.h_offset = 0.0; cam.v_offset = 0.0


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


## Desenhos por cima da luta: tarjas, linhas de velocidade, estouro das pancadas, cortina e onda de
## choque. Tudo em código, sem imagem nova.
class Tinta extends Control:
	var modo := ""
	var cor := Color.ORANGE
	var cor2 := Color.RED
	var tt := 0.0
	var anel := -1.0
	var abre := -1.0        # cortina abrindo (0 a 1)
	var fecha := -1.0       # cortina fechando (0 a 1)
	var impactos: Array = []
	var semente := 0

	func _draw() -> void:
		var s := size
		match modo:
			"frase":
				draw_rect(Rect2(Vector2(-60, -60), s + Vector2(120, 120)), Color(0.03, 0.005, 0.015))
				_linhas(s, 26, cor, -1.0, 1100.0, 0.08, 0.35)
			"luta":
				_linhas(s, 6, Color(1, 0.95, 0.85), 1.0, 420.0, 0.03, 0.09)
				# tarjas inclinadas de cinema, com fio na cor de cada lutador
				var h := s.y * 0.075
				draw_colored_polygon(PackedVector2Array([Vector2(-60, -60), Vector2(s.x + 60, -60), Vector2(s.x + 60, h * 0.55), Vector2(-60, h * 1.35)]), Color(0.02, 0.005, 0.015, 0.96))
				draw_line(Vector2(-60, h * 1.35), Vector2(s.x * 0.5, h * 0.95), cor, 5.0)
				draw_line(Vector2(s.x * 0.5, h * 0.95), Vector2(s.x + 60, h * 0.55), cor2, 5.0)
			"titulo":
				draw_rect(Rect2(Vector2(-60, s.y * 0.69), Vector2(s.x + 120, s.y * 0.4)), Color(0.14, 0.04, 0.34, 0.55))
				_linhas(Vector2(s.x, s.y * 0.68), 14, Color(1.0, 0.8, 0.9), 1.0, 500.0, 0.03, 0.10)
		for e in impactos:
			_impacto(e)
		if anel >= 0.0:
			var al := clampf(1.0 - anel / (s.x * 1.1), 0.0, 1.0)
			draw_arc(Vector2(s.x * 0.5, s.y * 0.32), anel, 0.0, TAU, 72, Color(1, 0.9, 0.6, al), 4.0 + 22.0 * al)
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

	## estouro de pancada: estrela de pontas, anel e riscos na cor de quem bateu
	func _impacto(e: Dictionary) -> void:
		var u: float = e.t / 0.32
		var r := RandomNumberGenerator.new(); r.seed = int(e.s)
		var g: float = 120.0 * float(e.g) * (0.55 + 0.6 * sqrt(u))
		var a := 1.0 - u * u
		var p: Vector2 = e.p
		var c: Color = e.cor
		for cam_ in [[1.0, Color(c.lightened(0.15), a * 0.95)], [0.66, Color(1.0, 0.85, 0.3, a)], [0.36, Color(1, 1, 0.95, a)]]:
			var pts := PackedVector2Array()
			r.seed = int(e.s)
			var n := 11
			for i in n * 2:
				var rr: float = g * float(cam_[0]) * (r.randf_range(0.8, 1.35) if i % 2 == 0 else 0.42)
				pts.append(p + Vector2.from_angle(TAU * i / (n * 2) + float(e.s % 7)) * rr)
			if Geometry2D.triangulate_polygon(pts).size() > 0:
				draw_colored_polygon(pts, cam_[1])
		draw_arc(p, g * (1.2 + u * 1.3), 0.0, TAU, 48, Color(1, 0.95, 0.8, a * 0.8), 3.0 + 9.0 * a)
		for i in 14:
			var d := Vector2.from_angle(r.randf() * TAU)
			var d0: float = g * (0.9 + 2.0 * u) * r.randf_range(0.8, 1.3)
			draw_line(p + d * d0, p + d * (d0 + g * r.randf_range(0.3, 0.9) * a), Color(c.lightened(0.5), a), r.randf_range(2.0, 6.0))

	## linhas de velocidade (sempre as mesmas dentro de uma cena, andando com o tempo)
	func _linhas(s: Vector2, n: int, c: Color, dir: float, vel: float, a_min: float, a_max: float) -> void:
		var r := RandomNumberGenerator.new(); r.seed = semente
		for i in n:
			var y := r.randf() * s.y
			var comp := r.randf_range(140.0, 520.0)
			var base := r.randf() * (s.x + comp)
			var x := fposmod(base + dir * vel * r.randf_range(0.7, 1.3) * tt, s.x + comp) - comp
			draw_line(Vector2(x, y), Vector2(x + comp, y), Color(c, r.randf_range(a_min, a_max)), r.randf_range(2.0, 7.0))
