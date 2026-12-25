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
		if pula and i == 52: p2.vel.y = 11.0; p2.set_state("jump")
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


## Super 2, Vaca Preta: a manada passa, bate uma vez e joga longe
func _vacas(d: float, defende: bool, pula: bool, foto := false) -> Dictionary:
	_reset(d)
	var x0 := p2.pos.x
	p1._start_special("dash")
	var r := {"vacas": 0, "bateu": 0, "longe": 0.0, "hp0": p2.hp, "pretas": true}
	var hp := p2.hp
	for i in 200:
		fight.ai.mode = "block" if defende else "idle"
		if pula and i == 50: p2.vel.y = 11.0; p2.set_state("jump")
		await get_tree().process_frame
		for pr in fight.projectiles:
			if pr.motion == "manada": r.vacas = pr.node.get_children().filter(func(c): return c is Sprite3D).size()
		if p2.hp < hp: r.bateu += 1; hp = p2.hp
		r.longe = maxf(r.longe, absf(p2.pos.x - x0))
		if foto and pasta != "" and i % 6 == 2 and i < 170:
			get_viewport().get_texture().get_image().save_jpg("%s/v%03d.jpg" % [pasta, nfoto], 0.9); nfoto += 1
	r["dano"] = r.hp0 - p2.hp
	return r


func _ready() -> void:
	await _novo("leo")
	var v := await _vacas(3.0, false, false, true)
	print("  ", v)
	_check(v.vacas == 5 and v.bateu == 1, "manada de 5 vacas bate uma vez")
	_check(v.longe > 2.0, "joga longe (%.1f m)" % v.longe)
	_check(v.dano > 70.0 and v.dano < 190.0, "dano da manada (%.0f)" % v.dano)
	_check(fight.projectiles.is_empty(), "a manada some")
	v = await _vacas(3.0, true, false)
	_check(v.dano < 40.0 and v.longe < 2.0, "quem defende só leva um arranhão (%.0f)" % v.dano)
	v = await _vacas(3.0, false, true)
	_check(v.bateu == 0, "pulando no tempo certo, a manada passa por baixo (%.0f)" % v.dano)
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
		await _novo(vs)
		r = await _solta(2.6, false, false)
		v = await _vacas(2.6, false, false)
		_check(v.bateu == 1, "a manada acerta: " + vs)
		_check(r.preso and not fight.caps.has(p2) and p2.model.rotation.z == 0.0, "prende e solta: " + vs)
	print("LUCAS_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails else 0)
