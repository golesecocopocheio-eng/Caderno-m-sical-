class_name TodosFX
extends RefCounted
## Poderes de comando e supremos novos de 21 lutadores (lista aprovada pelo Sanka, 27/12/2026), no modelo da Milly.
## O golpe é o mesmo para todos (mesmos tempos e o mesmo dano: Fighter.DANO_PODER e DANO_SUPER); muda o tema:
## cores, poder à distância, objeto que vai e volta, objeto gigante, estouros e sons (scripts/todos_temas.gd,
## gerado por tools/poderes_todos.py; artes em tools/make_fx_todos.py). `w` é a luta (fight.gd).
##   poderes "pd_<id>_<botão>": meia ↓↘→, volta ↓↙←, frente →→, baixo ↓↓, tras ←→
##   supremos: → + ULT = sequência de golpes (captura "pd_seq"); ← + ULT = objeto gigante cai (captura "pd_cai")

# ---- SEQUÊNCIA (→ + ULT): o objeto do lutador vai e bate no ritmo, depois chove em cima
const SQ_LUZ := 0.6
const SQ_BATE := 0.95
const SQ_N := 8
const SQ_PASSO := 0.36
const SQ_CHUVA := 4.0
const SQ_FIM := 5.4

# ---- OBJETO GIGANTE (← + ULT): sobe no ar, tudo para e o gigante cai em cima
const CA_SOBE := 0.35
const CA_PARA := 2.8
const CA_CAI := 3.7
const CA_BUM := 3.95
const CA_FIM := 5.1


static func tema(id: String) -> Dictionary:
	return TodosTemas.T.get(id, TodosTemas.T["leo"])


static func botao(kind: String) -> String:
	return kind.get_slice("_", 2)


static func dono(kind: String) -> String:
	return kind.get_slice("_", 1)


static func cor(tm: Dictionary, k: int) -> Color:
	return tm.c[k % 3]


static func passou(t: float, dt: float, t0: float) -> bool:
	return t >= t0 and t - dt < t0


static func som(tm: Dictionary, k: int, pitch := 1.0, vol := 1.0) -> void:
	Sfx.play(String(tm.sons[k]), pitch, vol)


# ================================================================ golpes
static func golpe(f: Fighter, a: Dictionary, kind: String, t: float, dt: float) -> void:
	var act_s: float = a.startup
	var act_e: float = act_s + float(a.active)
	var fim: float = act_e + float(a.recovery)
	match botao(kind):
		"meia":
			if f.hits_done == 0 and t >= act_s:
				var tm := tema(f.char_id); var img := String(tm.p).begins_with("img:")
				SankaFX._lanca(f, a, {"pshape": String(tm.p), "pmotion": "pd" if img else "straight", "pcolor": cor(tm, 0), "pspeed": 13.0, "py": 1.05})
		"volta":
			# o objeto vai (1º acerto) e volta (2º acerto, derruba)
			if (f.hits_done == 0 and t >= act_s + 0.12 and t <= act_s + 0.32) or (f.hits_done < 2 and f.multi_t < act_s + 0.33 and t >= act_s + 0.4 and t <= act_e):
				if f.hits_done == 0 and t >= act_s + 0.4: f.hits_done = 1   # errou a ida: a volta ainda vale
				if f._try_hit(a) != "miss": f.multi_t = t
		"frente":
			if t >= act_s and t <= act_e and f.hits_done == 0:
				f.vel.x = f.facing * float(a.speed) * f.speed_mul * (1.0 - 0.4 * (t - act_s) / float(a.active))
				if f._try_hit(a) != "miss": f.multi_t = t
			else:
				f.vel.x = move_toward(f.vel.x, 0, 24 * dt)
		"baixo":
			# o tremor corre pelo chão: quem está no ar escapa
			if t >= act_s and t <= act_e and f.hits_done == 0 and f.opponent.pos.y < 0.35: f._try_hit(a)
		"tras":
			if t >= act_s and f.spin_angle <= 0.0:
				f.spin_angle = 0.001   # já trocou de lado (vai na rede)
				var o := f.opponent; var lado := 1.0 if o.pos.x > f.pos.x else -1.0
				var x := o.pos.x + lado * 1.05
				if absf(x) > Fighter.ARENA_HALF: x = o.pos.x - lado * 1.05   # adversário no canto: aparece na frente dele
				f.pos.x = clampf(x, -Fighter.ARENA_HALF, Fighter.ARENA_HALF); f.facing = 1 if o.pos.x > f.pos.x else -1
			elif f.spin_angle > 0.0:
				f.spin_angle += dt
				if f.spin_angle >= 0.14 and t <= act_e and f.hits_done == 0: f._try_hit(a)
			if t > act_s * 0.6 and t < act_s: f.invuln = maxf(f.invuln, 0.05)   # some
	if t >= fim:
		f.spin_angle = 0.0
		f.set_state("idle")


