class_name SankaFX
extends RefCounted
## SANKA BRUNELLI: poderes e supremos de música (pedido do Sanka, 27/12/2026). `w` é a luta (fight.gd).
##   especiais: Cordas Cortantes, Batida em Loop, Solo de Joelhos, Fora do Ritmo, Rebobina
##   supremos: Gravando! (captura "grava") e Banda de Um Homem Só (captura "banda")
## O dano total é o mesmo de todos (Fighter.DANO_PODER e DANO_SUPER). Aqui ficam o golpe, a pose, o desenho e o som.

const OURO := Color(1.0, 0.82, 0.28)
const VERDE := Color(0.4, 0.95, 0.45)
const VERM := Color(1.0, 0.36, 0.3)
const ROXO := Color(0.8, 0.45, 1.0)
const CORES := [OURO, VERDE, VERM]

# ---- GRAVANDO! (segundos)
const GR_POE := 0.55       # o adversário solta o primeiro poder
const GR_PASSO := 0.42     # um poder a cada 0,42 s, três vezes
const GR_VOLTA := 1.95     # rebobina a fita
const GR_TOCA := 2.8       # devolve: cinco tiros do próprio poder, no ritmo
const GR_TIRO := 0.32
const GR_GIGANTE := 4.5    # o último cresce em cima dele
const GR_LANCA := 5.05
const GR_FIM := 5.4

# ---- BANDA DE UM HOMEM SÓ
const BA_BEAT := 0.33
const BA_1 := 0.35         # grava a batida (atabaque)
const BA_2 := 1.65         # grava o violão
const BA_3 := 2.95         # grava o grito
const BA_REFRAO := 4.1     # refrão: tudo junto, com o canto dele
const BA_FIM := 6.95


static func passou(t: float, dt: float, t0: float) -> bool:
	return t >= t0 and t - dt < t0


## boca do violão (de onde sai o som)
static func violao(q: Fighter) -> Vector3:
	var a := q.model.sprite_point("violao")
	if a == Vector3.INF: return Vector3(q.pos.x + q.facing * 0.5, q.pos.y + 1.25, 0.0)
	return Vector3(lerpf(q.pos.x, a.x, 0.45), lerpf(q.pos.y + 1.0, a.y, 0.5), 0.0)


# ================================================================ golpes (só no celular que calcula a luta)
static func golpe(f: Fighter, a: Dictionary, kind: String, t: float, dt: float) -> void:
	var act_s: float = a.startup
	var act_e: float = act_s + float(a.active)
	var fim: float = act_e + float(a.recovery)
	match kind:
		"sk_cordas":
			if f.hits_done < 3 and t >= act_s + 0.13 * f.hits_done:
				var k := f.hits_done
				_lanca(f, a, {"pshape": "img:sk_corda", "pmotion": "corda", "pcolor": CORES[k], "pspeed": 9.0, "py": [1.4, 1.1, 1.25][k], "psize": 1.0 + 0.1 * k, "knockdown": k == 2})
		"sk_loop":
			if f.hits_done == 0 and t >= act_s:
				_lanca(f, a, {"pshape": "img:sk_loop", "pmotion": "loop", "pcolor": VERDE, "pspeed": 0.0})
		"sk_fora":
			if f.hits_done == 0 and t >= act_s:
				_lanca(f, a, {"pshape": "img:sk_onda", "pmotion": "torta", "pcolor": ROXO, "pspeed": 6.0, "py": 1.2, "gelado": true})
		"sk_joelhos":
			if t >= act_s and t <= act_e and f.hits_done == 0:
				f.vel.x = f.facing * float(a.speed) * f.speed_mul * (1.0 - 0.45 * (t - act_s) / float(a.active))
				if f._try_hit(a) != "miss": f.multi_t = t
			else:
				f.vel.x = move_toward(f.vel.x, 0, 24 * dt)
		"sk_rebobina":
			# 1) a fita pega de longe e puxa; 2) violada quando ele chega perto. spin_angle = tempo desde a pegada (vai na rede)
			if f.hits_done == 0:
				if t >= act_s and t <= act_e:
					var p := a.duplicate(); p.dmg = float(a.dmg) * 0.35
					var r := f._try_hit(p)
					if r == "hit" and f.opponent.state == "hitstun": f.multi_t = t
					elif r != "miss": f.hits_done = 9   # defendeu ou aguentou: não puxa
			elif f.hits_done < 9:
				f.spin_angle = maxf(t - f.multi_t, 0.001)
				var o := f.opponent
				if f.spin_angle < 0.36 and o.state == "hitstun":
					o.pos.x = move_toward(o.pos.x, f.pos.x + f.facing * 1.25, 11.0 * dt); o.vel.x = 0.0
				elif f.hits_done == 1 and f.spin_angle < 0.52:
					var v := a.duplicate(); v.dmg = float(a.dmg) * 0.65; v.reach = 1.75; v.push = 3.0; v["knockdown"] = true
					f._try_hit(v)
				fim = f.multi_t + 0.78
	if t >= fim:
		f.spin_angle = 0.0
		f.set_state("idle")


static func _lanca(f: Fighter, a: Dictionary, muda: Dictionary) -> void:
	var pa := a.duplicate(); pa["projectile"] = true; pa.merge(muda, true)
	f.hits_done += 1
	f.emit_signal("spawn_projectile", f, pa)


