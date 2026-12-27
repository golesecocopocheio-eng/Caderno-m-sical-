extends Node
## Teste das correções do diagnóstico da 5.10.15: pausa e treino dentro da tela, vida zerada na defesa,
## captura em sequência do Nikoloco, vidas do chefão no tempo, pelo do Gato Negro no supremo,
## Torneio que continua Torneio e resultado do jogo em rede quando o amigo sai.
## A queda da conexão tem teste próprio: _wifi_queda.tscn.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_correcoes.tscn   ->  "CORRECOES_RESULT ok=N falhas=M"
const DT := 1.0 / 60.0
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(cfg: Dictionary) -> void:
	if is_instance_valid(fight): fight.free()
	var c := {"mode": "training", "player": "kelvin", "opponent": "fabio", "arena": "sertao", "difficulty": 1}
	c.merge(cfg, true)
	Game.match_cfg = c
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	p1 = fight.p1; p2 = fight.p2; p2.training_dummy = false


func zera(d: float) -> void:
	for f in [p1, p2]:
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.buffer = ""; f.cur_atk = {}; f.energy = 0.0
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
	for i in 10: passo()


func passo() -> void:
	p1.step(DT); p2.step(DT); fight._separate(); fight._update_projectiles(DT)
	p1.inp.clear_presses(); p2.inp.clear_presses()


func botoes(n: Node, lista: Array) -> Array:
	if n is Button: lista.append(n)
	for c in n.get_children(): botoes(c, lista)
	return lista


func quadros(n: int) -> void:
	for i in n: await get_tree().process_frame


