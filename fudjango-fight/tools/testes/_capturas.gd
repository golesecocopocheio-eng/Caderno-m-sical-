extends Node
## Teste dos poderes novos (dez/2026) dentro da luta de verdade:
## Pizza Faminta, Disco Onda Sonora (puxa + prende no vinil), Mixagem Corporal (cabeça para baixo),
## Jato de Fernet, Garrafa Aprisionadora, Garrafa Congelada, Coqueteleira Humana, Shake Duplo
## e Sequência de Garrafadas. Verifica captura, tempo preso, libertação, dano e o visual.
## Uso: godot --headless --path . tools/testes/_capturas.tscn   ->  "CAP_RESULT ok=N falhas=M"

var fight: Node
var p1: Fighter
var p2: Fighter
var ok := 0
var fails := 0


func _ready() -> void:
	if OS.has_environment("CAP_NOVOS"):
		await _alma(); await _campari(); get_tree().quit(); return
	await _char("gaston", [["Pizza Faminta", "projectile", 3.2, ""], ["Mordida de Rato", "dash", 1.2, ""]])
	await _char("milly", [["Disco Onda Sonora", "projectile", 5.5, "vinil"], ["Mixagem Corporal", "sweep", 2.2, "mix"]])
	await _char("nikoloco", [["Jato de Fernet", "projectile", 3.0, ""], ["Garrafa Aprisionadora", "sweep", 1.8, "garrafa"], ["Garrafa Congelada", "spin", 3.0, "gelo"]])
	await _char("kelvin", [["Garrafadas", "projectile", 3.0, ""], ["Coqueteleira Humana", "dash", 1.4, "coqueteleira"], ["Shake Duplo", "spin", 1.2, "hits2"], ["Taça Martini", "sweep", 3.5, "tonto"]])
	await _alma()
	await _campari()
	_check(Falas.provoca("kelvin").size() == 2 and ResourceLoader.exists("res://assets/audio/voz/kelvin_provoca_2.ogg") and ResourceLoader.exists("res://assets/audio/voz/barolo_golpe_3.ogg"), "falas novas gravadas")
	print("CAP_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _check(cond: bool, txt: String) -> void:
	if cond: ok += 1
	else: fails += 1
	print("  %s %s" % ["ok   " if cond else "FALHA", txt])


func _reset(dist: float) -> void:
	for pr in fight.projectiles:
		pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.block = false; f.inp.down = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.mix_t = 0.0; f.cap_kind = ""; f.dodge_z = 0.0
	p1.pos = Vector2(-1.0, 0); p2.pos = Vector2(-1.0 + dist, 0)
	p1.facing = 1; p2.facing = -1
	p1.energy = 100.0; p2.energy = 0.0
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0
	fight.ai.mode = "idle"; fight.timer = 99999.0


func _novo(id: String, vs := "fabio") -> void:
	Game.match_cfg = {"mode": "training", "player": id, "opponent": vs, "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	await _frames(3)
	fight.sim_mode = true; fight.sim_dt = 1.0 / 60.0
	fight.p1_ai = null; fight.training = false; fight.timer = 99999.0
	p1 = fight.p1; p2 = fight.p2
	p2.training_dummy = false
	fight.phase = "fight"


func _alma() -> void:
	print("mathias")
	await _novo("mathias")
	_reset(1.2)
	p2.energy = 60.0
	p1.inp.clear_presses(); p1.inp.super_ = true
	await get_tree().process_frame
	p1.inp.clear_presses()
	var preso := false; var visual := false; var solto := false
	for fr in 500:
		await get_tree().process_frame
		if p2.state == "captured" and p2.cap_kind == "alma": preso = true
		if fight.caps.has(p2): visual = true
		if preso and p2.state != "captured": solto = true
	_check(preso and visual, "Desenha a Alma: a alma sai do corpo (captura + visual)")
	_check(solto and p2.energy >= 60.0, "Desenha a Alma: volta sem roubar energia, igual aos outros supremos (%d)" % p2.energy)
	_check(p2.hp < Fighter.MAX_HP, "Desenha a Alma: dano %d" % (Fighter.MAX_HP - p2.hp))
	fight.queue_free()
	await _frames(3)


func _campari() -> void:
	print("barolo")
	await _novo("barolo")
	fight.sim_mode = false   # o objeto da vitória só aparece fora da simulação
	p1.set_state("victory")
	fight._victory_prop(p1)
	await _frames(20)
	_check(fight.props.has(p1) and is_instance_valid(fight.props[p1].node), "Barolo comemora com um Campari na mão")
	fight._legenda(p1, "Mamma mia!")
	await _frames(5)
	_check(fight.taunt_lbl.has(p1), "fala espontânea com legenda")
	fight.queue_free()
	await _frames(3)


func _char(id: String, moves: Array) -> void:
	print(id)
	Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio", "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	await _frames(3)
	fight.sim_mode = true; fight.sim_dt = 1.0 / 60.0
	fight.p1_ai = null; fight.training = false; fight.timer = 99999.0
	p1 = fight.p1; p2 = fight.p2
	p2.training_dummy = false
	fight.phase = "fight"
	for mv in moves:
		var nome: String = mv[0]; var kind: String = mv[1]; var dist: float = mv[2]; var esp: String = mv[3]
		_reset(dist)
		var x0 := p2.pos.x
		p1.inp.clear_presses(); p1.inp.special = true
		if kind == "dash": p1.inp.x = 1
		elif kind == "spin": p1.inp.x = -1
		elif kind == "sweep": p1.inp.down = true
		await get_tree().process_frame
		p1.inp.clear_presses(); p1.inp.x = 0; p1.inp.down = false
		var nm := String(p1.cur_atk.get("name", ""))
		var preso := false; var visual := false; var solto := false; var hits := 0; var last_hp := p2.hp
		var mix := false; var virado := false; var puxou := false; var tonto := false
		for fr in 260:
			await get_tree().process_frame
			if p2.state == "captured": preso = true
			if fight.caps.has(p2): visual = true
			if preso and p2.state != "captured": solto = true
			if p2.hp < last_hp: hits += 1; last_hp = p2.hp
			if p2.mix_t > 0.0: mix = true
			if p2.hypno_t > 0.0: tonto = true
			if absf(absf(p2.model.rotation.z) - PI) < 0.01: virado = true
			if esp == "vinil" and not preso and absf(p2.pos.x - x0) > 0.3: puxou = true
		var dano := Fighter.MAX_HP - p2.hp
		_check(dano > 0.0, "%s (%s): dano %d" % [nome, nm, dano])
		match esp:
			"vinil", "garrafa", "gelo", "coqueteleira":
				_check(preso and visual, "%s: adversário preso (%s) com o visual" % [nome, esp])
				_check(solto and not fight.caps.has(p2), "%s: libertado depois do tempo" % nome)
				_check(p2.model.visible and p2.model.scale == Vector3.ONE, "%s: desenho volta ao normal" % nome)
				if esp == "vinil": _check(puxou, "%s: puxou o adversário para o disco" % nome)
			"mix":
				_check(mix and virado, "%s: adversário de cabeça para baixo" % nome)
			"hits2":
				_check(hits >= 2, "%s: dois acertos (%d)" % [nome, hits])
			"tonto":
				_check(tonto, "%s: adversário tonto" % nome)
		# a mixagem acaba e o desenho volta
		if esp == "mix":
			p2.mix_t = 0.01
			await _frames(5)
			_check(p2.model.rotation.z == 0.0, "%s: desenho volta ao normal no fim" % nome)
	fight.queue_free()
	await _frames(3)