## projétil desenhado (pmotion "pd"): reto, girando ou não, deixando faíscas nas cores do lutador
static func projetil(w, pr: Dictionary, dt: float) -> void:
	var tm := tema(pr.owner.char_id) if is_instance_valid(pr.get("owner")) else tema("leo")
	pr.node.scale = Vector3(1.0 + 0.05 * sin(pr.t * 60.0), clampf(pr.t / 0.06, 0.3, 1.0), 1.0)
	if bool(tm.pgira): pr.node.rotation.z -= dt * 14.0 * pr.dir
	else: pr.node.rotation = Vector3.ZERO
	if int(pr.t * 18.0) != int((pr.t - dt) * 18.0): w._spark(pr.node.position - Vector3(pr.dir * 0.4, 0, 0), cor(tm, int(pr.t * 18.0)), 0.6)


# ================================================================ desenho dos especiais
static func especiais(w, _dt: float) -> void:
	for f in [w.p1, w.p2]:
		if not is_instance_valid(f): continue
		var kind := String(f.cur_atk.get("kind", "")) if f.state == "special" else ""
		if not kind.begins_with("pd_"):
			_limpa(w, f); continue
		if w.pd_props.has(f) and (w.pd_props[f].kind != kind or f.state_t < w.pd_props[f].t): _limpa(w, f)
		if not w.pd_props.has(f):
			var tm := tema(f.char_id)
			var no := Node3D.new(); w.add_child(no); var p := {"kind": kind, "no": no, "t": -1.0, "s": [], "tm": tm}
			if botao(kind) == "volta":
				var s := Powers.sprite(String(tm.v), float(tm.vh)); s.visible = false; s.render_priority = 42; no.add_child(s); p.s.append(s)
			w.pd_props[f] = p
		_anima(w, f, w.pd_props[f])


static func _limpa(w, f: Fighter) -> void:
	if w.pd_props.has(f):
		if f.model and not (f.state == "captured"): f.model.visible = true
		w.pd_props[f].no.queue_free(); w.pd_props.erase(f)


