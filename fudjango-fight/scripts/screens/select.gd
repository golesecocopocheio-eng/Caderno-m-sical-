extends Node
## Escolha de lutador, mundo e dificuldade. Tudo cabe na tela, sem rolar:
## painéis à esquerda, os dois lutadores com nome à direita e o botão de iniciar embaixo.

const PICK_TITLES := {"story": "MODO HISTÓRIA", "arcade": "ARCADE", "tournament": "TORNEIO"}
const ARENAS := [["ruinas", "Ruínas de Pedra Musgosa"], ["cachoeira", "Cachoeira do Véu Negro"], ["ponte_cipo", "Ponte de Cipó do Abismo"], ["pantano", "Pântano dos Jacarés"], ["raizes", "Raízes da Árvore Gigante"], ["templo_mata", "Templo Engolido pela Mata"], ["praia_negra", "Praia das Pedras Negras"], ["pier_por_do_sol", "Píer dos Pescadores ao Pôr do Sol"], ["farol_ventania", "Farol na Ventania"], ["recife_mare", "Recife na Maré Baixa"], ["caverna_mar", "Caverna do Mar"], ["palafitas", "Vila de Palafitas"], ["trilha_neblina", "Trilha da Neblina"], ["mosteiro_nuvens", "Mosteiro nas Nuvens"], ["lago_congelado", "Lago Congelado"], ["geleira_azul", "Geleira Azul"], ["ponte_pedra", "Ponte de Pedra do Vale"], ["mina", "Mina Abandonada"], ["canion", "Cânion Vermelho"], ["dunas_entardecer", "Dunas ao Entardecer"], ["oasis", "Oásis das Palmeiras"], ["cidade_barro", "Cidade de Barro"], ["salinas", "Salinas Brancas"], ["navio_areia", "Navio Encalhado na Areia"], ["feira", "Feira do Mercado"], ["beco_neon", "Beco da Chuva Neon"], ["arena_terra", "Arena de Terra Batida"], ["estacao_trem", "Estação de Trem Velha"], ["telhados_luar", "Telhados ao Luar"], ["porto_carga", "Porto de Carga"], ["vulcao", "Vulcão Desperto"], ["floresta_queimada", "Floresta Queimada"], ["fortaleza", "Fortaleza em Ruínas"], ["campo_lava", "Campo de Lava"], ["ponte_abismo", "Ponte sobre o Abismo"], ["cume_tempestade", "Cume da Tempestade Final"], ["sertao", "Vila do Sertão"], ["praia", "Praia Tropical"], ["submarino", "Reino Submarino"], ["nuvens", "Ilha das Nuvens"], ["torre", "Torre da Raposa"], ["selva", "Selva Encantada"], ["noite", "Arraial de São João"], ["deserto", "Deserto dos Mandacarus"], ["palco", "Palco do Rock"]]
const MUNDOS_COLUNAS := 5   # janela dos mundos: todos de uma vez, sem rolar
const FOV := 45.0
const DIST := 4.15        # distância da câmera: lutador com pouco mais da metade da tela
const ALTURA_CAM := 1.02  # deixa os pés à vista, logo abaixo da placa com o nome

var args := {}
var show: Showcase
var opp := "gaston"
var me := Elenco.PADRAO   # o Fudjango é o chefão final: fica fora da escolha
var arena := "ruinas"
var diff := 1
var pick := false         # história, arcade e torneio: só escolhe o próprio lutador
var me_btns := {}
var opp_btns := {}
var arena_btns := {}
var root: Control
var paineis: VBoxContainer
var placas := []          # [{no, nome, x}]
var vs: TextureRect
var titulo: TextureRect
var sub: Label
var info: Label
var go: Button
var rodape: Label
var mundo_btn: Button
var diff_btn: Button
var auxiliar := ""        # auxiliar do jogador 1
var auxiliar2 := ""       # do jogador 2 (só no versus)
var jan_aux: Control      # segundo passo: escolher o auxiliar
var aux_btns := {}
var aux_ok: Button
var aux_info: Label
var aux_dono := 1
var mundos: Control       # janela com todos os mundos


