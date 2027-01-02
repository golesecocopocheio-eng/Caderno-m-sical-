extends Node3D
## Tela de luta: rounds, tempo, câmera, efeitos, HUD, pausa e resultado.

const ROUND_TIME := 60.0
const WINS_NEEDED := 2

var chefe_gato := false
var chefe_kelvin := false
var gole_cd := 4.0        # tempo até o Kelvin chefão poder tomar outro gole
var bonus := false        # fase bônus (história e arcade, a cada 4 lutas): Festa da Banda (festa.gd) e Chuva de Cocos (cocos.gd), alternando
## Torneio: a cada 5 vitórias o jogador escolhe um prêmio para a luta seguinte (pedido do Sanka, 28/12/2026)
const TORNEIO_PREMIO_A_CADA := 5
const PREMIO_VIDA := 0.75     # vida extra: leva 25% menos dano (aguenta 1/3 a mais)
const PREMIO_FORCA := 1.25    # golpes 25% mais fortes
const PREMIOS := {"vida": "Vida extra", "poder": "Barra de poder cheia", "forca": "Golpes mais fortes"}
var premio := ""              # prêmio desta luta ("" = nenhum)
var festa: Festa          # 28/12/2026: a festa entrou no lugar do carro; o carro continua com "bonus_tipo": "carro"
var cocos: Cocos          # 28/12/2026: Chuva de Cocos na praia, um bônus sim, outro não ("bonus_tipo": "cocos")
var vidas_lbl: Label
var arena_music := ""
var musica_super_t := 0.0
var musica_super := ""
var cfg := {}
var arena: Arena
var p1: Fighter
var p2: Fighter
var ai: AIBrain
var cam: Camera3D
var touch: TouchControls
var touch2: TouchControls
var versus := false
# ---- jogo em rede (Wi-Fi): quem cria a sala calcula a luta; o outro só mostra
var online := false
var net_host := false
var net_guest := false
var me_idx := 0
var g_inp: Fighter.FInput
var g_counts := [0, 0, 0, 0, 0, 0, 0, 0, 0]   # jump, punch, punch_h, kick, kick_h, special, super, block_pressed, transform
var h_seen := [0, 0, 0, 0, 0, 0, 0, 0, 0]
var h_press := [false, false, false, false, false, false, false, false, false]
var h_held := [0, false, false, false, false]   # x, baixo, cima, defesa, TRF segurado
var g_poder := ""; var g_poder_n := 0   # botão de poder tocado por quem entrou na sala (vai com contador)
var h_poder := ""; var h_poder_n := 0
var next_proj_id := 0
var net_wait := 0.0
var autotest := false
var states_recv := 0
var hud: Control
var layer: CanvasLayer
var announcer: Label
var sub_announcer: Label
var combo_label: Label
var special_label: Label
var fps_label: Label
var darken: ColorRect
var pause_panel: Control
var result_panel: Control
var train_panel: Control

var phase := "intro"
var phase_t := 0.0
var round_n := 1
var wins := [0, 0]
var timer := ROUND_TIME
var projectiles: Array = []
var effects: Array = []
var hitstop := 0.0
var slow := 1.0
var slow_t := 0.0
var presented := false
var cam_punch := 0.0
var card: Control
var card_for := 0
var shake := 0.0
var paused := false
var rede_lbl: Label      # resultado do jogo em rede: aviso da revanche
var rede_btn: Button
var training := false
var stats := {"specials_hit": 0, "fight_time": 0.0, "rounds_lost": 0, "won": false}
var last_jump_stick := false
var hp_trail := [1000.0, 1000.0]
var cam_pos := Vector3(0, 2, 7)
var cam_look := Vector3(0, 1.1, 0)
var combo_show_t := 0.0
var sim_mode := false    # usado em testes automáticos (IA x IA)
var sim_dt := 1.0 / 30.0
var step_flip := false  # alterna quem age primeiro em cada quadro (golpes trocados no mesmo instante não favorecem um lado)
var p1_ai: AIBrain
var flash_rect: ColorRect
var vignette: TextureRect
var show_boxes := false


func _ready() -> void:
	cfg = Game.match_cfg.duplicate()
	training = cfg.mode == "training"
	versus = cfg.mode == "versus"
	online = cfg.mode == "online" and Net.role != ""
	net_host = online and Net.role == "host"
	net_guest = online and Net.role == "guest"
	me_idx = 1 if net_guest else 0
	if online:
		autotest = cfg.get("autotest", false) or "--lobbyhost" in OS.get_cmdline_user_args() or Array(OS.get_cmdline_user_args()).any(func(x): return String(x).begins_with("--lobbyjoin="))
		if autotest:
			presented = true
		Net.fight = self
		if net_guest:
			Net.start_match.connect(_on_revanche)
		g_inp = Fighter.FInput.new()
		Net.peer_left.connect(_on_peer_left)
	arena = Arena.new()
	add_child(arena)
	arena.build(Game.settings.shadows, cfg.get("arena", "sertao"), cfg.get("weather", "auto"))
	p1 = Fighter.new(); add_child(p1); p1.setup(cfg.player)
	p2 = Fighter.new(); add_child(p2); p2.setup(cfg.opponent)
	p1.opponent = p2; p2.opponent = p1
	p2.is_cpu = true
	_monta_duplas()
	premio = String(cfg.get("premio", "")) if String(cfg.get("mode", "")) == "tournament" else ""
	if premio == "vida": p1.premio_vida = PREMIO_VIDA
	if premio == "forca": p1.premio_forca = PREMIO_FORCA
	# chefão final do Arcade: o Fudjango (sempre na forma Gato Negro), uma vida só e mais forte (Fighter.chefe)
	chefe_gato = String(cfg.get("mode", "")) == "arcade" and String(cfg.opponent) == "fujango" \
		and cfg.has("ladder") and int(cfg.get("arcade_stage", 0)) == (cfg.ladder as Array).size() - 1
	# chefão final do Torneio Mundial (modo história): o mesmo Fudjango
	if String(cfg.get("mode", "")) == "story" and String(cfg.opponent) == CharDB.CHEFAO:
		chefe_gato = true
	# penúltimo chefão da história: o Kelvin recupera o poder a cada gole da garrafa
	chefe_kelvin = String(cfg.get("mode", "")) == "story" and String(cfg.opponent) == "kelvin" \
		and int(cfg.get("world", -1)) == StoryDB.PENULTIMO
	if chefe_gato:
		p2.sem_apoio = true
		p2.chefe = true   # 27/12/2026: sem as 7 recargas, pedido do Sanka para dar para vencer
		p2.data = p2.data.duplicate(); p2.data.name = "FUDJANGO"
	p2.training_dummy = training
	for f in [p1, p2]:
		f.struck.connect(_on_struck)
		f.special_started.connect(_on_special)
		f.super_hit.connect(_on_super_hit)
		f.spawn_projectile.connect(_on_projectile)
		f.power_event.connect(_on_power)
	# modo história RPG: cada fase tem a sua esperteza (nível 1 a 36 vira 0.0 a 2.0); força e vida iguais
	var nivel := float(cfg.get("difficulty", 1))
	if String(cfg.get("mode", "")) == "story" and cfg.has("nivel_ia"): nivel = float(cfg.nivel_ia)
	ai = AIBrain.new(p2, nivel)
	if training:
		ai.mode = "idle"
	bonus = String(cfg.get("mode", "")) == "bonus"
	if bonus:
		var bt := String(cfg.get("bonus_tipo", "festa"))
		if bt == "carro":
			_bonus_setup()
		elif bt == "cocos":
			cocos = Cocos.new(self)
		else:
			festa = Festa.new(self)
	if cfg.get("sim", false):
		sim_mode = true
		p1_ai = AIBrain.new(p1, 2)
	if autotest and net_host:
		p1_ai = AIBrain.new(p1, 1)
	if cfg.get("autoplay", false):   # testes: computador x computador com tudo ligado (fatality, vozes)
		p1_ai = AIBrain.new(p1, 2)
	if festa:
		festa.auto = sim_mode or cfg.get("autoplay", false)
	if cocos:
		cocos.auto = sim_mode or cfg.get("autoplay", false)
	cam = Camera3D.new()
	cam.fov = 44
	add_child(cam)
	cam.current = true
	_build_hud()
	if festa:
		festa.monta()
	if cocos:
		cocos.monta()
	if "--boxes" in OS.get_cmdline_user_args():
		show_boxes = true
	_start_round()
	# cada país tem a sua música; os outros cenários usam a música de luta
	var ar := String(cfg.get("arena", ""))
	var mus := "music_" + String(Arena.THEMES.get(ar, {}).get("music", ar))
	arena_music = mus if Sfx.streams.has(mus) else "music_fight"
	Sfx.music(arena_music)
	# sem engasgo na 1ª pancada: vozes dos dois já carregadas e efeitos de impacto já preparados na placa de vídeo
	if not sim_mode:
		Sfx.precarrega_vozes(p1.char_id); Sfx.precarrega_vozes(p2.char_id)
		_aquecer_efeitos()


## Aquecimento (tarefa do engasgo, 2026-12-26): na 1ª vez que um efeito aparece, a placa de vídeo prepara o
## desenho dele e a luta trava (0,6 a 2,6 s no PC de teste). Aqui cada efeito de pancada dos dois lutadores,
## o rastro do golpe e o poder que eles atiram aparecem num só quadro, minúsculos, no 1º quadro da luta, que
## ainda está coberto pela tela preta da troca de tela. No quadro seguinte tudo some. Nada muda na luta.
func _aquecer_efeitos() -> void:
	var antes := get_child_count()
	# duas vezes: longe de luz e dentro da luz que o poder acende (a placa prepara um desenho para cada caso)
	var alvos := [Vector3(-1.5, 1.2, 0.3), Vector3(1.5, 1.2, 0.3)]
	var fxs := ["ring", "star", "wind", "rock"]
	for f in [p1, p2]:
		_fx_do_kit(ClanSuperPowerSystem.kit(f.char_id), fxs)
	var sw := FighterModel._get_swoosh_tex()
	var nos: Array = []
	for alvo in alvos:
		var i0 := get_child_count()
		_spark(alvo, Color(1, 0.85, 0.3), 1.0)
		_spark(alvo, Color(0.5, 0.8, 1.0), 0.7)
		for f in [p1, p2]:
			if f.char_id in Fighter.CLAW_USERS:
				_claw_marks(alvo, 1, 1, false)
		for fx in fxs:
			_power_burst(alvo, ClanSuperPowerSystem.color(p1.char_id), fx, 0.8, 1)
		# rastro do golpe (sai em todo soco e chute): o mesmo tipo de material do _spawn_swoosh do fighter_model
		var rastro := MeshInstance3D.new(); rastro.mesh = QuadMesh.new()
		var rm := StandardMaterial3D.new()
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rm.albedo_texture = sw; rm.cull_mode = BaseMaterial3D.CULL_DISABLED
		rastro.material_override = rm; add_child(rastro)
		for f in [p1, p2]:
			var pw := Powers.get_for(f.char_id)   # o poder que o lutador atira
			add_child(Powers.build(String(pw.shape), pw.color, 1))
		for i in range(i0, get_child_count()):
			var n := get_child(i)
			nos.append(n)
			if n is Node3D:
				(n as Node3D).global_position = alvo
				(n as Node3D).scale = Vector3.ONE * 0.01
			_particulas_presas(n)
	# luz do poder, bem fraquinha (não se vê), só no 2º grupo; o chão e o cenário perto dela também se preparam
	var luz := OmniLight3D.new(); luz.light_energy = 0.001; luz.omni_range = 2.6; luz.position = alvos[1]
	add_child(luz); nos.append(luz)
	effects = effects.filter(func(e): return not nos.has(e.node))   # não crescem como efeito de verdade
	# o material novo só fica pronto no quadro seguinte: ficam 3 quadros (ainda debaixo da tela preta) e somem
	for i in 3:
		await RenderingServer.frame_post_draw
	for n in nos:
		if is_instance_valid(n):
			n.queue_free()


## faíscas do aquecimento andam junto com o efeito minúsculo (sem isso voariam do tamanho normal pela tela)
func _particulas_presas(n: Node) -> void:
	if n is CPUParticles3D:
		(n as CPUParticles3D).local_coords = true
	for ch in n.get_children():
		_particulas_presas(ch)


## todos os efeitos ("fx") que os golpes e poderes de um lutador usam
func _fx_do_kit(v, lista: Array) -> void:
	if v is Dictionary:
		for k in v:
			if k == "fx" and v[k] is String and String(v[k]) != "" and not lista.has(v[k]):
				lista.append(String(v[k]))
			else:
				_fx_do_kit(v[k], lista)
	elif v is Array:
		for x in v:
			_fx_do_kit(x, lista)


# ================================================================ HUD
func _build_hud() -> void:
	layer = CanvasLayer.new(); add_child(layer)
	hud = HudDraw.new(); hud.fight = self
	UI.full_rect(hud); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	vignette = TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.05, 1.05)
	var gr := Gradient.new()
	gr.set_color(0, Color(0, 0, 0, 0)); gr.set_color(1, Color(0.05, 0.01, 0.0, 0.55))
	gr.add_point(0.6, Color(0, 0, 0, 0.0))
	gt.gradient = gr; gt.width = 256; gt.height = 256
	vignette.texture = gt
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	UI.full_rect(vignette); vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(vignette)
	layer.move_child(vignette, 0)
	flash_rect = ColorRect.new(); flash_rect.color = Color(1, 0.97, 0.9, 0.0)
	UI.full_rect(flash_rect); flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	darken = ColorRect.new(); darken.color = Color(0.1, 0.02, 0.0, 0.0)
	UI.full_rect(darken); darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(darken)
	emo_tela = EmocaoFX.new(); UI.full_rect(emo_tela); layer.add_child(emo_tela); layer.move_child(emo_tela, 0)   # só o cenário e os lutadores: barras e letreiros ficam normais
	layer.add_child(flash_rect)
	touch = TouchControls.new()
	if versus:
		touch.side = 0
		touch2 = TouchControls.new(); touch2.side = 1
		layer.add_child(touch2)
	layer.add_child(touch)
	touch.pause_pressed.connect(_toggle_pause)
	# no computador (sem tela de toque) os botões da tela somem: joga no teclado ou no controle
	if not DisplayServer.is_touchscreen_available():
		touch.modulate.a = 0.0
		if touch2: touch2.modulate.a = 0.0
	if sim_mode:
		touch.visible = false
	if chefe_gato:
		vidas_lbl = UI.label("", 34, Color(0.6, 1.0, 0.55), true, 8)
		vidas_lbl.anchor_left = 1.0; vidas_lbl.anchor_right = 1.0
		vidas_lbl.offset_left = -520; vidas_lbl.offset_right = -40; vidas_lbl.offset_top = 128; vidas_lbl.offset_bottom = 176
		vidas_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vidas_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(vidas_lbl)
	announcer = UI.label("", 96, UI.ORANGE, true, 16)
	announcer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	announcer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.full_rect(announcer); announcer.offset_bottom = -120
	announcer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(announcer)
	sub_announcer = UI.label("", 34, UI.CREAM, false, 8)
	sub_announcer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.full_rect(sub_announcer); sub_announcer.offset_top = 330
	sub_announcer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(sub_announcer)
	combo_label = UI.label("", 44, Color(1, 0.85, 0.2), true, 10)
	combo_label.position = Vector2(40, 200)
	layer.add_child(combo_label)
	special_label = UI.label("", 52, Color(1, 0.5, 0.1), true, 12)
	special_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.full_rect(special_label); special_label.offset_top = 150; special_label.offset_bottom = -400
	special_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(special_label)
	fps_label = UI.label("", 18)
	fps_label.position = Vector2(10, 690)
	fps_label.visible = Game.settings.show_fps
	layer.add_child(fps_label)
	if training:
		_build_training_panel()


## onde fica o letreiro grande (altura do meio dele na tela): no fatality ele não tapa o rosto de ninguém (5.10.70)
func _letreiro_em(y: float) -> void:
	var h := get_viewport().get_visible_rect().size.y
	announcer.offset_top = 2.0 * y - h if y > h * 0.5 else 0.0
	announcer.offset_bottom = 0.0 if y > h * 0.5 else 2.0 * y - h
	sub_announcer.offset_top = y + 30.0


func _announce(text: String, sub := "", col := UI.ORANGE, y := -1.0) -> void:
	_letreiro_em(y if y > 0.0 else (get_viewport().get_visible_rect().size.y - 120.0) * 0.5)
	announcer.text = text
	announcer.add_theme_color_override("font_color", col)
	sub_announcer.text = sub
	announcer.pivot_offset = get_viewport().get_visible_rect().size * 0.5
	announcer.scale = Vector2(1.6, 1.6)
	announcer.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(announcer, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _build_training_panel() -> void:
	train_panel = UI.panel(Color(0.1, 0.05, 0.02, 0.75))
	train_panel.position = Vector2(16, 175)
	var fora := VBoxContainer.new(); fora.add_theme_constant_override("separation", 8)
	train_panel.add_child(fora)
	fora.add_child(UI.label("TREINAMENTO", 24, UI.ORANGE, true))
	var botoes := HBoxContainer.new(); botoes.add_theme_constant_override("separation", 10)
	fora.add_child(botoes)
	# a lista rola com o dedo; os botões ficam em cima, sempre à vista
	var rola := ScrollContainer.new()
	rola.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fora.add_child(rola)
	var v := VBoxContainer.new()
	rola.add_child(v)
	var data := CharDB.get_char(cfg.player)
	v.add_child(UI.label("A soco  •  B soco forte  •  X chute  •  Y chute forte", 17))
	v.add_child(UI.label("Combos: A-A-X  •  A-B-Y  •  A-X-X  •  ↓X-A  •  no ar: A-X", 17))
	v.add_child(UI.label("↓ + A/B: uppercut  •  ↓ + X/Y: chute baixo  •  ↑ ↖ ↗: pular", 17))
	v.add_child(UI.label("Especiais: ↓↘→ SP  •  ↓↙← SP  •  →→ SP  •  ↓ SP  •  ULT com a barra cheia", 17))
	v.add_child(UI.label("Correr: toque duas vezes para frente", 17))
	for mv in ClanSuperPowerSystem.move_list(cfg.player):
		v.add_child(UI.label("%s: %s" % [mv[0], mv[1]], 17))
	v.add_child(UI.label("Contra-ataque: DEFESA no momento do golpe", 17))
	v.add_child(UI.label("Esquiva: DEFESA e direção juntas", 17))
	var b := UI.button("Boneco: PARADO", 20, 250)
	b.pressed.connect(func():
		var modes := ["idle", "block", "attack", "fight"]
		var names := ["PARADO", "DEFENDE", "ATACA", "LUTA"]
		var i := (modes.find(ai.mode) + 1) % modes.size()
		ai.mode = modes[i]
		b.text = "Boneco: " + names[i])
	botoes.add_child(b)
	layer.add_child(train_panel)
	var bx := UI.button("Caixas de golpe: OFF", 18, 250)
	bx.pressed.connect(func():
		show_boxes = not show_boxes
		bx.text = "Caixas de golpe: " + ("ON" if show_boxes else "OFF"))
	botoes.add_child(bx)
	rola.custom_minimum_size = Vector2(v.get_combined_minimum_size().x + 16.0, minf(v.get_combined_minimum_size().y, 360.0))
	# começa fechado: aberto, o painel cobre o lutador e o direcional
	train_panel.visible = false
	var hide := UI.button("Ver golpes", 18, 200)
	hide.position = Vector2(16, 125)
	hide.pressed.connect(func():
		train_panel.visible = not train_panel.visible
		hide.text = "Ocultar golpes" if train_panel.visible else "Ver golpes"
		_tapa_toques())
	layer.add_child(hide)


## onde o toque não chega no lutador: a tela toda na pausa, ou o painel do treino aberto
func _tapa_toques() -> void:
	await get_tree().process_frame   # espera o painel ter o tamanho certo
	var area := Rect2()
	if paused:
		area = Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	elif train_panel and train_panel.visible:
		area = train_panel.get_rect()
	for tc in [touch, touch2]:
		if tc: tc.tapado = area


# ================================================================ rounds
func _start_round() -> void:
	for d in juntos.keys(): _junto_sai(d)
	for f in [p1, p2]: f_socorro_cura.erase(f)
	p1.reset_round(-2.6)
	p2.reset_round(2.6)
	if chefe_gato:
		p2.forma_de_chefe()   # o Gato Negro luta sempre transformado
	if round_n == 1:
		p1.energy = 0; p2.energy = 0
		if not sim_mode and not bonus: _parceiros_carrega()
	if training:
		p1.energy = 100
	if premio == "poder":
		p1.energy = 100   # prêmio do Torneio: barra de poder cheia em cada round
	if bonus and not festa and not cocos:
		p2.reset_round(BONUS_CAR_X); bonus_last_hp = p2.hp
	for pr in projectiles:
		pr.node.queue_free()
	projectiles.clear()
	timer = ROUND_TIME
	hp_trail = [1000.0, 1000.0]
	phase = "intro"; phase_t = 0.0
	slow = 1.0
	if round_n == 1 and not training and not sim_mode and not presented:
		presented = true
		phase = "present"
		p1.set_state("victory"); p2.set_state("victory")
	if training:
		phase = "fight"
		p1.set_state("idle"); p2.set_state("idle")
		_announce("TREINO", "Teste seus golpes à vontade")
		get_tree().create_timer(1.5).timeout.connect(func(): if announcer.text == "TREINO": announcer.text = ""; sub_announcer.text = "")
		return
	if bonus:
		phase = "bonus_intro"; phase_t = 0.0; timer = BONUS_TIME
		p1.set_state("intro")
	Sfx.play("bell")


## Relógio fixo da luta: a simulação anda sempre em passos iguais de 1/60 s, em qualquer aparelho.
## Celular lento (30 quadros por segundo) faz 2 passos por quadro; celular rápido faz 1. Assim os golpes,
## as janelas de combo e as caixas de acerto são iguais no Android, no Windows e na Web.
const PASSO := 1.0 / 60.0
const MAX_PASSOS := 4        # aparelho travando: no máximo 4 passos por quadro (não acelera a luta sem fim)
var relogio := 0.0           # tempo real guardado que ainda não virou passo
var ultimo_passo := true     # último passo do quadro (só ele envia o estado pela rede)


func _process(delta: float) -> void:
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	if paused:
		return
	if sim_mode:
		# lutas automáticas: mesma velocidade de antes (sim_dt por quadro), mas em passos de 1/60 s
		relogio = 0.0
		_passos(maxi(int(round(sim_dt / PASSO)), 1))
		return
	# quadro de 60 Hz com tremida pequena (o celular não entrega exatamente 16,7 ms): conta como um passo
	# exato, para a tela não alternar entre 0 e 2 passos
	var d := PASSO if absf(delta - PASSO) < PASSO * 0.25 else delta
	relogio += minf(d, MAX_PASSOS * PASSO)
	# 10% de folga: um quadro de 60 Hz que chega uns microssegundos antes ainda conta como um passo
	var n := mini(int((relogio + PASSO * 0.1) / PASSO), MAX_PASSOS)
	relogio = clampf(relogio - n * PASSO, -PASSO * 0.25, PASSO)
	_passos(n)


func _passos(n: int) -> void:
	for k in n:
		ultimo_passo = k == n - 1
		_tick(PASSO)
	ultimo_passo = true


func _tick(dt: float) -> void:
	if net_guest:
		_guest_tick(dt)
		return
	phase_t += dt
	_read_player()
	if festa:
		festa.le_toques()   # os toques do ritmo valem antes de a luta apagar os botões
	if cocos:
		cocos.controla()    # nos testes o computador corre atrás dos cocos
	if phase == "fatal_wait" and fatal_w >= 0:
		var fw: Fighter = p1 if fatal_w == 0 else p2
		if fw.inp.special or fw.inp.super_ or fw.inp.transform:
			_do_fatality()
	if net_host:
		_apply_remote(p2)
	if "--demo_sp" in OS.get_cmdline_user_args() and phase == "fight" and phase_t > 0.4 and phase_t < 0.45:
		p1.inp.special = true; p1.energy = 100   # demonstração: especial no início da luta
	if phase == "fight" and not (p1.cinematic or p2.cinematic):
		if not versus and not online:
			ai.update(dt, projectiles)
		if p1_ai:
			p1_ai.update(dt, projectiles)
	else:
		if not (versus or online) or phase != "fight":
			p2.inp.clear_presses(); p2.inp.x = 0; p2.inp.block = false
		if phase != "fight":
			p1.inp.clear_presses(); p1.inp.x = 0
	touch.begin_frame()
	if touch2: touch2.begin_frame()
	if slow_t > 0:
		slow_t -= dt
		if slow_t <= 0:
			slow = 1.0
	var sdt := dt * slow
	if hitstop > 0:
		hitstop -= dt
		sdt = 0.0
		# na pausa de impacto o toque fica guardado para o próximo golpe do combo
		p1.feed_input(); p2.feed_input()
	if sdt > 0:
		step_flip = not step_flip
		if step_flip:
			p1.step(sdt); p2.step(sdt)
		else:
			p2.step(sdt); p1.step(sdt)
		_separate()
		_update_projectiles(sdt)
	if festa:
		festa.tick(dt)
	elif cocos:
		cocos.tick(dt)
	elif bonus:
		_bonus_pin(dt)
	_socorro_tick(sdt)
	_update_status_fx(dt)
	_poeira_quedas()
	_update_effects(dt)
	if festa:
		festa.logica(dt)
	elif cocos:
		cocos.logica(dt)
	elif bonus:
		_bonus_logic(dt)
	else:
		_phase_logic(dt)
	_baile_tick(dt)
	_emocao_super(dt)
	_fatal_dupla_tick(dt)
	_update_camera(dt)
	_update_hud(dt)
	if net_host and ultimo_passo:
		Net.send_state([phase, phase_t, timer, round_n, wins, slow, p1.net_pack(), p2.net_pack(), announcer.text, sub_announcer.text, card_for])


# ================================================================ rede (Wi-Fi)
func _read_input_into(i: Fighter.FInput, tc: TouchControls, energy: float) -> void:
	i.clear_presses()
	# 8 direções (TouchControls.read_dir): andar com preferência; pular e agachar só com empurrão claro para cima/baixo
	var dd := tc.read_dir()
	var up: bool = dd.up
	i.x = int(dd.x); i.down = dd.down
	i.up = up
	i.jump = (up and not tc.last_jump_stick) or tc.was_pressed("jump")
	tc.last_jump_stick = up
	i.punch = tc.was_pressed("a"); i.punch_h = tc.was_pressed("b")
	i.kick = tc.was_pressed("x"); i.kick_h = tc.was_pressed("y")
	i.block = tc.is_held("def"); i.block_pressed = tc.was_pressed("def")
	i.special = tc.was_pressed("sp"); i.super_ = tc.was_pressed("ult")
	_le_poder(i, tc)
	i.transform = tc.was_pressed("tr")
	i.charge = tc.is_held("tr")
	tc.furia_ready = energy >= Fighter.MAX_EN
	tc.tr_ready = energy >= ClanSuperPowerSystem.TR_COST


func net_input(arr: Array) -> void:
	# chega do celular do amigo: direção/defesa seguradas + contadores de botões
	if arr.size() < 13: return
	h_held = [int(arr[0]), bool(arr[1]), bool(arr[2]), bool(arr[3]), bool(arr[13]) if arr.size() > 13 else false]
	if arr.size() > 15 and int(arr[15]) > h_poder_n: h_poder_n = int(arr[15]); h_poder = String(arr[14])
	for k in 9:
		var c := int(arr[4 + k])
		if c > h_seen[k]:
			h_press[k] = true
		h_seen[k] = c


func _apply_remote(f: Fighter) -> void:
	var i := f.inp
	i.clear_presses()
	i.x = h_held[0]; i.down = h_held[1]; i.up = h_held[2]; i.block = h_held[3]
	if f.mix_t > 0.0:
		i.x = -i.x   # Mixagem Corporal: esquerda e direita trocadas também no outro celular
	i.jump = h_press[0]; i.punch = h_press[1]; i.punch_h = h_press[2]; i.kick = h_press[3]
	i.kick_h = h_press[4]; i.special = h_press[5]; i.super_ = h_press[6]; i.block_pressed = h_press[7]
	i.transform = h_press[8]
	if h_poder != "": i.poder = h_poder; i.special = true; h_poder = ""
	i.charge = h_held[4] if h_held.size() > 4 else false
	for k in 9: h_press[k] = false


func _guest_tick(dt: float) -> void:
	# lê o controle local e envia; mostra o estado que chega de quem criou a sala
	if autotest:
		# comandos automáticos do teste: avança, bate, chuta, especial
		g_inp.clear_presses()
		var k := int(net_wait * 0.0) + int(Time.get_ticks_msec() / 250) % 8
		g_inp.x = -1 if p2.pos.x > p1.pos.x + 1.2 else 0
		g_inp.punch = k == 0; g_inp.kick = k == 2; g_inp.punch_h = k == 4; g_inp.kick_h = k == 5
		g_inp.special = k == 7 and p2.energy >= 25
	else:
		_read_input_into(g_inp, touch, p2.energy)
	# nomes dos golpes nos botões de quem entrou na sala (o p2 daqui só recebe o estado pela rede)
	p2.inp.x = -g_inp.x if p2.mix_t > 0.0 else g_inp.x
	p2.inp.down = g_inp.down; p2.inp.up = g_inp.up; p2.inp.block = g_inp.block
	p2._track_dir()   # comandos de direção do Kelvin (nome ao vivo no botão)
	_update_buttons(p2, touch)
	var pr := [g_inp.jump, g_inp.punch, g_inp.punch_h, g_inp.kick, g_inp.kick_h, g_inp.special, g_inp.super_, g_inp.block_pressed, g_inp.transform]
	for k in 9:
		if pr[k]: g_counts[k] += 1
	if g_inp.poder != "": g_poder = g_inp.poder; g_poder_n += 1
	if ultimo_passo:
		Net.send_input([g_inp.x, g_inp.down, g_inp.up, g_inp.block] + g_counts + [g_inp.charge, g_poder, g_poder_n])
	touch.begin_frame()
	net_wait += dt
	p1.net_visual(dt); p2.net_visual(dt)
	_update_projectiles(dt)
	_update_status_fx(dt)
	_poeira_quedas()
	_update_effects(dt)
	_guest_present()
	if phase == "match_end" and phase_t > 2.2 and result_panel == null:
		stats.won = wins[1] > wins[0]
		_show_result()
	_update_camera(dt)
	_update_hud(dt)


func net_state(a: Array) -> void:
	net_wait = 0.0
	states_recv += 1
	if states_recv % 300 == 1 and OS.has_environment("NETDBG"): print("NET estados recebidos ", states_recv, " p2=", p2.char_id, " hp ", p1.hp, "/", p2.hp)
	var old_phase := phase
	phase = String(a[0]); phase_t = float(a[1]); timer = float(a[2]); round_n = int(a[3]); wins = a[4]; slow = float(a[5])
	p1.net_apply(a[6]); p2.net_apply(a[7])
	announcer.text = String(a[8]); sub_announcer.text = String(a[9])
	if old_phase == "present" and phase != "present":
		_end_presentation()


func _guest_present() -> void:
	if phase != "present": return
	hud.visible = false; touch.visible = false
	if card_for == 0 and phase_t > 0.15:
		card_for = 1; _present_card(p1, true)
	if card_for == 1 and phase_t > 1.9:
		card_for = 2; _present_card(p2, false)


func _end_presentation() -> void:
	if card:
		var c := card; card = null
		var tw := create_tween(); tw.tween_property(c, "modulate:a", 0.0, 0.25); tw.tween_callback(c.queue_free)
	hud.visible = true; touch.visible = true


func _fi(f: Fighter) -> int:
	return 0 if f == p1 else 1


func _fx(i: int) -> Fighter:
	return p1 if i == 0 else p2


func net_event(ev: Array) -> void:
	match String(ev[0]):
		"struck": _on_struck(_fx(ev[1]), _fx(ev[2]), ev[3], ev[4], ev[5])
		"special": _on_special(_fx(ev[1]), ev[2])
		"superhit": _on_super_hit(_fx(ev[1]), ev[2], ev[3])
		"apelido": _apelido_fala(_fx(ev[1]), int(ev[2]))
		"furia": _furia(_fx(ev[1]))
		"socorro": _socorro_cena(_fx(ev[1]))
		"power": _on_power(_fx(ev[1]), ev[2], ev[3])
		"proj": _on_projectile(_fx(ev[1]), ev[2])
		"proj_end":
			for pr in projectiles:
				if int(pr.get("id", -1)) == int(ev[1]): pr.life = 0
		"bell": Sfx.play("bell")
		"rematch": pass


## revanche pedida por quem criou a sala (ligação da própria luta: some junto com ela)
func _on_revanche(c: Dictionary) -> void:
	Game.match_cfg = c.duplicate()
	Game.goto("fight")


func _on_peer_left() -> void:
	if result_panel:
		# no resultado: avisa e desliga a revanche (antes ela abria uma luta contra o computador)
		if rede_lbl: rede_lbl.text = "Seu amigo saiu da sala."
		if rede_btn: rede_btn.disabled = true
		return
	_announce("CONEXÃO PERDIDA", "Seu amigo saiu da sala", Color(0.8, 0.8, 0.9))
	paused = false
	get_tree().create_timer(2.5).timeout.connect(func(): Game.goto("menu"))


func _read_player() -> void:
	if sim_mode:
		return
	_read_from(p1, touch)
	if versus and touch2:
		_read_from(p2, touch2)


func _read_from(f: Fighter, tc: TouchControls) -> void:
	var i := f.inp
	i.clear_presses()
	# 8 direções (TouchControls.read_dir): andar com preferência; pular e agachar só com empurrão claro para cima/baixo
	var dd := tc.read_dir()
	var up: bool = dd.up
	i.x = int(dd.x); i.down = dd.down
	i.up = up
	if f.mix_t > 0.0:
		i.x = -i.x   # Mixagem Corporal: esquerda e direita trocadas
	i.jump = (up and not tc.last_jump_stick) or tc.was_pressed("jump")
	tc.last_jump_stick = up
	i.punch = tc.was_pressed("a")
	i.punch_h = tc.was_pressed("b")
	i.kick = tc.was_pressed("x")
	i.kick_h = tc.was_pressed("y")
	i.block = tc.is_held("def")
	i.block_pressed = tc.was_pressed("def")
	i.special = tc.was_pressed("sp")
	i.super_ = tc.was_pressed("ult")
	_le_poder(i, tc)
	i.transform = tc.was_pressed("tr")
	i.charge = tc.is_held("tr")
	_update_buttons(f, tc)


## botões de poder da tela: o toque vale como SP com o poder escolhido
func _le_poder(i: Fighter.FInput, tc: TouchControls) -> void:
	for b in TouchControls.PODERES:
		if tc.was_pressed("p_" + b):
			i.poder = b; i.special = true


func _update_buttons(f: Fighter, tc: TouchControls) -> void:
	tc.furia_ready = f.energy >= Fighter.MAX_EN
	# cada botão mostra o nome do golpe deste lutador; o SP mostra, ao vivo, o especial que vai sair
	# com a direção que está sendo apertada (nada / frente / trás / baixo / DEF)
	if tc.moves_for != f.char_id + str(f.transformed):
		tc.moves_for = f.char_id + str(f.transformed)
		tc.moves = f.button_names()
		tc.queue_redraw()
	var spn := f.preview_special()
	if String(tc.moves.get("sp", "")) != spn:
		tc.moves["sp"] = spn
		tc.queue_redraw()
	tc.set_poderes(f)
	if f.kit.has("ults"):   # Kelvin: o ULT mostra qual dos três supremos vai sair com a direção apertada
		var un := f.super_name(f._super_direcao())
		if String(tc.moves.get("ult", "")) != un:
			tc.moves["ult"] = un; tc.queue_redraw()
	tc.tr_ready = f.energy >= ClanSuperPowerSystem.TR_COST and (not f.transformed or (f.kit.has("tr2") and not f.supreme))
	tc.tr_active = f.transformed and not tc.tr_ready
	if tc.tr_charging != (f.state == "charge"):
		tc.tr_charging = f.state == "charge"
		tc.queue_redraw()


func _separate() -> void:
	if p1.state == "superhit" or p2.state == "superhit" or absf(p1.dodge_z) > 0.3 or absf(p2.dodge_z) > 0.3:
		return
	var dx := p2.pos.x - p1.pos.x
	var min_d := p1.model.body_radius() + p2.model.body_radius()
	if absf(dx) < min_d and absf(p1.pos.y - p2.pos.y) < 1.4:
		var push := (min_d - absf(dx)) * 0.5
		var s := signf(dx) if dx != 0 else 1.0
		p1.pos.x -= push * s
		p2.pos.x += push * s
		p1.pos.x = clampf(p1.pos.x, -Fighter.ARENA_HALF, Fighter.ARENA_HALF)
		p2.pos.x = clampf(p2.pos.x, -Fighter.ARENA_HALF, Fighter.ARENA_HALF)
		if absf(p2.pos.x - p1.pos.x) < min_d * 0.9:
			if absf(p1.pos.x) >= Fighter.ARENA_HALF - 0.01: p2.pos.x = p1.pos.x + s * min_d
			else: p1.pos.x = p2.pos.x - s * min_d


const BORDOES := {
	"alexandre": "ChatGPT! Alô, garotinho!", "barolo": "Agora vou jogar mais um!",
	"carneiro": "Paz, amor e pancada!", "curumim": "Oxe! Axé!",
	"fujango": "Gato sou eu!",
	 "gaston": "¡Dale, dale, arriba muchacho!", "kelvin": "Mistura, serve e faz a festa!",
	"milly": "Dois passinhos pra lá, dois pra cá!", "nikoloco": "Fernet com cola, vem!", "fabio": "Quando o vento chama, o oceano obedece!",
	"jacare": "Calma... vem cá.", "jaguar": "O rei chegou!", "javali": "Sai da frente!",
	"jurema": "Vem dançar comigo, meu bem!", "leo": "Auuuuuuuu!", "macaco": "Hihi! Bora zoar!",
	"mamacadela": "O quê? Me chamou de Mama Cadela?", "mathias": "Vamos fazer muitas coisas lá, mano!", "onca": "A rainha chegou!",
	"pantera": "Linda e perigosa!", "puma": "A caçada começou!", "raposa": "Esperta demais pra você!",
	"roqueiro": "Rock and roll, bebê!", "tatubala": "Rolando pra cima de você!",
	"evilasio": "Chegou o Rei da Resenha!", "sanka": "Tem que ter dendê, meu bem!", "lucas": "A maré tá cheia!", "touro": "Olé! Vem, toureiro!", "ze": "Bora trabalhar!",
}


## segundo bordão (fala <id>_entrada_2): a apresentação sorteia um dos dois, e a frase escrita é a que ele fala
const BORDOES_2 := {"mathias": "Aí, brow!"}


func _present_card(f: Fighter, left: bool) -> void:
	# cartão com nome, título e estilo do lutador (apresentação)
	if card: card.queue_free()
	card = Control.new(); layer.add_child(card)
	var vp := get_viewport().get_visible_rect().size
	var w := 800.0
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.72); bg.size = Vector2(w, 240)
	card.add_child(bg)
	var bar := ColorRect.new(); bar.color = f.data.color; bar.size = Vector2(12, 240)
	bar.position = Vector2(0 if left else w - 12, 0); card.add_child(bar)
	var nm := UI.label(f.data.name, 66, f.data.color.lightened(0.35), true, 10)
	nm.position = Vector2(34, 6); card.add_child(nm)
	var tt := UI.label(f.data.title, 30, UI.CREAM); tt.position = Vector2(38, 92); card.add_child(tt)
	var cdt := CombatData.get_for(f.char_id)
	var st := UI.label("Lutador %s" % String(cdt.label).to_lower(), 24, Color(0.75, 0.95, 1.0)); st.position = Vector2(38, 136); card.add_child(st)
	var y := vp.y - 300
	var x0 := -w - 40.0 if left else vp.x + 40.0
	var x1 := 40.0 if left else vp.x - w - 40.0
	card.position = Vector2(x0, y)
	# retrato do lutador no cartão e o bordão dele escrito; quem tem arte de apresentação
	# (assets/img/intro_<id>.png) mostra ela grande acima do cartão
	var ip := "res://assets/img/intro_%s.png" % f.char_id
	if ResourceLoader.exists(ip):
		var it := TextureRect.new(); it.texture = load(ip)
		it.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; it.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		it.size = Vector2(480, 360); it.position = Vector2(0 if left else w - 480, -370)
		card.add_child(it)
	var pt := "res://assets/img/portrait_%s.png" % f.char_id
	if ResourceLoader.exists(pt):
		var tr := TextureRect.new(); tr.texture = load(pt)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.size = Vector2(190, 190); tr.position = Vector2(w - 202 if left else 12, 0)
		card.add_child(tr)
		var cabe := w - 202.0 - 34.0 - 14.0   # nome comprido encolhe para não ficar embaixo do retrato
		var larg := nm.get_minimum_size().x
		if larg > cabe:
			nm.pivot_offset = Vector2(0, nm.get_minimum_size().y * 0.5); nm.scale = Vector2.ONE * (cabe / larg)
		nm.position.x = 34 if left else 214; tt.position.x = 38 if left else 218; st.position.x = 38 if left else 218
	var bordao2 := BORDOES_2.has(f.char_id) and randf() < 0.5
	var frase := UI.label("\"" + String((BORDOES_2 if bordao2 else BORDOES).get(f.char_id, "")) + "\"", 26, Color(1.0, 0.85, 0.35), true, 6)
	frase.position = Vector2(30, 196); card.add_child(frase)
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "position:x", x1, 0.45)
	Sfx.play(f.data.get("voice", "meow"), 1.0, 0.6)
	# o lutador faz a pose dele e fala o bordão
	f.set_state("victory")
	get_tree().create_timer(0.25).timeout.connect(func(): Sfx.voice(f.char_id, "entrada_2" if bordao2 else "entrada", 1.0, true))
	_power_burst(Vector3(f.pos.x, 1.2, 0.3), ClanSuperPowerSystem.color(f.char_id), "ring", 1.6, f.facing)


