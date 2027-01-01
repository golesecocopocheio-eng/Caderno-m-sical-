class_name Festa
extends RefCounted
## FASE BÔNUS: FESTA DA BANDA (pedido do Sanka, 28/12/2026). Entra no lugar do bônus do carro (história e arcade,
## a cada 4 lutas). O bônus do carro continua no código (fight.gd, "bonus_tipo": "carro") e no histórico.
##   1. Palco no Bar Clandestino: Porco Aranha (vocalista, no meio), Sanka (violão), Lucas (microfone), Milly (DJ) e
##      Mama Condessa (dança) tocam; o Mathias pinta um quadro do lado. Todos são só figurantes (não lutam).
##      Quem o jogador escolheu não aparece duas vezes: o lugar dele na banda fica com o próprio jogador.
##   2. TOCAR JUNTO: as notas chegam no tempo da música (music_brasil, 136 batidas por minuto) e o jogador aperta
##      soco (linha de cima) ou chute (linha de baixo) na hora certa. Cada acerto vale pontos e pinta o quadro.
##   3. A SOMBRA: as luzes baixam e a sombra do jogador sai do quadro do Mathias. É o mesmo lutador, todo escuro,
##      com os mesmos golpes e a mesma força. Um round. O ritmo vira energia para a luta (até a barra cheia).
##   4. Resultado: pontos do ritmo + vitória. Conta em Game.progress.bonus_festas (os carros salvos continuam).

const MUSICA := "music_brasil"
const BEAT := 0.44119            # medido na gravação (136 batidas por minuto)
const BEAT0 := 0.1975            # primeira batida da gravação (s)
const PRIMEIRA := 11             # primeira nota na batida 11 (~5 s): dá tempo de ler o aviso
const NOTAS_BATIDAS := 40        # quanto dura o ritmo (40 batidas, ~17,6 s)
const VIAGEM := 1.9              # segundos que a nota leva para atravessar a tela
const PERFEITO := 0.11           # janela de acerto (s)
const BOM := 0.22
const SOMBRA_TEMPO := 45.0
const INTRO := 3.2
## a cada 8 batidas: [batida, linha] (0 = soco, 1 = chute). Duas frases que se alternam.
const FRASES := [
	[[0, 0], [2, 1], [4, 0], [6, 1]],
	[[0, 0], [1, 0], [2, 1], [4, 0], [5, 1], [6, 1]],
]
## banda: quem, x no palco, olha para, estado e pose
const BANDA := [
	{"id": "sanka", "x": -3.3, "olha": 1, "faz": "victory"},
	{"id": "lucas", "x": -1.5, "olha": 1, "faz": "victory"},
	{"id": "roqueiro", "x": 0.3, "olha": 1, "faz": "victory"},   # vocalista (pedido do Sanka), no meio com o microfone
	{"id": "mamacadela", "x": 2.0, "olha": -1, "faz": "victory"},
	{"id": "milly", "x": 3.8, "olha": -1, "faz": "dj"},
]
const PALCO_X := 0.3
const PALCO_Z := -4.2
const PALCO_Y := 0.35
const QUADRO := Vector3(-4.7, 0.0, -1.6)   # cavalete do Mathias (à esquerda: a sombra sai dele e luta desse lado)
const MATHIAS_X := -5.6
const LADO_JOGADOR := 2.6                  # na festa o jogador fica à direita e a sombra à esquerda
const COR_SOMBRA := Color(0.3, 0.12, 0.5)

var f                      # a luta (fight.gd)
var raiz: Node3D
var banda: Array = []      # {"ap": Fighter, "x", "z", "olha", "faz", "y"}
var luzes: Array = []      # SpotLight3D
var tela_pintura: MeshInstance3D
var pintura_mat: StandardMaterial3D
var pinta := 0.0           # quanto do quadro já está pintado (0 a 1)
var notas: Array = []      # {"t", "linha", "feita": "" | "perfeito" | "bom" | "erro"}
var relogio := 0.0         # tempo da música (s)
var tocando := false
var acertos := 0
var perfeitos := 0
var combo := 0
var maior_combo := 0
var pontos := 0
var venceu := false
var acabou_luta := false
var pista: Control
var aviso := ""            # PERFEITO! / BOM! / ERROU
var aviso_t := 0.0
var aviso_cor := Color.WHITE
var luz_baixa := 0.0
var sombra_saiu := false
var auto := false          # testes: o computador toca e luta sozinho
var final: FinalBonus      # final próprio do lutador quando vence o bônus (final_bonus.gd)