func _ready() -> void:
	diff = Game.settings.difficulty
	var modo := String(args.get("mode", ""))
	pick = PICK_TITLES.has(modo)
	if pick:
		me = StoryDB.player_id()
	elif String(Game.progress.get("ultimo_lutador", "")) in CharDB.ESCOLHA:
		me = Game.progress.ultimo_lutador
	if me == opp:
		_no_mirror(true)
	_monta_cenario()
	var layer := CanvasLayer.new(); add_child(layer)
	root = Control.new(); UI.full_rect(root); layer.add_child(root)

	titulo = UI.image(preload("res://assets/telas/titulo.png")); root.add_child(titulo)
	var nome_modo := "TREINAMENTO" if modo == "training" else "LUTA RÁPIDA"
	if modo == "versus": nome_modo = "VERSUS: 2 JOGADORES"
	if pick: nome_modo = PICK_TITLES[modo]
	sub = UI.label("ESCOLHA DE PERSONAGENS / " + nome_modo, 24); sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(sub)

	paineis = VBoxContainer.new(); paineis.add_theme_constant_override("separation", 8)
	root.add_child(paineis)
	_painel("JOGADOR 1" if modo == "versus" else "SEU LUTADOR", me_btns, func(id): me = id; _no_mirror(true))
	if pick:
		info = UI.label("", 22); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.custom_minimum_size = Vector2(0, 118); info.clip_text = true
		paineis.add_child(info)
	else:
		_painel("JOGADOR 2" if modo == "versus" else "ADVERSÁRIO", opp_btns, func(id): opp = id; _no_mirror(false))
		_linha_mundo(modo)

	_placa("LUTADOR 1" if not pick else "SEU LUTADOR", 0.628 if not pick else 0.745)
	if not pick:
		_placa("LUTADOR 2", 0.872)
		vs = UI.image(preload("res://assets/telas/vs.png")); root.add_child(vs)

	go = UI.button("CONFIRMAR" if pick else ("INICIAR TREINO" if modo == "training" else "INICIAR LUTA"), 38, 0)
	var ouro := UI.tex_style(preload("res://assets/telas/iniciar.png"), 44)
	for st in ["normal", "hover", "focus"]:
		go.add_theme_stylebox_override(st, ouro if st != "focus" else StyleBoxEmpty.new())
	var aperta: StyleBoxTexture = ouro.duplicate(); aperta.modulate_color = Color(1, 0.82, 0.6)
	go.add_theme_stylebox_override("pressed", aperta)
	go.add_theme_constant_override("outline_size", 12)
	go.pressed.connect(_go)
	root.add_child(go)
	rodape = UI.label("Mundos: %d/%d  •  Vitórias: %d" % [StoryDB.vencidas(), StoryDB.WORLDS.size(), Game.progress.total_wins], 22)
	rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(rodape)
	UI.back_button(root, voltar)
	if not pick:
		_janela_mundos()
	root.resized.connect(_arruma)
	_arruma()
	_refresh_preview()
	_mark()


# ---------- montagem ----------

func _painel(titulo_p: String, mapa: Dictionary, ao_tocar: Callable) -> void:
	var p := PanelContainer.new()
	var sb := UI.tex_style(preload("res://assets/telas/painel.png"), 44)
	sb.content_margin_left = 16; sb.content_margin_right = 16; sb.content_margin_top = 8; sb.content_margin_bottom = 12
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paineis.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); p.add_child(v)
	v.add_child(UI.label(titulo_p, 23))
	var g := GridContainer.new(); g.columns = 6 if pick else 8
	g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	g.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(g)
	for id in CharDB.ESCOLHA:
		var b := _face_btn(id)
		b.pressed.connect(func(): ao_tocar.call(id); _refresh_preview(); _mark())
		g.add_child(b); mapa[id] = b