static func _anima(w, f: Fighter, p: Dictionary) -> void:
	var t: float = f.state_t; var d: float = t - maxf(p.t, 0.0) if p.t >= 0.0 else t + 0.001
	p.t = t
	var lado := float(f.facing); var s: Array = p.s; var a: Dictionary = f.cur_atk; var su: float = a.startup; var tm: Dictionary = p.tm
	var m := MillyFX.mao(f)
	match botao(String(p.kind)):
		"meia":
			# a energia junta na mão e sai o poder
			if t < su and int(t / 0.06) != int((t - d) / 0.06): w._spark(m + Vector3(lado * 0.15, 0.1 * sin(t * 20.0), 0.4), cor(tm, int(t / 0.06)), 0.5 + t)
			if passou(t, d, 0.05): Sfx.play("special", 1.3, 0.5)
			if passou(t, d, su): som(tm, 0, 1.1, 1.0); Sfx.play("whoosh", 1.5, 0.7); w._power_burst(m + Vector3(lado * 0.4, 0.1, 0.4), cor(tm, 0), "ring", 1.2, f.facing)
		"volta":
			var u := clampf((t - su) / float(a.active), 0.0, 1.0)
			s[0].visible = t < su + float(a.active) + 0.06
			var vai := sin(u * PI)
			s[0].position = (m + Vector3(lado * 0.1, 0, 0.42)).lerp(Vector3(f.pos.x + lado * 2.25, f.pos.y + 1.0, 0.42), vai)
			s[0].flip_h = lado < 0
			s[0].rotation.z = -lado * (t * 22.0 if u < 0.5 else -t * 22.0); s[0].scale = Vector3.ONE * clampf(t / 0.12, 0.0, 1.0) * (1.0 + 0.2 * vai)
			if passou(t, d, su): som(tm, 0, 1.0, 1.0); Sfx.play("whoosh", 1.2, 0.8)
			if passou(t, d, su + float(a.active) * 0.5): Sfx.play("whoosh", 0.9, 0.8); w._power_burst(s[0].position, cor(tm, 1), "ring", 1.4, f.facing)
			if u > 0.0 and u < 1.0 and int(t / 0.05) != int((t - d) / 0.05): w._spark(s[0].position + Vector3(0, -0.2, 0), cor(tm, int(t / 0.05)), 0.7)
		"frente":
			if passou(t, d, su): Sfx.play("whoosh", 1.0, 1.0); som(tm, 1, 0.9, 0.7); w._power_burst(Vector3(f.pos.x - lado * 0.2, 0.9, 0.35), cor(tm, 0), "ring", 1.3, f.facing)
			if t >= su and t < su + float(a.active) and int(t / 0.05) != int((t - d) / 0.05):
				w._spark(Vector3(f.pos.x - lado * 0.4, 0.1 + 0.6 * randf(), 0.35), cor(tm, int(t / 0.05)), 0.9)
		"baixo":
			if passou(t, d, su * 0.7): Sfx.play("whoosh", 0.7, 0.8)
			if passou(t, d, su):
				som(tm, 2, 1.1, 1.0); Sfx.play("block", 0.5, 1.0); w.shake = maxf(w.shake, 0.38)
				var x0: float = f.pos.x; var olha: int = f.facing; var bx: Array = tm.bx
				w._power_burst(Vector3(x0 + lado * 0.6, 0.1, 0.3), cor(tm, 0), String(bx[0]), 1.3, olha)
				for k in 4: w.create_tween().tween_interval(0.05 * k + 0.001).finished.connect(func(): w._power_burst(Vector3(x0 + lado * (1.0 + 0.75 * k), 0.08, 0.2), cor(tm, k), "ring", 1.9, olha))
		"tras":
			var some := t > su * 0.6 and f.spin_angle <= 0.0
			f.model.visible = not some
			if passou(t, d, su * 0.6): _blink(w, f, tm); Sfx.play("whoosh", 1.6, 1.0)
			if f.spin_angle > 0.0 and not p.has("veio"): p["veio"] = true; _blink(w, f, tm); Sfx.play("whoosh", 0.8, 1.0); som(tm, 1, 1.0, 0.8)


static func _blink(w, f: Fighter, tm: Dictionary) -> void:
	var c := Vector3(f.pos.x, f.pos.y + 0.85, 0.35)
	w._power_burst(c, cor(tm, 0), String(tm.bx[0]), 1.5, f.facing); w._power_burst(c, cor(tm, 1), "ring", 1.5, f.facing); w._power_burst(c, cor(tm, 2), String(tm.bx[1]), 1.1, f.facing)