func _phase_logic(dt: float) -> void:
	match phase:
		"present":
			# apresentação: close no rosto de cada lutador com o nome
			hud.visible = false; touch.visible = false
			if touch2: touch2.visible = false
			if card_for == 0 and phase_t > 0.15:
				card_for = 1; _present_card(p1, true); Sfx.play("whoosh", 0.9, 0.6)
			if card_for == 1 and phase_t > 1.9:
				card_for = 2; _present_card(p2, false); Sfx.play("whoosh", 0.9, 0.6)
			if card_for == 2 and phase_t > 3.0:
				card_for = 3
				_announce("VS", "", Color(1.0, 0.82, 0.25)); _screen_flash(0.3); Sfx.play("thunder", 1.2, 0.7)
			var skip := phase_t > 0.4 and (Input.is_anything_pressed() or touch.held.size() > 0)
			if phase_t > 4.2 or skip:
				if card:
					var c := card; card = null
					var tw := create_tween(); tw.tween_property(c, "modulate:a", 0.0, 0.25); tw.tween_callback(c.queue_free)
				p1.set_state("intro"); p2.set_state("intro")
				phase = "intro"; phase_t = 0.0
				hud.visible = true; touch.visible = true
				if touch2: touch2.visible = true
				Sfx.play("bell")
		"intro":
			if phase_t > 0.3 and announcer.text == "":
				_announce("ROUND %d" % round_n if round_n < 3 else "ROUND FINAL", ("Prêmio: " + String(PREMIOS[premio]).to_lower()) if PREMIOS.has(premio) else "")
			if phase_t > 1.6 and announcer.text.begins_with("ROUND"):
				_announce("LUTEM!", "", UI.RED)
				Sfx.play("crowd", 1.0, 0.5)
				arena.excite(0.6)
			if phase_t > 2.2:
				announcer.text = ""; sub_announcer.text = ""
				p1.set_state("idle"); p2.set_state("idle")
				phase = "fight"; phase_t = 0
		"fight":
			if not training:
				if not (p1.cinematic or p2.cinematic):
					timer -= dt
					stats.fight_time += dt
				if p1.ko or p2.ko:
					phase = "ko"; phase_t = 0
					slow = 0.3; slow_t = 1.1
					_announce("K.O.!", "", UI.RED)
					Sfx.play("ko"); Sfx.play("crowd", 1.1, 1.0)
					arena.excite(1.0)
					Game.vibrate(200)
				elif timer <= 0:
					timer = 0
					phase = "ko"; phase_t = 0
					_announce("TEMPO!", "Fudjango ainda tem %d vidas" % p2.vidas if _chefe_segura() else "")
					Sfx.play("bell")
			else:
				# treino: recupera vida e energia
				for f in [p1, p2]:
					if f.state in ["idle", "walk", "block"] and f.hp < Fighter.MAX_HP:
						f.hp = minf(Fighter.MAX_HP, f.hp + 400 * dt)
				p1.energy = minf(100, p1.energy + 30 * dt)
		"ko":
			if phase_t > 2.4:
				_end_round()
		"fatal_wait":
			# o computador dá o fatality sozinho; o jogador tem uns segundos para apertar
			var humano := (fatal_w == 0 and p1_ai == null) or (fatal_w == 1 and versus)
			if not humano and phase_t > 1.0:
				_do_fatality()
			elif phase_t > 3.5:
				_finish_round(fatal_w)
		"round_end":
			if phase_t > 2.8:
				round_n += 1
				_start_round()
		"match_end":
			if phase_t > 2.2 and result_panel == null:
				_show_result()


const BORDAO := ["alexandre", "curumim", "mathias", "gaston", "milly", "kelvin", "nikoloco", "leo", "fujango", "evilasio", "fabio"]
var fatal_w := -1          # quem venceu a luta e pode dar o fatality
var fatal_started := false
var frase_canto := ""      # o vencedor está cantando o refrão: a frase dele no resultado


## tempo esgotado contra o chefão: as vidas que sobraram contam (a barra na tela é só a da vida atual)
func _chefe_segura() -> bool:
	return chefe_gato and p2.vidas > 1 and not p1.ko and not p2.ko


func _end_round() -> void:
	var w := 0
	if _chefe_segura(): w = 1
	elif p1.hp > p2.hp: w = 0
	elif p2.hp > p1.hp: w = 1
	else: w = 1 if randf() < 0.5 else 0
	wins[w] += 1
	if w == 1:
		stats.rounds_lost += 1
	var winner: Fighter = p1 if w == 0 else p2
	var loser: Fighter = p2 if w == 0 else p1
	phase_t = 0
	# última vitória da luta: o perdedor levanta tonto e o vencedor pode dar o FATALITY
	if wins[w] >= WINS_NEEDED and not online and not training and not sim_mode:
		fatal_w = w; fatal_started = false
		phase = "fatal_wait"
		loser.ko = false
		loser.set_state("defeat")
		winner.set_state("idle")
		var humano := (w == 0 and p1_ai == null) or (w == 1 and versus)
		_announce("TERMINE!", "aperte ESPECIAL para o FATALITY" if humano else "", Color(0.95, 0.15, 0.1), get_viewport().get_visible_rect().size.y * 0.78)
		Sfx.play("thunder", 0.8, 0.8); Sfx.play("crowd", 0.9, 0.8)
		return
	_finish_round(w)


func _exit_tree() -> void:
	Engine.time_scale = 1.0   # a câmera lenta do fatality nunca fica ligada fora da luta
	for f in [p1, p2]:
		if is_instance_valid(f): Sfx.para_canto(f.char_id)


## comemoração: pose de vitória do lutador, efeitos, a frase dele na tela e na voz
func _finish_round(w: int) -> void:
	var winner: Fighter = p1 if w == 0 else p2
	var loser: Fighter = p2 if w == 0 else p1
	winner.set_state("victory")
	_victory_fx(winner)
	if not loser.ko and loser.state != "frozen":
		loser.set_state("defeat")
	Sfx.play(winner.data.get("voice", "meow"))
	# a frase escrita na tela é a mesma que ele fala (vitoria_2..4 = frases da ficha)
	var quotes: Array = winner.data.get("win_quotes", [])
	var qi := randi() % (quotes.size() + 1)
	var frase := String(quotes[qi - 1]) if qi > 0 else ""
	var vtipo := "vitoria" if qi == 0 else "vitoria_%d" % (qi + 1)
	if frase == "" and quotes.size() > 0 and wins[w] >= WINS_NEEDED:
		qi = 1 + randi() % quotes.size(); frase = String(quotes[qi - 1]); vtipo = "vitoria_%d" % (qi + 1)
	# quem tem canto (Sanka): no fim da luta, o refrão entra no sorteio junto com as frases
	var canto: Dictionary = winner.data.get("canto", {})
	if not canto.is_empty() and wins[w] >= WINS_NEEDED and randi() % (quotes.size() + 1) == 0:
		frase = String(canto.frase); vtipo = String(canto.vitoria); frase_canto = frase
	if cantou_fatal and not canto.is_empty():   # já está cantando desde o fatality: segue a mesma música
		frase = String(canto.frase); vtipo = String(canto.vitoria); frase_canto = frase
	if not sim_mode and not cantou_fatal:
		var wid := winner.char_id
		get_tree().create_timer(0.5).timeout.connect(func(): Sfx.voice(wid, vtipo, 1.0, true))
	_victory_prop(winner)
	phase_t = 0
	if wins[w] >= WINS_NEEDED:
		phase = "match_end"
		stats.won = w == 0
		if online:
			_announce(winner.data.name, "VENCE A LUTA!")
		else:
			_announce("VITÓRIA!" if w == 0 else "DERROTA", winner.data.name + " VENCE!" + ("\n\"" + frase + "\"" if frase != "" else ""), UI.ORANGE if w == 0 else Color(0.7, 0.7, 0.8))
		Sfx.music("")
		if canto.is_empty() or vtipo != String(canto.vitoria):   # o jingle não toca por cima do refrão
			Sfx.play("jingle_win" if w == 0 else "jingle_lose")
	else:
		phase = "round_end"
		_announce(winner.data.name, "vence o round %d" % round_n)


## FATALITY: o golpe final próprio de cada lutador (Fatalities.LISTA)
func _do_fatality() -> void:
	if fatal_started or fatal_w < 0:
		return
	for d in juntos.keys(): _junto_sai(d)
	fatal_started = true
	phase = "fatality"; phase_t = 0
	var w := fatal_w
	var winner: Fighter = p1 if w == 0 else p2
	var loser: Fighter = p2 if w == 0 else p1
	var F := Fatalities.of(winner.char_id)
	var col := ClanSuperPowerSystem.color(winner.char_id)
	var fx := String(F.fx)
	if String(F.kind) == "baile":
		_baile_comeca(winner, loser, F)
		_fatal_dupla_entra(winner, loser, "baile")
		return
	# o vencedor chega perto e prepara o golpe (longe da parede: a cena precisa de espaço dos dois lados)
	var dx := clampf(loser.pos.x, -4.8, 4.8) - loser.pos.x
	loser.pos.x += dx
	# 5.10.70: fica a um passo de distância (os corpos não se amontoam) e avança na hora do golpe
	var xv := loser.pos.x - winner.facing * FatalityFX.LONGE
	create_tween().tween_method(func(v: float): winner.pos.x = v, winner.pos.x, xv, 0.35).set_trans(Tween.TRANS_SINE)
	if _fatal_dupla_entra(winner, loser, "golpe"):
		winner.set_state("idle")
		await get_tree().create_timer(DUPLA_PREPARO).timeout   # o auxiliar entra, bate e segura o adversário
		if not is_inside_tree(): return
	if FatalityFX.tem_cena(winner.char_id):
		# 5.10.54: cena de cinema (faixas, câmera, carga, câmera lenta, objeto do lutador) em FatalityFX
		fatal_cena = FatalityFX.new()
		add_child(fatal_cena)
		fatal_cena.comeca(self, winner, loser, w)
		return
	winner._start_attack("hp")
	Sfx.voice(winner.char_id, "fatal")
	Sfx.play("special", 0.6); Sfx.play("thunder", 0.7, 0.9)
	_screen_flash(0.5); hitstop = 0.25
	if winner.model: winner.model.set_flash(0.4, col.lightened(0.3))
	var mid := Vector3(loser.pos.x, 1.0, 0.3)
	var tw := create_tween()
	tw.tween_interval(0.35)
	tw.tween_callback(func():
		Sfx.play("ko", 0.8); shake = 0.5; _screen_flash(0.6)
		for i in 3:
			_power_burst(mid + Vector3(randf_range(-0.4, 0.4), randf_range(-0.5, 0.6), 0), col, fx, 2.2, winner.facing)
		_power_burst(mid, Color(1, 1, 1), "ring", 2.6, winner.facing)
		_fatal_dupla_bate(mid))
	var m: FighterModel = loser.model
	match String(F.kind):
		"explode":
			tw.tween_callback(func():
				for i in 6:
					_power_burst(mid + Vector3(randf_range(-0.6, 0.6), randf_range(-0.8, 0.8), 0), col, fx, 1.8, -winner.facing)
				m.visible = false)
		"launch":
			tw.tween_property(m, "rotation_degrees:z", -720.0 * winner.facing, 1.0)
			tw.parallel().tween_method(func(v: float): loser.pos = Vector2(loser.pos.x + winner.facing * 0.12, v), 0.0, 9.0, 1.0)
			tw.tween_callback(func(): m.visible = false)
		"crush":
			tw.tween_property(m, "scale:y", 0.12, 0.18)
			tw.parallel().tween_property(m, "scale:x", 1.6, 0.18)
			tw.tween_callback(func(): _power_burst(Vector3(loser.pos.x, 0.1, 0.3), col, "rock", 2.0, 1))
		"burn":
			tw.tween_method(func(v: float): m.set_flash(0.2, Color(v, v * 0.5, 0.0)), 1.0, 0.0, 0.8)
			tw.tween_callback(func():
				_power_burst(mid, Color(0.2, 0.2, 0.2), "wind", 2.2, 1)
				m.visible = false)
		_:   # vanish: some num redemoinho
			tw.tween_property(m, "scale", Vector3(0.05, 1.6, 0.05), 0.6)
			tw.parallel().tween_property(m, "rotation_degrees:y", 900.0, 0.6)
			tw.tween_callback(func(): m.visible = false)
	tw.tween_callback(func():
		_fatal_anuncia(winner, String(F.name))
		Sfx.play("crowd", 1.0, 1.2))
	tw.tween_interval(1.6)
	tw.tween_callback(func(): _finish_round(w))


var fatal_cena: FatalityFX   # cena do golpe final em andamento (scripts/fatality_fx.gd)


## a cena do golpe final acabou: comemoração e resultado
func _fatal_cena_fim(i: int) -> void:
	fatal_cena = null
	_finish_round(i)


# ---------------------------------------------------------------- fatality com canto (Boas Vibrações, do Sanka)
var baile := {}            # cena em andamento: quem canta, quem dança, desenho, tempo
var cantou_fatal := false  # o canto continua na comemoração: a frase de vitória não corta a música


func _baile_comeca(winner: Fighter, loser: Fighter, F: Dictionary) -> void:
	# lugar para os dois: o cantor fica a 1,9 m, dentro do cenário
	winner.pos.x = loser.pos.x - winner.facing * 1.9
	if absf(winner.pos.x) > 6.5:
		winner.pos.x = clampf(winner.pos.x, -6.5, 6.5); loser.pos.x = winner.pos.x + winner.facing * 1.9
	winner.set_state("idle"); loser.set_state("victory")
	var sp := Powers.sprite(String(F.img), 1.5)
	sp.flip_h = winner.facing < 0
	sp.position = Vector3(winner.pos.x, 0.75, 0.25); add_child(sp)
	winner.model.visible = false
	baile = {"w": winner, "l": loser, "F": F, "sp": sp, "t": 0.0, "v": loser.model.mset.get("v", "flex"), "nota": 0.0, "vira": 0}
	loser.model.mset["v"] = "dance"
	cantou_fatal = true
	Sfx.music("")
	Sfx.voice(winner.char_id, String(F.get("fala", F.canto)), 1.0, true)   # fala primeiro, canta em seguida (_baile_canta)
	_screen_flash(0.4)
	_power_burst(Vector3(winner.pos.x, 1.0, 0.4), ClanSuperPowerSystem.color(winner.char_id), "ring", 2.2, winner.facing)
	_announce("", "", UI.ORANGE)
	touch.visible = false   # os botões não cobrem a cena
	if touch2: touch2.visible = false


## acabou a fala ("Boas vibrações, sinta o som"): começa o canto, uma vez só
func _baile_canta() -> void:
	if baile.has("canta") or not baile.F.has("fala"):
		return
	baile.canta = true
	Sfx.voice(baile.w.char_id, String(baile.F.canto), 1.0, true)


## cada quadro: o cantor balança no compasso, o adversário e a plateia dançam, notas saem do violão
func _baile_tick(dt: float) -> void:
	if baile.is_empty():
		return
	var b := baile
	var w: Fighter = b.w; var l: Fighter = b.l; var sp: Sprite3D = b.sp
	b.t += dt
	var intro := float(b.F.get("intro", 0.0))
	if float(b.t) >= intro: _baile_canta()
	var bt := float(b.t) * float(b.F.bpm) / 60.0   # batidas
	arena.dancar(float(b.F.bpm))
	if b.has("fim"):
		return
	var pulso := absf(sin(bt * PI))
	sp.scale = Vector3(1.0 + 0.015 * pulso, 1.0 - 0.02 * pulso, 1.0)
	sp.position.y = 0.75 - 0.015 * pulso
	sp.rotation.z = sin(bt * PI * 0.5) * 0.035
	# o adversário não resiste: dança e troca de lado a cada quatro batidas
	if int(bt / 4.0) != int(b.vira):
		b.vira = int(bt / 4.0); l.facing *= -1
	b.nota -= dt
	if b.nota <= 0.0:
		b.nota = 60.0 / float(b.F.bpm)
		_power_burst(Vector3(w.pos.x + w.facing * 0.3, 1.1, 0.4), [Color(0.95, 0.25, 0.2), Color(1.0, 0.85, 0.2), Color(0.3, 0.85, 0.35)][int(bt) % 3], "note", 1.0, w.facing)
	# qualquer toque depois de 1,5 s adianta o fim
	var pular := float(b.t) > 1.5 and Input.is_anything_pressed()
	if float(b.t) >= intro + float(b.F.dur) or pular:
		b.fim = true
		_baile_fim()


## último acorde: a onda de som manda o adversário para o alto e o cantor volta para a comemoração
func _baile_fim() -> void:
	var w: Fighter = baile.w; var l: Fighter = baile.l; var sp: Sprite3D = baile.sp
	var m: FighterModel = l.model
	var col := ClanSuperPowerSystem.color(w.char_id)
	var mid := Vector3(l.pos.x, 1.0, 0.3)
	_baile_canta()   # adiantaram a cena no meio da fala: o canto segue na comemoração
	Sfx.play("ko", 0.8, 0.7); Sfx.play("em_grave", 1.0, 1.0); shake = 0.5; _screen_flash(0.25); hitstop = 0.12
	emo_tela.impacto(0.09); m.sente("dor", 1.0)   # 5.10.70: o último acorde também tem peso
	for i in 2:
		_power_burst(mid + Vector3(randf_range(-0.4, 0.4), randf_range(-0.5, 0.6), 0), col, "note", 2.2, w.facing)
	_power_burst(mid, Color(1, 1, 1), "ring", 2.6, w.facing)
	_fatal_dupla_bate(mid)
	var tw := create_tween()
	tw.tween_property(m, "rotation_degrees:z", -720.0 * w.facing, 1.0)
	tw.parallel().tween_method(func(v: float): l.pos = Vector2(l.pos.x + w.facing * 0.12, v), 0.0, 9.0, 1.0)
	tw.tween_callback(func():
		m.visible = false
		_fatal_anuncia(w, String(baile.F.name))
		Sfx.play("crowd", 1.0, 0.6))
	tw.tween_interval(1.6)
	tw.tween_property(sp, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		sp.queue_free()
		m.mset["v"] = baile.v
		w.model.visible = true
		var i := 0 if w == p1 else 1
		baile = {}
		_finish_round(i))


# ================================================================ golpes e efeitos
func _on_struck(attacker: Fighter, defender: Fighter, result: String, atk: Dictionary, point: Vector3) -> void:
	if net_host:
		var ea := {"dmg": atk.get("dmg", 40), "sound": atk.get("sound", "punch"), "limb": atk.get("limb", ""), "fx": atk.get("fx", "")}
		if atk.has("kind"): ea["kind"] = atk.kind
		Net.send_event(["struck", _fi(attacker), _fi(defender), result, ea, point])
	match result:
		"hit":
			var heavy := float(atk.get("dmg", 40)) >= 70
			hitstop = 0.12 if heavy else 0.07
			shake = 0.3 if heavy else 0.14
			# acertou: quem apanhou pisca branco e sai um anel de impacto no ponto da pancada
			defender.model.set_flash(0.12 if heavy else 0.08, Color(1, 1, 1))
			_power_burst(point, Color(1.0, 0.95, 0.8), "ring", 0.9 if heavy else 0.55, attacker.facing)
			if heavy and not sim_mode:
				cam_punch = maxf(cam_punch, 0.18)
			# grito ao acertar: nos golpes fortes; o Barolo grita em italiano em quase toda pancada
			if not sim_mode and not atk.has("kind"):
				# bordões: esses lutadores falam a frase deles em boa parte das pancadas
				var chance := 0.7 if attacker.char_id == "barolo" else (0.5 if attacker.char_id in BORDAO else (0.45 if heavy else 0.0))
				if randf() < chance:
					Sfx.voice(attacker.char_id, "golpe", 0.9)
			_apelido(defender)
			Sfx.play(String(atk.get("sound", "punch")))
			_spark(point, Color(1, 0.85, 0.3) if not heavy else Color(1, 0.5, 0.1), 1.4 if heavy else 1.0)
			# impacto diferente por tipo: chute solta um corte de vento, poder solta estrelas
			if not sim_mode:
				if atk.has("kind"):
					_power_burst(point, ClanSuperPowerSystem.color(attacker.char_id), "star", 0.8, attacker.facing)
				elif String(atk.get("limb", "")).begins_with("foot") or String(atk.get("limb", "")).begins_with("knee"):
					_power_burst(point, Color(1, 1, 1, 0.8), "wind", 0.7 if not heavy else 1.0, attacker.facing)
			if attacker.char_id in Fighter.CLAW_USERS and String(atk.get("limb", "")).begins_with("hand") and not atk.has("kind"):
				_claw_marks(point, attacker.facing, 2 if attacker.cur_name == "hp" or attacker.cur_name == "jp" else 1, attacker.cur_name == "p2")
			# efeito próprio do golpe (ClanSuperPowerSystem)
			if String(atk.get("fx", "")) != "":
				_power_burst(point, ClanSuperPowerSystem.color(attacker.char_id), String(atk.fx), (1.6 if atk.get("finisher", false) or atk.get("big", false) else 1.0), attacker.facing)
			if atk.has("kind") and attacker == p1:
				stats.specials_hit += 1
			if defender.combo_taken >= 2:
				combo_label.text = "%d GOLPES!" % defender.combo_taken
				combo_label.position.x = 40 if attacker == p1 else get_viewport().get_visible_rect().size.x - 340
				combo_show_t = 1.4
			arena.excite(0.15)
			if attacker == p2:
				Game.vibrate(40)
		"block":
			hitstop = 0.04
			Sfx.play("block")
			_spark(point, Color(0.5, 0.8, 1.0), 0.7)
		"parry":
			hitstop = 0.15
			shake = 0.15
			Sfx.play("block", 1.5)
			_spark(point, Color(0.4, 1.0, 0.6), 1.5)
			_popup("CONTRA-ATAQUE!", Color(0.4, 1.0, 0.5))
	# zera combo de quem bateu quando volta a agir
	if attacker.combo_taken > 0 and attacker.can_act():
		attacker.combo_taken = 0