func _face_btn(id: String) -> Button:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS   # escolhe assim que o dedo encosta
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	b.tooltip_text = CharDB.get_char(id).name
	var path := "res://assets/img/portrait_%s.png" % id
	if ResourceLoader.exists(path):
		# o retrato cobre a largura e mostra a parte de cima, para não cortar a cabeça
		var tr := UI.image(load(path), TextureRect.STRETCH_SCALE)
		b.add_child(tr)
		b.resized.connect(func():
			var l := maxf(b.size.x, b.size.y) - 4.0
			tr.size = Vector2(l, l)
			tr.position = Vector2((b.size.x - l) * 0.5, 2.0 - maxf(0.0, l + 4.0 - b.size.y) * 0.2))
	else:
		b.text = CharDB.get_char(id).name.substr(0, 3)
	var borda := Panel.new(); UI.full_rect(borda); borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borda.name = "Borda"
	b.add_child(borda)
	b.pressed.connect(func(): Sfx.play("click"))
	return b


func _moldura(escolhido: bool) -> StyleBoxFlat:
	var sb := UI.box_style(Color.TRANSPARENT, Color(1, 0.86, 0.32) if escolhido else Color(0.72, 0.42, 0.14), 6, 5 if escolhido else 3)
	sb.draw_center = false
	sb.shadow_size = 0
	return sb


func _linha_mundo(modo: String) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8)
	h.custom_minimum_size.y = 52
	paineis.add_child(h)
	var seta := func(txt: String, passo: int):
		var b := UI.wood_button(txt, 26); b.custom_minimum_size = Vector2(58, 52)
		b.pressed.connect(func(): _muda_mundo(passo))
		h.add_child(b)
	seta.call("◀", -1)
	mundo_btn = UI.wood_button("", 22); mundo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mundo_btn.clip_text = true
	mundo_btn.pressed.connect(func(): mundos.visible = true)
	h.add_child(mundo_btn)
	seta.call("▶", 1)
	if modo not in ["training", "versus"]:
		diff_btn = UI.wood_button("", 22); diff_btn.custom_minimum_size.x = 172
		diff_btn.pressed.connect(func(): diff = (diff + 1) % Game.DIFF_NAMES.size(); _mark())
		h.add_child(diff_btn)


func _janela_mundos() -> void:
	mundos = Control.new(); UI.full_rect(mundos); mundos.visible = false
	root.add_child(mundos)
	var esc := ColorRect.new(); esc.color = Color(0, 0, 0, 0.65); UI.full_rect(esc); esc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mundos.add_child(esc)
	UI.tap_catcher(mundos, func(): mundos.visible = false)   # tocar fora fecha
	var c := CenterContainer.new(); UI.full_rect(c); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; mundos.add_child(c)
	var p := UI.panel(); c.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); p.add_child(v)
	var t := UI.label("ESCOLHA O MUNDO", 28, UI.ORANGE, true); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	# os 45 mundos cabem de uma vez na tela, sem rolar (pedido do Sanka, 26/12/2026): 5 colunas e o tamanho
	# dos botões calculado pelo tamanho da tela do aparelho
	var cols := MUNDOS_COLUNAS
	var linhas := ceili(float(ARENAS.size()) / cols)
	var tela := get_viewport().get_visible_rect().size
	var bw := floorf(minf(230.0, (tela.x - 80.0 - 6.0 * (cols - 1)) / cols))
	var bh := floorf(clampf((tela.y - 110.0 - 6.0 * (linhas - 1)) / linhas, 40.0, 64.0))
	var g := GridContainer.new(); g.columns = cols
	g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	for a in ARENAS:
		var b := UI.wood_button(a[1], 16); b.custom_minimum_size = Vector2(bw, bh)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.clip_text = true
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS   # escolhe assim que o dedo encosta
		b.pressed.connect(func(): mundos.visible = false; arena = a[0]; _rebuild_arena(); _mark())
		g.add_child(b); arena_btns[a[0]] = b


func _placa(etiqueta: String, x: float) -> void:
	var n := UI.image(preload("res://assets/telas/placa_nome.png"), TextureRect.STRETCH_SCALE)
	var nome := UI.label("", 32); nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.full_rect(nome); nome.offset_top = 6
	n.add_child(nome)
	var e := UI.label(etiqueta, 22, UI.CREAM, false, 6); e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sb := UI.box_style(Color(0.93, 0.5, 0.1), Color(1, 0.75, 0.35), 7, 2)
	sb.content_margin_top = 0; sb.content_margin_bottom = 0; sb.content_margin_left = 10; sb.content_margin_right = 10; sb.shadow_size = 2
	e.add_theme_stylebox_override("normal", sb)
	e.anchor_left = 0.5; e.anchor_right = 0.5; e.grow_horizontal = Control.GROW_DIRECTION_BOTH
	e.offset_top = -15; e.offset_bottom = 13
	n.add_child(e)
	root.add_child(n)
	placas.append({"no": n, "nome": nome, "x": x})