# ================================================================ poses (corpo de quem solta o golpe)
static func pose(g: Dictionary, f, kind: String, hs: float) -> void:
	var t: float = f.state_t; var a: Dictionary = f.cur_atk
	var su: float = a.startup; var fim: float = su + float(a.active)
	var sai := 1.0 - clampf((t - fim) / 0.2, 0.0, 1.0)
	g.guard = 0.0
	match botao(kind):
		"meia":
			if t < su:
				var k := t / su; g.fpunch = 0.25 * k; g.fpang = 35.0 * k; g.lean = -9.0 * k; g.hip = -10.0 * k; g.nod = 4.0
			else:
				var e := exp(-(t - su) * 5.0); g.fpunch = 0.5 + 0.5 * e; g.fpang = 4.0; g.lean = 15.0 * e; g.hip = 12.0 * e; g.hx = 0.07 * hs * e
		"volta":
			var u := clampf((t - su) / float(a.active), 0.0, 1.0)
			if t < su: g.fpunch = 0.35; g.fpang = 20.0; g.lean = -11.0 * t / su; g.hip = -14.0 * t / su
			else: g.fpunch = (0.5 + 0.5 * sin(u * PI)) * sai; g.fpang = 6.0; g.lean = (14.0 * cos(u * PI)) * sai; g.hip = 18.0 * cos(u * PI) * sai
		"frente":
			# investida de ombro: corpo para a frente, braço na frente
			var k := clampf(t / su, 0.0, 1.0) * sai
			g.lean = 20.0 * k; g.fpunch = 0.55 * k; g.fpang = -10.0; g.hy = -0.06 * hs * k; g.nod = -6.0 * k; g.hip = 6.0 * sin(t * 18.0) * k
		"baixo":
			if t < su: var u := clampf(t / (su * 0.7), 0.0, 1.0); g.fpunch = 0.85 * u; g.fpang = lerpf(80.0, 60.0, u); g.lean = -7.0 * u; g.nod = -8.0 * u; g.hy = 0.04 * hs * u
			else: g.fpunch = 0.8 * sai; g.fpang = -35.0; g.lean = 13.0 * sai; g.hy = -0.17 * hs * sai; g.nod = 6.0 * sai
		"tras":
			var s: float = f.spin_angle
			if s <= 0.0: g.hip = 14.0 * sin(t * 18.0); g.lean = -6.0; g.nod = -5.0
			else: var e := smoothstep(0.03, 0.14, s) * (1.0 - smoothstep(0.32, 0.5, s)); g.fpunch = e; g.fpang = 8.0; g.lean = 15.0 * e; g.hip = 16.0 * e; g.hx = 0.09 * hs * e


static func pose_super(g: Dictionary, cena: String, t: float, hs: float) -> void:
	g.guard = 0.0
	if cena == "pd_seq":
		if t < SQ_LUZ: var u := clampf(t / 0.25, 0.0, 1.0); g.fpunch = 0.9 * u; g.fpang = 70.0; g.lean = -6.0 * u; g.nod = -8.0 * u
		elif t < SQ_CHUVA:
			# solta um golpe em cada batida, alternando os braços
			var k := int((t - SQ_BATE) / SQ_PASSO); var u := fmod(maxf(t - SQ_BATE, 0.0), SQ_PASSO) / SQ_PASSO; var e := sin(u * PI)
			if k % 2 == 0: g.fpunch = 0.3 + 0.7 * e; g.bpunch = 0.2
			else: g.bpunch = 0.3 + 0.7 * e; g.fpunch = 0.2
			g.fpang = 5.0; g.lean = 10.0 * e; g.hip = (12.0 if k % 2 == 0 else -12.0) * e; g.nod = 4.0
		elif t < SQ_FIM - 0.35: var u := clampf((t - SQ_CHUVA) / 0.3, 0.0, 1.0); g.fpunch = 0.95 * u; g.fpang = 84.0; g.bpunch = 0.95 * u; g.lean = -8.0 * u; g.nod = -10.0 * u
		else: g.fpunch = 1.0; g.fpang = -20.0; g.lean = 16.0; g.hy = -0.12 * hs; g.hip = 12.0
		return
	if t < CA_PARA: var u := clampf(t / 0.3, 0.0, 1.0); g.fpunch = 0.9 * u; g.fpang = 80.0; g.bpunch = 0.6 * u; g.lean = -6.0 * u; g.nod = -9.0 * u + 3.0 * sin(t * 12.0)   # levanta o adversário com as mãos
	elif t < CA_CAI: g.fpunch = 0.95; g.fpang = 88.0; g.bpunch = 0.95; g.nod = -14.0; g.lean = -5.0                                                      # chama o gigante lá de cima
	elif t < CA_BUM: var u := (t - CA_CAI) / (CA_BUM - CA_CAI); g.fpunch = 1.0; g.fpang = lerpf(88.0, -25.0, u); g.lean = 15.0 * u; g.hy = -0.12 * hs * u
	else: g.fpunch = 0.4; g.fpang = 30.0; g.lean = -4.0; g.nod = 6.0; g.hip = 8.0 * sin(t * 6.0)


