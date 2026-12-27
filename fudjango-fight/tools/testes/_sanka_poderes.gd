extends Node
## Sanka: 5 poderes de comando, 3 supremos, golpes antigos e queda/levantar.
## godot --headless --path . --fixed-fps 60 tools/testes/_sanka_poderes.tscn -> SANKA_RESULT ok=N falhas=M
## Vídeo: VER=especiais | grava | banda (VS=id), com --write-movie e sem --headless.
var fight; var p1: Fighter; var p2: Fighter; var ok := 0; var falhas := 0
const CMD := {"sk_cordas": [[0, true], [1, true], [1, false]], "sk_loop": [[0, true], [-1, true], [-1, false]], "sk_joelhos": [[1, false], [0, false], [1, false]],
	"sk_fora": [[0, true], [0, false], [0, true]], "sk_rebobina": [[-1, false], [0, false], [1, false]]}
const DIST := {"sk_cordas": 3.0, "sk_loop": 1.8, "sk_joelhos": 2.4, "sk_fora": 3.0, "sk_rebobina": 2.6}
const NOME := {"sk_cordas": "Cordas Cortantes", "sk_loop": "Batida em Loop", "sk_joelhos": "Solo de Joelhos", "sk_fora": "Fora do Ritmo", "sk_rebobina": "Rebobina"}


func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)


func q(n := 1) -> void:
	for i in n: await get_tree().process_frame


func monta(b := "leo", arena := "beco_neon") -> void:
	if fight: fight.queue_free(); await q()
	Game.match_cfg = {"mode": "quick", "player": "sanka", "opponent": b, "arena": arena, "difficulty": 1, "partner": OS.get_environment("DUPLA") if OS.get_environment("DUPLA") != "" else "jurema"}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.presented = true
	while fight.phase != "fight": await q()
	p1 = fight.p1; p2 = fight.p2; fight.ai.mode = "idle"; fight.timer = 9999.0
	fight.set_meta("sem_toque", true)
	if OS.get_environment("VER") != "": fight.touch.visible = false


func zera(d: float, x := -1.0) -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.down = false; f.inp.block = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.invuln = 0.0; f.hp = Fighter.MAX_HP; f.energy = 100.0; f.combo_taken = 0; f.gelado_t = 0.0; f.dir_hist.clear()
	p1.pos = Vector2(x, 0); p2.pos = Vector2(x + d, 0); p1.facing = 1; p2.facing = -1
	fight.slow = 1.0; fight.slow_t = 0.0; fight.hitstop = 0.0


## faz o movimento direto nos comandos do lutador, como o direcional da tela
func comando(cmd: Array, botao := "special", bloq := false) -> void:
	for c in cmd:
		for i in 3:
			p1.inp.clear_presses(); p1.inp.x = c[0]; p1.inp.down = c[1]; p1.inp.block = false
			p1.anim_t += 1.0 / 60.0; p1._track_dir()
	p1.inp.set(botao, true)
	p1.set_state("idle"); p1.buffer = botao; p1.buffer_t = 0.2
	p1._ground_control(0.0); p1.inp.clear_presses(); p1.inp.x = 0; p1.inp.down = false


func roda(n: int, r: Dictionary) -> void:
	for i in n:
		await q()
		r.minx = minf(r.get("minx", 0.0), p2.pos.y); r.fora = r.get("fora", false) or absf(p2.pos.x) > Fighter.ARENA_HALF + 0.05
		if p2.state == "knockdown": r.caiu = true
		if r.get("caiu", false) and p2.state == "getup": r.levantou = true
		r.lento = maxf(r.get("lento", 0.0), p2.gelado_t); r.vx = maxf(r.get("vx", 0.0), p2.vel.x)
		r.acertos = maxi(r.get("acertos", 0), p2.combo_taken)