## posições medidas no desenho aprovado, em fração da tela
func _arruma() -> void:
	var t := root.size
	if t.x < 2.0:
		return
	var ky := t.y / 720.0
	var lw := t.x * 0.482 - 14.0
	titulo.size = Vector2(minf(t.x * 0.42, t.x - 2.0 * 250.0), 92); titulo.position = Vector2((t.x - titulo.size.x) * 0.5, 4)
	sub.size = Vector2(t.x, 30); sub.position = Vector2(0, 88)
	paineis.position = Vector2(14, 128); paineis.size = Vector2(lw, t.y - 128 - 12)
	var pw := maxf(t.x * (0.172 if not pick else 0.26), 244.0)
	for p in placas:
		p.no.size = Vector2(pw, 78); p.no.position = Vector2(t.x * p.x - pw * 0.5, 462 * ky)
		_cabe(p.nome, pw - 40.0)
	if vs:
		vs.size = Vector2(118, 118); vs.position = Vector2(t.x * 0.75 - 59, 440 * ky)
	go.size = Vector2(minf(t.x * 0.215, 360.0), 76); go.position = Vector2(t.x * 0.75 - go.size.x * 0.5, 596 * ky)
	if pick:
		go.position.x = t.x * placas[0].x - go.size.x * 0.5
	rodape.size = Vector2(t.x * 0.4, 30); rodape.position = Vector2(go.position.x + go.size.x * 0.5 - rodape.size.x * 0.5, t.y - 38)
	_posiciona_lutadores()


## diminui a letra só até o nome caber na placa
func _cabe(l: Label, larg: float) -> void:
	var s := 32
	while s > UI.MIN_LETRA and UI.BODY_FONT.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > larg:
		s -= 1
	l.add_theme_font_size_override("font_size", s)


# ---------- cenário e lutadores ----------

func _monta_cenario() -> void:
	show = Showcase.new(); add_child(show); move_child(show, 0)
	if arena == "sertao":
		show.setup_pintado(preload("res://assets/telas/escolha_fundo.jpg"))
	else:
		show.setup(arena)
	show.orbit = false
	show.cam.fov = FOV
	show.cam_target = Vector3(0, ALTURA_CAM, 0); show.cam_height = ALTURA_CAM; show.cam_dist = DIST


func _refresh_preview() -> void:
	show.clear_fighters()
	show.add_fighter(me, 0.0, 1, "idle")
	if not pick:
		show.add_fighter(opp, 0.0, -1, "idle")
	_posiciona_lutadores()


## cada lutador fica bem atrás da própria placa, em qualquer largura de tela
func _posiciona_lutadores() -> void:
	if show == null or root == null or root.size.y < 2.0:
		return
	var larg := 2.0 * DIST * tan(deg_to_rad(FOV) * 0.5) * root.size.x / root.size.y
	for i in mini(show.fighters.size(), placas.size()):
		show.fighters[i].pos.x = (placas[i].x - 0.5) * larg


func _rebuild_arena() -> void:
	show.queue_free()
	_monta_cenario()
	_refresh_preview()


func _muda_mundo(passo: int) -> void:
	var i := 0
	for k in ARENAS.size():
		if ARENAS[k][0] == arena: i = k
	arena = ARENAS[posmod(i + passo, ARENAS.size())][0]
	_rebuild_arena(); _mark()


# ---------- escolha ----------

func _no_mirror(changed_me: bool) -> void:
	# nunca o mesmo personagem dos dois lados
	if pick or me != opp:
		return
	var r: Array = CharDB.ESCOLHA
	if changed_me:
		opp = r[(r.find(opp) + 1) % r.size()]
	else:
		me = r[(r.find(me) + 1) % r.size()]