# ================================================================ projéteis
const LOOP_PULSOS := [0.28, 0.64, 1.0]


static func loop_nasce(w, pr: Dictionary, f: Fighter) -> void:
	var o: Fighter = w.p2 if f == w.p1 else w.p1
	pr.x = clampf(f.pos.x + f.facing * clampf((o.pos.x - f.pos.x) * f.facing, 1.0, 2.2), -Fighter.ARENA_HALF, Fighter.ARENA_HALF)
	pr.life = 1.3; pr.r = 0.2
	(pr.node.get_child(0) as Sprite3D).no_depth_test = true; (pr.node.get_child(0) as Sprite3D).render_priority = -20   # deitado: o chão não corta o selo
	Sfx.play("sk_rec", 1.0, 0.7); Sfx.play("sk_tambor", 1.2, 0.8)


## a batida acerta quem estiver em cima do selo na hora do pulso (pulando, passa por cima)
static func loop_acerta(pr: Dictionary, dt: float, o: Fighter) -> bool:
	for k in LOOP_PULSOS.size():
		if passou(pr.t, dt, LOOP_PULSOS[k]):
			pr.atk = pr.atk.duplicate(); pr.atk["knockdown"] = k == LOOP_PULSOS.size() - 1
			return absf(o.pos.x - pr.x) < 1.15 and o.pos.y < 0.7 and absf(o.dodge_z) < 0.4
	return false


static func projetil(w, pr: Dictionary, dt: float) -> void:
	var no: Node3D = pr.node; var t: float = pr.t
	match String(pr.motion):
		"corda":
			no.scale = Vector3(0.9 + 0.12 * sin(t * 70.0), clampf(t / 0.08, 0.3, 1.0) * (1.0 + 0.06 * sin(t * 53.0)), 1.0)
			if int(t * 14.0) != int((t - dt) * 14.0): w._spark(no.position - Vector3(pr.dir * 0.25, randf_range(-0.3, 0.3), 0), pr.col, 0.6)
		"torta":
			var c := clampf(t / 0.25, 0.45, 1.0)
			no.scale = Vector3(c * (1.0 + 0.1 * sin(t * 17.0)), c * (1.0 + 0.16 * cos(t * 23.0)), 1.0); no.rotation.z = 0.22 * sin(t * 13.0)
		"loop":
			# deitado no chão (quase): gira e estoura a cada batida
			var kick := 0.0
			for p in LOOP_PULSOS: if t >= p: kick = exp(-(t - p) * 9.0)
			no.position = Vector3(pr.x, 0.12, 0.35)
			no.rotation.x = -1.3; no.rotation.y = 0.0
			(no.get_child(0) as Node3D).rotation.z = -t * 5.0
			no.scale = Vector3.ONE * (1.9 * clampf(t / 0.15, 0.0, 1.0) * clampf(pr.life / 0.15, 0.0, 1.0) * (1.0 + 0.3 * kick))
			for k in LOOP_PULSOS.size():
				if passou(t, dt, LOOP_PULSOS[k]):
					var pt := Vector3(pr.x, 0.15, 0.3)
					w._power_burst(pt, CORES[k], "ring", 2.6 + 0.3 * k, int(pr.dir)); w._power_burst(pt + Vector3(0, 0.5, 0), CORES[k], "note", 1.3, int(pr.dir))
					Sfx.play("sk_tambor", 0.85 + 0.12 * k, 1.2); w.shake = maxf(w.shake, 0.12)


# ================================================================ desenho dos especiais
static func especiais(w, _dt: float) -> void:
	for f in [w.p1, w.p2]:
		if not is_instance_valid(f): continue
		# quem levou a onda Fora do Ritmo fica com notas tortas em volta
		if f.opponent and f.opponent.char_id == "sanka" and f.gelado_t > 0.0:
			if f.gelado_t > float(f.get_meta("sk_lento", 0.0)) + 0.3: w._popup("FORA DO RITMO!", ROXO); Sfx.play("sk_torto", 0.8, 0.9)
			if randf() < 0.05: w._power_burst(Vector3(f.pos.x + randf_range(-0.4, 0.4), f.pos.y + 1.9, 0.3), ROXO, "note", 0.6, f.facing)
		f.set_meta("sk_lento", f.gelado_t)
		var kind := String(f.cur_atk.get("kind", "")) if f.state == "special" else ""
		if not kind.begins_with("sk_"):
			_limpa(w, f); continue
		if w.sk_props.has(f) and (w.sk_props[f].kind != kind or f.state_t < w.sk_props[f].t): _limpa(w, f)
		if not w.sk_props.has(f): _monta_esp(w, f, kind)
		_anima_esp(w, f, w.sk_props[f])


static func _limpa(w, f: Fighter) -> void:
	if w.sk_props.has(f):
		w.sk_props[f].no.queue_free(); w.sk_props.erase(f)


static func _monta_esp(w, f: Fighter, kind: String) -> void:
	var no := Node3D.new(); w.add_child(no)
	var p := {"kind": kind, "no": no, "t": -1.0, "s": []}
	for d in {"sk_loop": [["sk_pedal", 0.36]], "sk_fora": [["sk_onda", 0.9]], "sk_rebobina": [["sk_rolo", 0.72], ["sk_fita", 0.16]]}.get(kind, []):
		var s := Powers.sprite(String(d[0]), float(d[1])); s.visible = false; s.render_priority = 42; no.add_child(s); p.s.append(s)
	w.sk_props[f] = p


