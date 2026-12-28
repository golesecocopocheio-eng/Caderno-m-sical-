extends Node
## Poderes e supremos feitos por ficha. QUEM=lucas,barolo,alexandre (padrão: todos os das fichas) -> GRUPO_RESULT ok=N falhas=M
## Vídeo: VER=especiais | frente | tras, QUEM=<id>, VS=<id>, DUPLA=<id>, com --write-movie e sem --headless
const MOV := {"meia": [[0, true], [1, true], [1, false]], "volta": [[0, true], [-1, true], [-1, false]], "frente": [[1, false], [0, false], [1, false]], "baixo": [[0, true], [0, false], [0, true]], "tras": [[-1, false], [0, false], [1, false]]}
var fight; var p1: Fighter; var p2: Fighter; var ok := 0; var falhas := 0; var eu := "lucas"
func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", eu, " ", t)
func q(n := 1) -> void:
	for i in n: await get_tree().process_frame
func monta(b := "leo", arena := "beco_neon") -> void:
	if fight: fight.queue_free(); await q()
	Game.match_cfg = {"mode": "quick", "player": eu, "opponent": b, "arena": arena, "difficulty": 1, "partner": OS.get_environment("DUPLA") if OS.get_environment("DUPLA") != "" else "jurema"}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.presented = true
	while fight.phase != "fight": await q()
	p1 = fight.p1; p2 = fight.p2; fight.ai.mode = "idle"; fight.timer = 9999.0
	if OS.get_environment("VER") != "": fight.touch.visible = false; fight.timer = 60.0
func zera(d: float, x := -1.0) -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.down = false; f.inp.block = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.invuln = 0.0; f.hp = Fighter.MAX_HP; f.energy = 100.0; f.combo_taken = 0; f.gelado_t = 0.0; f.dir_hist.clear(); f.model.show_fx("aura", false)
	p1.pos = Vector2(x, 0); p2.pos = Vector2(x + d, 0); p1.facing = 1; p2.facing = -1
	fight.slow = 1.0; fight.slow_t = 0.0; fight.hitstop = 0.0
func comando(cmd: Array, botao := "special") -> void:
	for c in cmd:
		for i in 3:
			p1.inp.clear_presses(); p1.inp.x = c[0]; p1.inp.down = c[1]; p1.anim_t += 1.0 / 60.0; p1._track_dir()
	p1.inp.set(botao, true); p1.set_state("idle"); p1.buffer = botao; p1.buffer_t = 0.2
	p1._ground_control(0.0); p1.inp.clear_presses(); p1.inp.x = 0; p1.inp.down = false
func dist(k: String) -> float:
	return {"lanca": 3.0, "arma": 1.6, "desliza": 2.4, "brota": 2.6, "chuva": 2.4, "chao": 2.3, "puxa": 2.8, "contra": 1.3}[ComandoFX.CMDS[k].tipo]
func roda(n: int, r: Dictionary) -> void:
	for i in n:
		await q()
		r.minx = minf(r.get("minx", 0.0), p2.pos.y); r.fora = r.get("fora", false) or absf(p2.pos.x) > Fighter.ARENA_HALF + 0.05
		if p2.state == "knockdown": r.caiu = true
		if r.get("caiu", false) and p2.state == "getup": r.levantou = true