func _init(luta) -> void:
	f = luta
	auto = f.sim_mode or f.cfg.get("autoplay", false)


## monta o palco, a banda, o cavalete e a pista de notas; a sombra fica escondida até sair do quadro
func monta() -> void:
	f.ai.mode = "idle"
	f.presented = true
	f.p2.training_dummy = true
	f.p2.sem_apoio = true
	f.p2.visible = false
	f.p2.data = f.p2.data.duplicate(); f.p2.data.name = "SOMBRA"
	f.p2.model.sombra = true
	raiz = Node3D.new(); raiz.name = "festa"; f.add_child(raiz)
	_palco()
	_cavalete()
	for b in BANDA:
		if String(b.id) == String(f.p1.char_id):
			continue   # o jogador toca no lugar dele
		_figurante(String(b.id), float(b.x), PALCO_Z + 0.2, int(b.olha), String(b.faz), PALCO_Y)
	if String(f.p1.char_id) != "mathias":
		_figurante("mathias", MATHIAS_X, QUADRO.z - 0.15, 1, "pinta", 0.0)
	_monta_notas()
	pista = Pista.new(); pista.festa = self
	UI.full_rect(pista); pista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pista.visible = false
	f.layer.add_child(pista)
	f.layer.move_child(pista, 1)


# ================================================================ cenário
func _palco() -> void:
	var a: Arena = f.arena
	var tabua := a.mat(Color(0.22, 0.13, 0.08), 0.7)
	var preto := a.mat(Color(0.06, 0.06, 0.07), 0.8)
	var bm := BoxMesh.new(); bm.size = Vector3(11.5, PALCO_Y, 2.4)
	a.add(bm, tabua, Vector3(PALCO_X, PALCO_Y * 0.5, PALCO_Z), Vector3.ZERO, Vector3.ONE, raiz)
	# fita de luz na beira do palco
	var fita := BoxMesh.new(); fita.size = Vector3(11.5, 0.05, 0.05)
	a.add(fita, a.mat(Color(1.0, 0.45, 0.15), 0.4, 2.5), Vector3(PALCO_X, PALCO_Y + 0.01, PALCO_Z + 1.2), Vector3.ZERO, Vector3.ONE, raiz)
	# caixas de som
	for s in [-1.0, 1.0]:
		for k in 2:
			var cx := BoxMesh.new(); cx.size = Vector3(0.9, 0.9, 0.7)
			a.add(cx, preto, Vector3(PALCO_X + s * 6.4, 0.45 + k * 0.92, PALCO_Z), Vector3.ZERO, Vector3.ONE, raiz)
			var cone := CylinderMesh.new(); cone.top_radius = 0.28; cone.bottom_radius = 0.28; cone.height = 0.03
			a.add(cone, a.mat(Color(0.3, 0.3, 0.34), 0.3, 0.2), Vector3(PALCO_X + s * 6.4, 0.45 + k * 0.92, PALCO_Z + 0.36), Vector3(90, 0, 0), Vector3.ONE, raiz)
	# pedestal do microfone do vocalista (Porco Aranha)
	var haste := CylinderMesh.new(); haste.top_radius = 0.02; haste.bottom_radius = 0.02; haste.height = 1.45
	a.add(haste, a.mat(Color(0.7, 0.7, 0.75), 0.3), Vector3(0.75, PALCO_Y + 0.72, PALCO_Z + 0.6), Vector3(0, 0, 8), Vector3.ONE, raiz)
	var pe := CylinderMesh.new(); pe.top_radius = 0.18; pe.bottom_radius = 0.2; pe.height = 0.03
	a.add(pe, preto, Vector3(0.65, PALCO_Y + 0.02, PALCO_Z + 0.6), Vector3.ZERO, Vector3.ONE, raiz)
	var mic := SphereMesh.new(); mic.radius = 0.06; mic.height = 0.14
	a.add(mic, a.mat(Color(0.2, 0.2, 0.22), 0.3), Vector3(0.66, PALCO_Y + 1.46, PALCO_Z + 0.6), Vector3.ZERO, Vector3.ONE, raiz)
	# mesa de DJ da Milly
	var mesa := BoxMesh.new(); mesa.size = Vector3(1.2, 0.75, 0.5)
	a.add(mesa, preto, Vector3(3.8, PALCO_Y + 0.375, PALCO_Z + 0.75), Vector3.ZERO, Vector3.ONE, raiz)
	for s in [-1.0, 1.0]:
		var disco := CylinderMesh.new(); disco.top_radius = 0.2; disco.bottom_radius = 0.2; disco.height = 0.02
		a.add(disco, a.mat(Color(0.9, 0.2, 0.7), 0.3, 0.8), Vector3(3.8 + s * 0.3, PALCO_Y + 0.76, PALCO_Z + 0.75), Vector3.ZERO, Vector3.ONE, raiz)
	# luzes coloridas em cima da banda (sem sombra: leve no celular)
	var cols := [Color(1, 0.25, 0.35), Color(0.25, 0.55, 1), Color(1, 0.8, 0.2), Color(0.75, 0.3, 1)]
	for i in cols.size():
		var sl := SpotLight3D.new()
		sl.position = Vector3(PALCO_X - 4.5 + i * 3.0, 5.2, PALCO_Z + 2.4)
		sl.light_color = cols[i]; sl.light_energy = 3.0
		sl.spot_range = 9.0; sl.spot_angle = 30.0
		sl.rotation_degrees = Vector3(-62, 0, 0)
		sl.shadow_enabled = false
		raiz.add_child(sl)
		luzes.append(sl)