static func _anima_esp(w, f: Fighter, p: Dictionary) -> void:
	var t: float = f.state_t; var d: float = t - maxf(p.t, 0.0) if p.t >= 0.0 else t + 0.001
	p.t = t
	var lado := float(f.facing); var s: Array = p.s; var a: Dictionary = f.cur_atk; var su: float = a.startup
	var m := violao(f)
	match String(p.kind):
		"sk_cordas":
			for k in 3:
				if passou(t, d, su + 0.13 * k):
					Sfx.play("sk_corda", 0.9 + 0.15 * k, 1.1); w._power_burst(m + Vector3(lado * 0.3, 0, 0.4), CORES[k], "note", 0.9, f.facing); w._spark(m + Vector3(lado * 0.4, 0, 0.4), CORES[k], 1.0)
			if passou(t, d, 0.04): Sfx.play("whoosh", 1.5, 0.5)
		"sk_loop":
			s[0].visible = t < su + 0.24
			s[0].position = Vector3(f.pos.x + lado * 0.62, 0.17, 0.5); s[0].scale = Vector3.ONE * clampf(t / 0.1, 0.0, 1.0)
			if passou(t, d, su): w._spark(s[0].position, VERM, 1.0); w.shake = maxf(w.shake, 0.06)
		"sk_joelhos":
			if passou(t, d, su): Sfx.play("kv_desliza", 0.9, 1.0); Sfx.play("sk_acorde", 1.5, 1.1)
			if t >= su and t < su + float(a.active) and int(t / 0.06) != int((t - d) / 0.06):
				w._spark(Vector3(f.pos.x - lado * 0.35, 0.08, 0.35), Color(1.0, 0.75, 0.35), 0.8)
				w._power_burst(m + Vector3(-lado * 0.3, 0.25, 0.3), CORES[int(t / 0.06) % 3], "note", 0.7, f.facing)
		"sk_fora":
			s[0].visible = t < su
			var u := clampf(t / su, 0.0, 1.0)
			s[0].position = m + Vector3(lado * 0.2, 0.05, 0.4); s[0].scale = Vector3(0.2 + 0.5 * u + 0.08 * sin(t * 40.0), 0.2 + 0.5 * u, 1.0); s[0].rotation.z = 0.5 * sin(t * 21.0); s[0].modulate.a = u
			if passou(t, d, 0.05): Sfx.play("sk_torto", 1.3, 0.7)
			if passou(t, d, su): Sfx.play("sk_torto", 1.0, 1.1); Sfx.play("whoosh", 0.7, 0.8)
		"sk_rebobina":
			var puxa: bool = f.spin_angle > 0.0
			var fora := t < su + 0.12 or (puxa and f.spin_angle < 0.42)
			s[0].visible = t < su + float(a.active) + 0.3
			s[0].position = m + Vector3(0, 0.02, 0.42); s[0].scale = Vector3.ONE * clampf(t / 0.1, 0.0, 1.0)
			s[0].rotation.z = (-lado * t * 9.0) if not puxa else lado * f.spin_angle * 34.0
			# a fita corre até o adversário e volta enrolando
			s[1].visible = t >= su * 0.55 and fora
			var o := f.opponent
			var alvo := Vector3(o.pos.x - lado * 0.1, o.pos.y + 1.15, 0.4) if puxa else Vector3(f.pos.x + lado * minf(4.4, maxf((o.pos.x - f.pos.x) * lado, 1.5)), 1.15, 0.4)
			var ini := m + Vector3(lado * 0.1, 0, 0.4)
			alvo = ini.lerp(alvo, clampf((t - su * 0.55) / (su * 0.45), 0.0, 1.0))
			var comp := maxf(ini.distance_to(alvo), 0.05)
			s[1].position = (ini + alvo) * 0.5; s[1].rotation.z = atan2(alvo.y - ini.y, alvo.x - ini.x)
			s[1].scale = Vector3(comp / maxf(s[1].texture.get_width() * s[1].pixel_size, 0.01), 1.0 + 0.2 * sin(t * 60.0), 1.0)
			if passou(t, d, su * 0.55): Sfx.play("whoosh", 1.4, 0.8)
			if puxa and f.spin_angle - d < 0.012: Sfx.play("sk_rebobina", 1.7, 1.0); w._popup("REBOBINA!", OURO)
			if puxa and passou(f.spin_angle, d, 0.36): Sfx.play("sk_acorde", 1.2, 1.2); w._power_burst(m + Vector3(lado * 0.6, 0.1, 0.4), OURO, "note", 1.5, f.facing)