func _ready() -> void:
	# mesma altura de tela do celular (o jogo desenha com 720 de altura), também sem janela
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(1600, 720)
	await quadros(3)
	var tela := get_viewport().get_visible_rect()
	print("tela do teste: ", tela.size)
	# ---- pausa: os três botões dentro da tela, nos 28 lutadores
	for id in Elenco.ROSTER:
		monta({"mode": "quick", "player": id, "opponent": "fabio" if id != "fabio" else "leo"})
		fight._toggle_pause(); await quadros(3)
		var fora := []
		for b in botoes(fight.pause_panel, []):
			if not tela.encloses(b.get_global_rect()): fora.append(b.text)
		chk(fora.is_empty() and botoes(fight.pause_panel, []).size() == 3, "%s: pausa com botão fora da tela: %s" % [id, fora])
		fight._toggle_pause(); await quadros(2)
		chk(fight.pause_panel == null and not fight.paused, "%s: a pausa não fechou" % id)
	# ---- treino: começa fechado; aberto, cabe na tela e os botões dele ficam à vista
	for id in Elenco.ROSTER:
		monta({"player": id, "opponent": "fabio" if id != "fabio" else "leo"}); await quadros(2)
		chk(not fight.train_panel.visible, "%s: treino começa com o painel aberto" % id)
		fight.train_panel.visible = true; await quadros(3)
		var fora := []
		for b in botoes(fight.train_panel, []):
			if not tela.encloses(b.get_global_rect()): fora.append(b.text)
		chk(fora.is_empty() and tela.encloses(fight.train_panel.get_global_rect()), "%s: painel do treino fora da tela %s" % [id, fora])
	# ---- defesa com pouca vida: sobra 1 e a luta segue
	monta({})
	for v in [1.0, 5.0, 12.0]:
		zera(1.2); p2.hp = v
		for i in 20: p2.inp.block = true; passo()
		p2.inp.block = true
		var r := p2.receive_hit(p1, {"dmg": 100.0, "chip": 0.2, "blockstun": 0.2, "hitstun": 0.3, "push": 1.5, "hy": 1.0})
		chk(r == "block" and p2.hp >= 1.0 and not p2.ko, "defesa com %.0f de vida deu %s e deixou %.1f" % [v, r, p2.hp])
	# ---- armadura dos pesados sem vida: vale o K.O.
	for id in Elenco.ROSTER:
		if not CombatData.get_for(id).get("armor", false): continue
		monta({"opponent": id}); zera(1.2); p2.hp = 5.0
		p2._start_attack("hp")
		p2.receive_hit(p1, {"dmg": 30.0, "hitstun": 0.3, "push": 1.5, "hy": 1.0})
		chk(p2.ko and p2.hp >= 0.0, "%s: armadura com 5 de vida ficou com %.1f sem K.O." % [id, p2.hp])
		zera(1.2); p2._start_attack("hp")
		p2.receive_hit(p1, {"dmg": 30.0, "hitstun": 0.3, "push": 1.5, "hy": 1.0})
		chk(p2.state == "attack" and p2.hp < 1000.0, "%s: a armadura deixou de funcionar" % id)
	# ---- Nikoloco: a primeira garrafa prende; depois dá para escapar
	for golpe in ["sweep", "spin"]:
		for fuga in ["defende baixo", "pula", "anda"]:
			monta({"player": "nikoloco"}); zera(1.6); p1.energy = 100.0
			var caps := 0; var antes := ""; var livre := 0; var menor := 999
			for i in 60 * 14:
				p1.energy = maxf(p1.energy, 30.0)
				if (caps == 0 or p2.state in ["captured", "stagger"]) and p1.can_act() \
						and (p2.state != "captured" or p2.cap_t - p2.state_t < 0.05): p1._start_special(golpe)
				if caps > 0:
					match fuga:
						"defende baixo": p2.inp.block = true; p2.inp.down = golpe == "sweep"
						"pula": p2.inp.up = true; p2.inp.jump = true
						"anda": p2.inp.x = 1
				passo()
				if p2.can_act(): livre += 1
				if p2.state == "captured" and antes != "captured":
					caps += 1
					if caps > 1: menor = mini(menor, livre)
					livre = 0
				antes = p2.state
			chk(caps >= 1, "nikoloco %s: não prendeu nenhuma vez" % golpe)
			chk(caps == 1 or menor >= 12, "nikoloco %s, rival %s: %d capturas, só %d quadros livres entre elas" % [golpe, fuga, caps, menor])
	# ---- chefão: no tempo esgotado contam as vidas; sem vida extra, vale a barra
	for caso in [[5, 300.0, 100.0, 1], [2, 900.0, 10.0, 1], [1, 300.0, 100.0, 0], [1, 100.0, 300.0, 1]]:
		monta({"mode": "arcade", "opponent": "fujango", "ladder": ["leo", "milly", "fujango"], "arcade_stage": 2})
		fight.sim_mode = true; fight.wins = [0, 0]
		p2.vidas = caso[0]; p1.hp = caso[1]; p2.hp = caso[2]
		fight._end_round()
		chk(fight.wins[caso[3]] == 1, "chefão com %d vidas, barras %d x %d: placar %s" % [caso[0], caso[1], caso[2], fight.wins])
	# ---- chefão no supremo: o pelo continua negro, e a força do supremo também vale
	monta({"mode": "arcade", "opponent": "fujango", "ladder": ["leo", "milly", "fujango"], "arcade_stage": 2})
	chk(p2.model.negro_target == 1.0, "chefão não começou Gato Negro")
	p2.energy = 100.0; p2._start_supreme()
	chk(p2.model.negro_target == 1.0, "o pelo negro sumiu no supremo")
	chk(p2.supreme and p2._turbo_mul() > Fighter.TURBO_DANO, "o supremo do chefão perdeu a força")
	chk(not p2.kit.tr2.has("pele"), "a ficha do Fudjango foi alterada")
	# ---- Torneio continua Torneio; Arcade e volta do bônus continuam Arcade
	for caso in [["tournament", "tournament"], ["arcade", "arcade"], ["bonus", "arcade"]]:
		monta({"mode": "quick"})
		Game.match_cfg.mode = caso[0]; Game.match_cfg.ladder = ["leo", "milly", "gaston"]
		fight._arcade_next(1)
		chk(String(Game.match_cfg.mode) == caso[1] and Game.match_cfg.opponent == "milly", "%s virou %s" % [caso[0], Game.match_cfg.mode])
	# ---- rede: a ligação da revanche some com a luta; o resultado avisa que o amigo saiu; voltar sai da sala
	var antes_n := Net.start_match.get_connections().size()
	for i in 3:
		Net.role = "guest"; monta({"mode": "online"}); fight.free()
	chk(Net.start_match.get_connections().size() == antes_n, "sobraram %d ligações de revanche" % (Net.start_match.get_connections().size() - antes_n))
	Net.role = "host"; monta({"mode": "online"}); fight._show_online_result(true); await quadros(2)
	fight._on_peer_left()
	var rev: Button = null
	for b in botoes(fight.result_panel, []): if b.text == "Revanche": rev = b
	chk(rev != null and rev.disabled, "revanche continua ligada sem o amigo")
	fight.voltar()
	chk(Net.role == "", "voltar no resultado não saiu da sala")
	Net.stop(); fight.free()
	print("CORRECOES_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