func _cavalete() -> void:
	var a: Arena = f.arena
	var madeira := a.mat(Color(0.45, 0.28, 0.14), 0.8)
	var base := Node3D.new(); base.position = QUADRO; raiz.add_child(base)
	for s in [-1.0, 1.0]:
		var perna := BoxMesh.new(); perna.size = Vector3(0.05, 1.75, 0.05)
		a.add(perna, madeira, Vector3(s * 0.38, 0.85, 0.05), Vector3(0, 0, -s * 6.0), Vector3.ONE, base)
	var tras := BoxMesh.new(); tras.size = Vector3(0.05, 1.6, 0.05)
	a.add(tras, madeira, Vector3(0, 0.8, -0.3), Vector3(-12, 0, 0), Vector3.ONE, base)
	var apoio := BoxMesh.new(); apoio.size = Vector3(0.95, 0.06, 0.12)
	a.add(apoio, madeira, Vector3(0, 0.78, 0.1), Vector3.ZERO, Vector3.ONE, base)
	var moldura := BoxMesh.new(); moldura.size = Vector3(1.0, 1.0, 0.04)
	a.add(moldura, a.mat(Color(0.75, 0.55, 0.2), 0.5), Vector3(0, 1.32, 0.1), Vector3.ZERO, Vector3.ONE, base)
	var tela := QuadMesh.new(); tela.size = Vector2(0.9, 0.9)
	a.add(tela, a.mat(Color(0.95, 0.93, 0.88), 0.9), Vector3(0, 1.32, 0.125), Vector3.ZERO, Vector3.ONE, base)
	# o retrato do jogador aparece aos poucos, a cada acerto
	pintura_mat = StandardMaterial3D.new()
	pintura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pintura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var path := "res://assets/img/portrait_%s.png" % String(f.p1.char_id)
	if ResourceLoader.exists(path):
		pintura_mat.albedo_texture = load(path)
	pintura_mat.albedo_color = Color(1, 1, 1, 0.0)
	var q := QuadMesh.new(); q.size = Vector2(0.84, 0.84)
	tela_pintura = a.add(q, pintura_mat, Vector3(0, 1.32, 0.13), Vector3.ZERO, Vector3.ONE, base)