# ================================================================ poses (os braços ficam no violão: FighterModel._violao_golpe)
static func pose(g: Dictionary, f, kind: String, hs: float) -> void:
	var t: float = f.state_t; var a: Dictionary = f.cur_atk
	var su: float = a.startup; var fim: float = su + float(a.active)
	var sai := 1.0 - clampf((t - fim) / 0.22, 0.0, 1.0)
	g.guard = 0.0
	match kind:
		"sk_cordas":
			if t < su:
				var u := clampf(t / su, 0.0, 1.0); g.lean = -11.0 * u; g.hip = -10.0 * u; g.hx = -0.05 * hs * u; g.nod = 5.0 * u
			else:
				var n := exp(-fmod(t - su, 0.13) * 14.0) if t < su + 0.39 else 0.0
				g.lean = (6.0 + 8.0 * n) * sai; g.hip = 10.0 * n; g.hx = (0.05 + 0.06 * n) * hs * sai; g.hy = -0.05 * hs * sai; g.nod = -5.0 * sai
		"sk_loop":
			# levanta o pé e pisa no pedal
			var sobe := sin(clampf(t / su, 0.0, 1.0) * PI)
			g.kick = 0.55 * sobe; g.kang = 48.0; g.lean = -5.0 * sobe
			var piso := exp(-maxf(t - su, 0.0) * 8.0) if t >= su else 0.0
			g.hy = -0.09 * hs * piso; g.nod = 12.0 * piso; g.lean += 7.0 * piso
		"sk_joelhos":
			var k := clampf(t / su, 0.0, 1.0) * sai
			g.hy = -0.5 * hs * k; g.tuck = 0.5 * k; g.lean = -26.0 * k; g.nod = -10.0 * k + 4.0 * sin(t * 30.0) * k; g.chest = -6.0 * k
		"sk_fora":
			var o := sin(t * 21.0)
			if t < su: g.lean = -6.0 + 5.0 * o; g.hip = 12.0 * o; g.chest = -10.0 * o; g.nod = 6.0 * o
			else: g.lean = 13.0 * sai; g.hip = 9.0 * sai; g.hx = 0.09 * hs * sai; g.hy = -0.06 * hs * sai; g.nod = -6.0 * sai
		"sk_rebobina":
			var s: float = f.spin_angle
			if s <= 0.0:
				var u := clampf(t / su, 0.0, 1.0); g.lean = lerpf(-8.0, 9.0, u * u) * sai; g.hx = 0.08 * hs * u * sai; g.nod = -4.0 * u * sai
			elif s < 0.34:   # puxa com o corpo todo
				var u := clampf(s / 0.12, 0.0, 1.0); g.lean = -17.0 * u; g.hx = -0.1 * hs * u; g.hy = -0.1 * hs * u; g.nod = 8.0 * u; g.hip = -10.0 * u
			else:            # violada
				var e := smoothstep(0.34, 0.42, s) * (1.0 - smoothstep(0.55, 0.75, s)); g.lean = 25.0 * e; g.hx = 0.3 * hs * e; g.hy = -0.05 * hs * e; g.nod = -13.0 * e


static func pose_super(g: Dictionary, cena: String, t: float, hs: float) -> void:
	g.guard = 0.0
	var b := sin(t * TAU / 0.66)
	if cena == "gravando":
		if t < GR_POE:                          # pisa no pedal
			var sobe := sin(clampf(t / 0.4, 0.0, 1.0) * PI); g.kick = 0.55 * sobe; g.kang = 46.0; g.nod = 8.0 * sobe
		elif t < GR_VOLTA: g.nod = 4.0 + 3.0 * b; g.hip = 5.0 * b; g.lean = -2.0            # só escuta, no balanço
		elif t < GR_TOCA: g.lean = -9.0; g.nod = 8.0 * sin(t * 30.0) * 0.4; g.hy = -0.05 * hs
		elif t < GR_GIGANTE:
			var n := exp(-fmod(t - GR_TOCA, GR_TIRO) * 9.0); g.lean = 2.0 + 13.0 * n; g.hip = 11.0 * n; g.hx = 0.09 * hs * n; g.hy = -0.06 * hs * n; g.nod = -6.0 * n
		elif t < GR_LANCA:
			var u := clampf((t - GR_GIGANTE) / 0.35, 0.0, 1.0); g.lean = -20.0 * u; g.nod = -10.0 * u; g.hy = -0.1 * hs * u + 0.01 * hs * sin(t * 60.0)
		else:
			var u := clampf((t - GR_LANCA) / 0.1, 0.0, 1.0); g.lean = lerpf(-20.0, 19.0, u); g.hx = 0.14 * hs * u; g.hy = -0.08 * hs * u; g.nod = -8.0 * u
		return
	for t0: float in [BA_1, BA_2, BA_3]:               # pisa no pedal no começo de cada camada
		var u: float = (t - (float(t0) - 0.2)) / 0.34
		if u > 0.0 and u < 1.0: g.kick = 0.5 * sin(u * PI); g.kang = 45.0
	var kick := exp(-fmod(maxf(t - BA_1, 0.0), BA_BEAT) * 9.0)
	if t < BA_REFRAO:
		g.hip = 7.0 * b; g.chest = -5.0 * b; g.nod = 7.0 * kick; g.lean = -2.0 + 3.0 * b; g.hy = -0.035 * hs * kick
		if t > BA_3 + 0.3: var e := clampf((t - BA_3 - 0.3) / 0.15, 0.0, 1.0); g.lean = -13.0 * e; g.nod = -14.0 * e   # grito
	else:
		var fim := clampf((t - BA_FIM + 0.45) / 0.2, 0.0, 1.0)
		g.hip = 11.0 * b; g.chest = -8.0 * b; g.nod = -6.0 + 10.0 * kick; g.lean = lerpf(5.0 * b, -18.0, fim); g.hy = -0.07 * hs * kick * (1.0 - fim)