var no_ar := [false, false]   # lutador derrubado ainda no ar (para a poeira da queda)
var poeiras := 0              # quedas com poeira (testes)


## Poeira e baque quando um lutador derrubado bate no chão.
func _poeira_quedas() -> void:
	for i in 2:
		var f: Fighter = p1 if i == 0 else p2
		var caindo := f.state == "knockdown" and not f.on_ground()
		if no_ar[i] and f.state == "knockdown" and f.on_ground():
			poeiras += 1
			if not sim_mode:
				_power_burst(Vector3(f.pos.x, 0.08, 0.3), Color(0.78, 0.68, 0.52), "rock", 0.8, f.facing)
				Sfx.play("kick", 0.6, 0.5)
				shake = maxf(shake, 0.12)
		no_ar[i] = caindo


func _on_special(f: Fighter, kind: String) -> void:
	if net_host:
		Net.send_event(["special", _fi(f), kind])
	var nm: String = String(f.cur_atk.get("name", "")) if f.cur_atk.has("name") else ClanSuperPowerSystem.special_name(f.char_id, kind, f.transformed)
	_popup(nm.to_upper(), f.data.color.lightened(0.3))
	var sg: Dictionary = f.kit.get("sig", {}) if not f.kit.is_empty() else {}
	if not f.kit.is_empty() and f.kit.get("spc", {}).has(kind):
		sg = f.kit.spc[kind].duplicate(); sg["kind"] = kind
	if sg.has("frase") and kind == String(sg.get("kind", "")):
		# Lucas Curumim: toca o violão e canta a frase do poder
		_popup(String(sg.frase), f.data.color.lightened(0.45))
		Sfx.play("violao", 1.0, 1.0)
		if sg.get("ruge", false): _vaca_espirito(f)
		for k in 3:
			_power_burst(Vector3(f.pos.x + f.facing * (0.2 + 0.25 * k), f.pos.y + 1.3 + 0.25 * k, 0.4), [Color(0.3, 0.85, 0.35), Color(1.0, 0.85, 0.2), Color(0.95, 0.25, 0.2)][k], "note", 0.9, f.facing)
	if kind == "super":
		for d in juntos.keys(): _junto_sai(d)   # no supremo o parceiro entra quando a sequência acerta
	else:
		_junto_entra(f, "especial", kind)
	if kind != "super": _apelido(f, 0.7)   # no poder dela o adversário provoca
	if kind != "super" and not sim_mode:
		slow = 0.4; slow_t = 0.32          # câmera lenta no início do especial
		_screen_flash(0.18)
		cam_punch = 0.35
	if kind == "super":
		Sfx.play(f.data.get("voice", "meow"))
	# voz do lutador: grita o nome do golpe de assinatura; nos outros especiais, um grito curto
	if not sim_mode and kind != "burst":   # o CHATGPT! do Alexandre já tem voz própria
		var sigk := String(f.kit.get("sig", {}).get("kind", "")) if not f.kit.is_empty() else ""
		if kind == "super":
			Sfx.voice(f.char_id, "ult")
			Sfx.canta_depois(f.char_id, String(f.data.get("canto", {}).get("poder", "")))
		elif kind == sigk:
			Sfx.voice(f.char_id, "especial")
		elif sg.has("voz") and kind == String(sg.get("kind", "")):
			Sfx.voice(f.char_id, String(sg.voz))   # poder com canto próprio (Vaca Preta do Lucas)
		else:
			Sfx.voice(f.char_id, "golpe", 0.9)


func _on_super_hit(f: Fighter, n: int, point: Vector3) -> void:
	if net_host:
		Net.send_event(["superhit", _fi(f), n, point])
	shake = 0.3 if n < 6 else 0.6
	hitstop = 0.05 if n < 6 else 0.2
	Sfx.play("kick" if n % 2 == 0 else "punch", 0.9 + n * 0.05)
	if n == 6:
		Sfx.play("thunder")
	var uk: Dictionary = f.kit.get("ult", {})
	var ucol := ClanSuperPowerSystem.color(f.char_id)
	_spark(point, ucol if n % 2 == 0 else Color(1, 0.55, 0.1), 1.6 if n < 6 else 2.6)
	_power_burst(point, ucol, String(uk.get("fx", "spark")), 1.3 if n < 6 else 2.4, f.facing)
	if n == 6 and f.kit.get("claw_trail", false):
		# explosão final de energia do Fudjango
		var ecol := Color(0.95, 0.97, 1.0) if f.supreme else Color(1.0, 0.7, 0.2)
		for k in 3:
			get_tree().create_timer(k * 0.08).timeout.connect(func(): _power_burst(point, ecol, "ring", 1.6 + k * 0.8, f.facing))
		_power_burst(point, ecol, "fire", 2.4, f.facing)
		_screen_flash(0.5)
	if n == 6 and String(uk.get("finish", "")) in ["slam", "explode"]:
		_power_burst(Vector3(point.x, 0.1, 0.3), ucol, "rock" if uk.finish == "slam" else "ring", 2.2, f.facing)
	if f == p1 and n == 0:
		stats.specials_hit += 1
	_junto_golpe(f, n, point)
	arena.excite(0.3)


# ================================================================ superpoderes
func _on_power(f: Fighter, kind: String, text: String) -> void:
	if net_host:
		Net.send_event(["power", _fi(f), kind, text])
	var col := ClanSuperPowerSystem.color(f.char_id)
	var mid := Vector3(f.pos.x, f.pos.y + 1.0, 0.3)
	match kind:
		"contragolpe":
			_popup("CONTRA-GOLPE!", Color(1.0, 0.85, 0.2))
			return
		"punicao":
			_popup("PUNIÇÃO!", Color(1.0, 0.45, 0.3))
			return
		"quebra":
			_popup("GUARDA QUEBRADA!", Color(0.45, 0.8, 1.0))
			Sfx.play("block", 0.6, 1.0)
			f.model.set_flash(0.35, Color(0.5, 0.85, 1.0))
			_power_burst(mid, Color(0.5, 0.85, 1.0), "star", 1.5, f.facing)
			shake = maxf(shake, 0.22); hitstop = maxf(hitstop, 0.12)
			return
		"vida":
			# o Gato Negro perde uma vida e volta
			_popup("%s VIDA%s!" % [text, "S" if int(text) > 1 else ""], Color(0.55, 1.0, 0.5))
			_screen_flash(0.35)
			Sfx.play("meow", 0.7, 1.0); Sfx.play("thunder", 1.2, 0.6)
			_power_burst(mid, Color(0.45, 1.0, 0.4), "ring", 2.8, f.facing)
			shake = maxf(shake, 0.35)
			if not sim_mode:
				slow = 0.4; slow_t = 0.5
		"tr_charge":
			# carrega o turbo com o próprio poder: aura e efeito da transformação, na cor dela
			var tcol: Color = f.kit.get("tr", {}).get("col", col)
			_popup("CARREGANDO: %s" % text.to_upper(), tcol.lightened(0.2))
			f.model.show_fx("aura", true)
			f.model.set_flash(0.3, tcol)
			_power_burst(Vector3(f.pos.x, f.pos.y + 0.3, 0.3), tcol, _fx_da_aura(f), 1.2, f.facing)
			Sfx.play("special", 0.6, 0.6)
			_carga_prop(f)
		"tr_charge_tick":
			var tcol2: Color = f.kit.get("tr", {}).get("col", col)
			_power_burst(Vector3(f.pos.x, f.pos.y + 0.2 + randf() * 1.2, 0.3), tcol2, _fx_da_aura(f), 0.8, f.facing)
			f.model.set_flash(0.15 + 0.15 * randf(), tcol2)
		"gole":
			_popup("GOLE DA CASA: PODER CHEIO!", Color(1.0, 0.75, 0.25))
			_power_burst(mid, Color(1.0, 0.7, 0.2), "ring", 2.4, f.facing)
			_power_burst(mid, Color(1.0, 0.8, 0.3), "bubble", 1.8, f.facing)
			_screen_flash(0.25); shake = maxf(shake, 0.2)
			Sfx.play("special", 0.7, 0.9); Sfx.play("bottle", 0.8, 0.8)
		"tr_charge_end":
			if f.state != "super":
				f.model.show_fx("aura", false)
			f.model.set_flash(0.0)
		"tr_in":
			_popup(text.to_upper(), col.lightened(0.2))
			_screen_flash(0.3)
			Sfx.play("special", 0.7); Sfx.play(f.data.get("voice", "meow"), 0.9)
			Sfx.voice(f.char_id, "transforma", 1.0, true)
			Sfx.play("thunder", 1.4, 0.5)
			_power_burst(mid, col, "ring", 2.6, f.facing)
			get_tree().create_timer(0.45).timeout.connect(func():
				if is_instance_valid(f):
					_power_burst(Vector3(f.pos.x, f.pos.y + 1.0, 0.3), col, String(f.kit.tr.get("aura", "spark")) if FX_FROM_AURA.has(String(f.kit.tr.get("aura", ""))) else "ring", 2.2, f.facing)
					shake = 0.3)
			if not sim_mode:
				cam_punch = 0.35; slow = 0.5; slow_t = 0.4
		"tr_out":
			_power_burst(mid, col, "ring", 1.2, f.facing)
			Sfx.play("whoosh", 0.7)
		"def":
			_power_burst(mid, col, "ring", 1.5, f.facing)
			_popup(text.to_upper(), col)
			Sfx.play("block", 0.7)
		"counter":
			_popup("CONTRA: " + text.to_upper(), Color(0.4, 1.0, 0.5))
			hitstop = 0.15; shake = 0.2
			_power_burst(mid, col, "spark", 1.8, f.facing)
		"thorns":
			_power_burst(mid, col, "spark", 0.8, f.facing)
		"combo":
			_popup("COMBO %s!" % text.to_upper(), col.lightened(0.35))
			_screen_flash(0.15)
		"blink":
			_power_burst(mid, col, "wind", 1.0, f.facing)
			Sfx.play("whoosh", 1.6)
		"charge":
			# energia dourada surgindo em volta do corpo
			_power_burst(Vector3(f.pos.x, f.pos.y + 0.3, 0.3), Color(1.0, 0.82, 0.25), "fire", 1.3, f.facing)
			_power_burst(mid, Color(1.0, 0.85, 0.3), "ring", 0.8, f.facing)
			f.model.show_fx("aura", true)
			f.model.set_flash(0.25, Color(1.0, 0.85, 0.3))
		"cap_start":
			_cap_fx_start(f, text)
		"cap_end":
			_cap_fx_end(f, text)
		"mix":
			_popup("MIXAGEM CORPORAL!", Color(0.95, 0.4, 1.0))
			_power_burst(mid, Color(0.9, 0.35, 1.0), "vinil", 1.5, f.facing)
			Sfx.play("scratch", 1.2, 0.9)
		"shout":
			Sfx.play("chatgpt", 1.0, 1.2)
			_popup(text, Color(1.0, 0.85, 0.25))
			if not sim_mode:
				cam_punch = 0.35
		"burst":
			# explosão circular dourada: anéis no chão e no ar, partículas e clarão
			var rad := float(text) if text.is_valid_float() else 2.8
			var gold := Color(1.0, 0.82, 0.25)
			_screen_flash(0.35); shake = 0.35; hitstop = maxf(hitstop, 0.08)
			Sfx.play("thunder", 1.3, 0.8); Sfx.play("special", 0.7)
			for k in 3:
				get_tree().create_timer(k * 0.07).timeout.connect(func():
					if is_instance_valid(f):
						_power_burst(Vector3(f.pos.x, f.pos.y + 1.0, 0.3), gold, "ring", rad * (0.55 + 0.2 * k), f.facing))
			var floor_ring := MeshInstance3D.new()
			var tm := TorusMesh.new(); tm.inner_radius = 0.9; tm.outer_radius = 1.0; tm.rings = 32; tm.ring_segments = 4
			var rm := StandardMaterial3D.new()
			rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; rm.albedo_color = Color(gold.r, gold.g, gold.b, 0.9)
			floor_ring.mesh = tm; floor_ring.material_override = rm
			var fr := Node3D.new(); fr.position = Vector3(f.pos.x, 0.05, 0.0); add_child(fr); fr.add_child(floor_ring)
			effects.append({"node": fr, "t": 0.0, "life": 0.5, "mat": rm, "kind": "spark"})
			fr.scale = Vector3.ONE * rad * 0.6
			_power_burst(mid, gold, "coin", 1.6, f.facing)
			_power_burst(mid, gold, "fire", 1.8, f.facing)
			get_tree().create_timer(0.5).timeout.connect(func():
				if is_instance_valid(f): f.model.show_fx("aura", false))
		"ult_start":
			# pausa dramática de ativação
			hitstop = 0.35
			if not sim_mode:
				Sfx.voice(f.char_id, "ult")
				if f.super_var == "": Sfx.canta_depois(f.char_id, String(f.data.get("canto", {}).get("poder", "")))
			_screen_flash(0.4)
			if not sim_mode:
				cam_punch = 0.35
			_power_burst(mid, col, "ring", 2.0, f.facing)


func _fx_da_aura(f: Fighter) -> String:
	var au := String(f.kit.get("tr", {}).get("aura", ""))
	return String(FX_FROM_AURA[au]) if FX_FROM_AURA.has(au) else "ring"


## quem carrega o turbo bebendo (Alexandre, Barolo, Kelvin): a bebida aparece na mão durante a carga
const CARGA_PROP := {"alexandre": "garrafa_fernet", "barolo": "campari", "kelvin": "kv_garrafa"}


func _carga_prop(f: Fighter) -> void:
	var nome := String(CARGA_PROP.get(f.char_id, ""))
	if nome == "" or sim_mode:
		return
	if props.has(f) and is_instance_valid(props[f].node):
		props[f].node.queue_free()
	var sp := Powers.sprite(nome, 0.62 if f.kit.get("carga_bebe", false) else 0.5)
	add_child(sp)
	props[f] = {"node": sp, "t": 0.0, "st": "charge"}


const FX_FROM_AURA := {"pasta": "pasta", "paint": "paint", "flame": "fire", "water": "bubble", "rock": "rock", "venom": "venom",
	"feather": "feather", "coin": "coin", "star": "star", "leaf": "leaf", "heart": "heart", "neon": "neon", "wind": "wind", "sound": "note", "claws": "slash", "peace": "peace"}


func _victory_fx(w: Fighter) -> void:
	if w.kit.is_empty():
		return
	var col := ClanSuperPowerSystem.color(w.char_id)
	var fx := String(w.kit.win.get("fx", "star"))
	for i in 4:
		get_tree().create_timer(0.35 + i * 0.45).timeout.connect(func():
			if is_instance_valid(w) and w.state == "victory":
				_power_burst(Vector3(w.pos.x + randf_range(-0.5, 0.5), 1.4 + randf() * 0.6, 0.3), col, fx, 1.3, w.facing))


static var _bmesh := {}
static var _malhas := {}   # formas dos efeitos de pancada, feitas uma vez só (mesmas medidas de antes)


static func _malha(tipo: String, t: float) -> Mesh:
	var k := "%s_%.3f" % [tipo, t]
	if _malhas.has(k):
		return _malhas[k]
	var m: Mesh
	match tipo:
		"bola":
			var sm := SphereMesh.new(); sm.radius = 0.25 * t; sm.height = 0.5 * t; sm.radial_segments = 10; sm.rings = 5; m = sm
		"raio":
			var bm := BoxMesh.new(); bm.size = Vector3(0.06, 0.06, 0.7) * t; m = bm
		"anel_spark":
			var tm := TorusMesh.new(); tm.inner_radius = 0.28; tm.outer_radius = 0.34; tm.rings = 24; tm.ring_segments = 4; m = tm
		"anel_poder":
			var tp := TorusMesh.new(); tp.inner_radius = 0.34; tp.outer_radius = 0.42; tp.rings = 24; tp.ring_segments = 4; m = tp
		"garra":
			var bg := BoxMesh.new(); bg.size = Vector3(0.05, t, 0.02); m = bg
	_malhas[k] = m
	return m


static func _burst_mesh(kind: String) -> Mesh:
	if _bmesh.has(kind):
		return _bmesh[kind]
	var m: Mesh
	match kind:
		"box":
			var b := BoxMesh.new(); b.size = Vector3(0.09, 0.09, 0.09); m = b
		"long":
			var b2 := BoxMesh.new(); b2.size = Vector3(0.035, 0.035, 0.38); m = b2
		"flat":
			var b3 := BoxMesh.new(); b3.size = Vector3(0.14, 0.05, 0.01); m = b3
		"coin":
			var c := CylinderMesh.new(); c.top_radius = 0.06; c.bottom_radius = 0.06; c.height = 0.015; c.radial_segments = 8; m = c
		"prism":
			var p := PrismMesh.new(); p.size = Vector3(0.12, 0.16, 0.03); m = p
		"nhoque":
			var q := QuadMesh.new(); q.size = Vector2(0.27, 0.2); m = q
		"ring":
			var t := TorusMesh.new(); t.inner_radius = 0.05; t.outer_radius = 0.08; t.rings = 10; t.ring_segments = 4; m = t
		_:
			var sp := SphereMesh.new(); sp.radius = 0.06; sp.height = 0.12; sp.radial_segments = 8; sp.rings = 4; m = sp
	_bmesh[kind] = m
	return m


## Efeito de impacto próprio de cada poder (uma nuvem de partículas leves).
func _power_burst(p: Vector3, col: Color, fx: String, size: float, facing: int) -> void:
	match fx:
		"pizza":
			# mordida (marcas de dente) + queijo e ingredientes voando
			_claw_marks(p, facing, 2, true)
			_power_burst(p, Color(1.0, 0.85, 0.3), "pasta", size * 1.2, facing)
			_power_burst(p, Color(0.85, 0.15, 0.08), "splash", size * 0.8, facing)
			_power_burst(p + Vector3(0, 0.1, 0), Color(0.25, 0.65, 0.2), "rock", size * 0.6, facing)
			return
		"nhoque":
			# macarronada do Barolo: fios de espaguete, molho e nhoques voando
			_power_burst(p, col, "pasta", size, facing)
			_power_burst(p, Color(0.85, 0.15, 0.08), "splash", size * 0.6, facing)
			_power_burst(p, Color.WHITE, "nhoque_solto", size, facing)
			return
		"fernet":
			_power_burst(p, Color(0.35, 0.15, 0.05), "splash", size * 1.3, facing)
			_power_burst(p, Color(0.95, 0.88, 0.7), "bubble", size, facing)
			return
		"gelo":
			_power_burst(p, Color(0.75, 0.92, 1.0), "glass", size * 1.4, facing)
			_spark(p, Color(0.7, 0.9, 1.0), size)
			return
		"vidro":
			_power_burst(p, Color(0.85, 0.95, 0.9), "glass", size * 1.2, facing)
			_power_burst(p, Color(0.9, 0.6, 0.2), "splash", size * 0.7, facing)
			return
		"vinil":
			_power_burst(p, Color(0.9, 0.3, 1.0), "note", size * 1.3, facing)
			_power_burst(p, Color(0.5, 0.4, 1.0), "ring", size, facing)
			return
		"slash":
			_claw_marks(p, facing, 2 if size > 1.2 else 1, randf() < 0.5)
			return
		"cross":
			# duas garras cruzadas em X + faíscas de energia
			_claw_marks(p, facing, 1, true)
			_claw_marks(p, facing, 1, false)
			if size > 1.2:
				_claw_marks(p + Vector3(0, 0.15, 0), facing, 1, true)
			_power_burst(p, col, "neon", size * 0.8, facing)
			return
		"ring":
			var ring := MeshInstance3D.new()
			var tm := _malha("anel_poder", 1.0)
			var rm := StandardMaterial3D.new()
			rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			rm.albedo_color = Color(col.r, col.g, col.b, 0.9); rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			ring.mesh = tm; ring.material_override = rm; ring.rotation_degrees = Vector3(90, 0, 0)
			var rroot := Node3D.new(); rroot.position = p; add_child(rroot); rroot.add_child(ring)
			effects.append({"node": rroot, "t": 0.0, "life": 0.45, "mat": rm, "kind": "ring", "grow": 3.2 * size})
			return
	# tipo de partícula: [malha, gravidade, velocidade, quantidade, alinhar]
	var cfgp := {"mesh": "ball", "g": -8.0, "v": 4.5, "n": 14, "align": false, "dir": Vector3(0, 0.5, 1), "spread": 180.0, "life": 0.55}
	match fx:
		"splash", "paint": cfgp.merge({"mesh": "ball", "g": -14.0, "v": 5.0, "n": 18}, true)
		"pasta": cfgp.merge({"mesh": "long", "g": -5.0, "v": 3.5, "n": 12, "life": 0.7}, true)
		"nhoque_solto": cfgp.merge({"mesh": "nhoque", "g": -9.0, "v": 4.2, "n": 9, "dir": Vector3(0, 1, 0.3), "spread": 85.0, "life": 0.85}, true)
		"note": cfgp.merge({"mesh": "prism", "g": 1.5, "v": 2.6, "n": 8, "life": 0.8}, true)
		"venom": cfgp.merge({"mesh": "ball", "g": -3.0, "v": 2.5, "n": 14, "life": 0.8}, true)
		"fire": cfgp.merge({"mesh": "prism", "g": 5.0, "v": 2.5, "n": 16, "life": 0.5}, true)
		"rock": cfgp.merge({"mesh": "box", "g": -16.0, "v": 5.5, "n": 12, "dir": Vector3(0, 1, 0.3), "spread": 70.0}, true)
		"feather", "leaf": cfgp.merge({"mesh": "flat", "g": -1.5, "v": 3.0, "n": 12, "life": 0.9}, true)
		"coin": cfgp.merge({"mesh": "coin", "g": -10.0, "v": 4.5, "n": 12, "dir": Vector3(0, 1, 0.3), "spread": 60.0}, true)
		"bubble": cfgp.merge({"mesh": "ball", "g": 2.0, "v": 2.0, "n": 14, "life": 0.9}, true)
		"star": cfgp.merge({"mesh": "prism", "g": -4.0, "v": 4.0, "n": 12}, true)
		"glass": cfgp.merge({"mesh": "flat", "g": -14.0, "v": 5.0, "n": 16, "life": 0.6}, true)
		"neon": cfgp.merge({"mesh": "long", "g": 0.0, "v": 6.0, "n": 12, "align": true, "life": 0.35}, true)
		"heart", "peace": cfgp.merge({"mesh": "ring" if fx == "peace" else "ball", "g": 1.0, "v": 2.2, "n": 10, "life": 0.8}, true)
		"wind": cfgp.merge({"mesh": "long", "g": 0.0, "v": 7.0, "n": 10, "align": true, "dir": Vector3(-facing, 0, 0), "spread": 25.0, "life": 0.3}, true)
		_: cfgp.merge({"mesh": "long", "align": true}, true)
	var parts := CPUParticles3D.new()
	parts.one_shot = true; parts.emitting = true
	parts.amount = maxi(4, int(float(cfgp.n) * size * Game.fx_scale()))
	parts.lifetime = float(cfgp.life); parts.explosiveness = 0.95
	parts.direction = cfgp.dir; parts.spread = float(cfgp.spread)
	parts.initial_velocity_min = float(cfgp.v) * 0.5 * size; parts.initial_velocity_max = float(cfgp.v) * size
	parts.gravity = Vector3(0, float(cfgp.g), 0)
	parts.angular_velocity_min = -360; parts.angular_velocity_max = 360
	parts.scale_amount_min = 0.7 * size; parts.scale_amount_max = 1.3 * size
	var pk := "%s|%s|%s" % [String(cfgp.mesh), fx if fx in ["paint", "nhoque_solto"] else "", col.to_html()]
	if not _malhas.has(pk):
		var pm := StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.vertex_color_use_as_albedo = fx == "paint"
		pm.albedo_color = Color.WHITE if fx == "paint" else col.lightened(0.15)
		if fx == "nhoque_solto":
			pm.albedo_color = Color.WHITE
			pm.albedo_texture = load("res://assets/img/fx/nhoque.png")
			pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			pm.billboard_keep_scale = true
		var mesh: Mesh = _burst_mesh(String(cfgp.mesh)).duplicate()
		if mesh is PrimitiveMesh:
			(mesh as PrimitiveMesh).material = pm
		_malhas[pk] = mesh
	if fx == "nhoque_solto":
		parts.angle_min = -180.0; parts.angle_max = 180.0
		parts.scale_amount_min = 0.7 * minf(size, 1.3); parts.scale_amount_max = 1.15 * minf(size, 1.3)   # não tapa a luta
	parts.mesh = _malhas[pk]
	if fx == "paint":
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
		gr.colors = PackedColorArray([Color(1, 0.2, 0.2), Color(1, 0.7, 0.1), Color(1, 1, 0.2), Color(0.3, 0.9, 0.3), Color(0.2, 0.5, 1), Color(0.7, 0.3, 1)])
		parts.color_initial_ramp = gr
	var fade := Curve.new(); fade.add_point(Vector2(0, 1)); fade.add_point(Vector2(1, 0.2))
	parts.scale_amount_curve = fade
	parts.particle_flag_align_y = bool(cfgp.align)
	parts.position = p
	add_child(parts)
	get_tree().create_timer(float(cfgp.life) + 0.4).timeout.connect(parts.queue_free)


func _screen_flash(a: float) -> void:
	if flash_rect == null:
		return
	flash_rect.color.a = a
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, 0.18)


var _popup_tw: Tween


func _popup(text: String, col: Color, dura := 0.8) -> void:
	# um aviso novo não pode ser apagado pelo sumiço do anterior
	if _popup_tw and _popup_tw.is_valid(): _popup_tw.kill()
	special_label.text = text
	# frase cantada comprida: letra menor para caber numa linha só, sem cobrir os lutadores
	special_label.add_theme_font_size_override("font_size", 52 if text.length() <= 34 else maxi(34, int(52.0 * 34.0 / text.length())))
	special_label.add_theme_color_override("font_color", col)
	special_label.modulate.a = 1.0
	_popup_tw = create_tween()
	_popup_tw.tween_interval(dura)
	_popup_tw.tween_property(special_label, "modulate:a", 0.0, 0.4)


func _spark(p: Vector3, col: Color, size: float) -> void:
	var root := Node3D.new(); root.position = p
	add_child(root)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = col
	var flash := MeshInstance3D.new()
	flash.mesh = _malha("bola", size); flash.material_override = m
	root.add_child(flash)
	for i in 6:
		var ray := MeshInstance3D.new()
		ray.mesh = _malha("raio", size); ray.material_override = m
		ray.rotation = Vector3(randf() * TAU, randf() * TAU, 0)
		root.add_child(ray)
	effects.append({"node": root, "t": 0.0, "life": 0.22, "mat": m, "kind": "spark"})
	# anel de impacto
	var ring := MeshInstance3D.new()
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(col.r, col.g, col.b, 0.9)
	rm.emission_enabled = true; rm.emission = col; rm.emission_energy_multiplier = 2.0
	ring.mesh = _malha("anel_spark", 1.0); ring.material_override = rm
	ring.rotation_degrees = Vector3(90, 0, 0)
	var rroot := Node3D.new(); rroot.position = p; add_child(rroot); rroot.add_child(ring)
	effects.append({"node": rroot, "t": 0.0, "life": 0.3, "mat": rm, "kind": "ring", "grow": 2.6 * size})
	# faíscas
	var parts := CPUParticles3D.new()
	parts.one_shot = true; parts.emitting = true
	parts.amount = int(18 * size * Game.fx_scale()) + 4
	parts.lifetime = 0.45; parts.explosiveness = 1.0
	parts.direction = Vector3(0, 0.4, 1); parts.spread = 180
	parts.initial_velocity_min = 3.0; parts.initial_velocity_max = 7.5
	parts.gravity = Vector3(0, -9, 0)
	parts.scale_amount_min = 0.5; parts.scale_amount_max = 1.2
	# a faísca não muda depois de criada: a mesma (forma e cor) serve para todas as pancadas dessa cor
	var qk := "faisca_" + col.to_html()
	if not _malhas.has(qk):
		var qm := BoxMesh.new(); qm.size = Vector3(0.03, 0.03, 0.16)
		var pm := StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.albedo_color = col.lightened(0.3)
		pm.emission_enabled = true; pm.emission = col; pm.emission_energy_multiplier = 3.0
		qm.material = pm
		_malhas[qk] = qm
	parts.mesh = _malhas[qk]
	parts.particle_flag_align_y = true
	parts.position = p
	add_child(parts)
	get_tree().create_timer(0.8).timeout.connect(parts.queue_free)
	if size >= 1.4:
		_screen_flash(0.18 if size < 2.0 else 0.35)


## marcas de arranhão: três riscos paralelos que aparecem no ponto do golpe
func _claw_marks(p: Vector3, facing: int, sets: int, upward: bool) -> void:
	for st in sets:
		var root := Node3D.new(); root.position = p + Vector3(0.12 * st * facing, 0.1 * st, 0.35)
		add_child(root)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.95, 0.75)
		m.emission_enabled = true; m.emission = Color(1.0, 0.6, 0.15); m.emission_energy_multiplier = 3.0
		var ang := (-35.0 if not upward else 35.0) * facing
		for i in 3:
			var mi := MeshInstance3D.new()
			mi.mesh = _malha("garra", 0.75 - absf(i - 1) * 0.15); mi.material_override = m
			mi.position = Vector3((i - 1) * 0.13, 0, 0)
			root.add_child(mi)
		root.rotation_degrees = Vector3(0, 0, ang)
		effects.append({"node": root, "t": 0.0, "life": 0.38, "mat": m, "kind": "claw"})


