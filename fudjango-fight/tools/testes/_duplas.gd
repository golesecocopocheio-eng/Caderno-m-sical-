extends Node
## DUPLAS FIXAS DE APOIO (scripts/apoio.gd): cada lutador, nos 4 especiais e no supremo.
## Compara a mesma luta com e sem parceiro (posição, vida, energia e estado dos dois, quadro a quadro).
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_duplas.tscn  ->  "DUPLAS_RESULT ok=N falhas=M"
const LISTA := [["sanka", "lucas"], ["lucas", "sanka"], ["barolo", "alexandre"], ["kelvin", "milly"], ["alexandre", "barolo"],
	["mathias", "alexandre"], ["gaston", "mathias"], ["nikoloco", "barolo"], ["fujango", "nikoloco"], ["evilasio", "fabio"],
	["fabio", "evilasio"], ["macaco", "evilasio"], ["carneiro", "roqueiro"], ["roqueiro", "carneiro"], ["ze", "jurema"],
	["jurema", "ze"], ["leo", "raposa"], ["raposa", "leo"], ["jaguar", "pantera"], ["pantera", "puma"],
	["puma", "pantera"], ["touro", "jacare"], ["jacare", "touro"], ["milly", "leo"], ["mamacadela", "sanka"]]
var fight: Node
var p1: Fighter
var p2: Fighter
var ok := 0
var fails := 0


func _check(c: bool, t: String) -> void:
	if c: ok += 1
	else: fails += 1; print("  FALHA ", t)


func _frames(n: int) -> void:
	for i in n: await get_tree().process_frame