static func pose_preso(g: Dictionary, kind: String, t: float, hs: float) -> void:
	g.guard = 0.0
	if kind == "grava":
		if t < GR_POE + 3 * GR_PASSO:
			# solta o próprio poder sem querer, três vezes
			var u := fmod(maxf(t - GR_POE, 0.0), GR_PASSO) / GR_PASSO; var e := exp(-u * 4.0) if t >= GR_POE else 0.2
			g.fpunch = 0.35 + 0.65 * e; g.fpang = 8.0; g.lean = -4.0 + 13.0 * e; g.hip = 8.0 * e; g.hx = 0.05 * hs * e
		elif t < GR_TOCA + 0.26: g.lean = -6.0; g.nod = -8.0 + 3.0 * sin(t * 13.0); g.fhy = 0.08 * hs; g.bhy = 0.05 * hs   # "ué, cadê meu poder?"
		elif t < GR_GIGANTE: _tranco(g, fmod(t - GR_TOCA - 0.26, GR_TIRO) / GR_TIRO, hs)
		else: g.lean = -10.0; g.nod = -16.0; g.fhy = 0.3 * hs; g.bhy = 0.3 * hs; g.hx = 0.01 * hs * sin(t * 70.0)
		return
	if t < BA_REFRAO:
		var u := 1.0
		for x in _ba_acertos(): if t >= x: u = (t - x) / BA_BEAT
		_tranco(g, minf(u, 1.0), hs)
	else:   # refrão: não consegue parar de dançar enquanto apanha do som
		var s := sin(t * TAU / 0.66); g.hip = 15.0 * s; g.chest = -11.0 * s; g.lean = 7.0 * s; g.fhy = (0.16 + 0.14 * s) * hs; g.bhy = (0.16 - 0.14 * s) * hs; g.hy = -0.06 * hs * absf(s); g.nod = -8.0 * s


static func _tranco(g: Dictionary, u: float, hs: float) -> void:
	var e := exp(-u * 3.6); g.lean = -4.0 - 17.0 * e; g.nod = -15.0 * e; g.hx = -0.07 * hs * e; g.fhy = 0.14 * hs * e; g.hy = -0.03 * hs * e


static func _ba_acertos() -> Array:
	return [BA_1 + 0.45, BA_1 + 0.78, BA_1 + 1.11, BA_2 + 0.5, BA_2 + 0.83, BA_2 + 1.16, BA_3 + 0.75]


# ================================================================ supremos
static func monta(w, f: Fighter, c: Dictionary) -> void:
	var q: Fighter = f.cap_by
	c["lado"] = q.facing if is_instance_valid(q) else -f.facing
	c.spr.render_priority = 44; c.spr.visible = c.kind == "grava"
	if is_instance_valid(q) and q.model: q.model.show_fx("aura", false)
	if q == w.p1: w.stats.specials_hit += 1
	# palco: o fundo escurece atrás dos dois
	var fu := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(40, 18); fu.mesh = qm
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(0.05, 0.02, 0.12, 0.0); mt.render_priority = -60; fu.material_override = mt; fu.position = Vector3(0, 5, -0.95); c.node.add_child(fu)
	c["fundo"] = mt
	c["pedal"] = _obj(c, "sk_pedal", 0.42)
	Sfx.play("sk_rec", 1.0, 1.0)
	if c.kind == "grava":
		c["rolos"] = [_obj(c, "sk_rolo", 0.85), _obj(c, "sk_rolo", 0.85)]; c["fita"] = _obj(c, "sk_fita", 0.12)
		var pw := Powers.get_for(f.char_id); c["pcor"] = pw.color
		c["pfx"] = String(f.kit.get("ult", {}).get("fx", "star"))
		var ps := []
		for k in 9:   # 3 gravados, 5 devolvidos e o gigante: sempre o poder do próprio adversário
			var n := Powers.build(String(pw.shape), pw.color, -int(c.lado) if k < 3 else int(c.lado)); n.visible = false; c.node.add_child(n); ps.append(n)
		c["ps"] = ps
	else:
		c["camadas"] = [_obj(c, "sk_atabaque", 1.15), _obj(c, "sk_violao", 1.35), _obj(c, "sk_microfone", 1.5)]
		c["selos"] = [_obj(c, "sk_loop", 0.5), _obj(c, "sk_loop", 0.5), _obj(c, "sk_loop", 0.5)]
		var cs := []
		for k in 3: cs.append(_obj(c, "sk_corda", 1.0))
		c["cordas"] = cs; c["onda"] = _obj(c, "sk_onda", 1.5)
		var bs := []
		for k in 16:
			var b := MeshInstance3D.new(); var bm := QuadMesh.new(); bm.size = Vector2(0.3, 1.0); b.mesh = bm
			var m2 := mt.duplicate(); m2.albedo_color = Color.from_hsv(0.12 + 0.33 * k / 15.0, 0.75, 1.0, 0.0); m2.render_priority = -55; b.material_override = m2
			c.node.add_child(b); bs.append(b)
		c["barras"] = bs


static func _obj(c: Dictionary, nome: String, h: float) -> Sprite3D:
	var s := Powers.sprite(nome, h); s.visible = false; s.render_priority = 42; c.node.add_child(s); return s


static func update(w, f: Fighter, c: Dictionary, dt: float) -> void:
	var q: Fighter = f.cap_by
	if not is_instance_valid(q) or q.model == null: return
	var dur := GR_FIM if c.kind == "grava" else BA_FIM
	c.fundo.albedo_color.a = 0.62 * clampf(c.t / 0.35, 0.0, 1.0) * clampf((dur - c.t) / 0.2, 0.0, 1.0)
	var kx: float = q.pos.x - f.pos.x; var lado := float(c.lado)
	c.pedal.visible = true; c.pedal.position = Vector3(kx + lado * 0.72, 0.2, 0.5)
	if c.kind == "grava": _gravando(w, f, q, c, dt, kx, lado)
	else: _banda(w, f, q, c, dt, kx, lado)