static func pose_preso(g: Dictionary, kind: String, t: float, hs: float) -> void:
	g.guard = 0.0
	if kind == "pd_seq":
		if t < SQ_BATE: g.nod = -8.0 + 10.0 * sin(t * 7.0); g.lean = -4.0
		else:   # leva o tranco de cada golpe
			var u := fmod(t - SQ_BATE, SQ_PASSO) / SQ_PASSO; var e := exp(-u * 5.0) if t < SQ_CHUVA else 0.5 + 0.5 * sin(t * 30.0)
			g.lean = -16.0 * e; g.nod = -14.0 * e; g.hx = -0.06 * hs * e; g.tuck = 0.25 * e
	elif t < CA_PARA: g.fhy = 0.3 * hs; g.bhy = 0.3 * hs; g.nod = -9.0 + 5.0 * sin(t * 15.0); g.hip = 11.0 * sin(t * 9.0); g.lean = 7.0 * sin(t * 6.0); g.tuck = 0.3 * clampf(t, 0.0, 1.0)
	elif t < CA_CAI: g.nod = -22.0; g.tuck = 0.25; g.fhy = 0.12 * hs     # olha para cima: vem coisa aí
	else: g.hy = -0.35 * hs; g.nod = 18.0; g.lean = 6.0


# ================================================================ supremos
static func monta(w, f: Fighter, c: Dictionary) -> void:
	var q: Fighter = f.cap_by
	var tm := tema(q.char_id if is_instance_valid(q) else "leo"); c["tm"] = tm
	c["lado"] = q.facing if is_instance_valid(q) else -f.facing
	c.spr.render_priority = 26; c.spr.visible = false
	if is_instance_valid(q) and q.model: q.model.show_fx("aura", false)
	if q == w.p1: w.stats.specials_hit += 1
	var nome := String(tm.ults[0 if c.kind == "pd_seq" else 1])
	w._popup(nome.to_upper() + "!", cor(tm, 0))
	c["fundo"] = MillyFX._quad(c, Vector2(40, 18), Color(cor(tm, 0).darkened(0.85), 0.0), -60); c.fundo.position = Vector3(0, 5, -0.95)
	var fx := []
	for k in 5:   # fachos de luz nas cores do lutador
		var b := MillyFX._quad(c, Vector2(0.55, 7.0), Color(cor(tm, k), 0.0), -50); fx.append(b)
	c["fachos"] = fx
	if c.kind == "pd_seq":
		var vs := []
		for k in 10:
			var s := Powers.sprite(String(tm.v), float(tm.vh)); s.visible = false; s.render_priority = 40; c.node.add_child(s); vs.append(s)
		c["objs"] = vs
	else:
		var g := Powers.sprite(String(tm.g), float(tm.gh)); g.visible = false; g.render_priority = 40; c.node.add_child(g); c["gigante"] = g


static func update(w, f: Fighter, c: Dictionary, dt: float) -> void:
	var q: Fighter = f.cap_by
	if not is_instance_valid(q) or q.model == null: return
	var t: float = c.t; var dur := SQ_FIM if c.kind == "pd_seq" else CA_FIM; var lado := float(c.lado); var kx: float = q.pos.x - f.pos.x
	var ent := clampf(t / 0.35, 0.0, 1.0) * clampf((dur - t) / 0.2, 0.0, 1.0)
	c.fundo.material_override.albedo_color.a = (0.65 if c.kind == "pd_seq" or t < CA_PARA or t > CA_CAI else 0.85) * ent
	if c.kind == "pd_seq": _sequencia(w, f, q, c, dt, kx, lado, ent)
	else: _gigante(w, f, q, c, dt, kx, lado, ent)


static func _luzes(c: Dictionary, t: float, cx: float, forca: float) -> void:
	for k in 5:
		var b: MeshInstance3D = c.fachos[k]; var an := (k - 2) * 0.42 + 0.3 * sin(t * 2.3 + k * 1.3)
		b.rotation.z = an; b.position = Vector3(cx + sin(an) * 3.4, 3.6 - cos(an) * 3.4 + 0.2, -0.8); b.material_override.albedo_color.a = forca * (0.55 + 0.45 * sin(t * 9.0 + k * 2.0))