func _mark() -> void:
	for par in [[me_btns, me], [opp_btns, opp]]:
		for id in par[0]:
			var b: Button = par[0][id]
			var sim: bool = id == par[1]
			b.self_modulate = Color.WHITE
			b.modulate = Color.WHITE if sim else Color(0.82, 0.8, 0.78)
			b.get_node("Borda").add_theme_stylebox_override("panel", _moldura(sim))
	var dm: Dictionary = CharDB.get_char(me)
	placas[0].nome.text = dm.name
	if pick:
		info.text = "%s\n%s" % [dm.title, dm.style]
	else:
		placas[1].nome.text = CharDB.get_char(opp).name
		for a in ARENAS:
			arena_btns[a[0]].modulate = Color(1.25, 1.15, 0.8) if a[0] == arena else Color.WHITE
			if a[0] == arena: mundo_btn.text = "Mundo: " + a[1]
		if diff_btn: diff_btn.text = "IA: " + Game.DIFF_NAMES[diff]
	_arruma()


func voltar() -> void:
	if is_instance_valid(jan_aux):
		_fecha_auxiliar()
		if aux_dono == 2: _abre_auxiliar(1)
		return
	if mundos and mundos.visible:
		mundos.visible = false
		return
	Game.goto("menu")


## segundo passo: quem vai ser o seu auxiliar. Todos na tela, sem rolar; o último usado já vem marcado.
func _abre_auxiliar(dono: int) -> void:
	aux_dono = dono
	var lut := me if dono == 1 else opp
	var fora := [me, opp] if not pick else [me]
	var q := Apoio.resolve(lut, opp if dono == 1 and not pick else me, Apoio.escolhido(lut))
	if dono == 1: auxiliar = q
	else: auxiliar2 = q
	jan_aux = Control.new(); UI.full_rect(jan_aux); jan_aux.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(jan_aux)
	var esc := ColorRect.new(); esc.color = Color(0.03, 0.01, 0.05, 0.88); UI.full_rect(esc); esc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jan_aux.add_child(esc)
	var t := root.size
	var tit := UI.label(("JOGADOR %d: " % dono if String(args.get("mode", "")) == "versus" else "") + "ESCOLHA SEU AUXILIAR", 38, UI.ORANGE, true)
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.position = Vector2(0, 12); tit.size = Vector2(t.x, 50); jan_aux.add_child(tit)
	var ex := UI.label("Ele luta junto nos especiais, te dá meia barra quando você está perdendo e entra no fatality.", 20)
	ex.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ex.position = Vector2(0, 66); ex.size = Vector2(t.x, 28); jan_aux.add_child(ex)
	var lista := CharDB.ESCOLHA.filter(func(id): return not (id in fora))
	var g := GridContainer.new(); g.columns = 8
	g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8)
	var linhas := ceili(lista.size() / 8.0)
	var lado := floorf(minf((t.x - 120.0) / 8.0 - 8.0, (t.y - 106.0 - 110.0) / linhas - 8.0))
	aux_btns = {}
	for id in lista:
		var b := _face_btn(id); b.custom_minimum_size = Vector2(lado, lado)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func():
			if aux_dono == 1: auxiliar = id
			else: auxiliar2 = id
			_marca_auxiliar())
		g.add_child(b); aux_btns[id] = b
	jan_aux.add_child(g)
	g.position = Vector2((t.x - (lado + 8.0) * 8.0 + 8.0) * 0.5, 104)
	aux_info = UI.label("", 26); aux_info.position = Vector2(200, t.y - 84); aux_info.size = Vector2(t.x - 200 - 420, 60)
	aux_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; aux_info.clip_text = true
	jan_aux.add_child(aux_info)
	aux_ok = UI.button("CONFIRMAR DUPLA", 30, 360); aux_ok.position = Vector2(t.x - 392, t.y - 92)
	aux_ok.pressed.connect(_confirma_auxiliar); jan_aux.add_child(aux_ok)
	var bv := UI.wood_button("◀ Voltar", 24); bv.position = Vector2(24, t.y - 84); bv.custom_minimum_size = Vector2(150, 60)
	bv.pressed.connect(voltar); jan_aux.add_child(bv)
	_marca_auxiliar()