func _figurante(id: String, x: float, z: float, olha: int, faz: String, y: float) -> void:
	if not Elenco.ROSTER.has(id):
		return
	var ap := Apoio.criar(id, 0.88, raiz)
	ap.name = "banda_" + id
	ap.facing = olha
	if faz == "pinta":
		ap.model.mset["v"] = "point"   # braço com o pincel esticado na tela
	if faz in ["victory", "pinta"]:
		ap.set_state("victory")
	banda.append({"ap": ap, "x": x, "z": z, "olha": olha, "faz": faz, "y": y})


# ================================================================ notas
func _monta_notas() -> void:
	notas.clear()
	var b := PRIMEIRA
	var k := 0
	while b < PRIMEIRA + NOTAS_BATIDAS:
		for n in FRASES[k % FRASES.size()]:
			var bb: int = b + int(n[0])
			if bb < PRIMEIRA + NOTAS_BATIDAS:
				notas.append({"t": BEAT0 + bb * BEAT, "linha": int(n[1]), "feita": ""})
		b += 8; k += 1


func fim_das_notas() -> float:
	return float(notas[-1].t) + 1.2 if not notas.is_empty() else INTRO


## lê os toques do jogador antes da luta apagar os botões (só no ritmo)
func le_toques() -> void:
	if f.phase != "festa_ritmo":
		return
	var i = f.p1.inp
	if auto:
		_toque_auto()
		return
	if i.punch or i.punch_h: _toca(0)
	if i.kick or i.kick_h: _toca(1)


func _toque_auto() -> void:
	# o computador acerta quase tudo (erra uma nota a cada 7), para os testes passarem pelo caminho inteiro
	for k in notas.size():
		var n: Dictionary = notas[k]
		if n.feita == "" and absf(float(n.t) - relogio) < 0.02 and k % 7 != 6:
			_toca(int(n.linha))


func _toca(linha: int) -> void:
	var melhor = null
	var dist := 99.0
	for n in notas:
		if n.feita != "" or int(n.linha) != linha: continue
		var d := absf(float(n.t) - relogio)
		if d < dist:
			dist = d; melhor = n
	if melhor == null or dist > BOM:
		combo = 0
		_aviso("FORA DO TEMPO", Color(0.8, 0.8, 0.85))
		return
	var p := dist <= PERFEITO
	melhor.feita = "perfeito" if p else "bom"
	acertos += 1; combo += 1; maior_combo = maxi(maior_combo, combo)
	if p: perfeitos += 1
	pontos += (100 if p else 50) + mini(combo, 20) * 5
	pinta = clampf(float(acertos) / float(notas.size()), 0.0, 1.0)
	_aviso("PERFEITO!" if p else "BOM!", Color(1.0, 0.85, 0.2) if p else Color(0.45, 0.9, 1.0))
	Sfx.play("punch" if linha == 0 else "kick", 1.2, 0.35)
	# a banda solta notas e o quadro ganha tinta
	var quem: Dictionary = banda[randi() % banda.size()] if not banda.is_empty() else {}
	if not quem.is_empty():
		f._power_burst(Vector3(float(quem.x), float(quem.y) + 1.4, float(quem.z) + 0.3), [Color(0.95, 0.25, 0.2), Color(1.0, 0.85, 0.2), Color(0.3, 0.85, 0.35)][acertos % 3], "note", 0.8, 1)
	f._spark(Vector3(f.p1.pos.x, 1.3, 0.3), Color(1.0, 0.8, 0.3) if linha == 0 else Color(0.4, 0.8, 1.0), 0.5)
	f.arena.excite(0.3)


func _aviso(t: String, c: Color) -> void:
	aviso = t; aviso_t = 0.6; aviso_cor = c