func _ready() -> void:
	Game.progress["trailer_seen"] = true
	var todos := OS.get_environment("QUEM").split(",") if OS.get_environment("QUEM") != "" else PackedStringArray(Elenco.ROSTER.filter(func(i): return ComandoFX.tem(String(Elenco.kit(i).get("cmds", {}).get("meia", "")))))
	eu = todos[0]
	if OS.get_environment("VER") != "": await video(OS.get_environment("VER")); get_tree().quit(); return
	for id in todos:
		eu = id; var cmds: Dictionary = Elenco.kit(eu).cmds; await monta("leo")
		for c in [["projectile", 0, false], ["dash", 1, false], ["spin", -1, false], ["sweep", 0, true]]:
			zera(2.0); p1.anim_t += 2.0; comando([[c[1], c[2]]])
			confere(p1.cur_name == ClanSuperPowerSystem.remap_special(eu, c[0]), "especial antigo %s saiu %s" % [c[0], p1.cur_name])
		for vs in Elenco.ROSTER:
			if vs == eu: continue
			await monta(vs)
			for mv in cmds:
				var k := String(cmds[mv]); zera(dist(k)); p1.anim_t += 2.0; comando(MOV[mv])
				confere(p1.cur_name == k and String(p1.cur_atk.get("name", "")) == String(p1.kit.spc[k].name), "%s x %s: comando (%s)" % [k, vs, p1.cur_name])
				var r := {}; await roda(200, r); var dano := Fighter.MAX_HP - p2.hp
				if vs == ("leo" if eu != "leo" else "ze"): print("%s dano=%d" % [k, dano])
				confere(dano > 84.0 and dano < 96.0, "%s x %s: dano %d" % [k, vs, dano])
				var brava: bool = p1.state == "walk" and p1.furia_ida > 0.0   # Mama Condessa provocada anda sozinha para cima (5.10.32, sorteado)
				if brava: print("PROVOCADA %s x %s" % [k, vs])
				confere((p1.state == "idle" or brava) and not fight.cm_props.has(p1) and p1.pos.y <= 0.01, "%s x %s: volta ao normal (%s)" % [k, vs, p1.state])
				confere(r.minx >= -0.001 and not r.fora, "%s x %s: ninguém atravessa o chão" % [k, vs])
				confere(r.get("caiu", false) and r.get("levantou", false) or p2.state == "getup", "%s x %s: cai e levanta" % [k, vs])
				if ComandoFX.CMDS[k].tipo == "contra":
					zera(1.1); p1._start_special(k); await q(8); p2._start_attack("p1"); await roda(150, {})
					confere(p1.hp >= Fighter.MAX_HP - 0.5 and p2.hp < Fighter.MAX_HP - 84.0, "%s x %s: respondeu o golpe (%d, %d)" % [k, vs, p1.hp, p2.hp])
			for v in ["frente", "tras"]:
				zera(1.6); p1.anim_t += 2.0; comando([[1 if v == "frente" else -1, false]], "super"); var ce := String(p1.kit.ults[v].cena)
				confere(p1.super_var == v, "supremo %s x %s: variante" % [ce, vs])
				var esp := float(p1.cur_atk.dmg); var cap := false; var r := {}; var ap := ""; var livre := false
				for i in 900:
					await roda(1, r)
					if p2.cap_kind == ce: cap = true
					if fight.caps.has(p2) and is_instance_valid(fight.caps[p2].get("ap")): ap = fight.caps[p2].ap.char_id
					if cap and p1.state == "idle" and r.get("levantou", false) and p2.state == "idle": livre = true; break
				confere(cap and absf(Fighter.MAX_HP - p2.hp - esp) < 1.0 and absf(esp - Fighter.DANO_SUPER) < 1.0, "supremo %s x %s: dano %d de %d" % [ce, vs, Fighter.MAX_HP - p2.hp, esp])
				confere(livre and p2.model.visible and not r.fora and r.minx >= -0.001 and not fight.caps.has(p2) and p2.model.position.is_zero_approx() and p2.model.rotation.is_zero_approx(), "supremo %s x %s: voa, cai, levanta e volta" % [ce, vs])
				confere(ap == Apoio.parceiro_na_luta(p1) and ap != "", "supremo %s x %s: auxiliar (%s)" % [ce, vs, ap])
		await monta("leo" if eu != "leo" else "ze")
		for mv in cmds:   # no canto
			var k := String(cmds[mv]); zera(dist(k), Fighter.ARENA_HALF - dist(k) - 0.05); p1.anim_t += 2.0; comando(MOV[mv]); var r := {}; await roda(200, r)
			confere(not r.fora and p1.state == "idle", "%s no canto" % k)
	print("GRUPO_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
func video(ver: String) -> void:
	await monta(OS.get_environment("VS") if OS.get_environment("VS") != "" else "leo", "pier_por_do_sol")
	if ver == "especiais":
		var cm: Dictionary = p1.kit.cmds
		for mv in ["meia", "volta", "frente", "baixo", "tras"]:
			var k := String(cm[mv]); zera(dist(k)); p2.energy = 0.0; p1.anim_t += 2.0; await q(20); print("T %s %d" % [k, Engine.get_process_frames()]); comando(MOV[mv])
			if ComandoFX.CMDS[k].tipo == "contra": await q(5); p2._start_attack("p1"); await q(100)
			else: await q(105)
	else:
		zera(1.6); p2.energy = 0.0; await q(10); print("T super %d" % Engine.get_process_frames()); comando([[1 if ver == "frente" else -1, false]], "super")
		await get_tree().create_timer(9.5).timeout