func _on_projectile(f: Fighter, atk: Dictionary) -> void:
	if net_host:
		Net.send_event(["proj", _fi(f), atk])
	# poder exclusivo do lutador (forma, cor e trajetória próprias)
	var pw := Powers.get_for(f.char_id)
	if atk.has("pshape") or atk.has("pmotion") or atk.has("pcolor"):
		pw = pw.duplicate()
		pw["shape"] = String(atk.get("pshape", pw.shape)); pw["motion"] = String(atk.get("pmotion", pw.motion))
		if atk.has("pcolor"): pw["color"] = atk.pcolor
	if atk.get("trap", false):
		pw = pw.duplicate(); pw["motion"] = "trap"; pw["shape"] = "paint"
	var motion: String = pw.motion
	if pw.get("sing", false):
		Sfx.play("music_menu" if f.char_id == "curumim" else "screech", 1.6, 0.35)
	var n := 3 if motion == "spread" else 1
	for k in n:
		_spawn_power(f, atk, pw, k, n)


func _spawn_power(f: Fighter, atk: Dictionary, pw: Dictionary, k: int, n: int) -> void:
	var motion: String = pw.motion
	var col: Color = pw.color
	var node := Powers.build(pw.shape, col, f.facing)
	add_child(node)
	var psize: float = float(atk.get("psize", 1.0)) * (0.75 if n > 1 else 1.0)
	node.scale = Vector3.ONE * psize
	var light := OmniLight3D.new(); light.light_color = col; light.light_energy = 1.4; light.omni_range = 2.6
	node.add_child(light)
	var spd: float = float(atk.get("pspeed", 8.0))
	var y: float = float(atk.get("py", 1.2))
	var vy := 0.0
	match motion:
		"beam": spd *= 1.7
		"ground": y = 0.32; spd *= 0.85
		"arc":
			# arremesso em curva calculado para cair em cima do adversário (perto ou longe)
			y = 1.5; spd *= 0.75
			var tgt: Fighter = p2 if f == p1 else p1
			var dist := absf(tgt.pos.x - f.pos.x) - 0.9
			var tfly := clampf(dist / spd, 0.3, 1.3)
			vy = ((1.0 - y) + 0.5 * 11.0 * tfly * tfly) / tfly
		"spread": y = 1.2 + (k - 1) * 0.42; spd *= 0.9 + k * 0.08
		"boomerang": spd *= 1.1
		"trap": y = 0.08; spd = 0.0
		"vortex": y = 1.0; spd = 6.0
		"capzone": y = 0.9; spd = 0.0
		"mare": y = 1.0; spd = 6.4
		"rugido": y = 1.15; spd = 5.5
		"loop": y = 0.1; spd = 0.0
		"rola": y = float(atk.get("py", 0.6))
		"fogo": y = 0.62   # onda de fogo rente ao chão (Drink Flamejante)
	var a2 := atk.duplicate()
	if pw.get("hypno", false):
		a2["hypno"] = true
	next_proj_id += 1
	var pr := {"id": next_proj_id, "node": node, "x": f.pos.x + f.facing * 0.9, "y": y, "vy": vy, "dir": float(f.facing), "owner": f, "atk": a2,
		"life": 2.6 * 8.0 / maxf(spd, 4.0), "speed": spd, "r": 0.24 * psize, "motion": motion, "t": 0.0,
		"x0": f.pos.x, "back": false, "wobble": atk.get("wobble", false), "shape": pw.shape, "col": col}
	if motion == "boomerang": pr.life = 3.0
	if motion == "trap":
		pr.life = 3.5; pr.x = f.pos.x + f.facing * 1.8; pr.r = 0.45
		node.scale = Vector3(2.2, 0.35, 1.4) * psize
	if motion == "vortex":
		pr.life = 2.4; pr.r = 0.5; pr["stopped"] = false
	if motion == "mare":
		pr.life = 1.5; pr.r = 0.55; pr["lado"] = f.facing
		Sfx.play("onda", 1.0, 1.0); shake = maxf(shake, 0.2)
	if motion == "loop": SankaFX.loop_nasce(self, pr, f)
	if motion == "fogo":
		pr.life = 0.75; pr.r = 0.42
	if motion == "rugido":
		# alcance curto: uns 2,5 m na frente do Lucas
		pr.life = 0.32; pr.r = 0.55; pr.x = f.pos.x + f.facing * 0.7
		Sfx.play("rugido", 1.0, 1.25); shake = maxf(shake, 0.22)
		# a onda desenhada corre sozinha até o fim, mesmo depois de acertar
		var ru := Powers.sprite("rugido", 1.9); add_child(ru); ru.flip_h = f.facing < 0
		var rx: float = f.pos.x; var rf := float(f.facing)
		var tr := create_tween()
		tr.tween_method(func(u: float):
			ru.position = Vector3(rx + rf * (0.75 + 1.5 * u), 1.25, 0.35)
			ru.scale = Vector3.ONE * (0.55 + 0.75 * u); ru.modulate.a = clampf((1.0 - u) / 0.4, 0.0, 1.0), 0.0, 1.0, 0.5)
		tr.tween_callback(ru.queue_free)
	if motion == "capzone":
		# a garrafa aparece na frente, onde o adversário está (até 2,6 m)
		var tg: Fighter = p2 if f == p1 else p1
		var d := clampf((tg.pos.x - f.pos.x) * f.facing, 1.0, 2.6)
		pr.x = f.pos.x + f.facing * d; pr.life = 0.55; pr.r = 0.6
		node.scale = Vector3.ONE * 1.6 * psize
		Sfx.play("bottle", 0.8, 0.9)
	node.position = Vector3(pr.x, pr.y, 0.2)
	projectiles.append(pr)


func _update_projectiles(dt: float) -> void:
	var dead := []
	for pr in projectiles:
		pr.life -= dt
		pr.t += dt
		var mo: String = pr.get("motion", "straight")
		if mo == "boomerang" and not pr.back and absf(pr.x - float(pr.x0)) > 4.6:
			pr.back = true; pr.dir = -pr.dir   # volta para quem jogou
		if mo == "boomerang" and pr.back and absf(pr.x - pr.owner.pos.x) < 0.5:
			pr.life = 0
		if mo == "vortex" and not pr.stopped and absf(pr.x - float(pr.x0)) > 3.2:
			# o disco para e vira um redemoinho de som que puxa o adversário
			pr.stopped = true; pr.speed = 0.0; pr.life = 1.6
			Sfx.play("scratch", 1.0, 0.9)
		if mo == "vortex" and pr.stopped:
			var tv: Fighter = p2 if pr.owner == p1 else p1
			if absf(tv.pos.x - pr.x) < 5.5 and tv.state not in ["knockdown", "getup", "captured", "superhit"] and not net_guest:
				tv.pos.x = move_toward(tv.pos.x, pr.x, 3.4 * dt)
			if int(pr.t * 10.0) % 3 == 0 and int((pr.t - dt) * 10.0) % 3 != 0:
				_power_burst(Vector3(pr.x, pr.y, 0.25), pr.col, "ring", 1.3, int(pr.dir))
		if mo not in ["trap", "capzone"]:
			pr.x += pr.dir * pr.speed * dt
		if mo == "arc":
			pr.vy -= 11.0 * dt; pr.y += pr.vy * dt
			if pr.y < 0.15:
				pr.life = 0; _spark(Vector3(pr.x, 0.2, 0.3), pr.col, 1.0)
		var wob: float = sin(pr.life * 6.0) * 0.45 if pr.get("wobble", false) else sin(pr.life * 15.0) * 0.05
		if mo == "wave": wob = sin(pr.t * 9.0) * 0.38
		if mo in ["ground", "beam", "mare", "rugido", "fogo", "loop", "corda", "agulha", "rola", "reto", "pd"]: wob = 0.0
		if mo == "fogo":
			var ac := clampf(pr.t / 0.15, 0.0, 1.0) * clampf(pr.life / 0.15, 0.2, 1.0)
			pr.node.scale = Vector3((0.95 + 0.07 * sin(pr.t * 31.0)) , ac * (1.0 + 0.12 * sin(pr.t * 43.0)), 1.0)
			if int(pr.t * 18.0) != int((pr.t - dt) * 18.0): _spark(Vector3(pr.x - pr.dir * 0.4, 0.15, 0.3), Color(1.0, 0.55, 0.12), 0.8)
		pr.node.position = Vector3(pr.x, pr.y + wob, 0.2)
		var shp := String(pr.get("shape", ""))
		if shp == "mare":
			_mare_anima(pr, dt)
		elif shp == "rugido":
			pass   # a onda é desenhada em _spawn_power
		elif shp.begins_with("img:"):
			if pr.atk.has("cm"): ComandoFX.projetil(self, pr, dt)
			elif mo in ["corda", "loop", "torta"]: SankaFX.projetil(self, pr, dt)
			elif mo == "agulha": MillyFX.projetil(self, pr, dt)
			elif mo == "pd": TodosFX.projetil(self, pr, dt)
			elif mo not in ["capzone", "fogo"]:
				pr.node.rotation.z += dt * (9.0 if shp != "img:pizza" else 4.0) * -pr.dir
		else:
			match shp:
				"ring", "roar", "sound", "peace", "coin", "claw", "slashes", "heart", "laser", "bolt", "wave", "jato": pr.node.rotation.y = 0.0
				"banana", "lasso", "star":
					pr.node.rotation.z += dt * 14.0 * pr.dir
				"ball", "rock":
					pr.node.rotation.z -= dt * 10.0 * pr.dir
				_: pr.node.rotation.x += dt * 8.0
		if mo == "ground" and int(pr.t * 20.0) % 3 == 0:
			_spark(Vector3(pr.x - pr.dir * 0.3, 0.1, 0.3), Color(0.8, 0.7, 0.5), 0.4)
		var target: Fighter = p2 if pr.owner == p1 else p1
		var hit_now := false
		if target.model and target.model.has_bones():
			hit_now = absf(target.dodge_z) < 0.4 and target.touches(Vector3(pr.x, pr.node.position.y, 0), float(pr.get("r", 0.22)), target)
		else:
			var py: float = pr.node.position.y
			var top := 1.0 if target.state == "crouch" else 1.75   # agachado, o projétil alto passa por cima
			hit_now = absf(pr.x - target.pos.x) < 0.45 + float(pr.get("r", 0.22)) * 0.5 and py - float(pr.get("r", 0.22)) < target.pos.y + top and py + 0.3 > target.pos.y and absf(target.dodge_z) < 0.4
		if mo == "loop": hit_now = SankaFX.loop_acerta(pr, dt, target)
		if net_guest:
			hit_now = false   # quem decide o acerto é o celular de quem criou a sala
		if hit_now and mo in ["mare", "rugido"] and target.pos.y > (1.0 if mo == "mare" else 0.45):
			hit_now = false   # pulando alto, passa por cima da onda
		if hit_now and mo == "trap" and target.pos.y > 0.3:
			hit_now = false   # pulando por cima da armadilha
		if hit_now:
			var res := target.receive_hit(pr.owner, pr.atk)
			if res == "reflect":
				# devolvido pela defesa especial: volta contra quem jogou
				pr.dir = -pr.dir; pr.owner = target; pr.life = maxf(pr.life, 1.5)
				_power_burst(Vector3(pr.x, pr.y, 0.3), ClanSuperPowerSystem.color(target.char_id), "ring", 1.0, target.facing)
				continue
			if res != "whiff":
				_on_struck(pr.owner, target, res, pr.atk, Vector3(pr.x, pr.y, 0.3))
				if mo != "loop": pr.life = 0
		for other in projectiles:
			if mo in ["trap", "capzone", "rugido", "loop"] or other.get("motion", "") in ["trap", "capzone", "rugido", "loop"]: continue
			if other != pr and other.owner != pr.owner and absf(other.x - pr.x) < 0.5:
				pr.life = 0; other.life = 0
				_spark(Vector3(pr.x, pr.y, 0.3), Color.WHITE, 1.2)
		if pr.life <= 0 or absf(pr.x) > 12:
			dead.append(pr)
	for d in dead:
		if net_host: Net.send_event(["proj_end", d.get("id", -1)])
		d.node.queue_free()
		projectiles.erase(d)


func _update_effects(dt: float) -> void:
	var dead := []
	for e in effects:
		e.t += dt
		var k: float = e.t / e.life
		if e.kind == "ring":
			e.node.scale = Vector3.ONE * (0.3 + k * float(e.grow))
			e.node.look_at(cam.global_position, Vector3.UP)
		elif e.kind == "claw":
			e.node.scale = Vector3(1.0, minf(1.0, k * 6.0), 1.0)   # o risco "corre" rápido e some devagar
		else:
			e.node.scale = Vector3.ONE * (0.4 + k * 1.6)
		e.mat.albedo_color.a = 1.0 - k
		if k >= 1.0:
			dead.append(e)
	for d in dead:
		d.node.queue_free()
		effects.erase(d)
	if combo_show_t > 0:
		combo_show_t -= dt
		if combo_show_t <= 0:
			combo_label.text = ""
	if vidas_lbl:
		vidas_lbl.text = "FUDJANGO — CHEFÃO FINAL" if p2.vidas <= 1 else "FUDJANGO — %d VIDAS" % p2.vidas
	# música própria do super (ex.: o Evilásio joga capoeira e entra a roda de capoeira)
	for f in [p1, p2]:
		var mu := String(f.kit.get("ult", {}).get("musica", ""))
		if mu != "" and f.state == "super" and Sfx.streams.has(mu):
			if Sfx.current_music != mu and Sfx.current_music != "":
				Sfx.music(mu)
			musica_super_t = 7.0; musica_super = mu
	if musica_super_t > 0.0:
		musica_super_t -= dt
		# volta a música do cenário (só se ainda estiver tocando a do super)
		if musica_super_t <= 0.0 and arena_music != "" and Sfx.current_music == musica_super:
			Sfx.music(arena_music)
	# escurece a tela na Fúria
	var cine := p1.cinematic or p2.cinematic or (p1.state == "super" and p1.super_step == 0) or (p2.state == "super" and p2.super_step == 0)
	# no Farol do Lucas o céu de pôr do sol faz esse papel (a tela escura apagaria a luz)
	for q in caps:
		if caps[q].kind in ["farol", "drinque", "udrink", "chumana"] or PoderesFX.captura(caps[q].kind) != null: cine = false
	var escuro := 0.38 if cine else (0.2 if fatal_cena and is_instance_valid(fatal_cena) and fatal_cena.etapa != "fim" else 0.0)
	darken.color.a = lerpf(darken.color.a, escuro, 1.0 - exp(-8.0 * dt))


# ================================================================ emoção no supremo (5.10.70)
var emo_tela: EmocaoFX
var emo_sup := {}      # lutador -> true enquanto a cena do supremo dele está acontecendo
var emo_bate := 0.0
## Supremo com emoção: quem ataca junta a força antes de ir; na cena o coração bate e as bordas escurecem; a última
## pancada tem quadro de impacto e câmera lenta; depois ele recupera o fôlego. Só visual e som: dano e tempos iguais.
func _emocao_super(dt: float) -> void:
	if sim_mode or emo_tela == null or phase != "fight" and emo_sup.is_empty(): return
	var em_cena := false
	for a in [p1, p2]:
		var d: Fighter = a.opponent
		if a.state == "super" and a.super_step == 0 and not a.cinematic:
			a.model.sente("raiva", 0.12)
		if a.cinematic:
			em_cena = true
			if not emo_sup.has(a):
				emo_sup[a] = true; emo_bate = 0.0
				Sfx.play("em_grave", 1.0, 0.8); emo_tela.impacto(0.05)
		elif emo_sup.has(a):
			emo_sup.erase(a)
			if a.state == "idle": a.model.sente("folego", 1.0)
		if emo_sup.has(a) and d and d.state == "knockdown" and not emo_sup.get("fim", false):
			emo_sup["fim"] = true   # a pancada decisiva
			emo_tela.impacto(0.08); shake = maxf(shake, 0.5); cam_punch = maxf(cam_punch, 0.3)
			Sfx.play("em_grave", 0.85, 1.0)
			if not online and slow_t <= 0.0: slow = 0.35; slow_t = 0.4
	if em_cena:
		emo_tela.clima(0.22, 0.45)
		emo_bate -= dt
		if emo_bate <= 0.0 and not emo_sup.has("fim"): emo_bate = 0.75; emo_tela.bate_coracao(0.6)
	else:
		emo_sup.clear(); emo_bate = 0.0
		if fatal_cena == null: emo_tela.clima(0.0, 0.0)


# ================================================================ câmera
## Câmera do supremo por estilo: [giro extra, altura, distância, lado (-1 = do outro lado)].
const CAM_SUPER := {
	"rapido": [0.04, -0.1, -0.2, 1.0],      # mais perto e baixa, acompanha a velocidade
	"pesado": [0.0, 0.35, 0.3, 1.0],        # mais alta e afastada, mostra o peso
	"acrobatico": [0.05, 0.5, 0.0, 1.0],    # de cima, acompanha os saltos
	"tecnico": [0.0, 0.0, 0.0, 1.0],        # a câmera de antes
	"imprevisivel": [0.06, 0.15, -0.1, -1.0],   # do outro lado
}
const CAM_SUPER_MAX := 0.35   # cerca de 20 graus


func _update_camera(dt: float) -> void:
	var mid := (p1.pos.x + p2.pos.x) * 0.5
	var sep := absf(p1.pos.x - p2.pos.x)
	var target_pos := Vector3(mid, 1.55, clampf(3.9 + sep * 0.6, 4.6, 8.6))
	var target_look := Vector3(mid, 1.08 + maxf(p1.pos.y, p2.pos.y) * 0.3, 0)
	var speed := 5.0
	var sf: Fighter = p1 if p1.cinematic else (p2 if p2.cinematic else null)
	if phase == "present":
		var pf: Fighter = p1 if phase_t < 1.85 else p2
		var hh: float = pf.model.sprite_h * 0.8 if pf.model.is_sprite else 1.6
		var head := Vector3(pf.pos.x, hh, 0)
		var drift := (phase_t if pf == p1 else phase_t - 1.85) * 0.12
		target_pos = head + Vector3(0.35 * pf.facing * -1.0 + drift * pf.facing, 0.05, 1.7 - drift)
		target_look = head + Vector3(0, -0.05, 0)
		speed = 5.5 if phase_t > 0.2 else 40.0
	elif sf and sf.super_step == Fighter.SUPER_APOIO and caps.has(sf.opponent) and caps[sf.opponent].kind == "farol":
		# O Farol: plano aberto com os dois músicos, o farol atrás e o adversário; fecha um pouco no golpe final
		var tf: float = caps[sf.opponent].t
		var xm := (float(caps[sf.opponent].get("ap_x", sf.pos.x)) + sf.opponent.pos.x) * 0.5
		var perto := clampf((tf - 4.4) / 0.6, 0.0, 1.0)
		target_pos = Vector3(xm + sf.facing * (0.5 - 0.16 * tf), 1.45, 6.3 - 0.12 * tf - 0.5 * perto)
		target_look = Vector3(xm, 1.75, 0)
		speed = 3.5
	elif sf and sf.super_step == Fighter.SUPER_APOIO and caps.has(sf.opponent) and caps[sf.opponent].kind == "drinque":
		# Coqueteleira Gigante: perto no gole e na garrafada, aberto para a coqueteleira, perto de novo na taça
		var td: float = caps[sf.opponent].t
		var xo := sf.opponent.pos.x
		var plano := [Vector3((sf.pos.x + xo) * 0.5, 1.35, 3.2), Vector3((sf.pos.x + xo) * 0.5, 1.85, 5.3), Vector3(lerpf(sf.pos.x, xo, 0.45), 1.55, 4.3), Vector3(lerpf(sf.pos.x, xo, 0.72), 1.75, 4.1)]
		var np := 0 if td < DR_FORTE + 0.35 else (1 if td < DR_GIRA else (2 if td < DR_SERVE - 0.1 else 3))
		var cp: Vector3 = plano[np]
		target_pos = Vector3(cp.x + sf.facing * 0.25, cp.y + 0.1, cp.z)
		target_look = Vector3(cp.x, cp.y, 0)
		speed = 5.0
	elif sf and sf.super_step == Fighter.SUPER_APOIO and caps.has(sf.opponent) and caps[sf.opponent].kind in ["udrink", "chumana"]:
		var pc := BarmanFX.camera(caps[sf.opponent].kind, caps[sf.opponent].t, sf.pos.x, sf.opponent.pos.x)
		target_look = pc[0]; target_pos = pc[0] + Vector3(sf.facing * 0.2, 0.1, pc[1])
		speed = 5.0
	elif sf and sf.super_step == Fighter.SUPER_APOIO and caps.has(sf.opponent) and PoderesFX.captura(caps[sf.opponent].kind) != null:
		var ps: Array = PoderesFX.captura(caps[sf.opponent].kind).camera(caps[sf.opponent].kind, caps[sf.opponent].t, sf.pos.x, sf.opponent.pos.x)
		target_look = ps[0]; target_pos = ps[0] + Vector3(sf.facing * 0.2, 0.1, ps[1])
		speed = 5.0
	elif sf and sf.super_step == Fighter.SUPER_APOIO:
		# Super com parceiro de apoio: a câmera chega perto do disco e do parceiro e gira devagar
		var ce := Vector3(lerpf(sf.pos.x, sf.opponent.pos.x, 0.7), 1.1, 0)
		var ang2 := 0.1 + sf.state_t * 0.06
		target_pos = ce + Vector3(sin(ang2) * 4.1 * sf.facing, 0.5, cos(ang2) * 4.1)
		target_look = ce
		speed = 4.0
	elif sf:
		var ph := float(sf.super_step)
		var ang := (0.4 + ph * 0.25) if not sf.model.is_sprite else (0.12 + ph * 0.03)
		var c := Vector3((sf.pos.x + sf.opponent.pos.x) * 0.5, 1.2, 0)
		# cada estilo filma o supremo de um jeito (giro no máximo 20 graus: o desenho é plano)
		var cs: Array = CAM_SUPER.get(CombatData.style_id(sf.char_id), [0.0, 0.0, 0.0, 1.0])
		if sf.model.is_sprite:
			ang = minf(ang + float(cs[0]), CAM_SUPER_MAX)
		var lado := float(sf.facing) * float(cs[3])
		target_pos = c + Vector3(sin(ang) * (3.2 + float(cs[2])) * lado, 0.6 + ph * 0.05 + float(cs[1]), cos(ang) * (3.2 + float(cs[2])))
		target_look = c
		speed = 4.0
	elif fatal_cena and is_instance_valid(fatal_cena) and not fatal_cena.camera().is_empty():
		var fc: Array = fatal_cena.camera()
		target_pos = fc[0]; target_look = fc[1]; speed = float(fc[2])
	elif not baile.is_empty():
		# plano aberto: o cantor, o adversário dançando e a plateia atrás
		var xb: float = (baile.w.pos.x * 0.55 + baile.sp.position.x * 0.45 + baile.sp.position.x + baile.w.facing * 1.9) * 0.5
		target_pos = Vector3(xb + sin(float(baile.t) * 0.5) * 0.35, 1.35, 4.7 - minf(float(baile.t) * 0.08, 0.5))
		target_look = Vector3(xb, 1.05, 0)
		speed = 3.5
	elif phase == "match_end" or (phase == "round_end"):
		var w: Fighter = p1 if p1.state == "victory" else p2
		target_pos = Vector3(w.pos.x + w.facing * 0.7, 1.55, 3.6)
		target_look = Vector3(w.pos.x, 1.25, 0)
		speed = 2.5
	elif phase == "ko":
		var l: Fighter = p1 if p1.ko or p1.hp < p2.hp else p2
		target_pos = Vector3(l.pos.x, 1.3, 4.5)
		target_look = Vector3(l.pos.x, 0.6, 0)
		speed = 3.0
	if festa or cocos:
		var fc: Array = festa.camera() if festa else cocos.camera()
		if not fc.is_empty():
			target_pos = fc[0]; target_look = fc[1]; speed = float(fc[2])
	if cam_punch > 0.0 and phase == "fight":
		# aproximação rápida da câmera no especial
		cam_punch = maxf(cam_punch - dt, 0.0)
		target_pos.z -= 1.4 * cam_punch / 0.35
	cam_pos = cam_pos.lerp(target_pos, 1.0 - exp(-speed * dt))
	cam_look = cam_look.lerp(target_look, 1.0 - exp(-speed * 1.3 * dt))
	var sh := Vector3.ZERO
	if shake > 0:
		shake = maxf(0, shake - dt)
		sh = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.35
	cam.position = cam_pos + sh
	cam.look_at(cam_look + sh * 0.5, Vector3.UP)


var ult_pronto := [false, false]   # aviso "SUPREMO PRONTO!" já mostrado nesta barra cheia


func _update_hud(dt: float) -> void:
	# avisa uma vez quando a barra do jogador enche: o ULT já sai
	for i in 2:
		var f: Fighter = p1 if i == 0 else p2
		var humano: bool = (i == 0 and p1_ai == null) or (i == 1 and versus)
		var cheio := f.energy >= Fighter.MAX_EN
		if cheio and not ult_pronto[i] and humano and not sim_mode and phase == "fight":
			_popup("SUPREMO PRONTO! (ULT)", Color(1.0, 0.6, 0.1))
		ult_pronto[i] = cheio
	hp_trail[0] = maxf(p1.hp, hp_trail[0] - 300 * dt) if hp_trail[0] > p1.hp else p1.hp
	hp_trail[1] = maxf(p2.hp, hp_trail[1] - 300 * dt) if hp_trail[1] > p2.hp else p2.hp
	hud.queue_redraw()


# ================================================================ pausa e resultado
func _show_online_result(won: bool) -> void:
	if autotest:
		result_panel = Control.new()
		print("NET_RESULT papel=%s placar=%s vida_p1=%d vida_p2=%d golpes_do_convidado=%d/%d estados_recebidos=%d" % [Net.role, wins, p1.hp, p2.hp, p2.stat_hit, p2.stat_try, states_recv])
		await get_tree().create_timer(1.0).timeout
		get_tree().quit()
		return
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.55); UI.full_rect(bg)
	var c := CenterContainer.new(); UI.full_rect(c); bg.add_child(c)
	var pnl := UI.panel(); c.add_child(pnl)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 16); pnl.add_child(v)
	var me: Fighter = _fx(me_idx)
	var t := UI.label("VOCÊ VENCEU!" if won else "VOCÊ PERDEU", 60, UI.ORANGE if won else Color(0.7, 0.7, 0.8), true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	v.add_child(UI.label("%s  %d x %d  %s" % [p1.data.name, wins[0], wins[1], p2.data.name], 26))
	if net_host:
		rede_btn = UI.button("Revanche")
		rede_btn.pressed.connect(func():
			if not Net.amigo_na_sala():
				_on_peer_left(); return
			Net.send_begin(Game.match_cfg)
			Game.goto("fight"))
		v.add_child(rede_btn)
	rede_lbl = UI.label("" if net_host else "Quem criou a sala pode pedir revanche...", 22, Color(0.8, 0.9, 1.0))
	rede_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(rede_lbl)
	var b2 := UI.button("Sair da sala"); b2.pressed.connect(func(): Net.stop(); Game.goto("menu")); v.add_child(b2)
	result_panel = bg; layer.add_child(bg)
	if not Net.amigo_na_sala():
		_on_peer_left()   # o amigo já tinha saído
	if won: Game.vibrate(120)


func _toggle_pause() -> void:
	if result_panel:
		return
	if online:
		# em rede não dá para pausar: só sair
		if pause_panel:
			pause_panel.queue_free(); pause_panel = null
			return
		var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.5); UI.full_rect(bg)
		var c := CenterContainer.new(); UI.full_rect(c); bg.add_child(c)
		var pnl := UI.panel(); c.add_child(pnl)
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); pnl.add_child(v)
		v.add_child(UI.label("Jogo em rede (a luta continua)", 26, UI.ORANGE))
		var b1 := UI.button("Voltar à luta"); b1.pressed.connect(_toggle_pause); v.add_child(b1)
		var b2 := UI.button("Sair da sala"); b2.pressed.connect(func(): Net.stop(); Game.goto("menu")); v.add_child(b2)
		pause_panel = bg; layer.add_child(bg)
		return
	paused = not paused
	if paused:
		pause_panel = _make_pause()
		layer.add_child(pause_panel)
	elif pause_panel:
		pause_panel.queue_free(); pause_panel = null
	_tapa_toques()


## botão voltar do celular: abre ou fecha a pausa (com o resultado na tela, volta ao menu)
func voltar() -> void:
	if result_panel:
		if online: Net.stop()   # sai da sala de verdade: uma revanche não puxa mais de volta
		Game.goto("menu")
	else:
		_toggle_pause()


func _make_pause() -> Control:
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.6); UI.full_rect(bg)
	var c := CenterContainer.new(); UI.full_rect(c); bg.add_child(c)
	var p := UI.panel(); c.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); p.add_child(v)
	var t := UI.label("PAUSA", 56, UI.ORANGE, true); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var data := CharDB.get_char(cfg.player)
	var moves := "Combos: A-A-X  |  A-B-Y  |  A-X-X  |  ↓X-A  |  no ar A-X\n"
	for mv in ClanSuperPowerSystem.move_list(cfg.player):
		moves += "%s: %s\n" % [mv[0], mv[1]]
	var pn := Apoio.parceiro_na_luta(p1)
	if pn != "": moves += "Auxiliar (especiais, socorro com pouca vida e fatality): %s\n" % String(CharDB.get_char(pn).name).capitalize()
	moves += "Golpes médios: → + A soco médio  |  → + X chute médio\n"
	moves += "Corrida: frente, frente  |  Recuo rápido: trás, trás\n"
	moves += "Contra-golpe: acertar quando ele começa um golpe  |  Punição: acertar quando ele erra\n"
	moves += "Contra-ataque: DEFESA no momento do golpe\nEsquiva: DEFESA e direção juntas (no mesmo toque)\nDois botões juntos: sai o mais forte (ULT, TRF, SP, B/Y, A/X)"
	var ml := UI.label(moves, 20)
	# a lista rola com o dedo; os botões ficam sempre à vista embaixo
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(ml)
	v.add_child(sc)
	sc.custom_minimum_size = Vector2(ml.get_combined_minimum_size().x + 16.0, minf(ml.get_combined_minimum_size().y, 440.0))
	var linha := HBoxContainer.new(); linha.add_theme_constant_override("separation", 14)
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(linha)
	var b1 := UI.button("Continuar", 26, 250); b1.pressed.connect(_toggle_pause); linha.add_child(b1)
	var b2 := UI.button("Recomeçar luta", 26, 250); b2.pressed.connect(func(): Game.goto("fight")); linha.add_child(b2)
	var b3 := UI.button("Sair para o menu", 26, 250); b3.pressed.connect(func(): Game.goto("menu")); linha.add_child(b3)
	return bg