# ================================================================ a cada passo
func tick(dt: float) -> void:
	# relógio da música: anda junto com a luta e se acerta pela posição da música de verdade
	if tocando:
		relogio += dt
		var mp: AudioStreamPlayer = Sfx.music_player
		if not auto and mp and mp.playing and Sfx.current_music == MUSICA:
			var real := mp.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
			if absf(real - relogio) > 0.04:
				relogio = lerpf(relogio, real, 0.2)
	aviso_t = maxf(aviso_t - dt, 0.0)
	# notas que passaram sem toque
	if f.phase == "festa_ritmo":
		for n in notas:
			if n.feita == "" and relogio - float(n.t) > BOM:
				n.feita = "erro"; combo = 0
				_aviso("ERROU", Color(1.0, 0.35, 0.3))
	# a sombra fica escondida e parada até sair do quadro
	if not sombra_saiu:
		f.p2.pos = Vector2(-LADO_JOGADOR, 0); f.p2.vel = Vector2.ZERO
		f.p2.ko = false
		f.p2.hp = Fighter.MAX_HP
	_anima_banda(dt)
	# o quadro: retrato aparece com os acertos; quando a sombra sai, ele escurece e some
	if pintura_mat:
		var c := pintura_mat.albedo_color
		var alvo := pinta * 0.95
		if sombra_saiu:
			alvo = 0.0
		c.a = move_toward(c.a, alvo, dt * 1.5)
		var esc := 1.0 - luz_baixa * 0.85
		c.r = esc; c.g = esc; c.b = esc + luz_baixa * 0.2
		pintura_mat.albedo_color = c
	var pulso := 0.0
	if tocando and f.phase in ["bonus_intro", "festa_ritmo"]:
		var bt := (relogio - BEAT0) / BEAT
		pulso = pow(1.0 - fposmod(bt, 1.0), 3.0)
	for i in luzes.size():
		var sl: SpotLight3D = luzes[i]
		sl.light_energy = (2.2 + 2.0 * pulso * float(i % 2 == int(relogio / BEAT) % 2)) * (1.0 - luz_baixa * 0.75)
	if pista:
		pista.queue_redraw()


func _anima_banda(dt: float) -> void:
	var bt := (relogio - BEAT0) / BEAT
	var pulo := absf(sin(bt * PI)) * 0.04 if tocando else 0.0
	for b in banda:
		var ap: Fighter = b.ap
		if not is_instance_valid(ap): continue
		if b.faz == "dj":
			ap.model.mixa_t = 0.12   # a Milly mixando o disco no ritmo
		Apoio.animar(ap, float(b.x), float(b.z), int(b.olha), dt, float(b.y) + (pulo if b.faz != "pinta" else 0.0))


func logica(dt: float) -> void:
	match f.phase:
		"bonus_intro":
			if f.phase_t < 0.05 and not tocando:
				f.p1.reset_round(LADO_JOGADOR); f.p1.set_state("intro")
				f.touch.so_ritmo = true
				Sfx.music("")
				f.arena_music = MUSICA
				Sfx.music(MUSICA)
				tocando = true; relogio = 0.0
				f.hud.visible = false
			if f.phase_t > 0.2 and f.announcer.text == "":
				f._announce("FESTA DA BANDA!", "Toque junto: SOCO na linha de cima, CHUTE na de baixo")
			if f.phase_t > INTRO - 0.6:
				pista.visible = true
			if f.phase_t > INTRO:
				f.announcer.text = ""; f.sub_announcer.text = ""
				f.p1.set_state("victory")
				f.phase = "festa_ritmo"; f.phase_t = 0.0
		"festa_ritmo":
			f.stats.fight_time += dt
			if relogio > fim_das_notas():
				f.phase = "festa_sombra"; f.phase_t = 0.0
				pista.visible = false
				f.touch.so_ritmo = false
				f.touch.visible = false
				Sfx.music("")
				Sfx.play("thunder", 0.8, 0.9)
				f._screen_flash(0.4)
				f._announce("%d DE %d NOTAS!" % [acertos, notas.size()], "Mas tem alguém no quadro do Mathias...", UI.ORANGE)
		"festa_sombra":
			luz_baixa = clampf(f.phase_t / 0.8, 0.0, 1.0)
			if f.phase_t > 1.6 and not sombra_saiu:
				_sombra_sai()
			if f.phase_t > 3.4 and f.announcer.text.begins_with("SUA SOMBRA"):
				f._announce("LUTEM!", "", UI.RED)
				Sfx.play("crowd", 1.0, 0.5)
			if f.phase_t > 4.0:
				f.announcer.text = ""; f.sub_announcer.text = ""
				f.p1.set_state("idle"); f.p2.set_state("idle")
				f.touch.visible = true
				f.p2.training_dummy = false
				f.ai.mode = "fight"
				f.timer = SOMBRA_TEMPO
				f.phase = "fight"; f.phase_t = 0.0
				Sfx.music("music_fight"); f.arena_music = "music_fight"
		"fight":
			if not (f.p1.cinematic or f.p2.cinematic):
				f.timer -= dt
				f.stats.fight_time += dt
			if f.p1.ko or f.p2.ko or f.timer <= 0.0:
				f.timer = maxf(f.timer, 0.0)
				venceu = f.p2.ko or (not f.p1.ko and f.p1.hp > f.p2.hp)
				acabou_luta = true
				f.phase = "bonus_end"; f.phase_t = 0.0
				f.slow = 0.35; f.slow_t = 0.9
				if venceu:
					pontos += 1000 + int(f.p1.hp)
					f._announce("SOMBRA VENCIDA!", "", UI.ORANGE)
					Sfx.play("crowd", 1.1, 1.0); f.arena.excite(1.0)
				else:
					f._announce("A SOMBRA VENCEU!" if f.p1.ko or f.timer > 0.0 else "TEMPO!", "", Color(0.7, 0.5, 1.0))
					Sfx.play("bell")
				luz_baixa = 0.0
				Game.vibrate(200)
		"bonus_end":
			if f.phase_t > 0.3 and f.phase_t < 0.4:
				if venceu: f.p1.set_state("victory")
			if f.phase_t > 2.8 and f.result_panel == null:
				# venceu: entra o final próprio do lutador (se ele já tiver um), depois o resultado
				if venceu and final == null and FinalBonus.tem(String(f.p1.char_id)) and not f.cfg.get("sem_final", false):
					final = FinalBonus.new(f, String(f.p1.char_id))
					final.comeca(raiz, self)
					f.phase = "bonus_final"; f.phase_t = 0.0
				else:
					_resultado()
		"bonus_final":
			if final.tick(dt):
				final.limpa()
				f.phase = "bonus_end"; f.phase_t = 3.0
				_resultado()


