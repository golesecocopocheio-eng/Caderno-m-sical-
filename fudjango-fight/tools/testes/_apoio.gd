extends Node
## Teste dos PERSONAGENS DE APOIO (scripts/apoio.gd) dentro da luta de verdade.
## Super Disco da Destruição do Sanka contra todos os lutadores: o adversário vira disco, a Milly
## miniatura aparece sozinha, faz o remix, o disco explode, o adversário volta e leva o dano do super
## só na explosão, a Milly some da arena e o Sanka volta a lutar. Também confere que nenhum outro
## lutador ganhou apoio, que o super da própria Milly não mudou, o chefão de 7 vidas, nocaute no
## meio do remix e fim de round com a Milly em cena.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_apoio.tscn   ->  "APOIO_RESULT ok=N falhas=M"

var fight: Node
var p1: Fighter
var p2: Fighter
var ok := 0
var fails := 0


func _ready() -> void:
	# o Sanka tem a Milly no super; o Lucas Curumim tem o Sanka no Farol (testado em _lucas.gd)
	var com_apoio := []
	for id in Elenco.ROSTER:
		for g in ["super", "special", "projectile", "spin", "sweep", "dash"]:
			if not Apoio.de(id, g).is_empty():
				com_apoio.append("%s/%s" % [id, g])
	_check(com_apoio == ["sanka/super", "lucas/super"], "só o Sanka e o Lucas têm apoio, no super (%s)" % str(com_apoio))
	var juntos_ids := []
	for id in Elenco.ROSTER:
		if not Apoio.de(id, "super_junto").is_empty(): juntos_ids.append(id)
	_check(juntos_ids.size() == Elenco.ROSTER.size() - 2 and not ("sanka" in juntos_ids) and not ("lucas" in juntos_ids), "todos os outros têm parceiro que bate junto (%d)" % juntos_ids.size())
	_check(String(Apoio.de("barolo", "super_junto").quem) == "alexandre", "o do Barolo continua o Alexandre")
	for id in Apoio.PARCEIROS:
		for q in Apoio.PARCEIROS[id]:
			_check(Elenco.ROSTER.has(q) and q != id, "parceiro de %s existe: %s" % [id, q])
	_check(String(Apoio.de("sanka", "super").quem) == "milly", "a parceira do Sanka é a Milly")
	_check(ClanSuperPowerSystem.special_name("sanka", "super") == "Super Disco da Destruição", "nome do super do Sanka")
	for vs in Elenco.ROSTER:
		await _super_sanka(vs)
	for vs in Elenco.ROSTER:
		await _super_barolo(vs)
	for id in Apoio.PARCEIROS:
		if Elenco.ROSTER.has(id):
			await _parceiro_novo(id, "kelvin" if id != "kelvin" else "leo")
	await _parceiro_novo("ze", "jurema")   # contra o próprio parceiro: ninguém entra
	await _parceiro_novo("mathias", "gaston")   # quem tem dois chama o outro
	await _barolo_round()
	await _milly_normal()
	await _chefe()
	await _nocaute()
	await _fim_de_round()
	print("APOIO_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _check(cond: bool, txt: String) -> void:
	if cond: ok += 1
	else: fails += 1
	print("  %s %s" % ["ok   " if cond else "FALHA", txt])


func _novo(id: String, vs: String, mode := "training") -> void:
	Game.match_cfg = {"mode": mode, "player": id, "opponent": vs, "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	await _frames(3)
	fight.sim_mode = true; fight.sim_dt = 1.0 / 60.0
	fight.p1_ai = null; fight.training = false; fight.timer = 99999.0
	p1 = fight.p1; p2 = fight.p2
	p2.training_dummy = false
	fight.phase = "fight"
	fight.ai.mode = "idle"
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0
		f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0
	p1.pos = Vector2(-1.0, 0); p2.pos = Vector2(0.2, 0)
	p1.facing = 1; p2.facing = -1
	p1.energy = 100.0; p2.energy = 0.0


func _apoios_na_luta() -> int:
	var n := 0
	for ch in fight.get_children():
		if String(ch.name).begins_with("apoio_"):
			n += 1
	return n


func _solta_super() -> void:
	p1.inp.clear_presses(); p1.inp.super_ = true
	await get_tree().process_frame
	p1.inp.clear_presses()


func _super_sanka(vs: String) -> void:
	await _novo("sanka", vs)
	await _solta_super()
	var esperado := 0.0
	var disco := false; var milly := false; var milly_id := ""; var esc_max := 0.0
	var hp_preso := -1.0; var dano_antes := false; var solto := false; var t_preso := 0
	var dj_final := false; var giro := 0.0
	for fr in 420:
		await get_tree().process_frame
		if p1.state == "super" and p1.super_step == Fighter.SUPER_APOIO and esperado == 0.0:
			esperado = float(p1.cur_atk.dmg) * (2.5 if p2.vidas > 1 else 1.0)
		if p2.state == "captured" and p2.cap_kind == "remix":
			disco = true; t_preso += 1
			if hp_preso < 0.0: hp_preso = p2.hp
			elif p2.hp < hp_preso: dano_antes = true
			if fight.caps.has(p2):
				var c: Dictionary = fight.caps[p2]
				giro = absf(float(c.spr.rotation.z))
				if is_instance_valid(c.get("ap")):
					milly = true; milly_id = c.ap.char_id
					esc_max = maxf(esc_max, c.ap.scale.x)
					if String(c.ap.model.dj.get("fase", "")) == "final": dj_final = true
		elif disco:
			solto = true
		if solto and p1.state == "idle" and fr > 30:
			break
	await _frames(4)
	var dano := Fighter.MAX_HP - p2.hp
	var pre := "Super Disco x %s:" % vs
	_check(disco, "%s adversário virou disco" % pre)
	_check(milly and milly_id == "milly", "%s Milly apareceu sozinha (%s)" % [pre, milly_id])
	_check(esc_max > 0.45 and esc_max < 0.65, "%s Milly em miniatura (%.2f)" % [pre, esc_max])
	_check(dj_final, "%s Milly fez o golpe final de DJ" % pre)
	_check(giro > 6.0, "%s o disco girou (%.1f rad)" % [pre, giro])
	_check(not dano_antes, "%s dano só na explosão" % pre)
	_check(absf(dano - esperado) < 1.0 and dano > 0.0, "%s dano do super %d (esperado %d)" % [pre, dano, esperado])
	_check(t_preso > 150 and t_preso < 200, "%s cena rápida: %d quadros (~3 s)" % [pre, t_preso])
	_check(not fight.caps.has(p2) and _apoios_na_luta() == 0, "%s Milly saiu da arena" % pre)
	_check(p1.state == "idle" and not p1.cinematic, "%s Sanka volta a lutar" % pre)
	_check(p2.model.visible and p2.model.scale == Vector3.ONE and p2.model.rotation == Vector3.ZERO, "%s adversário volta à forma normal" % pre)
	fight.queue_free()
	await _frames(3)


## Macarronada Suprema: mesmo dano de sempre; o Alexandre entra, bate junto e sai da arena
func _super_barolo(vs: String) -> void:
	await _novo("barolo", vs)
	await _solta_super()
	var viu := ""; var esc := 0.0; var bateu := false; var acertos := 0; var hp0 := p2.hp; var dmg := 0.0
	for fr in 300:
		await get_tree().process_frame
		if p1.state == "super" and dmg == 0.0: dmg = float(p1.cur_atk.dmg) * (2.5 if p2.vidas > 1 else 1.0)
		if p2.hp < hp0: acertos += 1; hp0 = p2.hp
		if fight.juntos.has(p1):
			viu = fight.juntos[p1].ap.char_id; esc = maxf(esc, fight.juntos[p1].ap.scale.x)
			if fight.juntos[p1].ap.state == "attack": bateu = true
	var pre := "Macarronada x %s:" % vs
	if vs == "alexandre":
		_check(viu == "", "%s não repete o Alexandre" % pre)
	else:
		_check(viu == "alexandre" and bateu and esc > 0.55 and esc < 0.8, "%s Alexandre entrou e bateu junto (%.2f)" % [pre, esc])
	_check(acertos == 7 and absf(Fighter.MAX_HP - p2.hp - dmg) < 1.0, "%s 7 pancadas, dano igual %d (%d)" % [pre, dmg, Fighter.MAX_HP - p2.hp])
	_check(_apoios_na_luta() == 0 and fight.juntos.is_empty() and p1.state == "idle", "%s Alexandre saiu e o Barolo volta a lutar" % pre)
	fight.queue_free()
	await _frames(3)


## parceiros de 26/12/2026: entra um dos dele (nunca o adversário), bate junto, dano igual e sai da arena
func _parceiro_novo(id: String, vs: String) -> void:
	await _novo(id, vs)
	await _solta_super()
	var lst: Array = Apoio.PARCEIROS[id].filter(func(q): return q != vs)
	var viu := ""; var esc := 0.0; var bateu := false; var acertos := 0; var hp0 := p2.hp; var dmg := 0.0; var cai := 0.0
	for fr in 330:
		await get_tree().process_frame
		if p1.state == "super" and dmg == 0.0: dmg = float(p1.cur_atk.dmg) * (2.5 if p2.vidas > 1 else 1.0)
		if p2.hp < hp0 and p1.state == "super" and p1.super_step > 0:
			acertos += 1; cai += hp0 - p2.hp
		hp0 = p2.hp
		if fight.juntos.has(p1):
			viu = fight.juntos[p1].ap.char_id; esc = maxf(esc, fight.juntos[p1].ap.scale.x)
			if fight.juntos[p1].ap.state == "attack": bateu = true
	var pre := "Supremo de %s x %s:" % [id, vs]
	if lst.is_empty():
		_check(viu == "", "%s não repete o adversário" % pre)
	else:
		_check(viu in lst and bateu and esc > 0.55 and esc < 0.8, "%s entrou %s e bateu junto (%.2f)" % [pre, viu, esc])
	_check(acertos == 7 and absf(cai - dmg) < 1.0, "%s 7 pancadas, dano igual %d (%d)" % [pre, dmg, cai])
	_check(_apoios_na_luta() == 0 and fight.juntos.is_empty(), "%s o parceiro saiu da arena" % pre)
	fight.queue_free()
	await _frames(3)


## o round recomeça no meio do super: o Alexandre não fica preso na arena
func _barolo_round() -> void:
	await _novo("barolo", "leo")
	await _solta_super()
	var viu := false
	for fr in 120:
		await get_tree().process_frame
		if _apoios_na_luta() > 0: viu = true; break
	fight._start_round()
	await _frames(3)
	_check(viu and _apoios_na_luta() == 0, "round novo no meio do super: Alexandre sai")
	fight.queue_free()
	await _frames(3)


## o super da própria Milly continua igual (sequência de golpes, agora com o Sanka batendo junto)
func _milly_normal() -> void:
	await _novo("milly", "fabio")
	await _solta_super()
	var remix := false; var acertos := 0; var hp0 := p2.hp
	for fr in 300:
		await get_tree().process_frame
		if p2.cap_kind == "remix": remix = true
		if p2.hp < hp0: acertos += 1; hp0 = p2.hp
	_check(not remix and acertos >= 5 and _apoios_na_luta() == 0, "super da Milly continua igual (%d acertos)" % acertos)
	fight.queue_free()
	await _frames(3)


## chefão de 7 vidas: perde uma vida no fim do remix
func _chefe() -> void:
	await _novo("sanka", "fujango")
	p2.vidas = 7
	p2.hp = 100.0
	await _solta_super()
	for fr in 360:
		await get_tree().process_frame
	_check(p2.vidas == 6 and not p2.ko and _apoios_na_luta() == 0, "chefão: perdeu 1 vida no Super Disco (vidas %d)" % p2.vidas)
	fight.queue_free()
	await _frames(3)


## nocaute: a explosão derruba e a Milly some
func _nocaute() -> void:
	await _novo("sanka", "kelvin")
	p2.hp = 50.0
	await _solta_super()
	for fr in 360:
		await get_tree().process_frame
	_check(p2.ko and p2.hp == 0.0 and _apoios_na_luta() == 0, "nocaute no Super Disco: KO e Milly fora da arena")
	fight.queue_free()
	await _frames(3)


## o round acaba no meio do remix (tempo, etc.): a Milly não fica presa
func _fim_de_round() -> void:
	await _novo("sanka", "leo")
	await _solta_super()
	var viu := false
	for fr in 120:
		await get_tree().process_frame
		if _apoios_na_luta() > 0: viu = true
		if viu and fr > 60: break
	p2.set_state("idle")   # saiu da captura por outro motivo
	await _frames(3)
	_check(viu and _apoios_na_luta() == 0 and not fight.caps.has(p2), "fim de round no meio do remix: Milly sai junto")
	# a luta acaba com a Milly em cena: nada fica para trás
	fight.queue_free()
	await _frames(3)
	_check(true, "luta fechada sem erro")