## GRAVANDO!: o adversário solta o poder dele, o pedal grava, a fita rebobina e o violão devolve tudo
static func _gravando(w, f: Fighter, q: Fighter, c: Dictionary, dt: float, kx: float, lado: float) -> void:
	var t: float = c.t; var cor: Color = c.pcor
	var pedal: Vector3 = c.pedal.position; var boca := violao(q) - Vector3(f.pos.x, 0, -0.4)
	# placa REC piscando em cima do adversário; vira PLAY (some) quando devolve
	c.spr.visible = t < GR_VOLTA and fmod(t, 0.5) < 0.36
	c.spr.position = Vector3(0, f.model.sprite_h + 0.42, 0.4)
	# rolos de fita atrás do Sanka
	var ent := clampf((t - 0.25) / 0.25, 0.0, 1.0) * clampf((GR_GIGANTE - t) / 0.2, 0.0, 1.0)
	var vel := 5.0 if t < GR_VOLTA else (-30.0 if t < GR_TOCA else 9.0)
	c["giro"] = float(c.get("giro", 0.0)) + vel * dt
	for k in 2:
		var r: Sprite3D = c.rolos[k]
		r.visible = ent > 0.0; r.position = Vector3(kx - lado * (0.82 + 0.86 * k), 2.0, -0.4); r.rotation.z = -float(c.giro) * lado; r.scale = Vector3.ONE * maxf(ent * (0.85 + 0.15 * (k if t < GR_VOLTA else 1 - k)), 0.01); r.render_priority = 30
	c.fita.visible = ent > 0.0; c.fita.position = Vector3(kx - lado * 1.25, 2.4, -0.38); c.fita.scale = Vector3(0.85 * ent, 1.0, 1.0); c.fita.render_priority = 29
	for k in 3:   # grava
		var n: Node3D = c.ps[k]; var t0: float = GR_POE + GR_PASSO * k; var u: float = (t - t0) / 0.4
		n.visible = u >= 0.0 and u < 1.0
		if n.visible:
			n.position = Vector3(lado * -0.6, 1.25, 0.4).lerp(pedal + Vector3(0, 0.15, 0.1), u * u) + Vector3(0, 0.7 * sin(u * PI), 0)
			n.scale = Vector3.ONE * lerpf(1.15, 0.12, u * u); n.rotation.z += dt * 9.0 * lado
		if passou(t, dt, t0):
			w._power_burst(Vector3(f.pos.x - lado * 0.6, 1.25, 0.4), cor, String(c.pfx), 1.0, int(-lado)); Sfx.play("special", 1.2 + 0.1 * k, 0.7); f.model.set_flash(0.5, cor)
		if passou(t, dt, t0 + 0.4):
			w._power_burst(pedal + Vector3(f.pos.x, 0.1, 0.1), VERM, "ring", 1.0, int(lado)); Sfx.play("sk_rec", 1.0 + 0.12 * k, 0.8)
	w._dr_uma(c, "nome", GR_VOLTA - 0.12, func(): w._popup("GRAVOU: %s!" % ClanSuperPowerSystem.special_name(f.char_id, ClanSuperPowerSystem.remap_special(f.char_id, "projectile")).trim_suffix("!").to_upper(), cor.lightened(0.25)))
	w._dr_uma(c, "reb", GR_VOLTA, func(): Sfx.play("sk_rebobina", 1.0, 1.1))
	w._dr_uma(c, "play", GR_TOCA, func(): w._popup("AGORA TOCA PRA VOCÊ!", OURO); Sfx.play("sk_acorde", 1.0, 1.2))
	for k in 5:   # devolve no ritmo
		var n: Node3D = c.ps[3 + k]; var t0: float = GR_TOCA + GR_TIRO * k; var u: float = (t - t0) / 0.26
		n.visible = u >= 0.0 and u < 1.0
		if n.visible:
			n.position = boca.lerp(Vector3(-lado * 0.15, 1.0 + 0.22 * (k % 3), 0.45), u) + Vector3(0, 0.3 * sin(u * PI), 0); n.scale = Vector3.ONE * (0.8 + 0.13 * k); n.rotation.z -= dt * 12.0 * lado
		if passou(t, dt, t0):
			w._power_burst(boca + Vector3(f.pos.x, 0, 0), CORES[k % 3], "note", 1.2, int(lado))
			if k % 2 == 0: Sfx.play("sk_acorde", [1.0, 1.0, 1.122, 1.0, 1.26][k], 1.0)
			else: Sfx.play("sk_corda", 1.0 + 0.1 * k, 0.8)
		if passou(t, dt, t0 + 0.26):
			var pt := Vector3(f.pos.x, f.pos.y + 1.0 + 0.22 * (k % 3), 0.45)
			w._power_burst(pt, cor, String(c.pfx), 1.5 + 0.1 * k, int(lado)); w._power_burst(pt, CORES[k % 3], "note", 1.1, int(lado)); w._spark(pt, cor, 1.3)
			f.model.set_flash(0.85, cor); w.shake = maxf(w.shake, 0.16 + 0.02 * k); Sfx.play("punch", 0.9 + 0.06 * k, 0.9); Sfx.play("sk_tambor", 1.0 + 0.05 * k, 0.8)
	# o gigante
	var g: Node3D = c.ps[8]; g.visible = t >= GR_GIGANTE
	if g.visible:
		var u := clampf((t - GR_GIGANTE) / (GR_LANCA - GR_GIGANTE), 0.0, 1.0); var v := clampf((t - GR_LANCA) / (GR_FIM - GR_LANCA), 0.0, 1.0)
		g.scale = Vector3.ONE * (0.4 + 2.3 * u * u + 0.08 * sin(t * 40.0)); g.rotation.z -= dt * 7.0 * lado
		g.position = Vector3(kx + lado * 0.15, 2.75, 0.45).lerp(Vector3(0, 1.2, 0.5), v * v)
		if u < 1.0 and int(t / 0.09) != int((t - dt) / 0.09): w._power_burst(g.global_position + Vector3(randf_range(-0.7, 0.7), randf_range(-0.6, 0.6), 0.1), CORES[randi() % 3], "note", 0.8, int(lado))
	w._dr_uma(c, "gig", GR_GIGANTE, func(): w._popup("VOLUME MÁXIMO!", VERM); Sfx.play("special", 0.7, 1.0); Sfx.play("sk_rebobina", 1.35, 0.6))
	w._dr_uma(c, "lan", GR_LANCA, func(): Sfx.play("sk_acorde", 0.84, 1.3); Sfx.play("whoosh", 0.6, 1.1))
	BarmanFX._parceira(w, q, c, dt, GR_TOCA - 0.5, GR_GIGANTE)


