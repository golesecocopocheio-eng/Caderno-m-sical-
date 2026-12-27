extends Node
## Teste obrigatório do ClanSuperPowerSystem: cada um dos 29 lutadores, dentro da luta de verdade.
## Uso: godot --headless --path . tools/testes/_poderes.tscn   (ou --  --so=fujango,leo)
## Verifica: 4 golpes normais, combo exclusivo, poder à distância, especial de assinatura,
## defesa especial, transformação (entrada, atributos, especial próprio, saída), Ultimate e
## retorno ao estado normal, vitória. Imprime uma tabela e "POWERS_RESULT ok=N falhas=M".

var fight: Node
var p1: Fighter
var p2: Fighter
var events := []
var results := {}
var fails := 0


func _ready() -> void:
	var ids: Array = CharDB.ROSTER
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--so="):
			ids = Array(a.split("=")[1].split(","))
	for id in ids:
		await _test_char(id)
	print("")
	var keys := ["A", "B", "X", "Y", "combo", "poder", "assin", "defesa", "transf", "tr_esp", "tr_sai", "ult", "volta", "vitoria"]
	print("%-10s %s" % ["lutador", " ".join(keys.map(func(k): return "%-6s" % k))])
	for id in ids:
		var r: Dictionary = results[id]
		var row := []
		for k in keys:
			row.append("%-6s" % ("ok" if r.get(k, false) == true else "FALHA"))
		print("%-10s %s   %s" % [id, " ".join(row), r.get("nota", "")])
	print("POWERS_RESULT ok=%d falhas=%d" % [ids.size() * keys.size() - fails, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _press(f: Callable, n := 1) -> void:
	for i in n:
		p1.inp.clear_presses()
		f.call(p1.inp)
		await get_tree().process_frame
	p1.inp.clear_presses(); p1.inp.x = 0; p1.inp.down = false; p1.inp.block = false


func _reset(dist := 1.15, keep_tr := false) -> void:
	for pr in fight.projectiles:
		pr.node.queue_free()
	fight.projectiles.clear()
	if not keep_tr and p1.transformed:
		p1._end_transform()
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.block = false; f.inp.down = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0
		f.cinematic = false; f.super_victim = false; f.combo_taken = 0; f.ko = false
		f.def_t = 0.0; f.def_cd = 0.0; f.def_type = ""; f.hypno_t = 0.0; f.stun_t = 0.0
		f.dodge_z = 0.0
	p1.pos = Vector2(-0.6, 0); p2.pos = Vector2(-0.6 + dist, 0)
	p1.facing = 1; p2.facing = -1
	p1.energy = 100.0; p2.energy = 0.0
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0
	fight.ai.mode = "idle"
	fight.timer = 99999.0
	events.clear()


func _test_char(id: String) -> void:
	var r := {}
	results[id] = r
	Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	await _frames(3)
	fight.sim_mode = true
	fight.sim_dt = 1.0 / 60.0   # como no celular (60 quadros por segundo)
	fight.p1_ai = null
	fight.training = false    # sem recuperar vida sozinho (para medir o dano)
	fight.timer = 99999.0
	p1 = fight.p1; p2 = fight.p2
	p2.training_dummy = false
	p1.power_event.connect(func(f, k, t): events.append([k, t]))
	var kit := p1.kit
	var nota := []
	# ---- 4 golpes normais
	var btns := {"A": "punch", "B": "punch_h", "X": "kick", "Y": "kick_h"}
	var base_dmg := {}
	for k in btns:
		_reset()
		var b: String = btns[k]
		await _press(func(i): i.set(b, true))
		await _frames(60)
		var d := Fighter.MAX_HP - p2.hp
		base_dmg[k] = d
		r[k] = d > 0.0
		if d <= 0.0: nota.append("%s errou" % k)
	# ---- combo exclusivo
	_reset(1.1)
	var seq: Array = kit.combo.seq
	await _press(func(i): i.set(seq[0], true))
	var idx := 1
	for fr in 240:
		if idx < seq.size() and idx == p1.combo_done.size() and p1.state == "attack" and p1.hits_done > 0 and p1.state_t > float(p1.cur_atk.startup) + 0.06:
			var bb: String = seq[idx]
			p1.inp.clear_presses(); p1.inp.set(bb, true)
			idx += 1
		else:
			p1.inp.clear_presses()
		if OS.has_environment("CDBG"): print("%d %s %s t=%.2f hits=%d p2=%s d=%.2f" % [fr, p1.state, p1.cur_name, p1.state_t, p1.hits_done, p2.state, p2.pos.x - p1.pos.x])
		await get_tree().process_frame
	r["combo"] = events.any(func(e): return e[0] == "combo")
	if not r.combo: nota.append("combo parou em %d/%d" % [idx, seq.size()])
	# ---- poder à distância (↓↘→ + SP ou SP parado)
	_reset(float(OS.get_environment("PDIST")) if OS.has_environment("PDIST") else (1.8 if kit.has("remap") else (6.0 if Powers.get_for(id).motion == "arc" else 3.0)))
	await _press(func(i): i.special = true)
	await _frames(120)
	r["poder"] = p2.hp < Fighter.MAX_HP
	# ---- especial de assinatura
	_reset(1.2 if String(kit.sig.get("mech", "")) != "trap" else 1.9)
	var sk := String(kit.sig.kind)
	await _press(func(i):
		i.special = true
		if sk == "dash": i.x = 1
		elif sk == "spin": i.x = -1
		elif sk == "sweep": i.down = true)
	var sig_name := String(p1.cur_atk.get("name", ""))
	await _frames(140)
	r["assin"] = p2.hp < Fighter.MAX_HP and sig_name == String(kit.sig.name)
	if not r.assin: nota.append("assinatura dano=%d nome=%s" % [Fighter.MAX_HP - p2.hp, sig_name])
	# ---- defesa especial
	_reset(1.0)
	var dtype := String(kit.def.type)
	if dtype == "heal": p1.hp = 500.0; p2.pos.x = 4.0   # cura: sem apanhar no meio
	var x0 := p1.pos.x
	await _press(func(i): i.block = true; i.special = true)
	var used := events.any(func(e): return e[0] == "def")
	var hp_before := p1.hp
	# o adversário ataca logo em seguida
	p2._buffer("punch")
	await _frames(90)
	var ok_def := used
	match dtype:
		"counter": ok_def = ok_def and p2.hp < Fighter.MAX_HP and events.any(func(e): return e[0] == "counter")
		"reflect", "shell", "phase": ok_def = ok_def and p1.hp >= hp_before - 1.0
		"armor": ok_def = ok_def and p1.state not in ["hitstun", "knockdown"]
		"thorns": ok_def = ok_def and (p2.hp < Fighter.MAX_HP or p1.hp == hp_before)
		"heal": ok_def = ok_def and p1.hp > 500.0
		"teleport": ok_def = ok_def and absf(p1.pos.x - x0) > 0.5
		"evade": ok_def = ok_def and events.any(func(e): return e[0] == "blink")
	r["defesa"] = ok_def
	if not ok_def: nota.append("defesa %s falhou (hp %d->%d, p2 %d)" % [dtype, hp_before, p1.hp, p2.hp])
	# ---- transformação
	_reset(2.5)
	var spd0 := p1.speed_mul
	await _press(func(i): i.transform = true)
	var entered := p1.state == "transform" and p1.transformed and events.any(func(e): return e[0] == "tr_in")
	await _frames(60)
	r["transf"] = entered and p1.state == "idle" and p1.model.power_on and is_equal_approx(p1.speed_mul, spd0 * float(kit.tr.get("spd", 1.0))) and absf(p1.energy - 50.0) < 0.01
	if not r.transf: nota.append("transf state=%s on=%s" % [p1.state, p1.model.power_on])
	# 2º nível (supremo), para quem tem
	if kit.has("tr2"):
		p1.energy = 100.0
		await _press(func(i): i.transform = true)
		await _frames(60)
		r["supremo"] = p1.supreme and p1.state == "idle" and is_equal_approx(p1.model.stripes_target, float(kit.tr2.get("stripes", 0.0)))
		if not r.supremo: nota.append("supremo falhou")
		_reset(1.2, true)
		await _press(func(i): i.special = true; i.x = -1)
		await _frames(90)
		r["cruzadas"] = p2.hp < Fighter.MAX_HP and p2.state in ["knockdown", "getup"] or p2.hp < Fighter.MAX_HP
		if not r.cruzadas: nota.append("garras cruzadas não acertou")
	# especial próprio da transformação (assinatura turbinada)
	_reset(1.2 if String(kit.sig.get("mech", "")) != "trap" else 1.9, true)
	await _press(func(i):
		i.special = true
		if sk == "dash": i.x = 1
		elif sk == "spin": i.x = -1
		elif sk == "sweep": i.down = true)
	var tr_name := String(p1.cur_atk.get("name", ""))
	var big := bool(p1.cur_atk.get("big", false))
	await _frames(140)
	var want_sp := String(kit.tr2.sp) if p1.supreme else String(kit.tr.sp)
	r["tr_esp"] = p1.transformed and tr_name == want_sp and big and p2.hp < Fighter.MAX_HP
	if not r.tr_esp: nota.append("tr_esp nome=%s dano=%d" % [tr_name, Fighter.MAX_HP - p2.hp])
	# saída da transformação quando o tempo acaba
	p1.tr_t = 0.05
	await _frames(40)
	r["tr_sai"] = not p1.transformed and not p1.supreme and is_equal_approx(p1.speed_mul, spd0) and events.any(func(e): return e[0] == "tr_out")
	await _frames(80)
	r["tr_sai"] = r.tr_sai and (p1.model.glow == null or not p1.model.glow.visible)
	# ---- Ultimate e retorno ao normal
	_reset(1.2)
	await _press(func(i): i.super_ = true)
	var cine := false
	for fr in (640 if p1.char_id == "kelvin" else 400):   # a cena do Kelvin dura 8,2 s
		if p1.cinematic: cine = true
		await get_tree().process_frame
	var udmg := Fighter.MAX_HP - p2.hp
	r["ult"] = cine and udmg >= 250.0 and events.any(func(e): return e[0] == "ult_start")
	if not r.ult: nota.append("ult cine=%s dano=%d" % [cine, udmg])
	r["volta"] = p1.state == "idle" and not p1.cinematic and not p2.super_victim and p2.state in ["idle", "getup", "knockdown"] and not fight.darken.color.a > 0.3
	if not r.volta: nota.append("volta p1=%s p2=%s" % [p1.state, p2.state])
	# ---- vitória
	_reset()
	p1.set_state("victory"); fight._victory_fx(p1)
	await _frames(40)
	r["vitoria"] = p1.state == "victory" and String(p1.model.mset.get("v", "")) == String(kit.win.pose)
	r["nota"] = "; ".join(nota)
	for k in r:
		if k != "nota" and r[k] != true: fails += 1
	fight.queue_free()
	await _frames(2)
