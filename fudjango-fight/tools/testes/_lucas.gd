extends Node
## Teste do LUCAS CURUMIM: Super 1 A Maré Tá Cheia (onda, rede, peixes), dentro da luta de verdade.
## Uso: godot --headless --path . tools/testes/_lucas.tscn  ->  "LUCAS_RESULT ok=N falhas=M"
## Com FOTOS=<pasta> (e com tela) salva quadros da cena.
var fight: Node
var p1: Fighter
var p2: Fighter
var ok := 0
var fails := 0
var nfoto := 0
var pasta := OS.get_environment("FOTOS")


func _check(c: bool, txt: String) -> void:
	if c: ok += 1
	else: fails += 1
	print("  %s %s" % ["ok   " if c else "FALHA", txt])


func _novo(vs: String) -> void:
	if fight: fight.queue_free(); await get_tree().process_frame
	Game.match_cfg = {"mode": "quick", "player": "lucas", "opponent": vs, "arena": "brasil", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	for i in 3: await get_tree().process_frame
	fight.sim_mode = true; fight.sim_dt = 1.0 / 60.0
	for i in 400:
		await get_tree().process_frame
		if fight.phase == "fight": break
	p1 = fight.p1; p2 = fight.p2
	p2.training_dummy = false
	if fight.get("touch") is CanvasItem or fight.get("touch") is CanvasLayer: fight.touch.visible = false


func _reset(d: float) -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.block = false; f.inp.down = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0; f.combo_taken = 0; f.ko = false; f.cap_kind = ""; f.dodge_z = 0.0
	p1.pos = Vector2(-1.8, 0); p2.pos = Vector2(-1.8 + d, 0); p1.facing = 1; p2.facing = -1
	p1.energy = 100.0; p2.energy = 0.0
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0; fight.ai.mode = "idle"; fight.timer = 99999.0


func _solta(d: float, defende: bool, pula: bool, foto := false) -> Dictionary:
	_reset(d)
	p2.inp.block = defende
	p1._start_special("sweep")
	var r := {"preso": false, "peixes": 0, "onda": false, "t": 0, "min": 9999.0, "hp0": p2.hp}
	for i in 330:
		fight.ai.mode = "block" if defende else "idle"; p2.inp.block = defende
		# a onda sai mais cedo quando o Lucas tem golpe mais rápido (Fighter.RITMO, 5.10.40): o pulo acompanha
		if pula and i == 52 - int(round(34.0 * (1.0 - float(Fighter.RITMO.get("lucas", 1.0))))): p2.vel.y = 11.0; p2.set_state("jump")
		await get_tree().process_frame
		for pr in fight.projectiles:
			if pr.motion == "mare": r.onda = true
		if p2.state == "captured":
			r.preso = true; r.t += 1
			if fight.caps.has(p2): r.peixes = fight.caps[p2].get("peixes", []).size()
		r.min = minf(r.min, p2.hp)
		if foto and pasta != "" and i % 9 == 4 and i < 260:
			get_viewport().get_texture().get_image().save_jpg("%s/m%03d.jpg" % [pasta, nfoto], 0.9); nfoto += 1
	r["dano"] = r.hp0 - r.min
	return r


## Super 2, Vaca Preta: um rugido só, de perto, com a força dos especiais dos outros
func _vacas(d: float, defende: bool, pula: bool, foto := false) -> Dictionary:
	_reset(d)
	var x0 := p2.pos.x
	p1._start_special("dash")
	var r := {"vacas": 0, "bateu": 0, "longe": 0.0, "hp0": p2.hp, "pretas": true}
	var hp := p2.hp
	for i in 200:
		fight.ai.mode = "block" if defende else "idle"
		if pula and i == 18: p2.vel.y = 11.0; p2.set_state("jump")
		await get_tree().process_frame
		for pr in fight.projectiles:
			if pr.motion == "rugido": r.vacas += 1
		if p2.hp < hp: r.bateu += 1; hp = p2.hp
		r.longe = maxf(r.longe, absf(p2.pos.x - x0))
		if foto and pasta != "" and i % 6 == 2 and i < 170:
			get_viewport().get_texture().get_image().save_jpg("%s/v%03d.jpg" % [pasta, nfoto], 0.9); nfoto += 1
	r["dano"] = r.hp0 - p2.hp
	return r


func _sankas() -> int:
	return fight.get_children().filter(func(n): return String(n.name).begins_with("apoio_") and not n.is_queued_for_deletion()).size()


## Super Fatal, O Farol: o Sanka entra em tamanho normal só aqui, o dano entra na explosão e tudo some depois
func _farol(vs: String, x0 := -1.8, hp := -1.0) -> void:
	_reset(1.6)
	p1.pos.x = x0; p2.pos.x = x0 + 1.6
	if hp > 0.0: p2.hp = hp
	var h0 := p2.hp
	p1._start_special("super")
	var r := {"farol": false, "sanka": "", "esc": 0.0, "antes": false, "voa": false, "fora": false, "colado": 9.0}
	for i in 560:
		fight.ai.mode = "idle"
		await get_tree().process_frame
		if p2.state == "captured" and p2.cap_kind == "farol":
			r.farol = true
			if p2.hp < h0: r.antes = true
			var ap = fight.caps[p2].get("ap") if fight.caps.has(p2) else null
			if is_instance_valid(ap):
				r.sanka = ap.char_id; r.esc = maxf(r.esc, ap.scale.x)
				if absf(ap.pos.x) > Fighter.ARENA_HALF: r.fora = true
				r.colado = minf(r.colado, minf(absf(ap.pos.x - p1.pos.x), absf(ap.pos.x - p2.pos.x)))
		elif r.farol and p2.state == "knockdown": r.voa = true
		if fight.phase != "fight": break
		if r.farol and p2.state != "captured" and p1.state == "idle" and i > 420: break
	var d := h0 - p2.hp
	if fight.phase != "fight":
		for i in 90: await get_tree().process_frame
	if vs == "sanka": _check(r.farol and r.sanka == "", "O Farol x sanka: o Sanka não se repete, o Farol segue")
	else: _check(r.farol and r.sanka == "sanka" and r.esc > 0.95 and not r.fora and r.colado > 0.6, "O Farol x %s: o Sanka entra ao lado (%.2f m)" % [vs, r.colado])
	_check(not r.antes and r.voa and (d > 200.0 or p2.ko), "O Farol x %s: dano só na explosão e voa (%.0f)" % [vs, d])
	_check(not fight.caps.has(p2) and _sankas() == 0 and p2.model.rotation.z == 0.0 and (not p1.cinematic), "O Farol x %s: tudo some no fim" % vs)


func _ready() -> void:
	await _novo("leo")
	if not OS.has_environment("SO_VACAS"):
		await _farol("leo no canto esquerdo", -Fighter.ARENA_HALF + 0.5)
		await _farol("leo no canto direito", Fighter.ARENA_HALF - 2.1)
		await _farol("leo com pouca vida", -1.8, 40.0)
		await _novo("leo")
		await _novo("leo")
	var v := await _vacas(1.8, false, false, true)
	print("  ", v)
	_check(v.vacas > 0 and v.bateu == 1, "o rugido bate uma vez")
	_check(v.longe < 1.8, "só empurra (%.1f m)" % v.longe)
	_check(v.dano > 60.0 and v.dano < 105.0, "dano do rugido (%.0f)" % v.dano)
	_check(fight.projectiles.is_empty(), "o rugido some")
	_check(_sankas() == 0, "o Sanka não aparece na Vaca Preta")
	v = await _vacas(4.2, false, false)
	_check(v.bateu == 0, "de longe o rugido não alcança")
	_check(is_equal_approx(ClanSuperPowerSystem.special_cost("lucas", "dash", 20.0, false), 20.0), "custa o mesmo que o dos outros")
	v = await _vacas(1.8, true, false)
	_check(v.dano < 40.0 and v.longe < 2.0, "quem defende só leva um arranhão (%.0f)" % v.dano)
	v = await _vacas(1.8, false, true)
	_check(v.bateu == 0, "pulando no tempo certo, o rugido passa por baixo (%.0f)" % v.dano)
	if OS.has_environment("SO_VACAS"): get_tree().quit(); return
	var r := await _solta(3.2, false, false, true)
	print("  ", r)
	_check(r.onda, "a onda sai")
	_check(r.preso and r.peixes == 6, "prende na rede com 6 peixes")
	_check(r.t > 100 and r.t < 190, "tempo preso (%d quadros)" % r.t)
	_check(r.dano > 60.0 and r.dano < 190.0, "dano da onda, das mordidas e do final (%.0f)" % r.dano)
	_check(p2.state != "captured" and not fight.caps.has(p2), "solta e limpa a rede")
	_check(fight.projectiles.is_empty(), "a onda some")
	r = await _solta(3.2, true, false)
	_check(not r.preso, "quem defende não é preso (dano %.0f)" % r.dano)
	r = await _solta(5.0, false, true)
	_check(not r.preso, "pulando no tempo certo, passa por cima da onda")
	_reset(3.2); p2.hp = 20.0
	p1._start_special("sweep")
	for i in 330:
		fight.ai.mode = "idle"; await get_tree().process_frame
		if fight.phase != "fight": break
	_check(p2.ko or fight.phase != "fight", "com pouca vida, o golpe final derruba")
	for vs in Elenco.ROSTER:
		if vs == "lucas": continue
		if OS.has_environment("PARTE") and Elenco.ROSTER.find(vs) % 3 != int(OS.get_environment("PARTE")): continue
		await _novo(vs)
		r = await _solta(2.6, false, false)
		await _farol(vs)
		v = await _vacas(1.6, false, false)
		_check(v.bateu == 1, "o rugido acerta: " + vs)
		_check(r.preso and not fight.caps.has(p2) and p2.model.rotation.z == 0.0, "prende e solta: " + vs)
	print("LUCAS_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails else 0)