func _show_result() -> void:
	var won: bool = stats.won
	if sim_mode:
		print("SIM_RESULT won=%s wins=%s rounds=%d time=%.1f specials=%d p1hp=%d p2hp=%d p1 normals %d/%d p2 normals %d/%d" % [won, wins, round_n, stats.fight_time, stats.specials_hit, p1.hp, p2.hp, p1.stat_hit, p1.stat_try, p2.stat_hit, p2.stat_try])
		get_tree().quit()
		return
	var mode: String = cfg.mode
	if mode == "online":
		_show_online_result(won)
		return
	if mode != "versus":
		if won:
			Game.progress.total_wins += 1
		else:
			Game.progress.total_losses += 1
	var title := "VITÓRIA!" if won else "DERROTA"
	if mode == "versus":
		title = "JOGADOR 1 VENCEU!" if won else "JOGADOR 2 VENCEU!"
	var msg := ""
	var mission_ok := false
	var winner: Fighter = p1 if won else p2
	var quotes: Array = [frase_canto] if frase_canto != "" else winner.data.win_quotes   # cantando: a frase do canto
	msg = "\"%s\"" % quotes[randi() % quotes.size()]
	var next_label := ""
	var next_action := Callable()
	var premio_botoes: Array = []   # Torneio: [texto, ação] de cada prêmio
	var skip_label := ""
	var skip_action := Callable()
	if mode == "story":
		var wi: int = cfg.world
		var world: Dictionary = StoryDB.WORLDS[wi]
		mission_ok = StoryDB.check_mission(world, stats)
		if mission_ok:
			StoryDB.mark_done(wi)
			title = "MISSÃO CUMPRIDA!"
			# a história continua de onde a luta parou: cena depois da vitória e, então, o mapa (ou o bônus)
			next_label = "CONTINUAR A HISTÓRIA ▶"
			next_action = func(): _cena_depois(wi, "story_map", {"just_cleared": wi}, "CONTINUAR ▶")
			if StoryDB.bonus_after(wi):
				# a cada 4 lutas: fase bônus antes de voltar ao mapa
				var btipo := StoryDB.bonus_tipo(wi)
				next_label = "FASE BÔNUS: %s!" % StoryDB.bonus_nome(btipo)
				next_action = func(): _go_bonus({"mode": "story", "wi": wi}, true, btipo)
				skip_label = "Pular o bônus"
				skip_action = func(): _cena_depois(wi, "story_map", {"just_cleared": wi}, "CONTINUAR ▶")
		else:
			if won:
				title = "MISSÃO FALHOU"
				msg += "\n\nVocê venceu, mas a missão era: %s." % StoryDB.missao(wi, String(cfg.player))
			next_label = "Tentar de novo"
			next_action = func(): Game.goto("fight")
	elif mode in ["arcade", "tournament"]:
		var ladder: Array = cfg.ladder
		if won:
			var st: int = cfg.arcade_stage + 1
			if mode == "arcade":
				Game.progress.arcade_best = maxi(int(Game.progress.arcade_best), st)
			if st < ladder.size():
				var stage_name := "Próxima luta (%d/%d)" % [st + 1, ladder.size()]
				if mode == "arcade" and st == ladder.size() - 1 and String(ladder[st]) == "fujango":
					stage_name = "Chefão final: FUDJANGO"
				if mode == "tournament":
					stage_name = _torneio_fase(st, ladder.size())
				next_label = stage_name
				next_action = func(): _arcade_next(st)
				if mode == "arcade" and st % StoryDB.BONUS_A_CADA == 0:
					# depois da 4ª luta do arcade: fase bônus
					var btipo := StoryDB.bonus_tipo_arcade(st)
					next_label = "FASE BÔNUS: %s!" % StoryDB.bonus_nome(btipo)
					next_action = func(): _go_bonus({"mode": "arcade", "st": st}, false, btipo)
					skip_label = "Pular o bônus"
					skip_action = func(): _arcade_next(st)
				if mode == "tournament" and st % TORNEIO_PREMIO_A_CADA == 0:
					# Torneio: a cada 5 lutas vencidas, um prêmio para a luta seguinte
					title = "PRÊMIO!"
					msg += "\n\n%d lutas vencidas! Escolha um prêmio para a próxima luta (%s):" % [st, stage_name]
					next_label = ""
					for k in PREMIOS:
						premio_botoes.append([String(PREMIOS[k]), func(): _arcade_next(st, k)])
			else:
				if mode == "tournament":
					Game.progress.tournaments_won = int(Game.progress.get("tournaments_won", 0)) + 1
					title = "CAMPEÃO DA COPA DO SERTÃO!"
					msg += "\n\nVocê venceu o torneio inteiro!"
				else:
					title = "CAMPEÃO DO ARCADE!"
					msg += "\n\nVocê venceu todos os adversários!"
		elif mode == "tournament":
			msg += "\n\nVocê foi eliminado da Copa do Sertão."
	Game.save_data()
	result_panel = Control.new(); UI.full_rect(result_panel)
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.35); UI.full_rect(bg); result_panel.add_child(bg)
	var p := UI.panel(Color(0.12, 0.06, 0.02, 0.92), UI.ORANGE if (won or mission_ok) else Color(0.5, 0.5, 0.6))
	p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 0.5; p.anchor_bottom = 0.5
	p.offset_left = -60; p.offset_right = 600; p.offset_top = -260; p.offset_bottom = 260
	result_panel.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(UI.label(title, 50, UI.ORANGE if (won or mission_ok) else Color(0.75, 0.75, 0.85), true))
	var ml := UI.label(msg, 22)
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml.custom_minimum_size = Vector2(560, 0)
	v.add_child(ml)
	if next_label != "":
		var bn := UI.button(next_label); bn.pressed.connect(next_action); v.add_child(bn)
	for pb in premio_botoes:
		var bp := UI.button(pb[0]); bp.pressed.connect(pb[1]); v.add_child(bp)
	if skip_label != "":
		var bs := UI.button(skip_label); bs.pressed.connect(skip_action); v.add_child(bs)
	if mode != "story" or not mission_ok:
		var br := UI.button("Revanche" if mode != "story" else "Revanche"); br.pressed.connect(func(): Game.goto("fight"))
		if mode != "story" and premio_botoes.is_empty(): v.add_child(br)
	var bm := UI.button("Menu principal"); bm.pressed.connect(func(): Game.goto("menu")); v.add_child(bm)
	layer.add_child(result_panel)
	announcer.text = ""; sub_announcer.text = ""


# ================================================================ fase bônus antiga: destruir o carro
## 28/12/2026: o bônus do carro saiu do jogo (entrou a Festa da Banda, festa.gd). O código fica guardado
## e ainda roda com Game.match_cfg "bonus_tipo": "carro" (usado nos testes).
const BONUS_TIME := 30.0
const BONUS_CAR_X := 1.2
var bonus_last_hp := Fighter.MAX_HP
var car: Node3D
var car_parts := {}      # nome -> MeshInstance3D
var car_stage := 0       # 0 inteiro, 1 vidros, 2 capô e porta, 3 rodas, 4 destruído
var car_debris: Array = []   # {"n", "v", "r"}
var car_shake := 0.0
var bonus_destroyed := false


## no fim de uma luta: guarda para onde voltar e abre a fase bônus
## cena da história depois da vitória
func _cena_depois(wi: int, prox: String, prox_args: Dictionary, fim: String) -> void:
	var w: Dictionary = StoryDB.WORLDS[wi]
	Game.goto("cena", {"quadros": Roteiro.quadros(wi, "depois", String(cfg.player)), "theme": w.arena, "me": String(cfg.player), "boss": String(cfg.opponent),
		"next": prox, "next_args": prox_args, "title": w.name, "fim": fim, "volta_args": {"just_cleared": wi}})


func _go_bonus(ret: Dictionary, com_cena := false, tipo := "festa") -> void:
	var c := Game.match_cfg
	ret.opponent = c.opponent; ret.arena = c.arena; ret.difficulty = c.get("difficulty", 1)
	c.bonus_ret = ret
	c.mode = "bonus"; c.arena = StoryDB.FESTA_ARENA; c.opponent = c.player   # a sombra é o próprio lutador
	c.erase("bonus_tipo")
	if tipo == "cocos":   # Chuva de Cocos (8ª, 16ª... luta): na praia, o lutador sozinho
		c.bonus_tipo = "cocos"; c.arena = StoryDB.COCOS_ARENA
	if com_cena: _cena_depois(int(ret.wi), "fight", {}, "FASE BÔNUS ▶")
	else: Game.goto("fight")


## nome da próxima luta do Torneio: "Luta 6 de 22", depois Semifinal e Final
static func _torneio_fase(st: int, total: int) -> String:
	if st >= total - 1: return "Final"
	if st == total - 2: return "Semifinal"
	return "Luta %d de %d" % [st + 1, total]


## próxima luta do arcade (usada pelo resultado e pela volta do bônus); no Torneio leva o prêmio escolhido
func _arcade_next(st: int, prox_premio := "") -> void:
	var c := Game.match_cfg
	var ladder: Array = c.ladder
	c.erase("premio")   # o prêmio vale só para uma luta
	if prox_premio != "": c.premio = prox_premio
	if String(c.mode) != "tournament":   # o Torneio continua Torneio até a final
		c.mode = "arcade"
	c.arcade_stage = st
	c.opponent = ladder[st]
	c.arena = Arena.WORLD[(st + int(c.get("arena_seed", 0))) % Arena.WORLD.size()]
	c.difficulty = mini(2, int(Game.settings.difficulty) + (1 if st >= ladder.size() - 2 else 0))
	Game.goto("fight")


func _bonus_continue() -> void:
	var c := Game.match_cfg
	var r: Dictionary = c.get("bonus_ret", {})
	c.erase("bonus_ret")
	c.erase("bonus_tipo")
	match String(r.get("mode", "")):
		"story":
			c.mode = "story"; c.opponent = r.opponent; c.arena = r.arena; c.difficulty = r.difficulty
			Game.goto("story_map", {"just_cleared": int(r.wi)})
		"arcade":
			_arcade_next(int(r.st))
		_:
			c.mode = "quick"
			Game.goto("menu")


func _bonus_setup() -> void:
	ai.mode = "idle"
	presented = true
	# o adversário é um boneco invisível preso no carro: cada golpe que acerta nele amassa o carro
	p2.training_dummy = true
	p2.visible = false
	p2.data = p2.data.duplicate(); p2.data.name = "CARRO"
	_build_car()


func _car_box(nm: String, sz: Vector3, at: Vector3, col: Color, rough := 0.5) -> MeshInstance3D:
	var bm := BoxMesh.new(); bm.size = sz
	var mi := arena.add(bm, arena.mat(col, rough), at, Vector3.ZERO, Vector3.ONE, car)
	car_parts[nm] = mi
	return mi


func _build_car() -> void:
	car = Node3D.new(); add_child(car)
	# o carro fica de lado, com a frente virada para o jogador
	car.position = Vector3(BONUS_CAR_X + 0.75, 0, 0)
	car.scale = Vector3(0.85, 0.85, 0.85)
	var red := Color(0.82, 0.12, 0.1)
	var glass := Color(0.55, 0.8, 0.95)
	_car_box("body", Vector3(2.6, 0.62, 1.4), Vector3(0, 0.58, 0), red)
	_car_box("cabin", Vector3(1.4, 0.5, 1.3), Vector3(0.15, 1.14, 0), red.darkened(0.1))
	_car_box("glass_f", Vector3(0.06, 0.4, 1.2), Vector3(-0.56, 1.14, 0), glass, 0.1)
	_car_box("glass_s", Vector3(1.2, 0.36, 1.34), Vector3(0.15, 1.16, 0), glass, 0.1)
	_car_box("hood", Vector3(0.8, 0.08, 1.36), Vector3(-0.85, 0.92, 0), red.lightened(0.08))
	_car_box("door_a", Vector3(0.9, 0.5, 0.06), Vector3(0.1, 0.6, 0.72), red.darkened(0.05))
	_car_box("door_b", Vector3(0.9, 0.5, 0.06), Vector3(0.1, 0.6, -0.72), red.darkened(0.05))
	_car_box("bumper", Vector3(0.12, 0.18, 1.44), Vector3(-1.32, 0.38, 0), Color(0.75, 0.75, 0.78), 0.3)
	var lamp := arena.mat(Color(1, 0.95, 0.6), 0.3, 1.2)
	for z in [-0.5, 0.5]:
		car_parts["lamp%d" % int(z * 10)] = arena.add(SphereMesh.new(), lamp, Vector3(-1.3, 0.66, z), Vector3.ZERO, Vector3(0.18, 0.18, 0.18), car)
	var k := 0
	for x in [-0.8, 0.8]:
		for z in [-0.62, 0.62]:
			var cm := CylinderMesh.new(); cm.top_radius = 0.3; cm.bottom_radius = 0.3; cm.height = 0.22
			car_parts["wheel%d" % k] = arena.add(cm, arena.mat(Color(0.08, 0.08, 0.08), 0.9), Vector3(x, 0.3, z), Vector3(90, 0, 0), Vector3.ONE, car)
			k += 1


## solta uma peça do carro e joga longe
func _car_drop(nm: String, push: Vector3) -> void:
	if not car_parts.has(nm): return
	var n: MeshInstance3D = car_parts[nm]
	car_parts.erase(nm)
	var gp := n.global_position
	n.get_parent().remove_child(n); add_child(n); n.global_position = gp
	car_debris.append({"n": n, "v": push, "r": Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))})


func _car_tint(col: Color) -> void:
	for nm in car_parts:
		if String(nm).begins_with("glass") or String(nm).begins_with("wheel") or String(nm).begins_with("lamp"): continue
		var mt: StandardMaterial3D = car_parts[nm].material_override
		mt.albedo_color = mt.albedo_color.lerp(col, 0.35)


func _car_stage_to(st: int) -> void:
	while car_stage < st:
		car_stage += 1
		match car_stage:
			1:   # vidros quebram
				for nm in ["glass_f", "glass_s"]:
					if car_parts.has(nm):
						var mt: StandardMaterial3D = car_parts[nm].material_override
						mt.albedo_color = Color(0.3, 0.38, 0.45)
				_spark(car.global_position + Vector3(-0.5, 1.2, 0.4), Color(0.7, 0.9, 1.0), 1.2)
				Sfx.play("bottle", 0.8)
			2:   # capô e uma porta voam
				_car_drop("hood", Vector3(2.5, 6.0, 0.5)); _car_drop("door_a", Vector3(1.5, 4.0, 3.0))
				_car_tint(Color(0.35, 0.2, 0.15))
				Sfx.play("kick", 0.7)
			3:   # rodas, porta e para-choque saem, o carro afunda
				_car_drop("bumper", Vector3(-1.0, 5.0, 1.5)); _car_drop("door_b", Vector3(1.5, 4.0, -3.0))
				_car_drop("wheel0", Vector3(-2.0, 3.0, -2.0)); _car_drop("wheel1", Vector3(-2.0, 3.0, 2.0))
				car.rotation_degrees.z = -6
				car.scale.y = 0.72
				_car_tint(Color(0.2, 0.15, 0.12))
				Sfx.play("punch", 0.7)
			4:   # destruído
				for nm in car_parts.keys():
					if nm == "body": continue
					_car_drop(nm, Vector3(randf_range(1.5, 4.0), randf_range(4.0, 8.0), randf_range(-3.0, 3.0)))
				car.scale.y = 0.47
				_car_tint(Color(0.1, 0.08, 0.07))
				_spark(car.global_position + Vector3(0, 0.8, 0), Color(1, 0.6, 0.15), 2.5)
				_screen_flash(0.5)
				Sfx.play("thunder", 1.1, 0.8); Sfx.play("ko")
				shake = 0.6


## a cada quadro: o boneco invisível fica preso no carro e o dano vira estrago no carro
func _bonus_pin(dt: float) -> void:
	p2.pos = Vector2(BONUS_CAR_X, 0); p2.vel = Vector2.ZERO
	p2.ko = false
	p2.energy = 0
	var hit := bonus_last_hp - p2.hp
	if hit > 0.01 and not bonus_destroyed:
		# o carro tem a mesma lataria de um lutador (1000): cada golpe que acerta amassa
		car_shake = 0.25
		if phase == "fight" and p2.hp <= 1.5:
			bonus_destroyed = true
	bonus_last_hp = p2.hp
	var frac := p2.hp / Fighter.MAX_HP
	var st := 0
	if frac < 0.75: st = 1
	if frac < 0.5: st = 2
	if frac < 0.25: st = 3
	if bonus_destroyed: st = 4
	_car_stage_to(st)
	if car:
		car_shake = maxf(0.0, car_shake - dt)
		car.position.x = BONUS_CAR_X + 0.75 + sin(phase_t * 90.0) * 0.06 * car_shake / 0.25
	for d in car_debris:
		var n: Node3D = d.n
		d.v.y -= 14.0 * dt
		n.position += d.v * dt
		n.rotation += d.r * dt
		if n.position.y < 0.1 and d.v.y < 0:
			n.position.y = 0.1
			d.v = Vector3(d.v.x * 0.5, -d.v.y * 0.3, d.v.z * 0.5); d.r *= 0.5


func _bonus_logic(dt: float) -> void:
	match phase:
		"bonus_intro":
			if phase_t > 0.2 and announcer.text == "":
				_announce("FASE BÔNUS!", "Destrua o carro em %d segundos!" % int(BONUS_TIME))
			if phase_t > 2.4 and announcer.text == "FASE BÔNUS!":
				_announce("VAI!", "", UI.RED)
				Sfx.play("crowd", 1.0, 0.5)
				arena.excite(0.6)
			if phase_t > 3.0:
				announcer.text = ""; sub_announcer.text = ""
				p1.set_state("idle"); p2.set_state("idle")
				phase = "fight"; phase_t = 0.0
		"fight":
			if not (p1.cinematic or p2.cinematic):
				timer -= dt
				stats.fight_time += dt
			if bonus_destroyed:
				phase = "bonus_end"; phase_t = 0.0
				_announce("CARRO DESTRUÍDO!", "", UI.ORANGE)
				Sfx.play("crowd", 1.1, 1.0); arena.excite(1.0)
				Game.vibrate(200)
			elif timer <= 0:
				timer = 0
				phase = "bonus_end"; phase_t = 0.0
				_announce("TEMPO!")
				Sfx.play("bell")
		"bonus_end":
			if phase_t > 0.3 and phase_t < 0.4:
				p1.set_state("victory" if bonus_destroyed else "idle")
			if phase_t > 2.6 and result_panel == null:
				_bonus_result()


func _bonus_result() -> void:
	var msg := ""
	if bonus_destroyed:
		Game.progress.bonus_carros = int(Game.progress.get("bonus_carros", 0)) + 1
		msg = "Carro destruído em %.1f segundos!" % stats.fight_time
		Sfx.play("jingle_win")
	else:
		msg = "O tempo acabou! O carro ficou com %d%% de lataria." % int(round(p2.hp / Fighter.MAX_HP * 100.0))
	if sim_mode or cfg.get("autoplay", false):
		print("BONUS_RESULT destruido=%s tempo=%.1f estagio=%d lataria=%d pecas_voando=%d" % [bonus_destroyed, stats.fight_time, car_stage, int(p2.hp), car_debris.size()])
	Game.save_data()
	result_panel = Control.new(); UI.full_rect(result_panel)
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.35); UI.full_rect(bg); result_panel.add_child(bg)
	var p := UI.panel(Color(0.12, 0.06, 0.02, 0.92), UI.ORANGE)
	p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 0.5; p.anchor_bottom = 0.5
	p.offset_left = -60; p.offset_right = 600; p.offset_top = -200; p.offset_bottom = 200
	result_panel.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(UI.label("FASE BÔNUS", 50, UI.ORANGE, true))
	var ml := UI.label(msg, 24)
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml.custom_minimum_size = Vector2(560, 0)
	v.add_child(ml)
	var bn := UI.button("Continuar"); bn.pressed.connect(_bonus_continue); v.add_child(bn)
	var bm := UI.button("Menu principal"); bm.pressed.connect(func(): Game.goto("menu")); v.add_child(bm)
	layer.add_child(result_panel)
	announcer.text = ""; sub_announcer.text = ""


# ================================================================ desenho do HUD
class HudDraw extends Control:
	var fight
	var font: Font = UI.BODY_FONT
	var tfont: Font = UI.TITLE_FONT
	var portraits := {}

	func _portrait(id: String) -> Texture2D:
		if not portraits.has(id):
			var path := "res://assets/img/portrait_%s.png" % id
			portraits[id] = load(path) if ResourceLoader.exists(path) else null
		return portraits[id]

	func _draw() -> void:
		if fight == null:
			return
		var w := size.x
		var bw := minf(w * 0.33, 470.0)
		_side(fight.p1, fight.hp_trail[0], false, fight.wins[0], bw)
		_side(fight.p2, fight.hp_trail[1], true, fight.wins[1], bw)
		# relógio hexagonal
		var tc := Vector2(w * 0.5, 54)
		var hexa := PackedVector2Array()
		for i in 6:
			var a := PI / 6.0 + i * PI / 3.0
			hexa.append(tc + Vector2(cos(a), sin(a)) * 46)
		draw_colored_polygon(hexa, Color(0.08, 0.04, 0.02, 0.92))
		hexa.append(hexa[0])
		draw_polyline(hexa, UI.ORANGE, 4, true)
		var tt := "∞" if fight.training else str(int(ceil(fight.timer)))
		var fs := 44
		var tw := tfont.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tcol := UI.CREAM if fight.timer > 10 or fight.training else Color(1, 0.3, 0.2)
		draw_string(tfont, tc + Vector2(-tw * 0.5, 15), tt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tcol)
		if fight.show_boxes:
			_boxes()

	func _boxes() -> void:
		var cam: Camera3D = fight.cam
		for f in [fight.p1, fight.p2]:
			for c in f.hurt_capsules():
				var a: Vector3 = Vector3(c[0].x, c[0].y, 0); var b: Vector3 = Vector3(c[1].x, c[1].y, 0)
				var pa := cam.unproject_position(a); var pb := cam.unproject_position(b)
				var rr: float = (cam.unproject_position(a + Vector3(float(c[2]), 0, 0)) - pa).length()
				draw_line(pa, pb, Color(0.3, 1, 0.4, 0.5), rr * 2.0, true)
			if f.hitbox_active and f.last_hit_pos != Vector3.INF:
				var hp: Vector3 = Vector3(f.last_hit_pos.x, f.last_hit_pos.y, 0)
				var ph := cam.unproject_position(hp)
				var hr: float = (cam.unproject_position(hp + Vector3(f.last_hit_r, 0, 0)) - ph).length()
				draw_circle(ph, hr, Color(1, 0.2, 0.1, 0.6))

	func _slant(x: float, y: float, wdt: float, h: float, sk: float, right: bool) -> PackedVector2Array:
		# paralelogramo inclinado (estilo jogo de luta moderno)
		if right:
			return PackedVector2Array([Vector2(x + sk, y), Vector2(x + wdt, y), Vector2(x + wdt - sk, y + h), Vector2(x, y + h)])
		return PackedVector2Array([Vector2(x, y), Vector2(x + wdt - sk, y), Vector2(x + wdt, y + h), Vector2(x + sk, y + h)])

	func _fill(x: float, y: float, full_w: float, h: float, sk: float, frac: float, right: bool, col: Color) -> void:
		frac = clampf(frac, 0, 1)
		if frac <= 0.001:
			return
		var fw := full_w * frac
		var fx := x + full_w - fw if right else x
		var poly := _slant(fx, y, fw, h, minf(sk, fw), right)
		draw_colored_polygon(poly, col)

	func _side(f, trail: float, right: bool, wins: int, bw: float) -> void:
		var w := size.x
		var ps := 92.0
		var px := 16.0 if not right else w - 16.0 - ps
		var py := 12.0
		var col: Color = f.data.color
		# retrato
		draw_rect(Rect2(px - 3, py - 3, ps + 6, ps + 6), Color(0.06, 0.03, 0.01, 0.95))
		var tex: Texture2D = null if (fight.bonus and f == fight.p2) else _portrait(f.char_id)
		if tex:
			draw_texture_rect(tex, Rect2(px, py, ps, ps), false)
		if f.flash_t > 0:
			draw_rect(Rect2(px, py, ps, ps), Color(1, 0.2, 0.1, 0.45))
		draw_rect(Rect2(px - 3, py - 3, ps + 6, ps + 6), col.lightened(0.2), false, 3)
		# auxiliar: retrato pequeno embaixo do lutador; apaga depois que ele já socorreu
		if f.parceiro_id != "" and not f.sem_apoio and not fight.bonus:
			var ap_s := 46.0
			var ap_x := px if not right else px + ps - ap_s
			var usado: bool = fight.f_socorro.has(f)
			draw_rect(Rect2(ap_x - 2, py + ps + 6, ap_s + 4, ap_s + 4), Color(0.06, 0.03, 0.01, 0.95))
			var at := _portrait(f.parceiro_id)
			if at: draw_texture_rect(at, Rect2(ap_x, py + ps + 8, ap_s, ap_s), false, Color(0.4, 0.4, 0.42) if usado else Color.WHITE)
			draw_rect(Rect2(ap_x - 2, py + ps + 6, ap_s + 4, ap_s + 4), Color(0.4, 0.4, 0.4) if usado else Color(0.45, 1.0, 0.55), false, 3)
		# barra de vida
		var h := 26.0
		var sk := 14.0
		var bx := px + ps + 10 if not right else px - 10 - bw
		var by := py + 8
		draw_colored_polygon(_slant(bx - 4, by - 4, bw + 8, h + 8, sk + 2, right), Color(0.06, 0.03, 0.01, 0.92))
		draw_colored_polygon(_slant(bx, by, bw, h, sk, right), Color(0.25, 0.04, 0.04))
		_fill(bx, by, bw, h, sk, trail / Fighter.MAX_HP, right, Color(1.0, 0.92, 0.85))
		var hp: float = f.hp / Fighter.MAX_HP
		var c1 := Color(0.25, 0.9, 0.35) if hp > 0.5 else (Color(1.0, 0.8, 0.15) if hp > 0.25 else Color(1.0, 0.25, 0.1))
		_fill(bx, by, bw, h, sk, hp, right, c1)
		_fill(bx, by, bw, h * 0.4, sk * 0.4, hp, right, Color(1, 1, 1, 0.22))
		# guarda: risco azul embaixo da vida, só aparece quando está gasta; pisca em vermelho perto de quebrar
		if f.guarda < Fighter.GUARDA_MAX - 0.5:
			var gf: float = f.guarda / Fighter.GUARDA_MAX
			var gc := Color(0.45, 0.8, 1.0) if gf > 0.36 else Color(1.0, 0.35, 0.25).lerp(Color.WHITE, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.02))
			draw_colored_polygon(_slant(bx, by + h, bw, 7.0, 4, right), Color(0.06, 0.03, 0.01, 0.92))
			_fill(bx, by + h + 1, bw, 5.0, 3, gf, right, gc)
		# nome e título
		var nm: String = f.data.name
		var fs := 24
		var nw := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var nx := bx + 6 if not right else bx + bw - nw - 6
		draw_string_outline(font, Vector2(nx, by + h + 28), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.08, 0.03, 0.0))
		draw_string(font, Vector2(nx, by + h + 28), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.CREAM)
		# vitórias (estrelas)
		for i in fight.WINS_NEEDED:
			var sx: float = (bx + bw - 18 - i * 28) if not right else (bx + 18 + i * 28)
			var c := Vector2(sx, by + h + 20)
			var st := PackedVector2Array()
			for k in 10:
				var a := -PI / 2 + k * PI / 5
				st.append(c + Vector2(cos(a), sin(a)) * (11.0 if k % 2 == 0 else 5.0))
			draw_colored_polygon(st, UI.ORANGE if i < wins else Color(0.25, 0.2, 0.17, 0.9))
		# energia (segmentada)
		var ew := bw * 0.62
		var eh := 12.0
		var ex := bx + sk if not right else bx + bw - sk - ew
		var ey := by + h + 40
		draw_colored_polygon(_slant(ex - 3, ey - 3, ew + 6, eh + 6, 8, right), Color(0.06, 0.03, 0.01, 0.92))
		var en: float = f.energy / Fighter.MAX_EN
		var full := en >= 1.0
		var pulse := 0.5 + sin(Time.get_ticks_msec() * 0.012) * 0.5
		var ec := Color(0.25, 0.6, 1.0) if not full else Color(1.0, 0.45 + pulse * 0.35, 0.05)
		_fill(ex, ey, ew, eh, 6, en, right, ec)
		for i in 4:
			var xx := ex + ew * (i + 1) / 5.0
			draw_line(Vector2(xx, ey), Vector2(xx, ey + eh), Color(0, 0, 0, 0.55), 2)
		if full:
			var txt := "FÚRIA!"
			var tx := ex + ew + 10 if not right else ex - 10 - font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			draw_string_outline(font, Vector2(tx, ey + 12), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0.08, 0.03, 0.0))
			draw_string(font, Vector2(tx, ey + 12), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.65 + pulse * 0.3, 0.2))


# ================================================================ capturas (garrafa, coqueteleira, vinil, gelo) e mixagem
var caps := {}   # Fighter -> {"node", "kind", "t", "spr"}

const CAP_INFO := {
	"garrafa": {"img": "garrafa_prisao", "h": 2.5, "txt": "PRESO NA GARRAFA!", "col": Color(0.6, 0.9, 1.0)},
	"coqueteleira": {"img": "coqueteleira", "h": 1.9, "txt": "COQUETELEIRA HUMANA!", "col": Color(0.85, 0.85, 0.95)},
	"vinil": {"img": "vinil", "h": 2.3, "txt": "DENTRO DO VINIL!", "col": Color(0.85, 0.3, 1.0)},
	# Super Disco da Destruição (Sanka): o adversário vira o disco e o parceiro de apoio faz o remix
	"remix": {"img": "vinil", "h": 2.3, "txt": "VIROU DISCO!", "col": Color(0.85, 0.3, 1.0)},
	# A Maré Tá Cheia (Lucas Curumim): preso na rede com os peixes mordendo
	"rede": {"img": "rede", "h": 2.25, "txt": "CAIU NA REDE!", "col": Color(0.45, 0.8, 1.0)},
	# O Farol (Lucas Curumim com o Sanka): preso na energia da música enquanto o farol acende
	"farol": {"img": "farol", "h": 4.6, "txt": "O FAROL!", "col": Color(1.0, 0.82, 0.3)},
	# Coqueteleira Gigante (supremo do Kelvin)
	"drinque": {"img": "kv_coqueteleira", "h": 3.5, "txt": "DRINQUE DA CASA!", "col": Color(1.0, 0.75, 0.25)},
	# O Último Drink da Casa e Super Coqueteleira Humana (Kelvin, scripts/barman_fx.gd)
	"udrink": {"img": "kv_coqueteleira", "h": 0.85, "txt": "O ÚLTIMO DRINK DA CASA!", "col": Color(1.0, 0.8, 0.3)},
	"chumana": {"img": "kv_coqueteleira", "h": 3.5, "txt": "COQUETELEIRA HUMANA!", "col": Color(0.85, 0.93, 1.0)},
	# Pista de Dança e Drop Final (Milly, scripts/milly_fx.gd)
	"pista": {"img": "ml_globo", "h": 1.35, "txt": "PISTA DE DANÇA!", "col": Color(1.0, 0.5, 0.95)},
	"drop": {"img": "ml_caixa", "h": 2.6, "txt": "SOBE O SOM!", "col": Color(0.5, 0.9, 1.0)},
	# supremos novos dos outros 18 (scripts/todos_fx.gd): o nome do supremo aparece em TodosFX.monta
	"pd_seq": {"img": "vinil", "h": 0.5, "txt": "", "col": Color(1.0, 0.85, 0.4)},
	"pd_cai": {"img": "vinil", "h": 0.5, "txt": "", "col": Color(1.0, 0.85, 0.4)},
	# Gravando! e Banda de Um Homem Só (Sanka, scripts/sanka_fx.gd)
	"grava": {"img": "sk_rec", "h": 0.42, "txt": "GRAVANDO!", "col": Color(1.0, 0.35, 0.3)},
	"banda": {"img": "sk_loop", "h": 0.9, "txt": "BANDA DE UM HOMEM SÓ!", "col": Color(0.45, 0.95, 0.5)},
	"gelo": {"img": "gelo", "h": 2.2, "txt": "CONGELADO!", "col": Color(0.6, 0.9, 1.0)},
	"alma": {"img": "", "h": 0.0, "txt": "DESENHOU A ALMA!", "col": Color(0.85, 0.95, 1.0)},
}


