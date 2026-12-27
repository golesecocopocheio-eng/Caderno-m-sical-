extends Node
## Kelvin: Coqueteleira Gigante (supremo), recarga bebendo da garrafa e gole do penúltimo chefão.
## godot --headless --path . --fixed-fps 60 tools/testes/_barman.tscn  ->  BARMAN_RESULT ok=N falhas=M
## Vídeo: VER=super (VS=id do adversário), VER=carga ou VER=chefe, com --write-movie e sem --headless.
var fight; var p1: Fighter; var p2: Fighter; var ok := 0; var falhas := 0


func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)


func monta(a: String, b: String, cfg := {}) -> void:
	if fight: fight.queue_free(); await get_tree().process_frame
	var c := {"mode": "quick", "player": a, "opponent": b, "arena": "beco_neon", "difficulty": 1}
	c.merge(cfg, true); Game.match_cfg = c
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	fight.presented = true
	while fight.phase != "fight": await get_tree().process_frame
	p1 = fight.p1; p2 = fight.p2; fight.ai.mode = "idle"
	if OS.get_environment("VER") != "": fight.touch.visible = false


func supremo(dono: Fighter, alvo: Fighter, x := -0.8) -> Dictionary:
	for f in [dono, alvo]: f.set_state("idle"); f.vel = Vector2.ZERO; f.invuln = 0.0; f.facing = 1 if f == dono else -1
	dono.pos = Vector2(x, 0); alvo.pos = Vector2(x + 1.7 * dono.facing, 0)
	dono.energy = 100.0; alvo.hp = alvo.hp if alvo.hp < 900.0 else Fighter.MAX_HP
	var r := {"cap": false, "ap": "", "h0": alvo.hp, "dano": 0.0, "esp": 0.0, "fora": false}
	dono.inp.x = -dono.facing   # ← + ULT = Drinque da Casa (taça de martini)
	dono._start_special("super"); dono.inp.x = 0; r.esp = float(dono.cur_atk.dmg)
	for i in 720:
		await get_tree().process_frame
		if alvo.cap_kind == "drinque": r.cap = true
		if fight.caps.has(alvo) and is_instance_valid(fight.caps[alvo].get("ap")): r.ap = fight.caps[alvo].ap.char_id
		if absf(alvo.pos.x) > Fighter.ARENA_HALF + 0.05: r.fora = true
		if r.cap and dono.state == "idle" and not fight.caps.has(alvo): break
	r.dano = r.h0 - alvo.hp
	return r


func _ready() -> void:
	Game.progress["trailer_seen"] = true
	var ver := OS.get_environment("VER")
	if ver != "": await video(ver); get_tree().quit(); return
	for vs in Elenco.ROSTER:
		if vs == "kelvin": continue
		await monta("kelvin", vs)
		var r := await supremo(p1, p2)
		confere(r.cap and absf(r.dano - r.esp) < 1.0, "supremo x %s: cena e dano (%d de %d)" % [vs, r.dano, r.esp])
		confere(r.ap == ("" if vs == "milly" else "milly"), "supremo x %s: parceira (%s)" % [vs, r.ap])
		confere(p2.model.visible and p2.model.scale.is_equal_approx(Vector3.ONE) and p1.model.scale.is_equal_approx(Vector3.ONE) and not r.fora, "supremo x %s: os dois voltam ao normal" % vs)
	await monta("kelvin", "leo"); p2.hp = 100.0
	var rk := await supremo(p1, p2)
	await get_tree().create_timer(0.5).timeout
	confere(rk.cap and (p2.ko or fight.phase != "fight") and not fight.caps.has(p2), "supremo com pouca vida nocauteia")
	await monta("kelvin", "leo")
	var rc := await supremo(p1, p2, Fighter.ARENA_HALF - 1.75)
	confere(rc.cap and not rc.fora, "supremo no canto")
	# recarga: bebe da garrafa, enche a barra e um golpe interrompe
	await monta("leo", "kelvin"); p2.energy = 0.0; p2.inp.charge = true; p2._start_charge()
	await get_tree().process_frame
	confere(fight.props.has(p2), "garrafa aparece na recarga")
	for i in 60: await get_tree().process_frame
	confere(p2.energy > 10.0, "recarga enche a barra (%d)" % p2.energy)
	# só na semifinal da história ele tem o gole de chefão
	await monta("leo", "kelvin", {"mode": "story", "world": 7, "arena": StoryDB.WORLDS[7].arena})
	confere(not fight.chefe_kelvin, "Kelvin da Saga 2 é normal")
	await monta("leo", "kelvin", {"mode": "story", "world": StoryDB.PENULTIMO, "arena": StoryDB.WORLDS[34].arena})
	confere(fight.chefe_kelvin and String(StoryDB.WORLDS[StoryDB.PENULTIMO].boss) == "kelvin", "Kelvin é o penúltimo chefão")
	var cheio := [0.0]
	p2.power_event.connect(func(f, k, _t): if k == "gole": cheio[0] = f.energy)
	for vez in 2:
		cheio[0] = 0.0
		p1.pos.x = -2.5; p2.pos.x = 2.0; p2.energy = 5.0; fight.gole_cd = 0.0; fight.ai.mode = "fight"
		p2.set_state("idle")
		var bebeu := false
		for i in 150:
			await get_tree().process_frame
			if p2.state == "charge" and p2.gole_t <= 0.0 and not bebeu: p2.set_state("idle"); p2.energy = 5.0   # a CPU resolveu recarregar sozinha
			if p2.gole_t > 0.0 and p2.state == "charge": bebeu = true
			if vez == 1 and bebeu: p2.set_state("hitstun"); break
			if cheio[0] > 0.0: break
		if vez == 0: confere(bebeu and cheio[0] >= 100.0, "gole enche o poder (%d)" % cheio[0])
		else:
			await get_tree().process_frame
			confere(bebeu and cheio[0] == 0.0 and p2.energy < 100.0, "golpe interrompe o gole (%d)" % p2.energy)
	print("BARMAN_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


func video(ver: String) -> void:
	var vs := OS.get_environment("VS") if OS.get_environment("VS") != "" else "leo"
	if ver == "super":
		await monta("kelvin", vs, {"arena": "pier_por_do_sol"})
		await supremo(p1, p2)
		await get_tree().create_timer(1.2).timeout
	elif ver == "carga":
		await monta(vs, "kelvin"); p1.pos.x = -1.4; p2.pos.x = 0.6; p2.energy = 0.0; p2.inp.charge = true; p2._start_charge()
		await get_tree().create_timer(2.6).timeout
	else:
		await monta(vs, "kelvin", {"mode": "story", "world": StoryDB.PENULTIMO, "arena": StoryDB.WORLDS[34].arena})
		fight.gole_cd = 9.0
		await get_tree().create_timer(0.6).timeout
		for f in [p1, p2]: f.set_state("idle"); f.vel = Vector2.ZERO; f.pos.y = 0.0
		p1.pos.x = -1.3; p2.pos.x = 0.9; p2.energy = 5.0; fight.gole_cd = 0.3; fight.ai.mode = "idle"
		await get_tree().create_timer(2.6).timeout
