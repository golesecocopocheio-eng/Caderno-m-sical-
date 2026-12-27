extends Node
## Escolha do adversário, da arena e da dificuldade (Jogar / Treinamento).

var args := {}
var show: Showcase
var opp := "gaston"
var me := Elenco.PADRAO   # o Fudjango é o chefão final: fica fora da escolha
var me_btns := {}
var arena := "ruinas"
var diff := 1
var opp_btns := {}
var arena_btns := {}
var diff_btns := []
var info: Label
var pick := false   # história, arcade e torneio: só escolhe o próprio lutador
const PICK_TITLES := {"story": "MODO HISTÓRIA", "arcade": "ARCADE", "tournament": "TORNEIO"}
const ARENAS := [["ruinas", "Ruínas de Pedra Musgosa"], ["cachoeira", "Cachoeira do Véu Negro"], ["ponte_cipo", "Ponte de Cipó do Abismo"], ["pantano", "Pântano dos Jacarés"], ["raizes", "Raízes da Árvore Gigante"], ["templo_mata", "Templo Engolido pela Mata"], ["praia_negra", "Praia das Pedras Negras"], ["pier_por_do_sol", "Píer dos Pescadores ao Pôr do Sol"], ["farol_ventania", "Farol na Ventania"], ["recife_mare", "Recife na Maré Baixa"], ["caverna_mar", "Caverna do Mar"], ["palafitas", "Vila de Palafitas"], ["trilha_neblina", "Trilha da Neblina"], ["mosteiro_nuvens", "Mosteiro nas Nuvens"], ["lago_congelado", "Lago Congelado"], ["geleira_azul", "Geleira Azul"], ["ponte_pedra", "Ponte de Pedra do Vale"], ["mina", "Mina Abandonada"], ["canion", "Cânion Vermelho"], ["dunas_entardecer", "Dunas ao Entardecer"], ["oasis", "Oásis das Palmeiras"], ["cidade_barro", "Cidade de Barro"], ["salinas", "Salinas Brancas"], ["navio_areia", "Navio Encalhado na Areia"], ["feira", "Feira do Mercado"], ["beco_neon", "Beco da Chuva Neon"], ["arena_terra", "Arena de Terra Batida"], ["estacao_trem", "Estação de Trem Velha"], ["telhados_luar", "Telhados ao Luar"], ["porto_carga", "Porto de Carga"], ["vulcao", "Vulcão Desperto"], ["floresta_queimada", "Floresta Queimada"], ["fortaleza", "Fortaleza em Ruínas"], ["campo_lava", "Campo de Lava"], ["ponte_abismo", "Ponte sobre o Abismo"], ["cume_tempestade", "Cume da Tempestade Final"], ["sertao", "Vila do Sertão"], ["praia", "Praia Tropical"], ["submarino", "Reino Submarino"], ["nuvens", "Ilha das Nuvens"], ["torre", "Torre da Raposa"], ["selva", "Selva Encantada"], ["noite", "Arraial de São João"], ["deserto", "Deserto dos Mandacarus"], ["palco", "Palco do Rock"]]


func _ready() -> void:
	diff = Game.settings.difficulty
	pick = PICK_TITLES.has(String(args.get("mode", "")))
	if pick:
		me = StoryDB.player_id()
	show = Showcase.new(); add_child(show)
	show.setup(arena)
	_refresh_preview()
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); layer.add_child(root)
	var p := UI.panel(Color(0.1, 0.05, 0.02, 0.85))
	p.anchor_left = 0.0; p.anchor_right = 0.0; p.anchor_bottom = 1.0
	p.offset_left = 16; p.offset_top = 16; p.offset_right = 600; p.offset_bottom = -16
	root.add_child(p)
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(sc)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	var mode_t := "TREINAMENTO" if args.get("mode") == "training" else "LUTA RÁPIDA"
	if args.get("mode") == "versus": mode_t = "VERSUS: 2 JOGADORES"
	if pick: mode_t = PICK_TITLES[args.mode]
	v.add_child(UI.label(mode_t, 40, UI.ORANGE, true))
	v.add_child(UI.label("Jogador 1 (lado esquerdo da tela)" if args.get("mode") == "versus" else ("Escolha o seu lutador" if pick else "Seu lutador"), 26))
	var gm := GridContainer.new(); gm.columns = 7; v.add_child(gm)
	for id in CharDB.ESCOLHA:
		var b := _face_btn(id)
		b.pressed.connect(func(): me = id; _no_mirror(true); _refresh_preview(); _mark())
		gm.add_child(b); me_btns[id] = b
	if pick:
		UI.back_button(root, voltar)
		_pick_tail(v)
		return
	v.add_child(UI.label("Jogador 2 (lado direito da tela)" if args.get("mode") == "versus" else "Adversário", 22))
	var g := GridContainer.new(); g.columns = 7; v.add_child(g)
	for id in CharDB.ESCOLHA:
		var b := _face_btn(id)
		b.pressed.connect(func(): opp = id; _no_mirror(false); _refresh_preview(); _mark())
		g.add_child(b); opp_btns[id] = b
	info = UI.label("", 17); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.custom_minimum_size = Vector2(540, 0)
	v.add_child(info)
	v.add_child(UI.label("Arena", 22))
	var g2 := GridContainer.new(); g2.columns = 2; v.add_child(g2)
	for a in ARENAS:
		var b := UI.button(a[1], 18, 265)
		b.custom_minimum_size.y = 44
		b.pressed.connect(func(): arena = a[0]; _rebuild_arena(); _mark())
		g2.add_child(b); arena_btns[a[0]] = b
	if args.get("mode") not in ["training", "versus"]:
		v.add_child(UI.label("Dificuldade da IA", 22))
		var h := HBoxContainer.new(); v.add_child(h)
		for i in 3:
			var b := UI.button(Game.DIFF_NAMES[i], 18, 170)
			b.custom_minimum_size.y = 44
			b.pressed.connect(func(): diff = i; _mark())
			h.add_child(b); diff_btns.append(b)
	UI.back_button(root, voltar)
	var go := UI.button("LUTAR!" if args.get("mode") != "training" else "TREINAR!", 30, 540, UI.RED)
	go.pressed.connect(_go)
	v.add_child(go)
	var back := UI.button("Voltar", 22, 540)
	back.pressed.connect(func(): Game.goto("menu"))
	v.add_child(back)
	_mark()