func _marca_auxiliar() -> void:
	var q := auxiliar if aux_dono == 1 else auxiliar2
	for id in aux_btns:
		var b: Button = aux_btns[id]
		b.modulate = Color.WHITE if id == q else Color(0.72, 0.7, 0.68)
		b.get_node("Borda").add_theme_stylebox_override("panel", _moldura(id == q))
	aux_info.text = "%s  +  %s" % [CharDB.get_char(me if aux_dono == 1 else opp).name, CharDB.get_char(q).name]


func _fecha_auxiliar() -> void:
	if is_instance_valid(jan_aux):
		root.remove_child(jan_aux); jan_aux.queue_free()
	jan_aux = null


func _confirma_auxiliar() -> void:
	Apoio.guarda(me if aux_dono == 1 else opp, auxiliar if aux_dono == 1 else auxiliar2)
	_fecha_auxiliar()
	if aux_dono == 1 and String(args.get("mode", "")) == "versus":
		_abre_auxiliar(2)
		return
	Game.match_cfg.partner = auxiliar
	if String(args.get("mode", "")) == "versus": Game.match_cfg.partner2 = auxiliar2
	else: Game.match_cfg.erase("partner2")
	_comeca()


func _go() -> void:
	if not is_instance_valid(jan_aux):
		_abre_auxiliar(1)


func _comeca() -> void:
	if pick:
		Game.progress.lutador_escolhido = me
		Game.save_data()
		match String(args.mode):
			"story": _start_story()
			"arcade": _start_arcade()
			"tournament": _start_tournament()
		return
	var c := Game.match_cfg
	c.mode = "training" if args.get("mode") == "training" else "quick"
	if args.get("mode") == "versus": c.mode = "versus"
	c.player = me; c.opponent = opp; c.arena = arena; c.difficulty = diff
	Game.progress.ultimo_lutador = me; Game.save_data()
	Game.goto("fight")


func _start_story() -> void:
	# modo história RPG: na primeira vez com cada lutador, abre o começo da história dele
	var vistos: Array = Game.progress.get("rpg_prologos", [])
	if not (me in vistos):
		vistos.append(me); Game.progress.rpg_prologos = vistos
		Game.save_data()
		Game.goto("cena", {"quadros": Roteiro.prologo(me), "theme": Roteiro.fundo_prologo(me), "me": me, "boss": StoryDB.oponente(0, me), "next": "story_map", "title": StoryDB.TITLE, "fim": "COMEÇAR ▶"})
	else:
		Game.goto("story_map")


func _start_arcade() -> void:
	var c := Game.match_cfg
	c.mode = "arcade"; c.player = me
	# sete lutas (com fase bônus depois da 4ª) e, no fim, o chefão: o Gato Negro (Fudjango transformado, uma vida só e mais forte)
	var lad := CharDB.ESCOLHA.duplicate(); lad.erase(me); lad.erase(auxiliar); lad.shuffle(); lad = lad.slice(0, 7); lad.append(CharDB.CHEFAO); c.ladder = lad
	c.arena_seed = randi() % Arena.WORLD.size()
	c.arcade_stage = 0; c.opponent = c.ladder[0]; c.arena = Arena.WORLD[c.arena_seed]
	c.difficulty = Game.settings.difficulty
	Game.goto("fight")


func _start_tournament() -> void:
	var c := Game.match_cfg
	var pool := CharDB.ESCOLHA.duplicate()
	pool.erase(me); pool.erase(auxiliar)   # o seu auxiliar não luta contra você
	pool.shuffle()
	c.mode = "tournament"; c.player = me
	# o Torneio é contra TODOS os lutadores (menos você e o seu auxiliar) até a final,
	# e, a cada 5 vitórias, um prêmio para a luta seguinte (fight.gd, TORNEIO_PREMIO_A_CADA)
	c.ladder = pool
	c.arcade_stage = 0; c.opponent = c.ladder[0]
	c.arena_seed = randi() % Arena.WORLD.size()
	c.arena = Arena.WORLD[c.arena_seed]
	c.difficulty = Game.settings.difficulty
	Game.goto("fight")