## a sombra sai do quadro: fumaça escura, a tela escurece e ela pula para o lugar de luta
func _sombra_sai() -> void:
	sombra_saiu = true
	f.p1.reset_round(LADO_JOGADOR)
	f.p2.reset_round(-LADO_JOGADOR)
	f.p2.visible = true
	f.p2.set_state("intro")
	f.p1.set_state("idle")
	# o ritmo vira energia: quanto mais acerto, mais barra para a luta
	f.p1.energy = clampf(float(acertos) / maxf(float(notas.size()), 1.0), 0.0, 1.0) * Fighter.MAX_EN
	f.p2.energy = 0.0
	var de := QUADRO + Vector3(0, 1.3, 0.2)
	for i in 3:
		f._power_burst(de + Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3), 0), COR_SOMBRA, "ring", 1.6, 1)
	f._power_burst(Vector3(-LADO_JOGADOR, 1.0, 0.3), COR_SOMBRA, "ring", 2.2, 1)
	f._spark(Vector3(-LADO_JOGADOR, 1.0, 0.3), COR_SOMBRA, 2.0)
	f._screen_flash(0.5)
	f.shake = 0.4
	Sfx.play("whoosh", 0.7, 0.9); Sfx.play("thunder", 1.2, 0.6)
	f._announce("SUA SOMBRA!", "Saiu do quadro: mesmos golpes, mesma força. Vença!", Color(0.75, 0.55, 1.0))
	f.timer = SOMBRA_TEMPO
	f.hud.visible = true