func _novo(id: String, vs: String, liga := true, arena := "sertao", x1 := -1.0, x2 := 0.2) -> void:
	seed(7)
	Game.match_cfg = {"mode": "training", "player": id, "opponent": vs, "arena": arena, "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	await _frames(3)
	fight.sim_mode = true; fight.sim_dt = 1.0 / 60.0; fight.apoio_ligado = liga
	fight.p1_ai = null; fight.training = false; fight.timer = 99999.0
	p1 = fight.p1; p2 = fight.p2; p2.training_dummy = false; fight.phase = "fight"; fight.ai.mode = "idle"
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0
	p1.pos = Vector2(x1, 0); p2.pos = Vector2(x2, 0)
	p1.facing = 1 if x2 > x1 else -1; p2.facing = -p1.facing
	p1.energy = 100.0; p2.energy = 0.0


func _fecha() -> void:
	fight.queue_free(); await _frames(2)


## bonecos de apoio visíveis agora
func _em_cena() -> Array:
	var v := []
	for ch in fight.get_children():
		if ch is Fighter and ch != p1 and ch != p2 and ch.visible and not String(ch.name).begins_with("dancarino"): v.append(ch)
	return v


## roda um golpe e devolve o que aconteceu
func _roda(kind: String, quadros: int) -> Dictionary:
	var r := {"traco": [], "quem": {}, "max": 0, "bateu": 0, "sinc": 0, "acertos": 0, "perto": 9.0, "dano": 0.0, "xs": [], "ultimo": 0, "esperado": 0.0}
	if kind == "super": p1.inp.super_ = true
	else: p1._start_special(kind)
	var bate_ant := -1.0; var passo_ant := 0; var hp0 := p2.hp
	for fr in quadros:
		await get_tree().process_frame
		if fr == 0: p1.inp.clear_presses()
		if kind == "super" and r.esperado == 0.0 and p1.state == "super": r.esperado = float(p1.cur_atk.dmg) * (2.5 if p2.vidas > 1 else 1.0)
		r.traco.append([snappedf(p1.pos.x, 0.0001), snappedf(p1.pos.y, 0.0001), p1.hp, p1.energy, p1.state, snappedf(p2.pos.x, 0.0001), snappedf(p2.pos.y, 0.0001), p2.hp, p2.energy, p2.state])
		var v := _em_cena()
		r.max = maxi(r.max, v.size())
		for ap in v:
			r.quem[ap.char_id] = true; r.ultimo = fr
			if ap.state == "attack":
				if ap.state_t < bate_ant or bate_ant < 0.0: r.bateu += 1
				bate_ant = ap.state_t
			else: bate_ant = -1.0
			if ap.state in ["attack", "idle"]:
				r.perto = minf(r.perto, minf(absf(ap.pos.x - p1.pos.x), absf(ap.pos.x - p2.pos.x)))
			if kind == "super" and p1.super_step > passo_ant and passo_ant >= 1:   # pancada do supremo neste quadro
				r.acertos += 1
				var ph: float = ap.state_t - float(ap.cur_atk.get("startup", 9.0))
				if ap.state == "attack" and ph > -0.05 and ph < float(ap.cur_atk.get("active", 0.0)) + 0.05: r.sinc += 1
		passo_ant = p1.super_step if p1.state == "super" else 0
	r.dano = hp0 - p2.hp
	return r


func _ready() -> void:
	_check(LISTA.size() == Elenco.ROSTER.size(), "%d lutadores com dupla" % LISTA.size())
	for l in LISTA: _check(Apoio.parceiro(l[0]) == l[1], "%s + %s" % l)
	var parte := OS.get_environment("PARTE")   # "1".."4" = um quarto das duplas; "5" = cantos e arenas; vazio = tudo
	for i in LISTA.size():
		if parte == "" or parte == str(i % 4 + 1): await _dupla(LISTA[i][0], LISTA[i][1])
	print("duplas ok=%d falhas=%d" % [ok, fails])
	if parte in ["", "5"]:
		await _mesmo_parceiro(); await _repete(); await _round_e_fatal(); await _cantos()
	if parte in ["", "6"]: await _arenas()
	print("DUPLAS_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _dupla(id: String, q: String) -> void:
	var vs := "leo" if not (id in ["leo", "raposa", "milly"]) else "ze"
	var res := []
	for kind in ["projectile", "dash", "spin", "sweep", "super"]:
		var n := (600 if id == "kelvin" else 420) if kind == "super" else 150   # a cena do Kelvin dura 8,2 s
		q = Apoio.parceiro(id, kind)   # golpe com parceiro próprio (Sanka + Mama Cadela)
		await _novo(id, vs, false); var sem := await _roda(kind, n); await _fecha()
		await _novo(id, vs); var com := await _roda(kind, n)
		var sobrou: int = _em_cena().size() + fight.juntos.size(); await _fecha()
		var pre := "%s %s:" % [id, kind]
		_check(sem.max == 0 or (kind == "super" and id in ["sanka", "lucas", "kelvin"]), pre + " desligado não entra")
		if kind == "super" and id == "mamacadela":   # no supremo dela só os dançarinos
			_check(com.max == 0 and com.dano > 300.0 and com.traco == sem.traco, pre + " só os dançarinos (%s, dano %d)" % [com.quem.keys(), com.dano]); continue
		_check(com.quem.keys() == [q] and com.max == 1, pre + " só entra %s (%s, max %d)" % [q, com.quem.keys(), com.max])
		_check(sobrou == 0, pre + " saiu da arena")
		var igual: bool = com.traco == sem.traco
		_check(igual, pre + " luta idêntica com e sem parceiro (dano %d / %d)" % [com.dano, sem.dano])
		if not igual:
			for i in com.traco.size():
				if com.traco[i] != sem.traco[i]: print("     quadro ", i, " ", com.traco[i], " x ", sem.traco[i]); break
		if kind == "super":
			if id in ["sanka", "lucas", "kelvin"]:
				_check(absf(com.dano - com.esperado) < 1.0, pre + " dano %d" % com.dano)
			else:
				_check(com.acertos == 7 and com.sinc == 7, pre + " bateu nas 7 pancadas (%d/%d)" % [com.sinc, com.acertos])
				_check(com.perto > 0.6, pre + " não encosta em ninguém (%.2f)" % com.perto)
		else:
			_check(com.bateu >= 1, pre + " bateu junto (%d)" % com.bateu)
			_check(com.ultimo < 110, pre + " saiu em %.1f s" % (com.ultimo / 60.0))
		res.append("%s:%d" % [kind.left(4), com.bateu if kind != "super" else com.sinc])
		# contra o próprio parceiro: o golpe sai igual e ninguém entra
		await _novo(id, q); var c := await _roda(kind, n); await _fecha()
		_check(c.max == 0, "%s %s contra %s: ninguém entra (%s)" % [id, kind, q, c.quem.keys()])
		if kind == "super": _check(absf(c.dano - c.esperado) < 1.0 or p2 == null or c.dano > 0.0, "%s x %s: supremo sai normal (%d de %d)" % [id, q, c.dano, c.esperado])
	print("  %-9s + %-9s  %s" % [id, q, "  ".join(res)])


## os dois lados chamam o mesmo parceiro ao mesmo tempo: nunca dois na arena
func _mesmo_parceiro() -> void:
	for d in [["alexandre", "nikoloco"], ["kelvin", "sanka"], ["leo", "ze"], ["evilasio", "evilasio"]]:
		await _novo(d[0], d[1], true, "sertao", -2.5, 2.5)
		p2.energy = 100.0
		var m := 0
		p1._start_special("projectile")
		for i in 160:
			await get_tree().process_frame
			if i == 6: p2._start_special("projectile")
			if i == 80: p1._start_special("projectile"); p2._start_special("sweep")
			m = maxi(m, _em_cena().size())
		_check(m == 1 and _em_cena().is_empty(), "%s x %s ao mesmo tempo: %d na arena" % [d[0], d[1], m])
		await _fecha()


## especial emendado em especial e em supremo: o mesmo parceiro, sem repetir
func _repete() -> void:
	await _novo("ze", "leo")
	var m := 0; var q := {}
	p1._start_special("projectile")
	for i in 420:
		await get_tree().process_frame
		if i in [12, 24, 40]: p1.energy = 100.0; p1._start_special("dash" if i == 24 else "projectile")
		if i == 60: p1.energy = 100.0; p1.pos.x = p2.pos.x - 1.0; p2.set_state("idle"); p2.invuln = 0.0; p2.pos.y = 0.0; p1._start_special("super")
		for ap in _em_cena(): q[ap.char_id] = true
		m = maxi(m, _em_cena().size())
	_check(m == 1 and q.keys() == ["jurema"] and _em_cena().is_empty(), "especiais e supremo emendados: um parceiro só (%d, %s)" % [m, q.keys()])
	_check(fight.parceiros.size() <= 2, "um boneco guardado por lutador (%d)" % fight.parceiros.size())
	await _fecha()


func _round_e_fatal() -> void:
	await _novo("barolo", "leo")
	p1._start_special("spin"); await _frames(12)
	_check(_em_cena().size() == 1, "em cena antes do round novo")
	fight._start_round(); await _frames(2)
	_check(_em_cena().is_empty(), "round novo: o parceiro sai")
	fight.phase = "fight"; p1.set_state("idle"); p1.energy = 100.0; p1._start_special("spin"); await _frames(12)
	fight.fatal_w = 0; fight.fatal_started = false; fight._do_fatality(); await _frames(2)
	_check(_em_cena().is_empty(), "fatality: o parceiro não fica")
	await _fecha()
	# levou golpe no meio do especial: o parceiro sai junto
	await _novo("jurema", "leo"); p1._start_special("spin"); await _frames(14)
	p1.stun_t = 0.5; p1.set_state("hitstun"); await _frames(24)
	_check(_em_cena().is_empty(), "especial interrompido: o parceiro sai")
	await _fecha()


## encostado nos cantos: o parceiro não fica em cima de ninguém
func _cantos() -> void:
	for l in LISTA:
		for lado in [1.0, -1.0]:
			await _novo(l[0], "macaco" if not (l[0] in ["macaco", "evilasio"]) else "leo", true, "sertao", lado * 7.5, lado * 8.6)
			var r := await _roda("super", 300)
			_check((l[0] == "mamacadela" and r.max == 0) or r.quem.keys() == [l[1]] and (r.perto > 0.55 or l[0] == "lucas"), "%s no canto: parceiro a %.2f m" % [l[0], r.perto])
			await _fecha()
			await _novo(l[0], "macaco" if not (l[0] in ["macaco", "evilasio"]) else "leo", true, "sertao", lado * 8.6, lado * 6.0)
			r = await _roda("projectile", 100)
			_check(r.quem.keys() == [l[1]] and r.perto > 0.55, "%s de costas para o canto: parceiro a %.2f m" % [l[0], r.perto])
			await _fecha()


## todas as arenas do jogo, com as duplas em rodízio
func _arenas() -> void:
	var i := 0
	for a in Arena.ALL:
		var l: Array = LISTA[i % LISTA.size()]; i += 1
		for kind in ["projectile", "super"]:
			await _novo(l[0], "kelvin" if l[0] != "kelvin" else "leo", true, a)
			var r := await _roda(kind, 420 if kind == "super" else 120)
			_check((l[0] == "mamacadela" and kind == "super" and r.max == 0) or r.quem.keys() == [l[1]] and r.max == 1 and _em_cena().is_empty(), "arena %s, %s %s" % [a, l[0], kind])
			await _fecha()
	print("  arenas: %d" % Arena.ALL.size())
