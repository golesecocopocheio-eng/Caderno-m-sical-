extends Node
## Os outros 18 lutadores (TodosFX): 5 poderes de comando, 3 supremos, golpes antigos e queda/levantar.
## godot --headless --path . --fixed-fps 60 tools/testes/_todos_poderes.tscn -> TODOS_RESULT ok=N falhas=M
## Desde 28/12/2026 todos têm ficha própria (_grupo_poderes); sem CHARS este teste não tem ninguém para conferir.
## CHARS=ids (padrão: os que ainda usam os poderes pd_*) e VS=ids (padrão: 3 adversários por lutador, mudando a cada um).
## Vídeo: VER=especiais | pd_seq | pd_cai (CHARS=um id, VS=id), com --write-movie e sem --headless.
var fight; var p1: Fighter; var p2: Fighter; var ok := 0; var falhas := 0
const CMD := {"meia": [[0, true], [1, true], [1, false]], "volta": [[0, true], [-1, true], [-1, false]], "frente": [[1, false], [0, false], [1, false]],
	"baixo": [[0, true], [0, false], [0, true]], "tras": [[-1, false], [0, false], [1, false]]}
const DIST := {"meia": 3.0, "volta": 1.9, "frente": 2.4, "baixo": 2.4, "tras": 3.0}
var eu := "leo"


func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)


func q(n := 1) -> void:
	for i in n: await get_tree().process_frame


