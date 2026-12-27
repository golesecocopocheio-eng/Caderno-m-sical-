extends Node
## DUPLA ESCOLHIDA (27/12/2026): escolha, socorro de meia barra e fatality em dupla.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_dupla_escolhida.tscn -> "DUPLA_RESULT ok=N falhas=M"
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


func _novo(cfg: Dictionary) -> void:
	seed(5)
	var c := {"mode": "quick", "arena": "sertao", "difficulty": 1}
	c.merge(cfg, true)
	Game.match_cfg = c
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	p1 = fight.p1; p2 = fight.p2
	await _frames(3)
	fight._end_presentation(); fight.phase = "fight"; fight.phase_t = 0.0; fight.timer = 99.0; fight.ai.mode = "idle"
	fight.announcer.text = ""
	for f in [p1, p2]: f.set_state("idle"); f.invuln = 0.0


func _fecha() -> void:
	fight.queue_free(); await _frames(3)


func _ap(quem: String) -> int:
	return fight.get_children().filter(func(n): return n is Fighter and n.visible and n != p1 and n != p2 and n.char_id == quem).size()


func _ready() -> void:
	_regras(); await _socorro(); await _chefe(); await _adversario()
	for i in CharDB.ESCOLHA.size():
		var id: String = CharDB.ESCOLHA[i]
		var q: String = CharDB.ESCOLHA[(i + 7) % CharDB.ESCOLHA.size()]
		await _fatal(id, q, 0)
	await _fatal("leo", "kelvin", 1)
	print("DUPLA_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _regras() -> void:
	for a in CharDB.ESCOLHA:
		_check(Apoio.sugestao(a) != "" and Apoio.sugestao(a) != a, "%s tem sugestão" % a)
		for b in CharDB.ESCOLHA:
			if a == b: continue
			_check(Apoio.resolve(a, "", b) == b, "%s pode escolher %s" % [a, b])
			var r := Apoio.resolve(a, b, b)
			_check(r != "" and r != a and r != b, "%s contra o próprio auxiliar %s: reserva %s" % [a, b, r])
	_check(Apoio.resolve("leo", "ze", "fujango") != "fujango", "o chefão não pode ser auxiliar")
	_check(Array(Net.dupla("leo+milly")) == ["leo", "milly"] and Net.dupla("leo")[1] == "", "dupla na sala Wi-Fi")


func _socorro() -> void:
	await _novo({"player": "leo", "opponent": "ze", "partner": "milly"})
	_check(p1.parceiro_id == "milly" and p2.parceiro_id != "" and p2.parceiro_id != "milly", "auxiliares %s / %s" % [p1.parceiro_id, p2.parceiro_id])
	for f in [p1, p2]:
		f.hp = 260.0; await _frames(20)
		_check(absf(f.hp - 260.0) < 0.1, "com 26%% ninguém entra (%.0f)" % f.hp)
		f.hp = 200.0; await _frames(8)
		_check(_ap(f.parceiro_id) == 1, "%s entrou no socorro" % f.parceiro_id)
		await _frames(130)
		_check(absf(f.hp - 700.0) < 1.0, "meia barra: 200 -> %.0f" % f.hp)
		_check(_ap(f.parceiro_id) == 0, "o auxiliar saiu")
		f.hp = 100.0; await _frames(90)
		_check(absf(f.hp - 100.0) < 0.1, "só uma vez por luta (%.0f)" % f.hp)
	fight.round_n = 2; fight._start_round(); fight.phase = "fight"
	for f in [p1, p2]: f.set_state("idle"); f.hp = 100.0
	await _frames(90)
	_check(p1.hp < 101.0 and p2.hp < 101.0, "round novo: não socorre de novo")
	p1._start_special("dash"); await _frames(12)
	_check(_ap("milly") == 1, "o escolhido entra no especial")
	await _fecha()
	# a cura não é cortada por golpe e não passa de meia barra
	await _novo({"player": "leo", "opponent": "ze", "partner": "milly"})
	p1.hp = 10.0; p1.pos.x = -0.4; p2.pos.x = 0.4; await _frames(2)
	for i in 5: p2._start_attack("p1"); await _frames(10)
	_check(p1.hp >= 400.0 and not p1.ko, "não cai durante o socorro (%.0f)" % p1.hp)
	await _fecha()


func _chefe() -> void:
	await _novo({"mode": "arcade", "player": "leo", "opponent": "fujango", "partner": "milly", "ladder": ["fujango"], "arcade_stage": 0})
	p2.hp = 150.0; await _frames(80)
	_check(p2.chefe and absf(p2.hp - 150.0) < 1.0 and Apoio.parceiro_na_luta(p2) == "", "o chefão luta sozinho")
	await _fecha()


func _adversario() -> void:
	await _novo({"player": "leo", "opponent": "milly", "partner": "milly"})
	_check(p1.parceiro_id != "milly" and p1.parceiro_id != "", "auxiliar é o adversário: entra o reserva (%s)" % p1.parceiro_id)
	await _fecha()


func _fatal(a: String, q: String, lado: int) -> void:
	var vs := "ze" if not ("ze" in [a, q]) else ("leo" if not ("leo" in [a, q]) else "puma")
	await _novo({"mode": "versus", "player": a if lado == 0 else vs, "opponent": vs if lado == 0 else a,
		"partner": q if lado == 0 else "", "partner2": q if lado == 1 else ""})
	var w := p1 if lado == 0 else p2
	fight.f_socorro[w] = true   # já socorreu: aparece no fatality do mesmo jeito
	fight.wins[lado] = 2 if fight.WINS_NEEDED > 2 else 1; fight.wins[lado] = fight.WINS_NEEDED - 1
	(p2 if lado == 0 else p1).hp = 0.0
	fight._end_round()
	_check(fight.phase == "fatal_wait", "%s: pode dar o fatality" % a)
	fight._do_fatality()
	if a == "lucas" and p1.opponent.char_id != "sanka" and p2.opponent.char_id != "sanka": q = "sanka"   # O Farol: sempre Lucas + Sanka (27/12/2026)
	var cena := 0; var bateu := 0; var texto := false; var n := 0
	while fight.phase == "fatality" and n < 1100:
		await get_tree().process_frame
		n += 1
		if _ap(q) == 1: cena += 1
		if not fight.dupla_fim.is_empty() and fight.dupla_fim.ap.state == "attack": bateu += 1
		if fight.announcer.text == "FATALITY EM DUPLA!": texto = true
	_check(fight.phase == "match_end", "%s + %s: fatality terminou (%s, %d)" % [a, q, fight.phase, n])
	_check(cena > 100 and bateu > 10 and texto, "%s + %s: o auxiliar participou (%d, %d, %s)" % [a, q, cena, bateu, texto])
	await _frames(110)
	_check(_ap(q) == 1 and fight.dupla_fim.ap.state == "victory" and w.state == "victory", "%s + %s: comemoram juntos" % [a, q])
	await _fecha()