## BANDA DE UM HOMEM SÓ: grava a batida, o violão e o grito; cada camada é um golpe e, no refrão, toca tudo junto
static func _banda(w, f: Fighter, q: Fighter, c: Dictionary, dt: float, kx: float, lado: float) -> void:
	var t: float = c.t
	var bt := maxf(t - BA_1, 0.0); var kick := exp(-fmod(bt, BA_BEAT) * 9.0); var nb := int(bt / BA_BEAT); var bateu := nb != int(maxf(bt - dt, 0.0) / BA_BEAT)
	var ref := clampf((t - BA_REFRAO) / 0.3, 0.0, 1.0)
	var onde := [Vector3(kx - lado * 1.0, 0.6, -0.3), Vector3(kx - lado * 1.05, 2.1, -0.4), Vector3(kx + lado * 1.05, 0.76, 0.3)]
	for k in 3:
		var t0: float = [BA_1, BA_2, BA_3][k]; var s: Sprite3D = c.camadas[k]; var se: Sprite3D = c.selos[k]
		s.visible = t >= t0; se.visible = t >= t0
		if s.visible:
			var u := clampf((t - t0) / 0.22, 0.0, 1.0); var pop := u * (1.0 + 0.35 * sin(u * PI))
			s.position = onde[k]; s.scale = Vector3(1.0 + 0.09 * kick, 1.0 - 0.07 * kick, 1.0) * maxf(pop, 0.01); s.render_priority = [28, 28, 43][k]
			if k == 1: s.rotation.z = lado * (0.95 + 0.12 * sin(t * 9.5)); s.position.y += 0.05 * sin(t * 4.0)
			se.position = onde[k] + Vector3([-0.62 * lado, -0.8 * lado, 0.0][k], [0.3, 0.1, 1.02][k], 0.05); se.rotation.z = -t * 4.0; se.scale = Vector3.ONE * maxf(pop * (0.8 + 0.25 * kick), 0.01)
		if passou(t, dt, t0):
			var p: Vector3 = onde[k] + Vector3(f.pos.x, 0, 0.2)
			w._popup(["GRAVA A BATIDA!", "GRAVA O VIOLÃO!", "GRAVA O GRITO!"][k], CORES[k]); Sfx.play("sk_rec", 1.0 + 0.12 * k, 1.0)
			w._power_burst(p, CORES[k], "ring", 1.8, int(lado)); w._power_burst(p, CORES[k], "star", 1.2, int(lado))
	# o que já foi gravado continua tocando
	if bateu:
		if t >= BA_1 + 0.3: Sfx.play("sk_tambor", [1.0, 1.3, 1.0, 1.5][nb % 4], 0.95 if t < BA_REFRAO else 0.7)
		if t >= BA_2 + 0.3 and nb % 2 == 0: Sfx.play("sk_acorde", [1.0, 0.891, 1.122, 1.0][int(nb / 2.0) % 4], 0.8 if t < BA_REFRAO else 0.45)
	var ac := _ba_acertos()
	for k in 3:   # cordas do violão voando
		var cd: Sprite3D = c.cordas[k]; var u: float = (t - float(ac[3 + k]) + 0.26) / 0.26
		cd.visible = u >= 0.0 and u < 1.0; cd.flip_h = lado < 0; cd.modulate = Color.WHITE
		if cd.visible: cd.position = Vector3(kx + lado * 0.7, 1.3, 0.45).lerp(Vector3(-lado * 0.2, 1.0 + 0.2 * k, 0.45), u)
		if passou(u * 0.26, dt, 0.0): Sfx.play("sk_corda", 1.0 + 0.12 * k, 0.9)
	var uo: float = (t - float(ac[6]) + 0.4) / 0.4; c.onda.visible = uo >= 0.0 and uo < 1.0   # o grito
	if c.onda.visible: c.onda.position = Vector3(kx + lado * 1.1, 1.5, 0.45).lerp(Vector3(0, 1.25, 0.45), uo); c.onda.scale = Vector3.ONE * lerpf(0.3, 1.1, uo)
	w._dr_uma(c, "grito", BA_3 + 0.3, func(): if not w.sim_mode: Sfx.voice(q.char_id, "golpe", 1.0, true))
	for k in ac.size():
		if passou(t, dt, ac[k]):
			var cam := mini(int(k / 3.0), 2); var pt := Vector3(f.pos.x, f.pos.y + 0.9 + 0.2 * (k % 3), 0.45)
			w._power_burst(pt, CORES[cam], ["ring", "note", "neon"][cam], 1.6 + 0.8 * float(cam == 2), int(lado)); w._power_burst(pt, CORES[cam], "note", 1.2, int(lado)); w._spark(pt, CORES[cam], 1.4)
			f.model.set_flash(0.85, CORES[cam]); w.shake = maxf(w.shake, 0.17); Sfx.play("punch", 0.85 + 0.05 * k, 0.9)
	# refrão
	w._dr_uma(c, "refrao", BA_REFRAO, func():
		w._popup("REFRÃO!", OURO); w._screen_flash(0.35); w.arena.excite(0.4); Sfx.play("crowd", 1.0, 0.7)
		if not w.sim_mode: Sfx.voice(q.char_id, "canto", 1.0, true))
	for k in 16:
		var b: MeshInstance3D = c.barras[k]
		var h := 0.25 + (1.3 + 1.5 * ref) * absf(sin(t * (5.0 + k % 5) + k * 1.7)) * (0.45 + 0.55 * kick)
		b.scale = Vector3(1.0, h, 1.0); b.position = Vector3(kx * 0.5 + (k - 7.5) * 0.42, h * 0.5, -0.85)
		b.material_override.albedo_color.a = (0.22 + 0.4 * ref) * clampf((t - BA_1) / 0.5, 0.0, 1.0) * clampf((BA_FIM - t) / 0.2, 0.0, 1.0)
	BarmanFX._parceira(w, q, c, dt, BA_REFRAO - 0.25, BA_REFRAO)   # o auxiliar escolhido entra no refrão
	if ref > 0.0 and bateu and t < BA_FIM - 0.1:
		var cr: Color = CORES[nb % 3]; var pt := Vector3(f.pos.x, f.pos.y + 1.1, 0.4)
		for s: Sprite3D in c.camadas: w._power_burst(s.global_position + Vector3(0, 0.3, 0.2), cr, "note", 0.9, int(lado))
		w._power_burst(pt, cr, "ring", 1.6 + 0.12 * (nb % 9), int(lado)); w._power_burst(pt, cr, "note", 1.4, int(lado)); w._power_burst(Vector3(f.pos.x + kx * 0.5, 0.06, 0.1), cr, "ring", 3.4, int(lado))
		f.model.set_flash(0.6, cr); w.shake = maxf(w.shake, 0.1 + 0.012 * (nb % 9))