## SEQUÊNCIA: o objeto do lutador vai e bate no adversário a cada batida; no fim chove em cima dele
static func _sequencia(w, f: Fighter, q: Fighter, c: Dictionary, dt: float, kx: float, lado: float, ent: float) -> void:
	var t: float = c.t; var tm: Dictionary = c.tm; var objs: Array = c.objs
	_luzes(c, t, kx * 0.5, 0.25 * ent * clampf((t - SQ_LUZ) / 0.3, 0.0, 1.0))
	var de := Vector3(kx + lado * 0.45, 1.15, 0.45); var alvo := Vector3(0, 1.0, 0.45)
	for i in 4: (objs[i] as Sprite3D).visible = false
	for k in SQ_N:
		var t0 := SQ_BATE + SQ_PASSO * k; var s: Sprite3D = objs[k % 4]
		if t >= t0 - SQ_PASSO * 0.7 and t < t0 + 0.05:
			var u := clampf((t - (t0 - SQ_PASSO * 0.7)) / (SQ_PASSO * 0.7), 0.0, 1.0)
			s.visible = true; s.position = de.lerp(alvo + Vector3(0, [0.0, 0.3, -0.25, 0.15][k % 4], 0), u) + Vector3(0, sin(u * PI) * 0.5, 0)
			s.rotation.z = -lado * u * 9.0; s.flip_h = lado < 0; s.scale = Vector3.ONE * (0.6 + 0.4 * u)
		if passou(t, dt, t0):
			var p := Vector3(f.pos.x, 1.0 + [0.0, 0.3, -0.25, 0.15][k % 4], 0.45); var cr := cor(tm, k)
			w._power_burst(p, cr, String(tm.bx[k % 3]), 1.4 + 0.08 * k, int(lado)); w._power_burst(p, cr, "ring", 1.3, int(lado))
			f.model.set_flash(0.85, cr); w.shake = maxf(w.shake, 0.14 + 0.015 * k); som(tm, 1, 1.0 + 0.05 * k, 0.85); Sfx.play("punch", 0.9 + 0.05 * k, 0.6)
	w._dr_uma(c, "chuva", SQ_CHUVA, func(): w._popup(String(tm.fim), cor(tm, 2)); som(tm, 2, 1.2, 0.9); w.arena.excite(0.4))
	if t > SQ_CHUVA:
		# chuva de objetos em cima do adversário
		for k in range(4, 10):
			var s: Sprite3D = objs[k]; var t0 := SQ_CHUVA + 0.12 * (k - 4); var u := clampf((t - t0) / 0.45, 0.0, 1.0)
			s.visible = t >= t0 and u < 1.0; s.position = Vector3((k - 7) * 0.35, lerpf(4.5, 0.6, u * u), 0.5 + 0.02 * k); s.rotation.z = u * 6.0 * (1.0 if k % 2 == 0 else -1.0)
			if passou(t, dt, t0 + 0.45): w._power_burst(Vector3(f.pos.x + (k - 7) * 0.35, 0.5, 0.5), cor(tm, k), String(tm.bx[k % 3]), 1.2, int(lado)); Sfx.play("punch", 1.1, 0.5); w.shake = maxf(w.shake, 0.2)
		f.model.set_flash(0.3 + 0.3 * sin(t * 40.0), cor(tm, int(t * 12.0)))
	BarmanFX._parceira(w, q, c, dt, SQ_LUZ + 0.3, SQ_CHUVA)