func _cap_fx_start(f: Fighter, kind: String) -> void:
	_cap_fx_clear(f)
	var info: Dictionary = CAP_INFO[kind] if CAP_INFO.has(kind) else ComandoFX.cap_info(kind)
	var root := Node3D.new(); add_child(root)
	var spr: Sprite3D
	if kind == "alma":
		# a alma é o próprio desenho do adversário, branca e transparente, saindo do corpo
		spr = Sprite3D.new()
		var tx: Texture2D = load("res://assets/sprites/%s.png" % f.char_id)
		spr.texture = tx; spr.pixel_size = f.model.sprite_h / float(tx.get_height())
		spr.shaded = false; spr.double_sided = true; spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		spr.modulate = Color(0.8, 0.95, 1.0, 0.0)
		spr.flip_h = (f.facing < 0) != (int(f.data.get("face", 1)) < 0)
	else:
		spr = Powers.sprite(String(info.img), float(info.h))
	root.add_child(spr)
	caps[f] = {"node": root, "kind": kind, "t": 0.0, "spr": spr, "pulse": 0.0}
	if String(info.txt) != "": _popup(String(info.txt), info.col)
	var mid := Vector3(f.pos.x, f.pos.y + 1.0, 0.4)
	match kind:
		"garrafa":
			spr.position = Vector3(0, float(info.h) * 0.5, 0.35)
			spr.modulate.a = 0.9
			Sfx.play("bottle", 0.7, 1.0)
		"coqueteleira":
			spr.position = Vector3(0, float(info.h) * 0.5, 0.35)
			f.model.visible = false
			Sfx.play("bottle", 1.2, 0.9)
		"vinil":
			spr.position = Vector3(0, 1.1, -0.25)
			Sfx.play("scratch", 0.9, 1.0)
		"remix":
			spr.position = Vector3(0, 1.1, -0.25)
			Sfx.play("scratch", 0.7, 1.0); Sfx.play("thunder", 1.6, 0.45)
			_screen_flash(0.3)
			# luz colorida do remix: pisca na batida e muda de cor
			var luz := OmniLight3D.new()
			luz.light_color = info.col; luz.omni_range = 6.0; luz.light_energy = 0.0
			luz.position = Vector3(0, 1.3, 1.3)
			root.add_child(luz)
			caps[f]["luz"] = luz
			if f.cap_by == p1:
				stats.specials_hit += 1
		"rede":
			spr.position = Vector3(0, float(info.h) * 0.5, 0.4)
			var ps := []
			for k in 6:
				var px := Powers.sprite("peixe_%d" % (1 + k % 2), 0.22 + 0.04 * (k % 3))
				root.add_child(px); ps.append(px)
			caps[f]["peixes"] = ps
			_power_burst(mid, Color(0.5, 0.85, 1.0), "splash", 2.0, f.facing)
			Sfx.play("onda", 1.25, 0.8)
		"farol":
			_farol_monta(f, caps[f])
		"drinque":
			_drinque_monta(f, caps[f])
		"udrink", "chumana":
			BarmanFX.monta(self, f, caps[f])
		_ when PoderesFX.captura(kind) != null:
			PoderesFX.captura(kind).monta(self, f, caps[f])
		"gelo":
			spr.position = Vector3(0, float(info.h) * 0.5, 0.35)
			spr.modulate.a = 0.85
			Sfx.play("freeze", 1.0, 1.0)
		"alma":
			spr.position = Vector3(0, f.model.sprite_h * 0.5, 0.25)
			Sfx.play("special", 0.6, 0.9); Sfx.play("freeze", 0.6, 0.6)
	_power_burst(mid, info.col, "ring", 1.8, f.facing)
	shake = maxf(shake, 0.15)


func _cap_fx_end(f: Fighter, kind: String) -> void:
	var mid := Vector3(f.pos.x, f.pos.y + 1.0, 0.4)
	match kind:
		"garrafa":
			_power_burst(mid, Color(0.85, 0.95, 1.0), "glass", 1.6, f.facing)
			Sfx.play("bottle", 1.3, 1.0)
		"coqueteleira":
			# abre a coqueteleira: sai o adversário com o drinque misturado
			_power_burst(mid + Vector3(0, 0.5, 0), Color(1.0, 0.45, 0.6), "splash", 1.8, f.facing)
			_power_burst(mid + Vector3(0, 0.5, 0), Color(1.0, 0.85, 0.3), "bubble", 1.4, f.facing)
			_popup("SERVIDO NA TAÇA MARTINI!", Color(1.0, 0.85, 0.45))
			# taça martini sobe e some
			var tm := Powers.sprite("martini", 0.9); add_child(tm)
			tm.position = mid + Vector3(0, 0.6, 0.3)
			var tw := create_tween()
			tw.tween_property(tm, "position:y", tm.position.y + 0.8, 1.0)
			tw.parallel().tween_property(tm, "modulate:a", 0.0, 0.5).set_delay(0.6)
			tw.tween_callback(tm.queue_free)
			Sfx.play("bottle", 1.5, 0.8); Sfx.play("punch", 0.8)
		"remix":
			# fim do remix: o disco explode numa onda sonora e o adversário volta (o dano entra agora)
			_popup("ONDA SONORA FINAL!", Color(1.0, 0.85, 0.4))
			_power_burst(mid, Color(0.85, 0.3, 1.0), "vinil", 2.6, f.facing)
			_power_burst(mid, Color(1.0, 0.85, 0.4), "fire", 2.6, f.facing)
			_power_burst(mid, Color(1.0, 0.9, 0.5), "star", 2.2, f.facing)
			_power_burst(mid, Color(0.35, 0.85, 1.0), "neon", 2.4, f.facing)
			for k in 3:
				get_tree().create_timer(k * 0.09).timeout.connect(func():
					_power_burst(mid, Color(0.35, 0.85, 1.0) if k % 2 == 0 else Color(0.95, 0.4, 1.0), "ring", 2.4 + k * 1.1, f.facing))
			_power_burst(Vector3(mid.x, 0.06, 0.1), Color(1.0, 0.5, 1.0), "ring", 4.0, f.facing)   # onda no chão
			_screen_flash(0.55)
			Sfx.play("scratch", 1.5, 1.0); Sfx.play("beat", 0.6, 1.0); Sfx.play("thunder", 1.1, 0.9); Sfx.play("special", 0.7, 0.8)
			shake = maxf(shake, 0.6)
			if not sim_mode:
				cam_punch = 0.45; slow = 0.4; slow_t = 0.4
			# a parceira some num brilho (nunca fica na arena)
			var ap = caps[f].get("ap") if caps.has(f) else null
			if is_instance_valid(ap):
				_power_burst(Vector3(ap.position.x, 0.5, ap.position.z), Color(1.0, 0.9, 0.5), "star", 1.2, f.facing)
		"vinil":
			# fim da mixagem: o disco explode e solta o adversário
			_popup("MIXAGEM FINAL!", Color(1.0, 0.5, 1.0))
			_power_burst(mid, Color(0.85, 0.3, 1.0), "vinil", 2.2, f.facing)
			_power_burst(mid, Color(1.0, 0.85, 0.4), "fire", 2.4, f.facing)
			_power_burst(mid, Color(0.35, 0.85, 1.0), "ring", 3.0, f.facing)
			_screen_flash(0.4)
			Sfx.play("scratch", 1.4, 0.9); Sfx.play("beat", 0.7, 1.0); Sfx.play("thunder", 1.3, 0.7)
			shake = maxf(shake, 0.45)
			if not sim_mode:
				cam_punch = 0.4; slow = 0.45; slow_t = 0.35
		"rede":
			# a rede estoura: água e peixes para todo lado e o adversário sai voando
			_power_burst(mid, Color(0.45, 0.8, 1.0), "splash", 2.6, f.facing)
			_power_burst(mid, Color(0.9, 0.97, 1.0), "splash", 1.8, f.facing)
			_power_burst(mid, Color(0.35, 0.75, 1.0), "ring", 2.4, f.facing)
			Sfx.play("onda", 1.4, 0.9); Sfx.play("punch", 0.8, 0.9)
			shake = maxf(shake, 0.35)
			for k in 5:
				var px := Powers.sprite("peixe_%d" % (1 + k % 2), 0.26); add_child(px)
				px.position = mid + Vector3(0, 0, 0.2); px.flip_h = k % 2 == 0
				var alvo := Vector3(mid.x + (k - 2) * 0.75, 0.12, 0.5)
				var tw := create_tween()
				tw.tween_method(func(u: float):
					px.position = mid.lerp(alvo, u) + Vector3(0, sin(u * PI) * (0.6 + 0.35 * float((k * 2) % 5)), 0.2)
					px.rotation.z = k * 1.3 + u * (4.0 + k * 1.1) * (1.0 if k % 2 == 0 else -1.0), 0.0, 1.0, 0.6 + 0.08 * float((k * 3) % 5))
				tw.tween_property(px, "modulate:a", 0.0, 0.25)
				tw.tween_callback(px.queue_free)
		"farol":
			_farol_fim(f, mid)
		"drinque":
			_drinque_fim(f, mid)
		"udrink", "chumana":
			BarmanFX.fim(self, f, kind, mid)
		_ when PoderesFX.captura(kind) != null:
			PoderesFX.captura(kind).fim(self, f, kind, mid)
		"alma":
			# a alma desenhada volta para o corpo
			_power_burst(mid, Color(0.85, 0.95, 1.0), "ring", 2.0, f.facing)
			_power_burst(mid, Color.WHITE, "paint", 1.6, f.facing)
			Sfx.play("thunder", 1.4, 0.7)
		"gelo":
			# quebra do gelo
			_power_burst(mid, Color(0.75, 0.92, 1.0), "gelo", 1.8, f.facing)
			Sfx.play("bottle", 1.6, 1.0)
	shake = maxf(shake, 0.2)
	_cap_fx_clear(f)


## O FAROL (Lucas Curumim): o farol sobe do mar atrás dos músicos, o Sanka entra em tamanho normal ao lado do
## Lucas e toca; a cada batida saem ondas de energia musical; os fachos giram e no fim fecham no adversário.
## Tempos (s): 0,5 entra o Sanka; 1,1 primeira frase; 3,0 segunda frase; 4,5 o facho fecha; 5,6 explosão.
const FAROL_FACHO := 4.5
const FAROL_Z := -2.2


func _farol_monta(f: Fighter, c: Dictionary) -> void:
	var quem: Fighter = f.cap_by
	var lado: int = quem.facing if is_instance_valid(quem) else -f.facing
	c["lado"] = lado
	# o farol fica entre o Lucas e o adversário, atrás (posições relativas ao adversário)
	c["fx"] = -lado * 0.85
	c.spr.position = Vector3(c.fx, -3.0, FAROL_Z)
	var ceu := Powers.sprite("farol_ceu", 9.0); ceu.modulate.a = 0.0
	ceu.position = Vector3(c.fx, 4.2, FAROL_Z - 0.6); c.node.add_child(ceu); c["ceu"] = ceu
	if is_instance_valid(quem) and quem.model: quem.model.show_fx("aura", false)
	var raios := Powers.sprite("farol_raios", 4.2); raios.modulate.a = 0.0
	c.node.add_child(raios); c["raios"] = raios
	var fs := []
	for k in 3:
		# 0 e 1: fachos que giram; 2: o que fecha no adversário
		var fa := Powers.sprite("farol_facho", 2.2); fa.centered = false
		fa.offset = Vector2(0, -fa.texture.get_height() * 0.5); fa.modulate.a = 0.0
		c.node.add_child(fa); fs.append(fa)
	c["fachos"] = fs
	var mar := []
	for k in 2:
		var on := Powers.sprite("onda", 1.25); on.flip_h = k == 0
		c.node.add_child(on); mar.append(on)
	c["mar"] = mar
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.45); luz.omni_range = 9.0; luz.light_energy = 0.0
	luz.position = Vector3(c.fx, 3.6, 0.6); c.node.add_child(luz); c["luz"] = luz
	Sfx.play("onda", 0.8, 0.9); Sfx.play("special", 0.6, 0.8)
	_screen_flash(0.3)
	if f.cap_by == p1:
		stats.specials_hit += 1


func _farol_update(f: Fighter, c: Dictionary, dt: float) -> void:
	var t: float = c.t
	var lado := float(c.lado)
	var quem: Fighter = f.cap_by
	var h: float = CAP_INFO.farol.h
	# ---- o farol sobe do mar, com ondas na base
	var sobe := 1.0 - pow(1.0 - clampf(t / 0.9, 0.0, 1.0), 3.0)
	c.spr.position = Vector3(c.fx + (sin(t * 40.0) * 0.03 if t < 0.8 else 0.0), h * 0.5 - (1.0 - sobe) * (h + 0.3) - f.pos.y, FAROL_Z)
	for k in 2:
		c.mar[k].position = Vector3(c.fx + (0.75 if k == 1 else -0.75) + sin(t * 2.2 + k * 2.0) * 0.1, 0.55 * sobe + 0.05 * sin(t * 4.0 + k) - f.pos.y, FAROL_Z + 0.15)
		c.mar[k].modulate.a = clampf(t / 0.4, 0.0, 1.0)
	if t < 0.9 and int(t * 12.0) != int((t - dt) * 12.0):
		_power_burst(Vector3(f.pos.x + c.fx + randf_range(-0.6, 0.6), 0.2, FAROL_Z + 0.3), Color(0.6, 0.85, 1.0), "splash", 1.2, int(lado))
		shake = maxf(shake, 0.12)
	c.ceu.modulate.a = 0.93 * clampf(t / 0.7, 0.0, 1.0)
	# ---- a lâmpada: raios e fachos girando
	var lamp := Vector3(c.fx, c.spr.position.y + h * 0.365, FAROL_Z + 0.1)
	var acende := clampf((t - 0.9) / 0.4, 0.0, 1.0)
	var fecha := clampf((t - FAROL_FACHO) / 0.35, 0.0, 1.0)
	var bat := fmod(t, 0.5) / 0.5
	var kick := exp(-bat * 5.0)
	# na hora do golpe o céu escurece e a luz do farol aparece mais
	var esc_c := Color(1, 1, 1).lerp(Color(0.42, 0.3, 0.5), fecha)
	c.ceu.modulate = Color(esc_c.r, esc_c.g, esc_c.b, c.ceu.modulate.a)
	c.raios.position = lamp; c.raios.rotation.z = t * 0.5
	c.raios.scale = Vector3.ONE * (0.75 + 0.15 * kick + 0.5 * fecha); c.raios.modulate.a = acende * (0.75 + 0.25 * kick)
	for k in 2:
		c.fachos[k].position = lamp + Vector3(0, 0, -0.02)
		c.fachos[k].rotation.z = sin(t * 1.1 + 0.6) * 0.55 - 0.1 + (PI if k == 1 else 0.0)
		c.fachos[k].modulate.a = acende * 0.5 * (1.0 - fecha)
	# o facho final sai da lâmpada e fecha no adversário
	var ff: Sprite3D = c.fachos[2]
	var dir := Vector2(-lamp.x, 1.0 - lamp.y)
	ff.position = lamp + Vector3(0, 0, 0.4)
	ff.rotation.z = dir.angle()
	ff.scale = Vector3(clampf(dir.length() / 5.4, 0.2, 1.2) * lerpf(0.3, 1.0, fecha), lerpf(0.25, 1.05, fecha) * (1.0 + 0.15 * sin(t * 50.0)), 1.0)
	ff.modulate.a = fecha
	c.luz.light_energy = acende * (1.0 + 1.6 * kick) + 5.0 * fecha
	# ---- o adversário sobe preso na música
	var ar := clampf((t - 0.3) / 0.6, 0.0, 1.0)
	f.model.position = Vector3(sin(t * 50.0) * 0.03 * fecha, 0.35 * ar + 0.06 * sin(t * 3.0) + 0.25 * fecha, 0)
	f.model.rotation.z = sin(t * 2.2) * 0.1
	f.model.set_flash(0.1 * ar + 0.1 * kick + 0.15 * fecha, Color(1.0, 0.85, 0.4))
	# ---- o Sanka entra tocando, ao lado do Lucas
	var cfg := Apoio.cena_de(quem)
	if t >= 0.5 and not c.has("ap") and not cfg.is_empty():
		var ap := Apoio.criar(String(cfg.quem), 0.01, self)
		c["ap"] = ap; c["ap_t"] = 0.0
		var x := quem.pos.x - lado * 1.25
		if absf(x) > Fighter.ARENA_HALF - 0.3:
			x = f.pos.x + lado * 1.3   # Lucas no canto: o Sanka entra do outro lado
		c["ap_x"] = x
		_popup("%s NO VIOLÃO!" % String(CharDB.get_char(String(cfg.quem)).get("name", "")).to_upper(), Color(1.0, 0.85, 0.4))
		_power_burst(Vector3(x, 1.0, 0.3), Color(1.0, 0.9, 0.5), "star", 1.6, int(lado))
		_power_burst(Vector3(x, 1.0, 0.3), Color(0.4, 0.9, 0.4), "ring", 1.8, int(lado))
		Sfx.play("special", 1.3, 0.6)
	if is_instance_valid(c.get("ap")):
		var ap: Fighter = c.ap
		c.ap_t = float(c.ap_t) + dt
		var u := clampf(float(c.ap_t) / 0.25, 0.0, 1.0)
		ap.scale = Vector3.ONE * maxf(float(cfg.get("escala", 1.0)) * u * (1.0 + 0.12 * sin(u * PI)), 0.01)
		ap.model.dj = {"fase": "violao", "beat": bat, "f": t}
		Apoio.animar(ap, float(c.ap_x), 0.05, 1 if float(c.ap_x) < f.pos.x else -1, dt)
	# ---- as duas frases cantadas
	if t >= 1.1 and not c.has("f1"):
		c["f1"] = true
		_popup("BOM SERIA ENTENDER PARA ONDE VAI O SOL...", Color(1.0, 0.92, 0.6), 1.4)
	if t >= 3.0 and not c.has("f2"):
		c["f2"] = true
		_popup("DEPOIS DE QUE É MEU FAROL!", Color(1.0, 0.85, 0.35), 1.2)
	if t >= FAROL_FACHO and not c.has("f3"):
		c["f3"] = true
		_screen_flash(0.35); shake = maxf(shake, 0.3)
		Sfx.play("charge" if Sfx.streams.has("charge") else "special", 0.8, 1.0); Sfx.play("thunder", 1.6, 0.6)
	# ---- música: violão dos dois, batida e ondas de energia até o adversário
	var nv := int((t - 0.5) / 1.5) if t >= 0.5 else -1
	if nv > int(c.get("nv", -1)) and t < FAROL_FACHO:
		c["nv"] = nv
		Sfx.play("violao", [1.0, 0.891, 1.0][nv % 3], 1.1)
	var nb := int(t / 0.5)
	if nb > int(c.get("beats", 0)):
		c["beats"] = nb
		if nb % 2 == 0: Sfx.play("beat", 0.9, 0.6)
		var cores := [Color(0.3, 0.85, 0.35), Color(1.0, 0.85, 0.2), Color(0.95, 0.25, 0.2)]
		for q in [quem, c.get("ap")]:
			if is_instance_valid(q):
				var px: float = q.pos.x
				_power_burst(Vector3(px, 1.9, 0.3), cores[nb % 3], "note", 1.0, int(lado))
				_power_burst(Vector3(px, 0.06, 0.1), cores[(nb + 1) % 3], "ring", 1.6, int(lado))
		_power_burst(Vector3(f.pos.x, 1.3, 0.2), cores[(nb + 2) % 3], "ring", 1.5 + 0.12 * nb, int(lado))
		if nb % 2 == 1: arena.excite(0.12)
		shake = maxf(shake, 0.05)


## a luz explode: clarão, ondas de energia e o adversário voa. O farol some aos poucos e o Sanka sai num brilho
func _farol_fim(f: Fighter, mid: Vector3) -> void:
	var c: Dictionary = caps.get(f, {})
	_popup("O FAROL!", Color(1.0, 0.9, 0.45))
	_screen_flash(0.8)
	_power_burst(mid, Color(1.0, 0.9, 0.5), "star", 2.8, f.facing)
	_power_burst(mid, Color(1.0, 0.8, 0.3), "fire", 2.8, f.facing)
	_power_burst(mid, Color(0.4, 0.9, 0.4), "note", 2.4, f.facing)
	_power_burst(Vector3(mid.x, 0.06, 0.1), Color(1.0, 0.9, 0.5), "ring", 4.4, f.facing)
	for k in 3:
		var cor: Color = [Color(0.3, 0.85, 0.35), Color(1.0, 0.85, 0.2), Color(0.95, 0.25, 0.2)][k]
		get_tree().create_timer(k * 0.09).timeout.connect(func(): _power_burst(mid, cor, "ring", 2.6 + k * 1.1, 1))
	Sfx.play("thunder", 0.9, 1.0); Sfx.play("violao", 1.0, 1.2); Sfx.play("special", 0.7, 0.8)
	shake = maxf(shake, 0.65)
	if not sim_mode:
		cam_punch = 0.4; slow = 0.4; slow_t = 0.4
	if c.is_empty():
		return
	var ap = c.get("ap")
	if is_instance_valid(ap):
		_power_burst(Vector3(ap.position.x, 1.0, 0.3), Color(1.0, 0.9, 0.5), "star", 1.8, f.facing)
	# o farol e os raios ficam mais um instante e somem
	for s in [c.spr, c.get("raios"), c.get("ceu")] + c.get("mar", []):
		if is_instance_valid(s):
			s.reparent(self)
			var tw := create_tween()
			tw.tween_property(s, "modulate:a", 0.0, 0.7)
			tw.tween_callback(s.queue_free)


## COQUETELEIRA GIGANTE (Kelvin). Tempos em segundos; as posições são relativas ao adversário.
var cm_props := {}         # objetos dos poderes feitos por ficha (ComandoFX)
var ml_props := {}         # objetos dos poderes da Milly (MillyFX)
var pd_props := {}         # objetos dos poderes novos dos outros 18 (TodosFX)
var sk_props := {}         # objetos dos poderes do Sanka (SankaFX)
var kv_props := {}         # objetos dos poderes do Kelvin (BarmanFX)
const DR_QUEBRA := 1.8     # a garrafa quebra na cabeça
const DR_FORTE := 2.0      # fica fortão
const DR_CAI := 2.75       # a coqueteleira gigante cai em cima do adversário
const DR_APERTA := 3.4     # espreme com as mãos, em três apertos
const DR_GIRA := 4.5       # gira e bate o drinque
const DR_SERVE := 5.8      # serve na taça
const DR_PRAIA := 6.4      # o adversário toma sol na taça, comendo azeitona
const DR_TACA := 2.45      # altura da taça


func _drinque_monta(f: Fighter, c: Dictionary) -> void:
	var quem: Fighter = f.cap_by
	c["lado"] = quem.facing if is_instance_valid(quem) else -f.facing
	c.spr.visible = false
	for nm in ["kv_garrafa", "kv_garrafa_vazia"]:
		var g := Powers.sprite(nm, 0.72); c.node.add_child(g); g.top_level = true; c[nm] = g
	for d in [["fundo", "kv_taca_fundo", DR_TACA, -0.1], ["sol", "kv_guarda_sol", 1.3, -0.06], ["frente", "kv_taca_frente", DR_TACA, 0.32], ["oliva", "kv_azeitona", 0.25, 0.42]]:
		var s := Powers.sprite(String(d[1]), float(d[2])); s.visible = false
		c.node.add_child(s); s.position.z = float(d[3]); c[d[0]] = s
	c.oliva.top_level = true
	if is_instance_valid(quem) and quem.model: quem.model.show_fx("aura", false)   # a aura cheia esconderia o Kelvin
	Sfx.play("bottle", 0.7, 0.7)
	if quem == p1:
		stats.specials_hit += 1


## roda `cb` uma vez só quando a cena passa de `t0`
func _dr_uma(c: Dictionary, chave: String, t0: float, cb: Callable) -> void:
	if float(c.t) >= t0 and not c.has(chave):
		c[chave] = true
		cb.call()