static func fim(w, f: Fighter, kind: String, mid: Vector3) -> void:
	var gr := kind == "grava"; var cor: Color = Powers.get_for(f.char_id).color if gr else VERDE
	var fx := String(f.kit.get("ult", {}).get("fx", "star")) if gr else "note"
	w._popup("DEVOLVIDO!" if gr else "MAIS UM! MAIS UM!", OURO)
	for d in [[cor, fx, 3.2], [OURO, "note", 2.8], [VERDE, "note", 2.2], [cor, "ring", 4.2], [Color.WHITE, "star", 2.2]]: w._power_burst(mid + Vector3(0, 0.15, 0), d[0], String(d[1]), float(d[2]), f.facing)
	var olha: int = f.facing
	for k in 3:
		w.create_tween().tween_interval(0.08 * (k + 1)).finished.connect(func(): w._power_burst(mid + Vector3((k - 1) * 0.6, 0.35 * k, 0), CORES[k], "ring" if gr else "note", 2.2, olha))
	w._power_burst(Vector3(mid.x, 0.06, 0.1), cor, "ring", 5.0, f.facing)
	w._screen_flash(0.5); w.shake = maxf(w.shake, 0.65)
	Sfx.play("thunder", 1.0, 1.0); Sfx.play("sk_acorde", 0.75, 1.4); Sfx.play("sk_tambor", 0.7, 1.3); Sfx.play("crowd", 1.0, 0.8)
	if not w.sim_mode: w.cam_punch = 0.45; w.slow = 0.35; w.slow_t = 0.4


## câmera de cada momento: [alvo, distância]
static func camera(kind: String, t: float, kx: float, ox: float) -> Array:
	var meio := (kx + ox) * 0.5
	if kind == "grava":
		if t < GR_VOLTA - 0.1: return [Vector3(meio, 1.65, 0), 5.0]
		if t < GR_TOCA - 0.1: return [Vector3(lerpf(kx, ox, 0.08), 1.75, 0), 4.2]
		return [Vector3(meio, 1.7, 0), 5.0]
	if t < BA_REFRAO: return [Vector3(lerpf(kx, ox, 0.4), 1.65, 0), 5.1]
	return [Vector3(lerpf(kx, ox, 0.42), 1.7, 0), 5.2 - 0.12 * (t - BA_REFRAO)]