func _ready() -> void:
	Game.progress["trailer_seen"] = true
	var ver := OS.get_environment("VER")
	if ver != "": await video(ver); get_tree().quit(); return
	await monta()
	# comandos antigos continuam
	for c in [["projectile", 0, false], ["dash", 1, false], ["spin", -1, false], ["sweep", 0, true]]:
		zera(2.0); p1.anim_t += 2.0
		await comando([[c[1], c[2]]])
		confere(p1.cur_name == c[0], "especial antigo %s saiu %s" % [c[0], p1.cur_name])
	for b in ["punch", "punch_h", "kick", "kick_h"]:
		zera(1.05); p1._start_attack({"punch": "p1", "punch_h": "hp", "kick": "k1", "kick_h": "k2"}[b]); await q(45)
		confere(p2.hp < Fighter.MAX_HP, "golpe %s" % b)
	# os cinco poderes novos, em pé, no canto, defendidos e contra todos os lutadores
	for vs in Elenco.ROSTER:
		if vs == "sanka": continue
		await monta(vs)
		for k in CMD:
			zera(DIST[k]); p1.anim_t += 2.0
			await comando(CMD[k])
			confere(p1.cur_name == k and String(p1.cur_atk.get("name", "")) == NOME[k], "%s x %s: comando (%s)" % [k, vs, p1.cur_name])
			var r := {}
			await roda(190, r)
			var dano := Fighter.MAX_HP - p2.hp
			if vs == "leo": print("%s dano=%d acertos=%d" % [k, dano, r.acertos])
			confere(dano > 80.0 and dano < 95.0, "%s x %s: dano %d (%d acertos)" % [k, vs, dano, r.acertos])
			confere(p1.state == "idle" and not fight.sk_props.has(p1) and p1.pos.y <= 0.01, "%s x %s: Sanka volta ao normal (%s)" % [k, vs, p1.state])
			confere(r.minx >= -0.001 and not r.fora, "%s x %s: ninguém atravessa o chão" % [k, vs])
			if k == "sk_fora": confere(r.lento > 1.0, "gelo deixa %s lento" % vs)
			else: confere(r.get("caiu", false) and r.get("levantou", false) or p2.state == "getup", "%s x %s: cai e levanta" % [k, vs])
		for v in [["", 0, "remix"], ["frente", 1, "grava"], ["tras", -1, "banda"]]:
			zera(1.6); p1.anim_t += 2.0; p1.energy = 100.0
			await comando([[v[1], false]], "super_"if false else "super")
			confere(p1.super_var == v[0], "supremo %s x %s: variante" % [v[2], vs])
			var esp := float(p1.cur_atk.dmg); var cap := false; var r := {}; var ap := ""; var livre := false
			for i in 900:
				await roda(1, r)
				if p2.cap_kind == v[2]: cap = true
				if fight.caps.has(p2) and is_instance_valid(fight.caps[p2].get("ap")): ap = fight.caps[p2].ap.char_id
				if cap and p1.state == "idle" and (r.get("levantou", false) or v[2] == "remix") and p2.state == "idle": livre = true; break
			confere(cap and absf(Fighter.MAX_HP - p2.hp - esp) < 1.0, "supremo %s x %s: dano %d de %d" % [v[2], vs, Fighter.MAX_HP - p2.hp, esp])
			confere(livre and p2.model.visible and not r.fora and r.minx >= -0.001 and not fight.caps.has(p2) and p1.model.scale.is_equal_approx(Vector3.ONE), "supremo %s x %s: voa, cai, levanta e volta" % [v[2], vs])
			confere(ap != "" and ap == Apoio.parceiro_na_luta(p1), "supremo %s x %s: parceira (%s)" % [v[2], vs, ap])
	# regra de 27/12/2026: O Farol é sempre Lucas + Sanka; nos outros golpes entra o auxiliar escolhido
	for d in [["sanka", "kelvin", "kelvin"], ["lucas", "kelvin", "sanka"]]:
		if fight: fight.queue_free(); await q()
		Game.match_cfg = {"mode": "quick", "player": d[0], "opponent": "leo", "arena": "beco_neon", "difficulty": 1, "partner": d[1]}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.presented = true
		while fight.phase != "fight": await q()
		p1 = fight.p1; p2 = fight.p2; fight.ai.mode = "idle"; fight.timer = 9999.0
		zera(1.6); await comando([[0, false]], "super"); var ap := ""
		for i in 500:
			await q()
			if fight.caps.has(p2) and is_instance_valid(fight.caps[p2].get("ap")): ap = fight.caps[p2].ap.char_id
		confere(ap == d[2], "supremo do %s com %s escolhido: entrou %s" % [d[0], d[1], ap])
		confere(Apoio.parceiro_na_luta(p1, "sweep") == d[1], "especial do %s: %s" % [d[0], d[1]])
		confere(fight._fatal_dupla_entra(p1, p2, "golpe") and fight.dupla_fim.ap.char_id == d[2], "fatality do %s" % d[0])
	# velocidade com gelo, defesa e canto da arena
	await monta(); zera(3.0); p2.gelado_t = 2.0
	confere(absf(p2._lento() - 0.55) < 0.01, "gelo diminui a velocidade"); p2.gelado_t = 0.0; confere(p2._lento() == 1.0, "volta ao normal")
	for k in CMD:
		zera(DIST[k], Fighter.ARENA_HALF - DIST[k] - 0.05); p1.anim_t += 2.0; await comando(CMD[k]); var r := {}; await roda(190, r)
		confere(not r.fora and p1.state == "idle", "%s no canto" % k)
	for v in ["", "frente", "tras"]:
		zera(1.6, Fighter.ARENA_HALF - 1.65); p1.anim_t += 2.0; await comando([[{"": 0, "frente": 1, "tras": -1}[v], false]], "super"); var r := {}; await roda(760, r)
		confere(not r.fora and p1.state == "idle" and p2.model.visible, "supremo %s no canto" % v)
	p2.hp = 60.0
	print("SANKA_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


func video(ver: String) -> void:
	var vs := OS.get_environment("VS") if OS.get_environment("VS") != "" else "leo"
	await monta(vs, "pier_por_do_sol")
	fight.timer = 60.0
	if ver == "especiais":
		for k in ["sk_loop", "sk_cordas", "sk_joelhos", "sk_fora", "sk_rebobina"]:
			zera(DIST[k]); p2.energy = 0.0; p1.anim_t += 2.0; await q(20); print("T %s %d" % [k, Engine.get_process_frames()]); await comando(CMD[k]); await q(150)
	else:
		zera(1.6); p2.energy = 0.0; await q(10); print("T super %d" % Engine.get_process_frames()); await comando([[1 if ver == "grava" else -1, false]], "super")
		await get_tree().create_timer(9.2).timeout