func _drinque_update(f: Fighter, c: Dictionary, dt: float) -> void:
	var t: float = c.t
	var lado := float(c.lado)
	var quem: Fighter = f.cap_by
	if not is_instance_valid(quem) or quem.model == null:
		return
	var kx: float = quem.pos.x - f.pos.x
	var ouro := Color(1.0, 0.75, 0.25)
	var cheia: Sprite3D = c.kv_garrafa; var vazia: Sprite3D = c.kv_garrafa_vazia
	# ---- 1. vira a garrafa inteira
	if t < DR_QUEBRA:
		var nivel := clampf((t - 0.3) / 1.0, 0.0, 1.0)
		if t < 1.35:
			for g in [cheia, vazia]: _bebe_garrafa(quem, g, clampf(t / 0.25, 0.0, 1.0), t)
			_dr_uma(c, "g1", 0.45, func(): Sfx.play("bottle", 0.6, 0.5))
			_dr_uma(c, "g2", 0.8, func(): Sfx.play("bottle", 0.66, 0.5))
			_dr_uma(c, "g3", 1.15, func(): Sfx.play("bottle", 0.72, 0.5))
		else:
			# ergue por trás da cabeça e desce na cabeça do adversário
			var ce := quem.model.sprite_point("head")
			var alvo := f.model.sprite_point("head")
			if ce == Vector3.INF: ce = Vector3(quem.pos.x, 1.6, 0)
			if alvo == Vector3.INF: alvo = Vector3(f.pos.x, 1.6, 0)
			var sobe := clampf((t - 1.35) / 0.25, 0.0, 1.0)
			var bate := pow(clampf((t - 1.62) / 0.18, 0.0, 1.0), 2.0)
			var alto := ce + Vector3(-lado * 0.1, 0.62 * sobe, 0.3)
			for g in [cheia, vazia]:
				g.position = alto.lerp(alvo + Vector3(-lado * 0.22, 0.3, 0.3), bate)
				g.rotation.z = lerpf(lado * 0.7 * sobe, -lado * 1.7, bate)
		cheia.modulate.a = 1.0 - nivel; vazia.modulate.a = 1.0
		f.model.set_flash(0.0)
	_dr_uma(c, "quebra", DR_QUEBRA, func():
		cheia.visible = false; vazia.visible = false
		var pc := Vector3(f.pos.x, f.pos.y + 1.7, 0.4)
		_power_burst(pc, Color(0.75, 0.95, 0.85), "glass", 2.0, int(lado))
		_power_burst(pc, Color(0.75, 0.95, 0.85), "vidro", 1.6, int(lado))
		_spark(pc, Color(1, 0.9, 0.5), 1.6)
		_popup("CRASH!", Color(1.0, 0.95, 0.7))
		Sfx.play("bottle", 1.4, 1.2); Sfx.play("punch", 0.7, 1.0); Sfx.play("crowd", 1.1, 0.6)
		_screen_flash(0.3); shake = maxf(shake, 0.4))
	if t >= DR_QUEBRA and t < DR_CAI:
		# o adversário fica tonto da pancada
		var tonto := 1.0 - clampf((t - DR_QUEBRA) / 1.1, 0.0, 1.0)
		f.model.rotation.z = sin(t * 9.0) * 0.12 - lado * 0.22 * tonto
		f.model.set_flash(0.6 * clampf(1.0 - (t - DR_QUEBRA) / 0.25, 0.0, 1.0), Color(1, 0.9, 0.7))
	# ---- 2. a bebida bate: fica fortão até servir
	var forte := clampf((t - DR_FORTE) / 0.5, 0.0, 1.0) * (1.0 - clampf((t - DR_PRAIA) / 0.5, 0.0, 1.0))
	var pulso := (sin(t * 22.0) * 0.5 + 0.5) * clampf(1.0 - (t - DR_FORTE) / 0.8, 0.0, 1.0)
	quem.model.scale = Vector3(1.0 + 0.36 * forte + 0.04 * pulso * forte, 1.0 + 0.22 * forte, 1.0)
	quem.model.set_flash(0.22 * forte * (0.4 + 0.6 * pulso), ouro)
	_dr_uma(c, "forte", DR_FORTE, func():
		_popup("FÚRIA DO BARMAN!", ouro)
		var pk := Vector3(quem.pos.x, 1.1, 0.3)
		_power_burst(pk, ouro, "ring", 2.6, int(lado)); _power_burst(pk, Color(1.0, 0.55, 0.15), "fire", 2.2, int(lado))
		_power_burst(Vector3(quem.pos.x, 0.06, 0.1), ouro, "ring", 3.0, int(lado))
		Sfx.play("special", 0.6, 1.0); Sfx.play("thunder", 1.2, 0.7); shake = maxf(shake, 0.3))
	# ---- 3. a coqueteleira gigante cai, é espremida, gira
	var sh: Sprite3D = c.spr
	var hh: float = CAP_INFO.drinque.h
	if t >= DR_CAI and t < DR_PRAIA + 0.35:
		sh.visible = true
		var cai := pow(clampf((t - DR_CAI) / 0.35, 0.0, 1.0), 2.0)
		_dr_uma(c, "caiu", DR_CAI + 0.35, func():
			f.model.visible = false; f.model.rotation.z = 0.0
			_popup("COQUETELEIRA GIGANTE!", Color(0.92, 0.95, 1.0))
			_power_burst(Vector3(f.pos.x, 0.08, 0.2), Color(0.9, 0.9, 0.95), "ring", 3.4, int(lado))
			_power_burst(Vector3(f.pos.x, 0.3, 0.3), Color(0.8, 0.75, 0.65), "rock", 1.8, int(lado))
			Sfx.play("bell", 0.5, 0.9); Sfx.play("thunder", 0.8, 0.8); shake = maxf(shake, 0.55))
		# três apertos: cada um tira um pedaço do tamanho
		var u := clampf((t - DR_APERTA) / (DR_GIRA - DR_APERTA), 0.0, 1.0) * 3.0
		var passo := floorf(minf(u, 2.999)); var fr := smoothstep(0.35, 0.85, u - passo)
		var tam := lerpf(1.0, 0.27, clampf((passo + (fr if u < 3.0 else 1.0)) / 3.0, 0.0, 1.0))
		var espreme := sin(clampf((u - passo - 0.2) / 0.7, 0.0, 1.0) * PI) if u > 0.0 and u < 3.0 else 0.0
		for k in 3:
			_dr_uma(c, "ap%d" % k, DR_APERTA + (k + 0.45) * (DR_GIRA - DR_APERTA) / 3.0, func():
				Sfx.play("block", 0.7 + 0.2 * k, 1.0); Sfx.play("punch", 0.8 + 0.2 * k, 0.8)
				_power_burst(sh.global_position + Vector3(0, 0, 0.2), Color(1, 1, 1), "ring", 2.0 - 0.45 * k, int(lado))
				if k == 0: _popup("ESPREME!", Color(1.0, 0.9, 0.6))
				shake = maxf(shake, 0.25))
		var u3 := clampf(u / 3.0, 0.0, 1.0)
		var mao := Vector3(kx + lado * 0.62, 1.42, 0.45)   # na frente do peito do Kelvin
		var chao := Vector3(0, hh * 0.5 * tam + 6.0 * (1.0 - cai), 0.45)
		sh.position = chao.lerp(mao, u3 * u3)
		sh.scale = Vector3(tam * (1.0 - 0.2 * espreme), tam * (1.0 + 0.08 * espreme), 1.0)
		sh.rotation.z = sin(t * 34.0) * 0.05 * (1.0 if t > DR_CAI + 0.35 else 0.0)
		if t >= DR_GIRA:
			var g := clampf((t - DR_GIRA) / (DR_SERVE - DR_GIRA), 0.0, 1.0)
			var fi := TAU * 3.0 * g * g * (3.0 - 2.0 * g)
			sh.position = Vector3(kx + lado * cos(fi) * 0.8, 1.5 + 0.55 * sin(PI * g) + 0.16 * sin(fi * 2.0), 0.1 + sin(fi) * 0.5)
			sh.rotation.z = -lado * fi * 1.5 + sin(t * 40.0) * 0.12
			c.pulse -= dt
			if c.pulse <= 0.0 and g < 1.0:
				c.pulse = 0.13
				Sfx.play("bottle", 1.5 + 0.3 * g, 0.45); Sfx.play("whoosh", 1.0 + 0.5 * g, 0.4)
				_power_burst(sh.global_position, [Color(1.0, 0.5, 0.6), Color(0.35, 0.9, 0.95), ouro][int(t * 8.0) % 3], "bubble", 0.8, int(lado))
				shake = maxf(shake, 0.06)
		if t >= DR_SERVE:
			# vai para cima da taça, vira e derrama
			var v := smoothstep(0.0, 1.0, clampf((t - DR_SERVE) / 0.32, 0.0, 1.0))
			sh.position = Vector3(kx + lado * 0.8, 1.5, 0.2).lerp(Vector3(-lado * 0.55, DR_TACA + 0.75, 0.2), v)
			sh.rotation.z = lerpf(0.0, -lado * 2.2, v)
			sh.modulate.a = 1.0 - clampf((t - DR_PRAIA - 0.05) / 0.3, 0.0, 1.0)
		_dr_uma(c, "gira", DR_GIRA, func(): _popup("BATE O DRINQUE!", Color(0.6, 0.95, 1.0)))
	else:
		sh.visible = false
	# ---- 4. serve na taça
	if t >= DR_SERVE - 0.2:
		var w := clampf((t - DR_SERVE + 0.2) / 0.35, 0.0, 1.0)
		var cresce := 1.0 - pow(1.0 - w, 3.0) + 0.1 * sin(w * PI)
		for n in ["fundo", "frente"]:
			c[n].visible = true; c[n].scale = Vector3.ONE * cresce; c[n].position.y = DR_TACA * 0.5 * cresce - 0.08
	_dr_uma(c, "serve", DR_PRAIA, func():
		f.model.visible = true
		_popup("SERVIDO NO MARTINI!", Color(0.6, 0.95, 1.0))
		_power_burst(Vector3(f.pos.x, 2.0, 0.4), Color(0.35, 0.85, 0.95), "splash", 2.0, int(lado))
		_power_burst(Vector3(f.pos.x, 2.0, 0.4), Color(1, 1, 1), "splash", 1.3, int(lado))
		Sfx.play("onda", 1.6, 0.8); Sfx.play("bottle", 1.6, 0.7); Sfx.play("crowd", 1.0, 0.7))
	if t >= DR_PRAIA:
		# deitado de costas na borda, como numa espreguiçadeira, boiando de leve
		var e := clampf((t - DR_PRAIA) / 0.3, 0.0, 1.0)
		var boia := sin(t * 2.6)
		_spin_model(f, float(f.facing) * (1.12 + 0.05 * boia), 0.74, lerpf(2.8, 1.96, e * e) + 0.03 * boia)
		f.model.position.z = 0.05
		c.sol.visible = true
		c.sol.scale = Vector3.ONE * (1.0 - pow(1.0 - e, 3.0) + 0.12 * sin(e * PI))
		c.sol.position = Vector3(-f.facing * 0.42, 2.45, -0.06); c.sol.rotation.z = f.facing * 0.2 + 0.03 * boia
		# a azeitona vai da mão à boca e some mordida por mordida
		var mf := f.model.sprite_point("hand_f")
		c.oliva.visible = mf != Vector3.INF
		var cb := f.model.sprite_point("head")
		if mf != Vector3.INF and cb != Vector3.INF:
			# boca: um pouco abaixo do alto da cabeça, na direção do corpo deitado
			var bc := cb.lerp(Vector3(f.pos.x, f.pos.y + 1.96, 0), 0.24)
			var leva := smoothstep(0.1, 0.9, 0.5 - 0.5 * cos((t - DR_PRAIA) * TAU / 0.62))
			c.oliva.position = mf.lerp(bc, leva) + Vector3(0, 0.03, 0.42)
		for k in 2:
			_dr_uma(c, "nhac%d" % k, DR_PRAIA + 0.62 + 0.62 * k, func():
				c.oliva.scale *= 0.72
				Sfx.play("click", 0.7, 0.9)
				if k == 0: _popup("NHAC!", Color(0.7, 0.95, 0.4)))
	# ---- a parceira mixa enquanto ele bate o drinque
	var cfg := Apoio.cena_de(quem) if apoio_ligado else {}
	if t >= DR_FORTE + 0.3 and not c.has("ap") and not cfg.is_empty():
		var ap := Apoio.criar(String(cfg.quem), 0.01, self)
		c["ap"] = ap; c["ap_t"] = 0.0
		c["ap_x"] = clampf(quem.pos.x - lado * 1.15, -Fighter.ARENA_HALF - 0.6, Fighter.ARENA_HALF + 0.6)
		_power_burst(Vector3(c.ap_x, 0.5, 0.3), Color(0.95, 0.4, 1.0), "ring", 1.4, int(lado))
		Sfx.play("scratch", 1.2, 0.6)
	if is_instance_valid(c.get("ap")):
		var ap: Fighter = c.ap
		c.ap_t = float(c.ap_t) + dt
		var bat := fmod(t, 0.32) / 0.32
		var ue := clampf(float(c.ap_t) / 0.2, 0.0, 1.0)
		ap.scale = Vector3.ONE * maxf(float(cfg.get("escala", 0.5)) * ue * (1.0 + 0.25 * sin(ue * PI)), 0.01)
		ap.model.dj = {"fase": "remix", "beat": bat, "vel": 0.5, "f": c.ap_t, "t": 0.0}
		Apoio.animar(ap, float(c.ap_x), -0.1, int(lado), dt)
		if int(t / 0.32) != int((t - dt) / 0.32) and t > DR_GIRA and t < DR_SERVE:
			Sfx.play("beat", 1.1, 0.7)


## a taça quebra e o adversário volta para a arena (o dano entra agora)
func _drinque_fim(f: Fighter, mid: Vector3) -> void:
	_popup("SAÚDE!", Color(1.0, 0.85, 0.35))
	var p := mid + Vector3(0, 0.9, 0)
	_power_burst(p, Color(0.85, 0.97, 1.0), "glass", 2.4, f.facing)
	_power_burst(p, Color(0.35, 0.85, 0.95), "splash", 2.6, f.facing)
	_power_burst(mid, Color(1.0, 0.75, 0.25), "ring", 3.2, f.facing)
	_screen_flash(0.45)
	Sfx.play("bottle", 1.3, 1.2); Sfx.play("onda", 1.4, 0.8); Sfx.play("thunder", 1.1, 0.8); Sfx.play("punch", 0.7, 1.0)
	shake = maxf(shake, 0.55)
	if not sim_mode:
		cam_punch = 0.4; slow = 0.45; slow_t = 0.35


## A MARÉ TÁ CHEIA: a onda cresce, corre pelo chão e os peixes pulam na frente dela
func _mare_anima(pr: Dictionary, dt: float) -> void:
	var vira: Node3D = pr.node.get_node("vira")
	var t: float = pr.t
	var nasce := clampf(t / 0.22, 0.0, 1.0)
	var some := clampf(float(pr.life) / 0.25, 0.0, 1.0)
	var alt := (0.25 + 0.75 * nasce) * (0.3 + 0.7 * some) * (1.0 + 0.03 * sin(t * 16.0))
	# devolvida pela defesa, a onda vira para o outro lado
	vira.scale = Vector3(signf(pr.dir) * (1.0 + 0.03 * sin(t * 13.0)), alt, 1.0)
	vira.position.y = alt - 1.0   # sempre encostada no chão
	vira.get_node("rede").rotation.z = sin(t * 11.0) * 0.18
	for k in 4:
		var px: Sprite3D = vira.get_node("p%d" % k)
		var u := fmod(t * 1.9 + k * 0.27, 1.0)
		px.position = Vector3(-0.35 + u * 1.35 + k * 0.06, -0.5 + sin(u * PI) * (0.75 + 0.22 * (k % 3)), 0.1 + k * 0.01)
		px.rotation.z = lerpf(1.0, -1.1, u)
	if int(t * 14.0) != int((t - dt) * 14.0):
		_spark(Vector3(pr.x - pr.dir * 0.5, 0.15, 0.3), Color(0.8, 0.93, 1.0), 0.7)


## VACA PRETA: a vaca preta aparece como um espírito atrás do Lucas, cresce e ruge junto com ele (só visual)
func _vaca_espirito(f: Fighter) -> void:
	var vc := Powers.sprite("vaca_1", 2.7); add_child(vc)
	vc.position = Vector3(f.pos.x - f.facing * 0.25, f.pos.y + 1.45, -0.4)
	vc.modulate = Color(1, 1, 1, 0)
	_power_burst(Vector3(f.pos.x, f.pos.y + 0.1, 0.1), Color(1.0, 0.75, 0.25), "ring", 1.6, f.facing)
	_power_burst(Vector3(f.pos.x, f.pos.y + 0.8, 0.2), Color(1.0, 0.7, 0.2), "fire", 1.2, f.facing)
	f.model.set_flash(0.35, Color(1.0, 0.8, 0.35))
	var y0 := vc.position.y
	var tw := create_tween()
	tw.tween_method(func(u: float):
		# 0 a 0,42 s: surge; depois ruge (treme e cresce) e some
		var t := u * 1.25
		var ruge := clampf((t - 0.42) / 0.08, 0.0, 1.0)
		vc.modulate.a = 0.85 * clampf(t / 0.3, 0.0, 1.0) * clampf((1.25 - t) / 0.4, 0.0, 1.0)
		vc.scale = Vector3.ONE * (0.8 + 0.2 * clampf(t / 0.35, 0.0, 1.0) + 0.1 * ruge)
		vc.position.y = y0 + sin(t * 70.0) * 0.025 * ruge, 0.0, 1.0, 1.25)
	tw.tween_callback(vc.queue_free)


## A MARÉ TÁ CHEIA: a rede balança e os peixes rodeiam e dão o bote no ritmo das mordidas
func _rede_update(f: Fighter, c: Dictionary, dt: float) -> void:
	var t: float = c.t
	var h: float = CAP_INFO.rede.h
	var bote := exp(-fmod(t, Fighter.MORDIDA_T) / Fighter.MORDIDA_T * 5.0)
	var cai := 1.0 - pow(1.0 - clampf(t / 0.18, 0.0, 1.0), 2.0)   # a rede cai por cima
	c.spr.position.y = h * 0.5 + (1.0 - cai) * 1.3
	c.spr.rotation.z = sin(t * 9.0) * 0.07
	c.spr.scale = Vector3(1.0 + 0.05 * bote, 1.0 - 0.04 * bote, 1.0)
	var n := int(t / Fighter.MORDIDA_T)
	for k in c.peixes.size():
		var px: Sprite3D = c.peixes[k]
		var a: float = t * 3.4 + k * TAU / 6.0
		var r := 0.62
		if k % 3 == n % 3:
			r = lerpf(0.62, 0.2, bote)   # esse dá a mordida
		px.position = Vector3(cos(a) * r, 0.35 + (k + 0.5) / 6.0 * (h - 0.8) + sin(a * 1.7) * 0.1, 0.34 + sin(a) * 0.03)
		px.flip_h = px.position.x > 0.0
		px.rotation.z = sin(t * 17.0 + k) * 0.28
	if n != int(c.get("n", 0)):
		c["n"] = n
		_spark(Vector3(f.pos.x + randf_range(-0.25, 0.25), f.pos.y + randf_range(0.6, 1.5), 0.6), Color(1, 0.95, 0.9), 0.8)
		f.model.set_flash(0.5, Color(1.0, 0.55, 0.5))
		Sfx.play("kick", 1.7, 0.6)
		shake = maxf(shake, 0.09)
	else:
		f.model.set_flash(0.5 * bote, Color(1.0, 0.55, 0.5))


## SUPER DISCO DA DESTRUIÇÃO: o adversário é o disco; o parceiro de apoio (Milly miniatura) entra,
## faz o remix (o disco gira cada vez mais rápido, a batida acelera, ondas de frequência, luzes e
## partículas na batida), faz o golpe final de DJ e o disco explode (em _cap_fx_end, quando a
## captura acaba e o dano entra). Tempos: entra 0,22 s; remix até 0,55 s antes do fim; golpe final.
const REMIX_ENTRA := 0.22
const REMIX_FINAL := 0.55


func _remix_update(f: Fighter, c: Dictionary, dt: float) -> void:
	var t: float = c.t
	var dur: float = maxf(f.cap_t, 1.0)
	var t_final: float = dur - REMIX_FINAL
	var final: bool = t >= t_final
	# aceleração: a batida vai de 0,34 s para 0,16 s e o disco gira cada vez mais rápido
	var vel := clampf((t - REMIX_ENTRA) / maxf(t_final - REMIX_ENTRA, 0.1), 0.0, 1.0)
	var bpm_t := lerpf(0.34, 0.16, vel * vel)
	c["bph"] = float(c.get("bph", 0.0)) + dt / bpm_t
	var beat_ph := fmod(float(c.bph), 1.0)
	var kick := exp(-beat_ph * 6.0)
	var pump := 1.0 + 0.14 * kick
	c.spr.rotation.z -= dt * (7.0 + 30.0 * vel * vel + (16.0 if final else 0.0))
	var cresce := lerpf(1.0, 1.2, clampf(t / 2.0, 0, 1)) + (0.18 * clampf((t - t_final) / REMIX_FINAL, 0, 1) if final else 0.0)
	c.spr.scale = Vector3.ONE * pump * cresce
	# o disco nunca entra no chão: o centro sobe junto com o tamanho
	var cy: float = maxf(1.1, float(CAP_INFO.remix.h) * 0.5 * c.spr.scale.y + 0.04 - f.pos.y)
	c.spr.position.y = cy
	var sc := lerpf(1.0, 0.42, clampf(t / 0.4, 0, 1)) * pump
	_spin_model(f, c.spr.rotation.z, sc, cy)
	var cores := [Color(0.85, 0.3, 1.0), Color(0.3, 0.85, 1.0), Color(1.0, 0.8, 0.3)]
	var cor: Color = cores[int(c.bph) % cores.size()]
	f.model.set_flash(0.35 + 0.3 * kick, cor)
	if is_instance_valid(c.get("luz")):
		c.luz.light_color = cor
		c.luz.light_energy = (1.5 + 5.0 * kick) * clampf(t / 0.3, 0, 1) * (1.6 if final else 1.0)
	var quem: Fighter = f.cap_by
	# ---- o parceiro de apoio aparece (miniatura) e mixa
	var ap_cfg := Apoio.cena_de(quem)
	if t >= REMIX_ENTRA and not c.has("ap") and not ap_cfg.is_empty():
		var ap := Apoio.criar(String(ap_cfg.quem), 0.01, self)
		c["ap"] = ap; c["ap_t"] = 0.0; c["dj_f"] = 0.0
		var lado: int = quem.facing   # do lado de lá do disco (o Sanka fica do lado de cá)
		c["ap_x"] = clampf(f.pos.x + lado * 0.62, -Fighter.ARENA_HALF - 0.7, Fighter.ARENA_HALF + 0.7)
		c["ap_face"] = -1 if c.ap_x > f.pos.x else 1
		var nome := String(CharDB.get_char(String(ap_cfg.quem)).get("name", "")).to_upper()
		_popup("DJ %s NO REMIX!" % nome, Color(1.0, 0.55, 1.0))
		_power_burst(Vector3(c.ap_x, 0.5, 0.3), Color(1.0, 0.9, 0.5), "star", 1.3, f.facing)
		_power_burst(Vector3(c.ap_x, 0.5, 0.3), Color(0.95, 0.4, 1.0), "ring", 1.4, f.facing)
		Sfx.play("special", 1.3, 0.7); Sfx.play("scratch", 1.2, 0.8)
	if is_instance_valid(c.get("ap")):
		var ap: Fighter = c.ap
		c.ap_t = float(c.ap_t) + dt; c.dj_f = float(c.dj_f) + dt
		# entra crescendo com um pulinho (passa um pouco do tamanho e assenta)
		var esc := float(ap_cfg.get("escala", 0.45))
		var u := clampf(float(c.ap_t) / 0.2, 0.0, 1.0)
		var pop := u * (1.0 + 0.25 * sin(u * PI))
		ap.scale = Vector3.ONE * maxf(esc * pop * (1.0 + 0.05 * kick), 0.01)
		var dj := {"fase": "final" if final else "remix", "beat": beat_ph, "vel": vel, "f": c.dj_f, "t": t - t_final}
		ap.model.dj = dj
		Apoio.animar(ap, float(c.ap_x), 0.3, int(c.ap_face), dt)
		if final and not c.get("fim_dj", false):
			# golpe final de DJ: puxa o disco, aponta para o alto, o disco grita e acelera
			c["fim_dj"] = true
			_popup("DROP!", Color(1.0, 0.9, 0.45))
			Sfx.play("scratch", 0.6, 1.0); Sfx.play("special", 1.5, 0.7)
			var mao := Vector3(float(c.ap_x), esc * 1.58 + 0.2, 0.35)
			_power_burst(mao, Color(1.0, 0.9, 0.5), "star", 1.5, f.facing)
			_power_burst(mao, Color(0.35, 0.85, 1.0), "neon", 1.4, f.facing)
			_screen_flash(0.25)
			shake = maxf(shake, 0.25)
	# ---- a cada batida: som, ondas de frequência saindo do disco, partículas e o chão vibra
	var nb := int(c.bph)
	if nb > int(c.get("beats", 0)):
		c["beats"] = nb
		var centro := Vector3(f.pos.x, cy + f.pos.y, 0.1)
		Sfx.play("beat", 1.0 + 0.3 * vel + 0.05 * float(nb % 4 == 0), 0.95)
		if nb % 2 == 0:
			Sfx.play("scratch", 0.9 + 0.5 * vel + 0.2 * float(nb % 4 == 2), 0.6)
		_power_burst(centro, cor, "ring", 1.4 + 0.12 * float(nb) + 1.2 * vel, f.facing)
		if nb % 2 == 1:
			_power_burst(centro, cores[(nb + 1) % 3], "neon", 1.0 + vel, f.facing)
		if nb % 4 == 0:
			_power_burst(centro, Color(1.0, 0.85, 0.35), "note", 1.4 + 0.6 * vel, f.facing)
			_power_burst(Vector3(f.pos.x, 0.05, 0.1), Color(1.0, 0.5, 1.0), "ring", 2.6 + vel, f.facing)   # onda no chão
			arena.excite(0.15)
		shake = maxf(shake, 0.05 + 0.04 * vel + 0.03 * float(nb % 4 == 0))


# ---- DUPLA ESCOLHIDA (pedido do Sanka, 27/12/2026)
const SOCORRO_VIDA := 0.25       # abaixo de 25% da vida o auxiliar entra
const SOCORRO_CURA := 0.5        # e dá metade da vida dele: meia barra
const SOCORRO_TEMPO := 0.9       # a barra enche neste tempo (s); durante ele o dono não leva golpe
const SOCORRO_CENA := 1.5        # tempo do auxiliar na arena
const DUPLA_PREPARO := 1.15      # fatality: entrada, pancada e pegada do auxiliar antes do golpe final
var f_socorro := {}        # quem já usou o socorro nesta luta (vale uma vez por luta, não por round)
var f_socorro_cura := {}   # dono -> vida que ainda falta receber
var dupla_fim := {}        # auxiliar no fatality e na comemoração


## auxiliar de cada lado. Sem "partner" na luta (testes antigos) vale a regra antiga: dupla oficial, sem socorro.
func _monta_duplas() -> void:
	if not cfg.has("partner") or String(cfg.get("mode", "")) == "bonus": return
	p1.parceiro_id = Apoio.resolve(p1.char_id, p2.char_id, String(cfg.partner))
	var pedido := String(cfg.get("partner2", ""))
	# o computador não repete o auxiliar do jogador; dois jogadores podem escolher o mesmo
	p2.parceiro_id = Apoio.resolve(p2.char_id, p1.char_id, pedido, p1.parceiro_id if pedido == "" else "")


## SOCORRO: com menos de 25% da vida o auxiliar entra sozinho e dá meia barra, uma vez por luta para cada lado
func _socorro_tick(dt: float) -> void:
	if phase != "fight":
		f_socorro_cura.clear()
		return
	for f in [p1, p2]:
		if f_socorro_cura.has(f):
			var v := minf(Fighter.MAX_HP * SOCORRO_CURA / SOCORRO_TEMPO * dt, float(f_socorro_cura[f]))
			f.hp = minf(f.hp + v, Fighter.MAX_HP)
			f_socorro_cura[f] = float(f_socorro_cura[f]) - v
			if float(f_socorro_cura[f]) <= 0.01: f_socorro_cura.erase(f)
		elif f.parceiro_id != "" and not f.sem_apoio and not f_socorro.has(f) and not f.ko and f.hp > 0.0 \
				and f.hp < Fighter.MAX_HP * SOCORRO_VIDA and not training and not bonus and apoio_ligado \
				and not (p1.cinematic or p2.cinematic) and not (f.state in ["special", "super", "superhit", "captured", "frozen", "transform"]):
			f_socorro_cura[f] = Fighter.MAX_HP * SOCORRO_CURA
			f.invuln = maxf(f.invuln, SOCORRO_TEMPO + 0.1)
			if net_host: Net.send_event(["socorro", _fi(f)])
			_socorro_cena(f)


func _socorro_cena(f: Fighter) -> void:
	f_socorro[f] = true
	if sim_mode: return
	_junto_entra(f, "socorro")
	_popup("%s TE DEU MEIA BARRA!" % String(CharDB.get_char(f.parceiro_id).name).to_upper() if f == _fx(me_idx) else "%s SOCORREU %s!" % [String(CharDB.get_char(f.parceiro_id).name).to_upper(), String(f.data.name).to_upper()], Color(0.5, 1.0, 0.55), 1.4)
	if f.model: f.model.set_flash(0.5, Color(0.5, 1.0, 0.55))
	for k in 3:
		_power_burst(Vector3(f.pos.x, 0.5 + 0.5 * k, 0.35), Color(0.45, 1.0, 0.55), "ring" if k == 1 else "star", 1.4, f.facing)
	Sfx.play("special", 1.4, 0.8)
	Sfx.voice(f.parceiro_id, "golpe", 1.0)


## FATALITY EM DUPLA: o auxiliar entra do outro lado, bate e segura; no golpe final batem juntos.
## No fatality com canto (Sanka) ele dança e bate no último acorde. false = luta sem auxiliar.
func _fatal_dupla_entra(w: Fighter, l: Fighter, tipo: String) -> bool:
	var quem := Apoio.no_farol(w)   # fatality O Farol: o Lucas sempre com o Sanka; nos outros, o auxiliar escolhido
	if quem == "": quem = w.parceiro_id
	if quem == "" or w.sem_apoio or bonus or not apoio_ligado: return false
	var ap := _junto_boneco(w, quem)
	ap.model.reset_visual(); ap.cur_atk = {}; ap.spin_angle = 0.0
	ap.name = "apoio_" + quem; ap.visible = true
	ap.running = true; ap.set_state("walk")
	var alvo := l.pos.x + w.facing * (0.95 if tipo == "golpe" else 1.15)
	dupla_fim = {"w": w, "l": l, "ap": ap, "tipo": tipo, "t": 0.0, "x": alvo + w.facing * 2.6, "alvo": alvo,
		"olha": -w.facing, "lx": l.pos.x, "fase": "entra"}
	announcer.text = ""; sub_announcer.text = ""   # o "TERMINE!" e os botões não cobrem a cena
	touch.visible = false
	if touch2: touch2.visible = false
	_popup("%s ENTRA NO FATALITY!" % String(CharDB.get_char(quem).name).to_upper(), Color(1.0, 0.85, 0.35), 1.1)
	return true


## a pancada do auxiliar junto com o golpe final do dono, com o efeito dele
func _fatal_dupla_bate(mid: Vector3) -> void:
	if dupla_fim.is_empty(): return
	var ap: Fighter = dupla_fim.ap
	dupla_fim.fase = "final"; dupla_fim.t = 0.0
	_junto_bate(ap, "k2", 0.04)
	var cor := ClanSuperPowerSystem.color(ap.char_id)
	var fx := String(ClanSuperPowerSystem.kit(ap.char_id).get("ult", {}).get("fx", "star"))
	for i in 2:
		_power_burst(mid + Vector3(randf_range(-0.3, 0.3), randf_range(-0.4, 0.5), 0.05), cor, fx, 2.0, int(dupla_fim.olha))


func _fatal_anuncia(w: Fighter, nome: String) -> void:
	if dupla_fim.is_empty():
		_announce("FATALITY!", nome.to_upper(), Color(0.95, 0.1, 0.1), get_viewport().get_visible_rect().size.y * 0.72)
	else:
		_announce("FATALITY EM DUPLA!", "%s + %s\n%s" % [String(w.data.name).to_upper(), String(dupla_fim.ap.data.name).to_upper(), nome.to_upper()], Color(0.95, 0.1, 0.1), get_viewport().get_visible_rect().size.y * 0.72)


func _fatal_dupla_tick(dt: float) -> void:
	if dupla_fim.is_empty(): return
	var d := dupla_fim
	var ap: Fighter = d.ap; var w: Fighter = d.w; var l: Fighter = d.l
	if not is_instance_valid(ap): dupla_fim = {}; return
	d.t = float(d.t) + dt
	var t := float(d.t)
	if ap.state == "attack" and ap.state_t > float(ap.cur_atk.startup) + float(ap.cur_atk.active) + float(ap.cur_atk.recovery):
		ap.cur_atk = {}; ap.set_state("idle")
	if phase != "fatality" and d.fase != "festa":
		# acabou: vem para o lado do vencedor (o lado que o painel do resultado não cobre) e comemora junto
		d.fase = "festa"; d.t = 0.0; d.alvo = w.pos.x - 1.05; ap.cur_atk = {}; ap.running = true; ap.set_state("walk")
	var antes := float(d.x)
	match String(d.fase):
		"entra":
			d.x = move_toward(antes, float(d.alvo), 8.0 * dt)
			if absf(float(d.x) - float(d.alvo)) < 0.02:
				ap.running = false
				if d.tipo == "baile":
					d.fase = "danca"; ap.model.mset["v"] = "dance"; ap.set_state("victory")
				else:
					d.fase = "pega"; d.t = 0.0; _junto_bate(ap, "hp", 0.1)
					ap.cur_atk.active = DUPLA_PREPARO + 0.2 + FatalityFX.OLHAR + FatalityFX.PREPARO   # fica com o braço esticado, segurando o adversário
		"pega":
			if t >= 0.12 and not d.has("bateu"):
				d.bateu = true
				var p := Vector3(float(d.lx), 1.1, 0.35)
				_spark(p, ClanSuperPowerSystem.color(ap.char_id), 1.8)
				_power_burst(p, ClanSuperPowerSystem.color(ap.char_id), String(ClanSuperPowerSystem.kit(ap.char_id).get("ult", {}).get("fx", "star")), 1.5, int(d.olha))
				Sfx.play("punch", 0.9, 1.0); Sfx.voice(ap.char_id, "golpe", 1.0)
				shake = maxf(shake, 0.25); l.model.set_flash(0.3, Color(1, 0.7, 0.3))
			# o adversário vai preso do auxiliar para o vencedor, tremendo
			if t >= 0.12: l.pos.x = float(d.lx) - w.facing * 0.12 + sin(t * 55.0) * 0.025
		"danca":
			ap.model.mset["v"] = "dance"
		"festa":
			if ap.state == "walk":
				d.olha = signi(int(signf(float(d.alvo) - antes))) if absf(float(d.alvo) - antes) > 0.05 else int(d.olha)
				d.x = move_toward(antes, float(d.alvo), 5.0 * dt)
				if absf(float(d.x) - float(d.alvo)) < 0.02:
					d.olha = 1; ap.running = false; ap.set_state("victory")
	ap.vel = Vector2((float(d.x) - antes) / maxf(dt, 0.001), 0.0)
	ap.scale = Vector3.ONE
	Apoio.animar(ap, float(d.x), JUNTO_Z, int(d.olha), dt)


# ---- DUPLAS DE APOIO (scripts/apoio.gd): o parceiro entra no especial e no supremo, bate junto e sai.
# Só visual: fica fora do passo da luta (sem dano, sem colisão, sem mexer no controle).
var apoio_ligado := true   # os testes desligam para comparar a luta com e sem parceiro
var juntos := {}       # dono -> {ap, modo, x, t, sai, n, ...}  (nunca mais de um na arena)
var parceiros := {}    # dono -> boneco do parceiro já montado e escondido (a entrada não engasga no celular)
const JUNTO_ENTRA := 0.2     # corrida de entrada
const JUNTO_SAI := 0.28      # pulo de saída
const JUNTO_Z := -0.35       # um passo atrás dos lutadores: os corpos não se atravessam
const JUNTO_FORA := 1.0     # dono encostado no canto: o parceiro pode ficar um pouco além do limite
const JUNTO_SUPER := ["p1", "p2", "k1", "hp", "p1", "k1", "k2"]   # um golpe para cada pancada do supremo
const JUNTO_ESPECIAL := {"projectile": ["hp", "p1"], "dash": ["hp", "k1"], "spin": ["k2", "p2"], "sweep": ["k1", "hp"], "burst": ["hp", "k2"]}


