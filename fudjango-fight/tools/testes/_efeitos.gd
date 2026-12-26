extends Node
## Teste dos efeitos prometidos dos golpes (puxa, deixa tonto, hipnotiza, joga para o alto,
## derruba, rouba energia, agarra, vários acertos, aparece atrás, salto por cima, onda longe).
## Para cada lutador do elenco, solta cada golpe que promete um efeito num adversário parado
## e confere se o efeito aconteceu de verdade.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_efeitos.tscn  ->  "EFEITOS_RESULT ok=N falhas=M"
const DT := 1.0 / 60.0
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(id: String) -> void:
	if fight: fight.free()
	var adv := "fabio" if id != "fabio" else "leo"
	Game.match_cfg = {"mode": "training", "player": id, "opponent": adv, "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false); fight.sim_mode = true
	p1 = fight.p1; p2 = fight.p2; p2.training_dummy = false
	for f in [p1, p2]:
		f.cd = f.cd.duplicate(); f.cd.chaos = 0.0


func zera(d: float, tr: bool) -> void:
	for f in [p1, p2]:
		if f.transformed: f._end_transform()
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.dodge_z = 0.0; f.buffer = ""; f.dir_hist = []
		f.cur_atk = {}; f.energy = 50.0; f.hits_done = 0; f.combo_done = []; f.jump_buf = 0.0; f.running = false
		f.def_t = 0.0; f.anim_t += 5.0; f.hypno_t = 0.0; f.stale = 0; f.combo_log = {}; f.combo_uid = -1
		f.cap_kind = ""; f.cap_t = 0.0; f.mix_t = 0.0
	for pr in fight.projectiles:
		pr.life = 0.0
	fight._update_projectiles(DT)
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
	for i in 6: passo()
	if tr:
		p1.energy = 100.0; p1._start_transform()
		for i in 90:
			passo()
			if p1.state in ["idle"]: break
		p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
		p1.set_state("idle"); p2.set_state("idle"); p2.hp = 1000.0; p2.vel = Vector2.ZERO; p2.combo_taken = 0
	p1.energy = 100.0; p2.energy = 50.0


func passo() -> void:
	p1.step(DT); p2.step(DT); fight._separate(); fight._update_projectiles(DT)
	p1.inp.clear_presses(); p2.inp.clear_presses()


## solta o golpe e mede o que aconteceu com o adversário
func solta(kind: String, nm: String, d: float, tr: bool) -> Dictionary:
	zera(d, tr)
	var lado0 := signf(p2.pos.x - p1.pos.x)
	var a_lado0 := signf(p1.pos.x - p2.pos.x)
	var en0 := p2.energy
	if kind == "n": p1._start_attack(nm)
	else: p1._start_special(nm)
	var r := {"hit": false, "hits": 0, "state": "", "stun": 0.0, "vy": 0.0, "hypno": 0.0, "dreno": 0.0,
		"lado": false, "puxou": 0.0, "salto": false, "teleporte": false, "cap": "", "caiu": false, "vymax": 0.0, "gap_hit": 0.0, "gap_fim": 0.0, "vx_perto": 0.0}
	var hp := p2.hp
	if signf(p1.pos.x - p2.pos.x) != a_lado0: r.teleporte = true
	for i in 150:
		passo()
		if p1.vel.y > 2.5: r.salto = true
		if signf(p1.pos.x - p2.pos.x) != a_lado0 and not r.hit: r.teleporte = true
		if p2.hp < hp - 0.5:
			r.hits += 1
			if not r.hit:
				r.hit = true
				r.state = p2.state; r.stun = p2.stun_t; r.vy = p2.vel.y; r.hypno = p2.hypno_t
				r.vymax = p2.vel.y; r.caiu = p2.state == "knockdown"
				r.dreno = en0 - p2.energy; r.cap = p2.cap_kind
				r.lado = signf(p2.pos.x - p1.pos.x) != lado0
				r.gap_hit = absf(p2.pos.x - p1.pos.x)
				r.vx_perto = p2.vel.x * signf(p1.pos.x - p2.pos.x)

				# quanto o adversário anda na direção de quem bateu nos próximos 0,2 s
				var dir_atk := signf(p1.pos.x - p2.pos.x)
				var x0 := p2.pos.x
				for j in 12:
					var h2 := p2.hp
					passo()
					if p2.hp < h2 - 0.5: r.hits += 1
					if p2.state == "knockdown": r.caiu = true
					r.vymax = maxf(float(r.vymax), p2.vel.y)
				r.puxou = (p2.pos.x - x0) * dir_atk
				r.gap_fim = absf(p2.pos.x - p1.pos.x)
			hp = p2.hp
		if r.hit:
			if p2.state == "knockdown": r.caiu = true
			r.vymax = maxf(float(r.vymax), p2.vel.y)
		if r.hit and p1.state in ["idle", "walk", "crouch"]: break
		if not r.hit and p1.state in ["idle", "walk", "crouch"] and i > 5 and fight.projectiles.is_empty(): break
	return r


## tenta várias distâncias até acertar
const DISTS := [1.1, 1.4, 0.9, 1.8, 2.3, 3.0, 4.0]
const ONDA := [3.0, 3.3]   # a onda pelo chão tem que pegar de longe
const LONGE := [2.3, 1.8, 1.4, 1.1, 0.9]   # puxão: do mais longe que ainda acerta


func acerta(kind: String, nm: String, tr: bool, dists: Array = DISTS) -> Dictionary:
	for d in dists:
		var r := solta(kind, nm, d, tr)
		if r.hit:
			r["d"] = d
			return r
	return {"hit": false}


func promessas_normal(m: Dictionary) -> Array:
	var p := []
	if m.has("stun"): p.append("stun")
	if m.get("pull", false): p.append("pull")
	if m.get("hypno", false): p.append("hypno")
	if m.get("launch", false): p.append("launch")
	elif m.get("kd", false): p.append("kd")
	if m.has("drain"): p.append("drain")
	if int(m.get("hits", 1)) > 1: p.append("hits%d" % int(m.hits))
	return p


func promessas_esp(s: Dictionary, mech2: String) -> Array:
	var p := []
	for mk in [String(s.get("mech", "")), mech2]:
		match mk:
			"pull": p.append("pull")
			"stun": p.append("stun")
			"hypno": p.append("hypno")
			"drain": p.append("drain")
			"uppercut": p.append("launch")
			"grab": p.append("grab")
			"teleport": p.append("teleport")
			"pounce": p.append("pounce")
			"wave": p.append("wave")
	if s.get("pull", false) and not p.has("pull"): p.append("pull")
	if s.get("hypno", false) and not p.has("hypno"): p.append("hypno")
	if s.get("launch", false) and not p.has("launch"): p.append("launch")
	if int(s.get("hits", 1)) > 1: p.append("hits%d" % int(s.hits))
	return p


func confere(id: String, golpe: String, p: Array, r: Dictionary) -> void:
	var tag := "%s %s" % [id, golpe]
	print("GOLPE %s promete %s -> acertou=%s d=%s estado=%s tonto=%.2f vy=%.1f caiu=%s hipno=%.2f dreno=%.0f lado=%s dist=%.2f->%.2f acertos=%d" % [
		tag, p, r.hit, r.get("d", "-"), r.get("state", ""), float(r.get("stun", 0)), float(r.get("vymax", 0)), r.get("caiu", false), float(r.get("hypno", 0)),
		float(r.get("dreno", 0)), r.get("lado", false), float(r.get("gap_hit", 0)), float(r.get("gap_fim", 0)), int(r.get("hits", 0))])
	chk(r.hit, "%s: não acertou o adversário parado" % tag)
	if not r.hit: return
	for e in p:
		match e:
			"stun": chk(r.state == "stagger", "%s: promete deixar tonto, ficou em %s" % [tag, r.state])
			"pull":
				var colado: bool = float(r.gap_fim) <= p1.model.body_radius() + p2.model.body_radius() + 0.05
				chk(float(r.vx_perto) > 0.5 and (float(r.gap_hit) - float(r.gap_fim) > 0.05 or colado),
					"%s: promete puxar: veloc. para perto %.1f, distância %.2f -> %.2f m (estado %s)" % [tag, float(r.vx_perto), float(r.gap_hit), float(r.gap_fim), r.state])
			"hypno": chk(float(r.hypno) > 0.3, "%s: promete hipnotizar, hipnose %.2f s (estado %s)" % [tag, float(r.hypno), r.state])
			"launch": chk(r.caiu and float(r.vymax) > 8.0, "%s: promete jogar para o alto, caiu=%s, subida %.1f" % [tag, r.caiu, float(r.vymax)])
			"kd": chk(r.caiu, "%s: promete derrubar, ficou em %s" % [tag, r.state])
			"drain": chk(float(r.dreno) > 1.0, "%s: promete roubar energia, roubou %.0f" % [tag, float(r.dreno)])
			"grab": chk(r.lado, "%s: promete agarrar e arremessar, adversário não passou para o outro lado" % tag)
			"teleport": chk(r.teleporte, "%s: promete aparecer atrás, não trocou de lado" % tag)
			"pounce": chk(r.salto and r.caiu, "%s: promete salto por cima que derruba (salto=%s, estado %s)" % [tag, r.salto, r.state])
			"hits2", "hits3", "hits4", "hits5":
				var n := int(e.substr(4))
				chk(int(r.hits) >= n, "%s: promete %d acertos, acertou %d" % [tag, n, int(r.hits)])
			"wave": chk(float(r.d) >= 2.9, "%s: promete onda pelo chão, só acertou a %.1f m" % [tag, float(r.d)])


func _ready() -> void:
	var nomes := ["p1", "hp", "k1", "k2"]
	for id in Elenco.ROSTER:
		monta(id)
		var k: Dictionary = Elenco.kit(id)
		if k.is_empty(): continue
		for tr in [false, true]:
			var lista: Array = k.tr_n if tr and k.has("tr_n") else ([] if tr else k.n)
			for i in lista.size():
				var p := promessas_normal(lista[i][1])
				if p.is_empty(): continue
				confere(id, "%s%s \"%s\"" % ["TRF " if tr else "", nomes[i], lista[i][0]], p, acerta("n", nomes[i], tr, LONGE if p.has("pull") else DISTS))
		var esp := {}
		esp[String(k.sig.kind)] = k.sig
		if k.has("spc"):
			for kind in k.spc:
				if kind != String(k.sig.kind): esp[kind] = k.spc[kind]
		for kind in esp:
			var p := promessas_esp(esp[kind], "")
			if p.is_empty(): continue
			confere(id, "%s \"%s\"" % [kind, ClanSuperPowerSystem.special_name(id, kind)], p, acerta("s", kind, false, ONDA if p.has("wave") else (LONGE if p.has("pull") else DISTS)))
		# especial de assinatura transformado (mecânica extra da transformação)
		var s2: Dictionary = k.sig.duplicate()
		if k.has("spc_tr") and k.spc_tr.has(String(k.sig.kind)):
			s2.merge(k.spc_tr[String(k.sig.kind)], true)
		var p2s := promessas_esp(s2, String(k.tr.get("sp_mech", "")))
		if not p2s.is_empty():
			confere(id, "TRF %s \"%s\"" % [k.sig.kind, String(k.tr.sp)], p2s, acerta("s", String(k.sig.kind), true, ONDA if p2s.has("wave") else (LONGE if p2s.has("pull") else DISTS)))
	print("EFEITOS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