func _resultado() -> void:
	Game.progress.bonus_festas = int(Game.progress.get("bonus_festas", 0)) + 1
	Game.progress.festa_recorde = maxi(int(Game.progress.get("festa_recorde", 0)), pontos)
	if venceu: Sfx.play("jingle_win")
	if auto:
		print("FESTA_RESULT notas=%d acertos=%d perfeitos=%d combo=%d pontos=%d venceu=%s tempo_luta=%.1f banda=%d sombra=%s" % [
			notas.size(), acertos, perfeitos, maior_combo, pontos, venceu, SOMBRA_TEMPO - f.timer, banda.size(), f.p2.char_id])
	Game.save_data()
	var rp := Control.new(); UI.full_rect(rp)
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.35); UI.full_rect(bg); rp.add_child(bg)
	var p := UI.panel(Color(0.1, 0.04, 0.12, 0.92), UI.ORANGE)
	p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 0.5; p.anchor_bottom = 0.5
	p.offset_left = -60; p.offset_right = 600; p.offset_top = -220; p.offset_bottom = 220
	rp.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(UI.label("FESTA DA BANDA", 50, UI.ORANGE, true))
	var msg := "Ritmo: %d de %d notas (%d perfeitas, maior sequência %d)." % [acertos, notas.size(), perfeitos, maior_combo]
	msg += "\n" + ("Você venceu a sua sombra!" if venceu else "A sombra venceu desta vez.")
	msg += "\nPontos: %d   (recorde: %d)" % [pontos, int(Game.progress.festa_recorde)]
	var ml := UI.label(msg, 24)
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml.custom_minimum_size = Vector2(560, 0)
	v.add_child(ml)
	var bn := UI.button("Continuar"); bn.pressed.connect(f._bonus_continue); v.add_child(bn)
	var bm := UI.button("Menu principal"); bm.pressed.connect(func(): Game.goto("menu")); v.add_child(bm)
	f.layer.add_child(rp)
	f.result_panel = rp
	f.announcer.text = ""; f.sub_announcer.text = ""


## câmera aberta na festa (palco inteiro e o quadro); na luta com a sombra a câmera normal volta
func camera() -> Array:
	if final and f.phase == "bonus_final":
		return final.camera()
	if f.phase in ["bonus_intro", "festa_ritmo"]:
		return [Vector3(0.0, 2.3, 9.4), Vector3(0.0, 0.55, -1.6), 2.5]
	if f.phase == "festa_sombra" and f.phase_t < 1.6:
		return [Vector3(QUADRO.x + 1.1, 1.7, QUADRO.z + 3.0), Vector3(QUADRO.x, 1.25, QUADRO.z), 3.0]
	return []


# ================================================================ pista de notas na tela
class Pista extends Control:
	var festa
	const LINHA_Y := [0.13, 0.24]     # altura das duas linhas (fração da tela)
	const ALVO_X := 0.14

	func _draw() -> void:
		if festa == null: return
		var s := size
		var fonte: Font = UI.BODY_FONT
		var x0 := s.x * ALVO_X
		var x1 := s.x * 0.94
		var nomes := ["SOCO", "CHUTE"]
		var cores := [Color(1.0, 0.62, 0.12), Color(0.3, 0.7, 1.0)]
		draw_rect(Rect2(Vector2(0, s.y * 0.07), Vector2(s.x, s.y * 0.23)), Color(0, 0, 0, 0.45))
		for l in 2:
			var y: float = s.y * float(LINHA_Y[l])
			draw_line(Vector2(x0, y), Vector2(x1, y), Color(1, 1, 1, 0.25), 4)
			draw_circle(Vector2(x0, y), 30, Color(cores[l], 0.25))
			draw_arc(Vector2(x0, y), 30, 0, TAU, 32, cores[l], 4, true)
			draw_string(fonte, Vector2(10, y + 9), nomes[l], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, cores[l])
		for n in festa.notas:
			if n.feita in ["perfeito", "bom"]: continue
			var falta: float = float(n.t) - float(festa.relogio)
			if falta > Festa.VIAGEM or falta < -0.35: continue
			var x := x0 + (x1 - x0) * falta / Festa.VIAGEM
			var y: float = s.y * float(LINHA_Y[int(n.linha)])
			var c: Color = cores[int(n.linha)]
			if n.feita == "erro": c = Color(0.5, 0.5, 0.5, 0.6)
			draw_circle(Vector2(x, y), 22, c)
			draw_arc(Vector2(x, y), 22, 0, TAU, 24, Color(1, 1, 1, 0.9), 3, true)
		if festa.aviso_t > 0.0:
			var a: float = clampf(festa.aviso_t / 0.3, 0.0, 1.0)
			draw_string(fonte, Vector2(x0 + 50, s.y * 0.335), festa.aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(festa.aviso_cor, a))
		draw_string(fonte, Vector2(s.x * 0.62, s.y * 0.335), "%d pontos   x%d" % [festa.pontos, festa.combo], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1, 1, 1, 0.95))