## OBJETO GIGANTE: o adversário sobe no ar tremendo, tudo para e o gigante cai em cima dele
static func _gigante(w, f: Fighter, q: Fighter, c: Dictionary, dt: float, kx: float, lado: float, ent: float) -> void:
	var t: float = c.t; var tm: Dictionary = c.tm; var u := clampf((t - CA_SOBE) / (CA_PARA - CA_SOBE), 0.0, 1.0); var para := t >= CA_PARA and t < CA_CAI
	_luzes(c, t, 0.0 if t >= CA_CAI else kx * 0.4, (0.05 + 0.25 * u) * ent * (0.0 if para else 1.0))
	w._dr_uma(c, "sobe", CA_SOBE, func(): som(tm, 0, 0.8, 0.9); Sfx.play("special", 0.8, 0.7))
	if t < CA_PARA and int(t / 0.22) != int((t - dt) / 0.22):
		var cr := cor(tm, int(t / 0.22)); w._power_burst(Vector3(f.pos.x, f.pos.y + 0.9 + f.model.position.y, 0.4), cr, "ring", 1.0 + u, int(lado)); f.model.set_flash(0.5, cr); w.shake = maxf(w.shake, 0.04 + 0.08 * u)
	var alto := 1.05 * u * u
	if t < CA_CAI: f.model.position.y = alto + (0.05 * sin(t * 30.0) * u if not para else 0.02 * sin(t * 5.0))
	w._dr_uma(c, "para", CA_PARA, func(): w._popup(String(tm.ults[1]).to_upper() + "!", cor(tm, 2)); Sfx.play("whoosh", 0.5, 1.0))
	var g: Sprite3D = c.gigante; var gh := float(tm.gh)
	g.visible = t >= CA_CAI - 0.02
	if t >= CA_CAI:
		var v := pow(clampf((t - CA_CAI) / (CA_BUM - CA_CAI), 0.0, 1.0), 2.0)
		g.position = Vector3(0, lerpf(7.0, gh * 0.5 + 0.02, v), 0.45); g.modulate.a = ent
		f.model.position.y = lerpf(alto, 0.0, v); f.model.scale = Vector3(1.0 + 0.4 * v, 1.0 - 0.55 * v, 1.0)
		if t >= CA_BUM: var e := exp(-(t - CA_BUM) * 6.0); g.scale = Vector3(1.0 + 0.09 * e, 1.0 - 0.07 * e, 1.0)
	w._dr_uma(c, "bum", CA_BUM, func():
		w._screen_flash(0.45); w.shake = maxf(w.shake, 0.7); f.model.visible = false
		for k in 3: w._power_burst(Vector3(f.pos.x, 0.3 + 0.3 * k, 0.5), cor(tm, k), String(tm.bx[k]), 2.6 - 0.3 * k, int(lado))
		w._power_burst(Vector3(f.pos.x, 0.08, 0.2), cor(tm, 0), "ring", 4.4, int(lado)); w._power_burst(Vector3(f.pos.x, 0.25, 0.5), Color(0.8, 0.75, 0.7), "rock", 2.2, int(lado))
		som(tm, 2, 0.8, 1.2); Sfx.play("thunder", 0.8, 0.8); Sfx.play("crowd", 1.0, 0.8); w.arena.excite(0.5))
	BarmanFX._parceira(w, q, c, dt, CA_SOBE + 0.3, CA_PARA)


static func fim(w, f: Fighter, kind: String, mid: Vector3) -> void:
	var tm: Dictionary = w.caps[f].get("tm", tema("leo")) if w.caps.has(f) else tema("leo")
	w._popup(String(tm.fim), cor(tm, 0))
	for k in 3: w._power_burst(mid + Vector3(0, 0.15, 0), cor(tm, k), String(tm.bx[k]), 3.0 - 0.3 * k, f.facing)
	var olha: int = f.facing
	for k in 3: w.create_tween().tween_interval(0.08 * (k + 1)).finished.connect(func(): w._power_burst(mid + Vector3((k - 1) * 0.6, 0.35 * k, 0), cor(tm, k), "ring", 2.0, olha))
	w._power_burst(Vector3(mid.x, 0.06, 0.1), cor(tm, 1), "ring", 5.0, f.facing)
	w._screen_flash(0.5); w.shake = maxf(w.shake, 0.65); som(tm, 2, 1.25, 1.2); Sfx.play("thunder", 1.1, 0.8); Sfx.play("crowd", 1.0, 0.8)
	if not w.sim_mode: w.cam_punch = 0.45; w.slow = 0.35; w.slow_t = 0.4


## câmera de cada momento: [alvo, distância]
static func camera(kind: String, t: float, kx: float, ox: float) -> Array:
	var meio := (kx + ox) * 0.5
	if kind == "pd_seq": return [Vector3(meio, 1.5, 0), 5.0 if t < SQ_CHUVA else 4.6]
	if t < CA_PARA: return [Vector3(lerpf(kx, ox, 0.5), 1.5, 0), 5.0 - 0.25 * t]
	if t < CA_CAI: return [Vector3(lerpf(kx, ox, 0.7), 1.6, 0), 3.9]
	return [Vector3(lerpf(kx, ox, 0.6), 1.8, 0), 5.6]