func _parceiros_carrega() -> void:
	# arte do supremo (cabelo solto do Sanka) já na memória: a troca não engasga no celular
	for f in [p1, p2]:
		var nome := String(f.kit.get("arte_super", {}).get("arte", ""))
		if nome == "" or f.has_meta("arte_super"): continue
		var refs := [load("res://assets/sprites/%s.png" % nome)]
		for i in 5: refs.append(load("res://assets/rigs/%s_w%d.png" % [nome, i]))
		for L in JSON.parse_string(FileAccess.get_file_as_string("res://assets/rigs/%s.json" % nome)).layers:
			for k in ["tex", "wtex"]:
				if L.has(k): refs.append(load("res://assets/rigs/" + String(L[k])))
		f.set_meta("arte_super", refs)
	for f in [p1, p2]:
		if f.kit.get("ult", {}).has("grupo"): _grupo_monta(f)
		for g in ["", "projectile", "dash", "spin", "sweep"]:
			var q := Apoio.parceiro_na_luta(f, g)
			if q != "": _junto_boneco(f, q)


func _junto_boneco(f: Fighter, quem: String) -> Fighter:
	if not parceiros.has(f): parceiros[f] = {}
	var ap: Fighter = parceiros[f].get(quem)
	if not is_instance_valid(ap):
		ap = Apoio.criar(quem, 0.01, self)
		ap.name = "guardado_" + quem; ap.visible = false
		parceiros[f][quem] = ap
	return ap


## modo "especial" (ao lado do dono) ou "super" (do outro lado do adversário)
func _junto_entra(f: Fighter, modo: String, golpe := "") -> void:
	var quem := Apoio.parceiro_na_luta(f, golpe)
	if quem == "" or bonus or not apoio_ligado: return
	if modo == "especial" and juntos.has(f) and juntos[f].modo == modo and juntos[f].ap.char_id == quem and float(juntos[f].sai) < 0.0:
		juntos[f].n = 0; juntos[f].t0 = float(juntos[f].t); juntos[f].golpe = golpe
		return   # já está em cena: continua batendo, não entra outro
	for d in juntos.keys(): _junto_sai(d)   # um apoio de cada vez na arena
	var ap := _junto_boneco(f, quem)
	ap.model.reset_visual(); ap.cur_atk = {}; ap.spin_angle = 0.0
	ap.name = "apoio_" + quem; ap.visible = true
	ap.running = true; ap.set_state("walk")
	var j := {"ap": ap, "modo": modo, "t": 0.0, "t0": 0.0, "sai": -1.0, "n": 0, "golpe": golpe, "x": 0.0}
	juntos[f] = j
	var alvo := _junto_lugar(f, j)
	j.x = alvo.x - alvo.y * 1.3   # vem correndo de trás do lugar dele
	var cor := ClanSuperPowerSystem.color(quem)
	_power_burst(Vector3(alvo.x, 0.3, 0.2), cor, String(ClanSuperPowerSystem.kit(quem).get("ult", {}).get("fx", "star")), 0.9, int(alvo.y))
	if modo == "socorro":
		ap.running = true
	if modo == "super":
		_popup("%s NO APOIO!" % String(CharDB.get_char(quem).name).to_upper(), Color(1.0, 0.85, 0.35))
		_power_burst(Vector3(alvo.x, 0.5, 0.3), Color(1.0, 0.8, 0.25), "ring", 1.3, f.facing)
	_junto_anima(f, j, 0.0)


## lugar do parceiro (x) e para onde ele olha (y = 1 ou -1)
func _junto_lugar(f: Fighter, j: Dictionary) -> Vector2:
	var lim := Fighter.ARENA_HALF + JUNTO_FORA
	if j.modo == "super":
		return Vector2(clampf(f.opponent.pos.x + f.facing * 0.95, -lim, lim), -f.facing)
	return Vector2(clampf(f.pos.x - f.facing * (0.75 + f.model.body_radius()), -lim, lim), f.facing)


## faz o parceiro bater de modo que o golpe dele chegue em `falta` segundos
func _junto_bate(ap: Fighter, nm: String, falta: float) -> void:
	ap._start_attack(nm)
	ap.cur_atk.startup = maxf(falta, 0.04)
	ap.cur_atk.recovery = minf(float(ap.cur_atk.recovery), 0.2)


## efeito de cada pancada do supremo (0 a 6), chamado junto com ela
func _junto_golpe(f: Fighter, n: int, point: Vector3) -> void:
	if not juntos.has(f) or juntos[f].modo != "super": return
	var j: Dictionary = juntos[f]
	var quem: String = j.ap.char_id
	var garrafada := quem == "alexandre"
	if n == 4 and not sim_mode:
		if garrafada: Sfx.voice(quem, "golpe_3", 1.0, true)   # "Toma, campeão!"
		else: Sfx.voice(quem, "golpe", 1.0)
	if n == 6:
		if garrafada:
			# a garrafada fecha junto com a última pancada
			_power_burst(point, Color(0.75, 0.92, 1.0), "glass", 1.6, -f.facing)
			_power_burst(point, Color(1.0, 0.82, 0.25), "coin", 1.4, -f.facing)
			Sfx.play("bottle", 1.0, 1.0)
		else:
			# cada parceiro fecha com o efeito do supremo dele
			var cp := ClanSuperPowerSystem.color(quem)
			_power_burst(point, cp, String(ClanSuperPowerSystem.kit(quem).get("ult", {}).get("fx", "star")), 1.6, -f.facing)
			_power_burst(point, cp.lightened(0.4), "ring", 1.4, -f.facing)


func _junto_update(dt: float) -> void:
	# o supremo acertou: o parceiro entra na hora em que a sequência começa (vale também para quem entrou na sala)
	for f in [p1, p2]:
		if is_instance_valid(f) and f.state == "super" and f.super_step >= 1 and f.super_step <= 7 \
				and not (juntos.has(f) and juntos[f].modo == "super") and Apoio.de(f.char_id, "super").is_empty() \
				and not f.kit.get("ult", {}).has("grupo"):
			_junto_entra(f, "super")
	for f in juntos.keys():
		var j: Dictionary = juntos[f]
		if not is_instance_valid(f) or not is_instance_valid(j.ap):
			_junto_sai(f)
			continue
		if net_guest or hitstop <= 0.0 or float(j.sai) >= 0.0: j.t += dt * slow   # para junto com a luta na pausa do impacto
		var ap: Fighter = j.ap
		var tp: float = float(j.t) - float(j.t0)
		if float(j.sai) < 0.0:
			var acabou := false
			if j.modo == "super":
				acabou = f.state != "super" or f.super_step > 7
				if not acabou and int(j.n) < 7:
					var falta: float = float(Fighter.SUPER_TEMPOS[j.n]) - f.state_t
					if falta <= 0.13:
						_junto_bate(ap, JUNTO_SUPER[j.n], falta); j.n += 1
				elif acabou and ap.state == "attack": acabou = f.state != "super"   # termina o último golpe antes de sair
			elif j.modo == "socorro":
				if ap.state == "idle" and tp > JUNTO_ENTRA: ap.set_state("victory")   # incentiva o dono
				acabou = tp > SOCORRO_CENA or f.ko or f.state in ["super", "superhit", "captured"]
			else:
				# bate junto com o golpe do dono e emenda outro
				var chega: float = maxf(float(f.cur_atk.get("startup", 0.24)) if f.state == "special" else 0.0, 0.26)
				var gs: Array = JUNTO_ESPECIAL.get(j.golpe, JUNTO_ESPECIAL.dash)
				if int(j.n) < 2 and f.state == "special" and tp >= chega + 0.28 * int(j.n) - 0.12:
					_junto_bate(ap, gs[j.n], 0.12); j.n += 1
				acabou = f.state in ["hitstun", "stagger", "knockdown", "captured", "frozen", "superhit", "super"] or f.ko \
					or (f.state != "special" and ap.state != "attack" and tp > 0.12)   # na sala Wi-Fi o aviso do golpe chega antes do estado
			if phase != "fight" and phase != "ko": acabou = true
			if acabou:
				j.sai = 0.0; ap.cur_atk = {}; ap.running = false; ap.set_state("jump")
				j["xs"] = j.x
		if float(j.sai) >= 0.0:
			j.sai += dt
			if float(j.sai) >= JUNTO_SAI:
				_junto_sai(f)
				continue
		_junto_anima(f, j, dt)


func _junto_anima(f: Fighter, j: Dictionary, dt: float) -> void:
	var ap: Fighter = j.ap
	var alvo := _junto_lugar(f, j)
	var y := 0.0; var esc := 1.0
	if float(j.sai) >= 0.0:
		# sai pulando para trás e some
		var u := clampf(float(j.sai) / JUNTO_SAI, 0.0, 1.0)
		j.x = float(j.xs) - ap.facing * 1.1 * u
		y = 0.7 * sin(u * PI); esc = 1.0 - u * u
		ap.vel = Vector2(-ap.facing * 4.0, 4.0 * cos(u * PI))
		alvo.y = ap.facing
	else:
		var u := clampf(float(j.t) / JUNTO_ENTRA, 0.0, 1.0)
		esc = lerpf(0.5, 1.0, u)
		var antes: float = j.x
		j.x = move_toward(antes, alvo.x, maxf(9.0, absf(alvo.x - antes) * 10.0) * dt)
		ap.vel = Vector2((float(j.x) - antes) / maxf(dt, 0.001), 0.0)
		if ap.state == "walk" and u >= 1.0 and absf(float(j.x) - alvo.x) < 0.05:
			ap.running = false; ap.set_state("idle")
		if ap.state == "attack" and ap.state_t > float(ap.cur_atk.startup) + float(ap.cur_atk.active) + float(ap.cur_atk.recovery):
			ap.cur_atk = {}; ap.set_state("idle")
	ap.scale = Vector3.ONE * maxf(Apoio.ESCALA_JUNTO * esc, 0.01)
	Apoio.animar(ap, float(j.x), JUNTO_Z, int(alvo.y), dt, y)


func _junto_sai(f) -> void:
	if juntos.has(f):
		var ap = juntos[f].ap
		if is_instance_valid(ap):
			ap.visible = false; ap.name = "guardado_" + ap.char_id
			ap.cur_atk = {}; ap.running = false; ap.set_state("idle")
		juntos.erase(f)


func _cap_fx_clear(f: Fighter) -> void:
	if caps.has(f):
		var c: Dictionary = caps[f]
		if is_instance_valid(c.node):
			c.node.queue_free()
		# o parceiro de apoio sai junto (não pode ficar preso na arena)
		if is_instance_valid(c.get("ap")):
			c.ap.queue_free()
		if c.kind in ["drinque", "udrink", "chumana"] and is_instance_valid(f.cap_by) and f.cap_by.model:
			f.cap_by.model.scale = Vector3.ONE   # o Kelvin volta ao tamanho dele
			f.cap_by.model.set_flash(0.0)
		caps.erase(f)
	if is_instance_valid(f) and f.model:
		f.model.visible = true; f.model.scale = Vector3.ONE
		f.model.rotation = Vector3.ZERO; f.model.position = Vector3.ZERO


## gira o desenho do lutador em volta do meio do corpo (ângulo a) e põe o centro na altura cy
func _spin_model(f: Fighter, a: float, sc: float, cy: float) -> void:
	var hc := f.model.sprite_h * 0.5 * sc
	var off := Vector2(0, -hc).rotated(a)
	f.model.scale = Vector3.ONE * sc
	f.model.rotation = Vector3(0, 0, a)
	f.model.position = Vector3(off.x, off.y + cy, 0)


# ---- falas espontâneas no meio da luta (com legenda em cima da cabeça)
# ---------------------------------------------------------------- Dança em Grupo (super da Mama Cadela)
## Os dançarinos são silhuetas de luz com o corpo e a dança da própria lutadora, até chegar a arte deles.
## É só visual: o dano é o do super (330, igual ao de todos).
var grupo := {}          # {dono, t, bon: [Fighter...], sai}
var grupo_pronto := {}   # dono -> silhuetas já montadas e escondidas (a entrada não engasga)
const GRUPO_LUGAR := [Vector2(-1.7, -0.7), Vector2(-0.75, -1.15), Vector2(1.75, -1.15), Vector2(2.7, -0.7)]   # x a partir do dono, z
const GRUPO_COR := [Color(0.95, 0.3, 0.9), Color(0.6, 0.35, 1.0), Color(1.0, 0.75, 0.25), Color(0.35, 0.7, 1.0)]


func _grupo_monta(f: Fighter) -> Array:
	if not grupo_pronto.has(f):
		var l := []
		for i in mini(int(f.kit.ult.grupo), GRUPO_LUGAR.size()):
			var b := Apoio.criar(f.char_id, 0.9, self)
			b.name = "dancarino_%d" % i; b.visible = false
			b.model.mset["v"] = "dance"
			b.model.set_silhueta(GRUPO_COR[i])
			l.append(b)
		grupo_pronto[f] = l
	return grupo_pronto[f]


func _grupo_update(dt: float) -> void:
	if grupo.is_empty():
		for f in [p1, p2]:
			if is_instance_valid(f) and f.state == "super" and f.super_step >= 1 and f.super_step <= 7 and f.kit.get("ult", {}).has("grupo"):
				grupo = {"f": f, "t": 0.0, "bon": _grupo_monta(f), "sai": -1.0, "n": 0}
				for d in juntos.keys(): _junto_sai(d)
				_popup("DANÇA EM GRUPO!", Color(1.0, 0.45, 0.95))
				for b in grupo.bon: b.visible = true; b.set_state("victory")
		if grupo.is_empty(): return
	var f: Fighter = grupo.f
	if not is_instance_valid(f): grupo = {}; return
	grupo.t += dt
	if float(grupo.sai) < 0.0 and (f.state != "super" or f.super_step > 7 or phase not in ["fight", "ko"]):
		grupo.sai = 0.0
	if float(grupo.sai) >= 0.0: grupo.sai += dt
	var u := clampf(float(grupo.t) / 0.25, 0.0, 1.0) * (1.0 - clampf(float(grupo.sai) / 0.35, 0.0, 1.0))
	arena.dancar(120.0)
	# a cada pancada, dois dançarinos avançam e batem junto
	var bate: int = f.super_step - 1
	if bate > int(grupo.n) and bate <= 6:
		grupo.n = bate
	for i in grupo.bon.size():
		var b: Fighter = grupo.bon[i]
		var lug: Vector2 = GRUPO_LUGAR[i]
		var falta := 9.0
		if float(grupo.sai) < 0.0 and f.super_step >= 1 and f.super_step <= 7:
			falta = float(Fighter.SUPER_TEMPOS[f.super_step - 1]) - f.state_t
		var vez: bool = f.super_step == 7 or (f.super_step + i) % 2 == 0
		if vez and falta < 0.12 and falta > 0.0 and b.state != "attack":
			b._start_attack("p1" if i % 2 == 0 else "k1"); b.cur_atk.startup = 0.1; b.cur_atk.recovery = 0.12
		if b.state == "attack" and b.state_t > float(b.cur_atk.startup) + float(b.cur_atk.active) + float(b.cur_atk.recovery):
			b.cur_atk = {}; b.set_state("victory")
		var x: float = f.pos.x + f.facing * lug.x
		var olha := 1 if f.opponent.pos.x > x else -1
		b.scale = Vector3.ONE * maxf(0.9 * u, 0.01)
		Apoio.animar(b, x + (0.25 * olha if b.state == "attack" else 0.0), lug.y, olha, dt, 0.0)
	if float(grupo.sai) > 0.35:
		for b in grupo.bon: b.visible = false; b.cur_atk = {}
		grupo = {}


var taunt_t := {}
var taunt_lbl := {}
var props := {}   # vencedor -> objeto na mão (Campari do Barolo...)


func _taunts(dt: float) -> void:
	if sim_mode or phase != "fight" or online:
		return
	for f in [p1, p2]:
		if not taunt_t.has(f):
			taunt_t[f] = randf_range(5.0, 10.0)
		taunt_t[f] -= dt
		# não corta uma fala ou canto que ainda está tocando (A Maré Tá Cheia do Lucas, canto do Sanka...):
		# a provocação espera a voz calar e mais um respiro, para o canto que vem logo depois da fala entrar
		if not Sfx.fala_agora(f.char_id).is_empty():
			taunt_t[f] = maxf(taunt_t[f], 1.5)
			continue
		var other: Fighter = p2 if f == p1 else p1
		var falando: bool = taunt_lbl.has(other) and is_instance_valid(taunt_lbl[other])
		if taunt_t[f] <= 0.0 and f.state in ["idle", "walk", "crouch"] and not falando:
			taunt_t[f] = randf_range(9.0, 16.0)
			if _provocada(other) and float(apelido_cd.get(other, 0.0)) <= 0.0 and randf() < 0.6:
				_apelido(other); continue
			var linhas := Falas.provoca(f.char_id)
			if linhas.is_empty():
				continue
			var i := randi() % linhas.size()
			Sfx.voice(f.char_id, "provoca" if i == 0 else "provoca_%d" % (i + 1), 1.0, true)
			_legenda(f, String(linhas[i]))


## Provocação da Mama Condessa (kit "apelido" e "resposta", pedido do Sanka): o adversário a chama pelo apelido,
## ela fica furiosa, vai para cima e responde. No máximo uma vez a cada 12 s. Na rede quem decide é quem criou a sala.
const APELIDO_ESPERA := 12.0
const FURIA_T := 4.5
var furia_lbl := []    # a legenda da resposta acompanha a lutadora
var apelido_cd := {}   # quem foi provocada -> tempo até poder de novo
var apelido_de := {}   # quem foi provocada -> tempo até a resposta


func _provocada(f: Fighter) -> bool:
	var o: Fighter = p2 if f == p1 else p1
	return f.kit.has("apelido") and o != null and not o.kit.has("apelido")


func _apelido(f: Fighter, demora := 0.0) -> void:
	if sim_mode or net_guest or phase != "fight" or f.ko or not _provocada(f) or float(apelido_cd.get(f, 0.0)) > 0.0 or apelido_de.has(f):
		return
	var o: Fighter = p2 if f == p1 else p1
	if o.ko: return
	apelido_cd[f] = APELIDO_ESPERA
	apelido_de[f] = demora + 1.0
	var n := randi() % (f.kit.apelido as Array).size()
	if demora > 0.0:
		get_tree().create_timer(demora).timeout.connect(func():
			if is_instance_valid(self) and is_inside_tree() and phase == "fight": _apelido_fala(f, n))
	else:
		_apelido_fala(f, n)


func _apelido_fala(f: Fighter, n: int) -> void:
	if net_host: Net.send_event(["apelido", _fi(f), n])
	var o: Fighter = p2 if f == p1 else p1
	Sfx.voice(o.char_id, "apelido" if n == 0 else "apelido_%d" % (n + 1), 1.0, true)
	_legenda(o, String(f.kit.apelido[n]))


func _furia(f: Fighter) -> void:
	if net_host: Net.send_event(["furia", _fi(f)])
	Sfx.voice(f.char_id, "resposta", 1.0, true)
	_legenda(f, String(f.kit.get("resposta", "")), 2.8)
	var lb: Label3D = taunt_lbl[f]
	lb.modulate = Color(1.0, 0.45, 0.8); lb.outline_modulate = Color(0.12, 0.0, 0.08); lb.font_size = 38; lb.outline_size = 18; lb.position.y -= 0.05
	furia_lbl = [f, lb]
	f.model.set_flash(0.3, Color(1.0, 0.25, 0.6))
	_power_burst(Vector3(f.pos.x, f.pos.y + 1.1, 0.4), Color(1.0, 0.2, 0.55), "ring", 1.3, f.facing)
	if not net_guest:
		f.furia_t = FURIA_T; f.furia_ida = 0.9


func _apelido_update(dt: float) -> void:
	if furia_lbl.size() == 2:
		if is_instance_valid(furia_lbl[1]): furia_lbl[1].position.x = furia_lbl[0].pos.x
		else: furia_lbl = []
	for f in apelido_cd.keys(): apelido_cd[f] = maxf(float(apelido_cd[f]) - dt, 0.0)
	for f in apelido_de.keys():
		if phase != "fight" or f.ko:
			apelido_de.erase(f); continue
		apelido_de[f] = float(apelido_de[f]) - dt
		# responde quando já pode ir para cima (não no meio do golpe, do supremo nem caída)
		if float(apelido_de[f]) <= 0.0 and (f.state in ["idle", "walk", "crouch", "block"] or float(apelido_de[f]) < -4.0):
			apelido_de.erase(f)
			_furia(f)


func _legenda(f: Fighter, txt: String, dur := 1.4) -> void:
	if taunt_lbl.has(f) and is_instance_valid(taunt_lbl[f]):
		taunt_lbl[f].queue_free()
	var l := Label3D.new()
	l.text = txt; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 46; l.outline_size = 14; l.pixel_size = 0.0045
	l.modulate = Color(1.0, 0.95, 0.75); l.outline_modulate = Color(0.1, 0.05, 0.0)
	l.no_depth_test = true; l.render_priority = 10
	l.position = Vector3(f.pos.x, f.model.sprite_h + 0.35, 0.6)
	add_child(l)
	taunt_lbl[f] = l
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.25, dur + 0.4)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(dur)
	tw.tween_callback(l.queue_free)


## objeto que o vencedor segura na comemoração (kit.win.prop)
func _victory_prop(f: Fighter) -> void:
	var nome := String(f.kit.get("win", {}).get("prop", ""))
	if nome == "" or sim_mode:
		return
	if props.has(f) and is_instance_valid(props[f].node):
		props[f].node.queue_free()
	var sp := Powers.sprite(nome, 0.5)
	add_child(sp)
	props[f] = {"node": sp, "t": 0.0, "st": "victory"}
	if nome == "campari":
		_popup("UM CAMPARI PRA COMEMORAR!", Color(1.0, 0.3, 0.25))


## põe a garrafa na boca do lutador, virada para cima: k = 0 na mão, 1 bebendo (posição na arena)
func _bebe_garrafa(f: Fighter, g: Sprite3D, k: float, t: float) -> void:
	var alt: float = g.texture.get_height() * g.pixel_size * g.scale.y
	var boca := f.model.sprite_point("head")
	var mao := f.model.sprite_point("hand_f")
	if boca == Vector3.INF or mao == Vector3.INF:
		return
	boca += Vector3(f.facing * 0.06, -f.model.sprite_h * 0.105, 0)   # o ponto "head" é o alto da cabeça
	# para onde aponta o fundo da garrafa: deitada na mão e, bebendo, cada vez mais para cima
	var ang := lerpf(-1.2, 0.35 + 0.25 * clampf(t / 1.2, 0.0, 1.0) + 0.05 * sin(t * 13.0), k)
	var fundo := Vector2(cos(ang) * f.facing, sin(ang))
	var c := boca + Vector3(fundo.x, fundo.y, 0) * alt * 0.5
	g.position = mao.lerp(c, k) + Vector3(0, 0, 0.3)
	g.rotation.z = Vector2(0, 1).angle_to(-fundo)


## penúltimo chefão: com a barra vazia e um respiro, o Kelvin toma um gole e enche o poder de novo
func _kelvin_chefe(dt: float) -> void:
	if not chefe_kelvin or phase != "fight" or net_guest:
		return
	gole_cd -= dt
	if gole_cd <= 0.0 and p2.energy < 40.0 and p2.can_act() and p2.pos.y <= 0.01 and absf(p2.pos.x - p1.pos.x) > 1.5 \
			and p1.state not in ["super", "special"]:
		gole_cd = GOLE_ESPERA
		p2.toma_gole()


const GOLE_ESPERA := 12.0


func _update_props(dt: float) -> void:
	for fk in props.keys():
		var f: Fighter = fk
		var pr: Dictionary = props[fk]
		if not is_instance_valid(f) or not is_instance_valid(pr.node) or f.state != String(pr.get("st", "victory")):
			if is_instance_valid(pr.node): pr.node.queue_free()
			props.erase(fk)
			continue
		pr.t += dt
		if String(pr.st) == "charge" and f.kit.get("carga_bebe", false):
			_bebe_garrafa(f, pr.node, clampf(pr.t / 0.35, 0.0, 1.0), pr.t)
			continue
		var hand := f.model.sprite_point("hand_f")
		var head := f.model.sprite_point("head")
		if hand == Vector3.INF:
			hand = Vector3(f.pos.x + f.facing * 0.3, 1.3, 0)
		# leva a garrafa à boca e vira para beber (e repete)
		var k := clampf(pr.t / 0.6, 0.0, 1.0)
		var tgt: Vector3 = hand.lerp(head + Vector3(f.facing * 0.12, -0.1, 0), k * 0.6) if head != Vector3.INF else hand
		pr.node.position = tgt + Vector3(0, 0.1, 0.35)
		var gole := sin(pr.t * 2.2) * 0.5 + 0.5
		pr.node.rotation.z = -f.facing * (0.3 + k * (1.6 + gole * 0.5))
		pr.node.flip_h = f.facing < 0


func _update_status_fx(dt: float) -> void:
	_junto_update(dt)
	BarmanFX.especiais(self, dt)
	SankaFX.especiais(self, dt)
	MillyFX.especiais(self, dt)
	ComandoFX.especiais(self, dt)
	TodosFX.especiais(self, dt)
	_grupo_update(dt)
	_taunts(dt)
	_apelido_update(dt)
	_update_props(dt)
	_kelvin_chefe(dt)
	for f in [p1, p2]:
		if f == null or not is_instance_valid(f):
			continue
		if caps.has(f):
			var c: Dictionary = caps[f]
			c.t += dt
			var t: float = c.t
			c.node.position = Vector3(f.pos.x, f.pos.y, 0.0)
			if f.state != "captured":
				_cap_fx_clear(f)   # saiu por outro motivo (fim do round, KO)
				continue
			match String(c.kind):
				"garrafa":
					_spin_model(f, sin(t * 2.5) * 0.06, 0.6, f.model.sprite_h * 0.3 + 0.2)
					c.spr.rotation.z = sin(t * 2.5) * 0.06
				"coqueteleira":
					# o Kelvin sacode: a coqueteleira pula e balança, com pancadas
					c.spr.rotation.z = sin(t * 26.0) * 0.38
					c.spr.position.y = 0.95 + absf(sin(t * 13.0)) * 0.45
					c.pulse -= dt
					if c.pulse <= 0.0:
						c.pulse = 0.24
						_spark(Vector3(f.pos.x, f.pos.y + 1.0 + randf() * 0.6, 0.6), Color(1, 1, 1), 0.6)
						Sfx.play("punch", 1.3, 0.5)
						shake = maxf(shake, 0.08)
				"vinil":
					# RAINHA DO VINIL: o adversário vira o selo do disco (gira junto, roxo) e a Milly
					# mixa: batida a cada tempo, scratch, o disco pulsa e solta ondas de choque
					var bpm_t := 0.32
					var beat_ph := fmod(t, bpm_t) / bpm_t
					var pump := 1.0 + 0.14 * exp(-beat_ph * 6.0)
					c.spr.rotation.z -= dt * (9.0 + 8.0 * clampf(t / 2.0, 0.0, 1.0))
					c.spr.scale = Vector3.ONE * pump * lerpf(1.0, 1.18, clampf(t / 2.4, 0, 1))
					# o disco nunca entra no chão: o centro sobe junto com o tamanho
					var cy: float = maxf(1.1, float(CAP_INFO.vinil.h) * 0.5 * c.spr.scale.y + 0.04 - f.pos.y)
					c.spr.position.y = cy
					var sc := lerpf(1.0, 0.42, clampf(t / 0.4, 0, 1)) * pump
					_spin_model(f, c.spr.rotation.z, sc, cy)
					f.model.set_flash(0.35 + 0.25 * exp(-beat_ph * 5.0), Color(0.85, 0.3, 1.0))
					if is_instance_valid(f.cap_by) and f.cap_by.model:
						f.cap_by.model.mixa_t = 0.12   # a Milly mixa enquanto o disco toca
					c.pulse -= dt
					if c.pulse <= 0.0:
						c.pulse = bpm_t
						c["beats"] = int(c.get("beats", 0)) + 1
						var bt: int = c.beats
						Sfx.play("beat", 1.0 + 0.05 * float(bt % 4 == 0), 0.95)
						if bt % 2 == 0:
							Sfx.play("scratch", 0.9 + 0.25 * float(bt % 4 == 2), 0.55)
						_power_burst(Vector3(f.pos.x, cy, 0.1), Color(0.8, 0.35, 1.0) if bt % 2 else Color(0.35, 0.85, 1.0), "ring", 1.2 + 0.15 * float(bt), f.facing)
						if bt % 4 == 0:
							_power_burst(Vector3(f.pos.x, cy, 0.2), Color(1.0, 0.85, 0.35), "note", 1.4, f.facing)
							_power_burst(Vector3(f.pos.x, 0.05, 0.1), Color(1.0, 0.5, 1.0), "ring", 2.6, f.facing)   # onda no chão
						shake = maxf(shake, 0.06 + 0.02 * float(bt % 4 == 0))
						if is_instance_valid(f.cap_by) and f.cap_by.model:
							f.cap_by.model.set_flash(0.25, Color(0.9, 0.5, 1.0))
				"remix":
					_remix_update(f, c, dt)
				"rede":
					_rede_update(f, c, dt)
				"farol":
					_farol_update(f, c, dt)
				"drinque":
					_drinque_update(f, c, dt)
				"udrink", "chumana":
					BarmanFX.update(self, f, c, dt)
				_ when PoderesFX.captura(c.kind) != null:
					PoderesFX.captura(c.kind).update(self, f, c, dt)
				"gelo":
					f.model.set_flash(0.55, Color(0.6, 0.85, 1.0))
				"alma":
					# o corpo fica cinza e a alma sobe, balança e vai sendo "pintada"
					f.model.set_flash(0.7, Color(0.55, 0.55, 0.6))
					var up := clampf(t / 0.7, 0.0, 1.0)
					c.spr.position = Vector3(sin(t * 3.0) * 0.12, f.model.sprite_h * 0.5 + up * 0.9, 0.25)
					c.spr.modulate.a = 0.6 * up * (0.8 + 0.2 * sin(t * 9.0))
					c.spr.scale = Vector3.ONE * (1.0 + 0.04 * sin(t * 5.0))
					c.pulse -= dt
					if c.pulse <= 0.0:
						c.pulse = 0.22
						var pp := Vector3(f.pos.x + randf_range(-0.4, 0.4), f.model.sprite_h * 0.5 + up * 0.9 + randf_range(-0.6, 0.6), 0.5)
						_power_burst(pp, Color.WHITE, "paint", 0.7, f.facing)
		elif f.mix_t > 0.0:
			# Mixagem Corporal: de cabeça para baixo enquanto dura
			_spin_model(f, PI, 1.0, f.model.sprite_h * 0.5)
			f.model.set_flash(0.15 + 0.1 * sin(phase_t * 12.0), Color(0.95, 0.4, 1.0))
		elif f.model and (f.model.rotation.z != 0.0 or f.model.position != Vector3.ZERO) and phase == "fight":
			f.model.rotation = Vector3.ZERO; f.model.position = Vector3.ZERO; f.model.scale = Vector3.ONE