## final da tela no modo de escolha: info, confirmar e voltar
func _pick_tail(v: VBoxContainer) -> void:
	info = UI.label("", 17); info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.custom_minimum_size = Vector2(540, 0)
	v.add_child(info)
	var go := UI.button("CONFIRMAR", 30, 540, UI.RED)
	go.pressed.connect(_go)
	v.add_child(go)
	var back := UI.button("Voltar", 22, 540)
	back.pressed.connect(func(): Game.goto("menu"))
	v.add_child(back)
	_mark()


func voltar() -> void:
	Game.goto("menu")


func _face_btn(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(72, 72)
	var path := "res://assets/img/portrait_%s.png" % id
	if ResourceLoader.exists(path):
		var tr := TextureRect.new()
		tr.texture = load(path)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 3; tr.offset_top = 3; tr.offset_right = -3; tr.offset_bottom = -3
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tr)
	else:
		b.text = CharDB.get_char(id).name.substr(0, 3)
	b.tooltip_text = CharDB.get_char(id).name
	b.add_theme_stylebox_override("normal", UI.box_style(Color(0.15, 0.08, 0.03), UI.ORANGE, 10, 2))
	b.add_theme_stylebox_override("hover", UI.box_style(Color(0.3, 0.15, 0.05), Color(1, 0.85, 0.3), 10, 3))
	b.add_theme_stylebox_override("pressed", UI.box_style(Color(0.4, 0.2, 0.05), Color(1, 0.95, 0.5), 10, 3))
	b.pressed.connect(func(): Sfx.play("click"))
	return b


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
	for id in me_btns:
		me_btns[id].modulate = Color(1, 1, 1) if id == me else Color(0.7, 0.7, 0.7)
	for id in opp_btns:
		opp_btns[id].modulate = Color(1, 1, 1) if id == opp else Color(0.7, 0.7, 0.7)
	for id in arena_btns:
		arena_btns[id].modulate = Color(1, 1, 1) if id == arena else Color(0.6, 0.6, 0.6)
	for i in diff_btns.size():
		diff_btns[i].modulate = Color(1, 1, 1) if i == diff else Color(0.6, 0.6, 0.6)
	var dm: Dictionary = CharDB.get_char(me)
	if pick:
		info.text = "%s, %s\n%s" % [dm.name, dm.title, dm.style]
		return
	var d: Dictionary = CharDB.get_char(opp)
	info.text = "%s  x  %s\n%s: %s" % [dm.name, d.name, d.name, d.style]


func _refresh_preview() -> void:
	show.clear_fighters()
	if pick:
		show.add_fighter(me, 1.2, -1, "victory")
		show.cam_target = Vector3(1.2, 1.2, 0); show.cam_dist = 4.2; show.cam_height = 1.6; show.cam_offset_x = -1.4
		return
	show.add_fighter(me, 0.2, 1, "victory")
	show.add_fighter(opp, 2.2, -1, "victory")
	show.cam_target = Vector3(1.2, 1.2, 0); show.cam_dist = 5.0; show.cam_height = 1.7; show.cam_offset_x = -1.6


func _rebuild_arena() -> void:
	show.queue_free()
	show = Showcase.new(); add_child(show); move_child(show, 0)
	show.setup(arena)
	_refresh_preview()


func _go() -> void:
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
	Game.goto("fight")


func _start_story() -> void:
	if int(Game.progress.story_chapter_cleared) == 0 and not Game.progress.get("story_intro_seen", false):
		Game.progress.story_intro_seen = true
		Game.save_data()
		Game.goto("cena", {"quadros": Roteiro.CENAS.intro, "theme": "cidade_barro", "me": me, "boss": "raposa", "next": "story_map", "title": StoryDB.TITLE, "fim": "COMEÇAR ▶"})
	else:
		Game.goto("story_map")


func _start_arcade() -> void:
	var c := Game.match_cfg
	c.mode = "arcade"; c.player = me
	# sete lutas (com fase bônus depois da 4ª) e, no fim, o chefão: o Gato Negro (Fudjango transformado, com sete vidas)
	var lad := CharDB.ESCOLHA.duplicate(); lad.erase(me); lad.shuffle(); lad = lad.slice(0, 7); lad.append(CharDB.CHEFAO); c.ladder = lad
	c.arena_seed = randi() % Arena.WORLD.size()
	c.arcade_stage = 0; c.opponent = c.ladder[0]; c.arena = Arena.WORLD[c.arena_seed]
	c.difficulty = Game.settings.difficulty
	Game.goto("fight")


func _start_tournament() -> void:
	var c := Game.match_cfg
	var pool := CharDB.ESCOLHA.duplicate()
	pool.erase(me)
	pool.shuffle()
	c.mode = "tournament"; c.player = me
	c.ladder = pool.slice(0, 3)
	c.arcade_stage = 0; c.opponent = c.ladder[0]
	c.arena_seed = randi() % Arena.WORLD.size()
	c.arena = Arena.WORLD[c.arena_seed]
	c.difficulty = Game.settings.difficulty
	Game.goto("fight")