func monta(b := "ze", arena := "beco_neon") -> void:
	if fight: fight.queue_free(); await q()
	Game.match_cfg = {"mode": "quick", "player": eu, "opponent": b, "arena": arena, "difficulty": 1, "partner": OS.get_environment("DUPLA") if OS.get_environment("DUPLA") != "" else ("jurema" if eu != "jurema" else "milly")}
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
	var ids: Array = OS.get_environment("CHARS").split(",", false) if OS.get_environment("CHARS") != "" else TodosTemas.T.keys().filter(func(i): return String(Elenco.kit(i).get("cmds", {}).get("meia", "")).begins_with("pd_"))   # quem ganhou ficha própria sai daqui e vai para _grupo_poderes
	var ver := OS.get_environment("VER")
	if ver != "": eu = String(ids[0]); await video(ver); get_tree().quit(); return
	var todos: Array = Elenco.OPPONENTS.duplicate()
	for n in ids.size():
		eu = String(ids[n])
		var vss: Array = OS.get_environment("VS").split(",", false) if OS.get_environment("VS") != "" else [todos[(n * 3) % todos.size()], todos[(n * 3 + 1) % todos.size()], todos[(n * 3 + 2) % todos.size()]]
		vss.erase(eu)
		await monta(String(vss[0]))
		confere(p1.kit.has("cmds") and p1.kit.ults.size() == 2, "%s: kit com poderes e supremos" % eu)
		# comandos antigos continuam
		for c in [["projectile", 0, false], ["dash", 1, false], ["spin", -1, false], ["sweep", 0, true]]:
			zera(2.0); p1.anim_t += 2.0
			await comando([[c[1], c[2]]])
			confere(p1.cur_name == ClanSuperPowerSystem.remap_special(eu, c[0]) or p1.cur_name == c[0], "%s: especial antigo %s saiu %s" % [eu, c[0], p1.cur_name])
		for vs in vss:
			await monta(String(vs))
			for b in CMD:
				var k := "pd_%s_%s" % [eu, b]
				zera(DIST[b]); p1.anim_t += 2.0
				await comando(CMD[b])
				confere(p1.cur_name == k and String(p1.cur_atk.get("name", "")) == String(p1.kit.spc[k].name), "%s x %s: comando %s (%s)" % [eu, vs, b, p1.cur_name])
				var r := {}
				await roda(190, r)
				var dano := Fighter.MAX_HP - p2.hp
				confere(dano > 80.0 and dano < 95.0, "%s x %s: %s dano %d (%d acertos)" % [eu, vs, b, dano, r.acertos])
				confere(p1.state == "idle" and not fight.pd_props.has(p1) and p1.pos.y <= 0.01 and p1.model.visible, "%s x %s: %s volta ao normal (%s)" % [eu, vs, b, p1.state])
				confere(r.minx >= -0.001 and not r.fora, "%s x %s: %s ninguém atravessa o chão" % [eu, vs, b])
				confere(r.get("caiu", false) and r.get("levantou", false) or p2.state == "getup", "%s x %s: %s cai e levanta" % [eu, vs, b])
			for v in [["", 0, ""], ["frente", 1, "pd_seq"], ["tras", -1, "pd_cai"]]:
				zera(1.6); p1.anim_t += 2.0; p1.energy = 100.0
				await comando([[v[1], false]], "super")
				confere(p1.super_var == v[0], "%s x %s: supremo %s variante" % [eu, vs, v[2]])
				var esp := float(p1.cur_atk.get("dmg", 330.0)); var cap: bool = String(v[2]) == ""; var r := {}; var ap := ""; var livre := false
				for i in 900:
					await roda(1, r)
					if v[2] != "" and p2.cap_kind == v[2]: cap = true
					if fight.caps.has(p2) and is_instance_valid(fight.caps[p2].get("ap")): ap = fight.caps[p2].ap.char_id
					if p1.state == "idle" and r.get("levantou", false) and p2.state == "idle": livre = true; break
				var dano := Fighter.MAX_HP - p2.hp
				confere(cap and (absf(dano - esp) < 1.0 or v[2] == ""), "%s x %s: supremo %s dano %d de %d" % [eu, vs, v[2], dano, esp])
				if v[2] == "": confere(dano > 250.0 and dano < 420.0, "%s x %s: ULT de sempre dano %d" % [eu, vs, dano])
				confere(livre and p2.model.visible and not r.fora and r.minx >= -0.001 and not fight.caps.has(p2) and p1.model.scale.is_equal_approx(Vector3.ONE) and p2.model.scale.is_equal_approx(Vector3.ONE), "%s x %s: supremo %s volta ao normal" % [eu, vs, v[2]])
				confere(v[2] == "" or ap != "" and ap == Apoio.parceiro_na_luta(p1), "%s x %s: supremo %s auxiliar (%s)" % [eu, vs, v[2], ap])
		# canto da arena
		await monta(String(vss[0]))
		for b in CMD:
			zera(DIST[b], Fighter.ARENA_HALF - DIST[b] - 0.05); p1.anim_t += 2.0; await comando(CMD[b]); var r := {}; await roda(190, r)
			confere(not r.fora and p1.state == "idle", "%s: %s no canto" % [eu, b])
		for v in ["frente", "tras"]:
			zera(1.6, Fighter.ARENA_HALF - 1.65); p1.anim_t += 2.0; p1.energy = 100.0; await comando([[{"frente": 1, "tras": -1}[v], false]], "super"); var r := {}; await roda(760, r)
			confere(not r.fora and p1.state == "idle" and p2.model.visible, "%s: supremo %s no canto" % [eu, v])
		print("%s ok=%d falhas=%d" % [eu, ok, falhas])
	print("TODOS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


func video(ver: String) -> void:
	var vs := OS.get_environment("VS") if OS.get_environment("VS") != "" else "ze"
	await monta(vs, "pier_por_do_sol")
	fight.timer = 60.0
	if ver == "especiais":
		for k in ["volta", "meia", "frente", "baixo", "tras"]:
			zera(DIST[k]); p2.energy = 0.0; p1.anim_t += 2.0; await q(20); print("T %s %d" % [k, Engine.get_process_frames()]); await comando(CMD[k]); await q(150)
	else:
		zera(1.6); p2.energy = 0.0; await q(10); print("T super %d" % Engine.get_process_frames()); await comando([[1 if ver == "pd_seq" else -1, false]], "super")
		await get_tree().create_timer(9.2).timeout
