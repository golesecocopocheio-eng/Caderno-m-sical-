class_name MillyFX
extends RefCounted
## MILLY DJ MILAGROS: poderes e supremos de DJ (lista aprovada pelo Sanka, 27/12/2026). `w` é a luta (fight.gd).
##   especiais: Agulha Certeira, Scratch Duplo, Patins de Vinil, Grave no Chão, Troca de Faixa
##   supremos: Pista de Dança (captura "pista") e Drop Final (captura "drop")
## O dano total é o mesmo de todos (Fighter.DANO_PODER e DANO_SUPER).

const ROSA := Color(1.0, 0.42, 0.92)
const AZUL := Color(0.42, 0.9, 1.0)
const OURO := Color(1.0, 0.85, 0.35)
const CORES := [ROSA, AZUL, OURO]
const BEAT := 0.3

# ---- PISTA DE DANÇA (segundos)
const PI_LUZ := 0.7        # o globo desce e a pista acende
const PI_BATE := 1.1       # os quadrados explodem embaixo do adversário, um por batida dupla
const PI_N := 8
const PI_PASSO := 0.36
const PI_TODOS := 4.2      # a pista inteira pisca, de fora para dentro
const PI_FIM := 5.4

# ---- DROP FINAL
const DR_SOBE := 0.35      # a música sobe e o adversário vai junto
const DR_CALA := 2.95      # silêncio
const DR_CAI := 3.85       # a batida (uma caixa de som gigante) cai em cima dele
const DR_BUM := 4.1
const DR_FIM := 5.2


static func passou(t: float, dt: float, t0: float) -> bool:
	return t >= t0 and t - dt < t0


static func mao(q: Fighter, k := "f") -> Vector3:
	var a := q.model.sprite_point("hand_" + k)
	return Vector3(q.pos.x + q.facing * 0.35, q.pos.y + 1.0, 0) if a == Vector3.INF else a


# ================================================================ golpes
static func golpe(f: Fighter, a: Dictionary, kind: String, t: float, dt: float) -> void:
	var act_s: float = a.startup
	var act_e: float = act_s + float(a.active)
	var fim: float = act_e + float(a.recovery)
	match kind:
		"ml_agulha":
			if f.hits_done == 0 and t >= act_s:
				SankaFX._lanca(f, a, {"pshape": "img:ml_agulha", "pmotion": "agulha", "pcolor": ROSA, "pspeed": 13.0, "py": 1.05})
		"ml_scratch":
			# o disco vai (1º acerto) e volta (2º acerto, derruba)
			if (f.hits_done == 0 and t >= act_s + 0.12 and t <= act_s + 0.32) or (f.hits_done < 2 and f.multi_t < act_s + 0.33 and t >= act_s + 0.4 and t <= act_e):
				if f.hits_done == 0 and t >= act_s + 0.4: f.hits_done = 1   # errou a ida: a volta ainda vale
				if f._try_hit(a) != "miss": f.multi_t = t
		"ml_patins":
			if t >= act_s and t <= act_e and f.hits_done == 0:
				f.vel.x = f.facing * float(a.speed) * f.speed_mul * (1.0 - 0.4 * (t - act_s) / float(a.active))
				if f._try_hit(a) != "miss": f.multi_t = t
			else:
				f.vel.x = move_toward(f.vel.x, 0, 24 * dt)
		"ml_grave":
			# o tremor corre pelo chão: quem está no ar escapa
			if t >= act_s and t <= act_e and f.hits_done == 0 and f.opponent.pos.y < 0.35: f._try_hit(a)
		"ml_faixa":
			if t >= act_s and f.spin_angle <= 0.0:
				f.spin_angle = 0.001   # já trocou de lado (vai na rede)
				var o := f.opponent; var lado := 1.0 if o.pos.x > f.pos.x else -1.0
				var x := o.pos.x + lado * 1.05
				if absf(x) > Fighter.ARENA_HALF: x = o.pos.x - lado * 1.05   # adversário no canto: aparece na frente dele
				f.pos.x = clampf(x, -Fighter.ARENA_HALF, Fighter.ARENA_HALF); f.facing = 1 if o.pos.x > f.pos.x else -1
			elif f.spin_angle > 0.0:
				f.spin_angle += dt
				if f.spin_angle >= 0.14 and t <= act_e and f.hits_done == 0: f._try_hit(a)
			if t > act_s * 0.6 and t < act_s: f.invuln = maxf(f.invuln, 0.05)   # some na batida
	if t >= fim:
		f.spin_angle = 0.0
		f.set_state("idle")


static func projetil(w, pr: Dictionary, dt: float) -> void:
	pr.node.scale = Vector3(1.0 + 0.05 * sin(pr.t * 60.0), clampf(pr.t / 0.06, 0.3, 1.0), 1.0); pr.node.rotation = Vector3.ZERO
	if int(pr.t * 18.0) != int((pr.t - dt) * 18.0): w._spark(pr.node.position - Vector3(pr.dir * 0.5, 0, 0), CORES[int(pr.t * 18.0) % 3], 0.6)


# ================================================================ desenho dos especiais
static func especiais(w, _dt: float) -> void:
	for f in [w.p1, w.p2]:
		if not is_instance_valid(f): continue
		var kind := String(f.cur_atk.get("kind", "")) if f.state == "special" else ""
		if not kind.begins_with("ml_"):
			_limpa(w, f); continue
		if w.ml_props.has(f) and (w.ml_props[f].kind != kind or f.state_t < w.ml_props[f].t): _limpa(w, f)
		if not w.ml_props.has(f):
			var no := Node3D.new(); w.add_child(no); var p := {"kind": kind, "no": no, "t": -1.0, "s": []}
			for d in {"ml_agulha": [["ml_agulha", 0.34], ["vinil", 0.7]], "ml_scratch": [["vinil", 1.0]], "ml_patins": [["vinil", 0.62], ["vinil", 0.62]], "ml_grave": [["ml_caixa", 1.15]]}.get(kind, []):
				var s := Powers.sprite(String(d[0]), float(d[1])); s.visible = false; s.render_priority = 42; no.add_child(s); p.s.append(s)
			w.ml_props[f] = p
		_anima(w, f, w.ml_props[f])


static func _limpa(w, f: Fighter) -> void:
	if w.ml_props.has(f):
		if f.model and not (f.state == "captured"): f.model.visible = true
		w.ml_props[f].no.queue_free(); w.ml_props.erase(f)


static func _anima(w, f: Fighter, p: Dictionary) -> void:
	var t: float = f.state_t; var d: float = t - maxf(p.t, 0.0) if p.t >= 0.0 else t + 0.001
	p.t = t
	var lado := float(f.facing); var s: Array = p.s; var a: Dictionary = f.cur_atk; var su: float = a.startup
	var m := mao(f)
	match String(p.kind):
		"ml_agulha":
			s[1].visible = t < su + 0.1; s[1].position = m + Vector3(lado * 0.1, 0.05, 0.38); s[1].rotation.z = -lado * t * 16.0; s[1].scale = Vector3.ONE * clampf(t / 0.12, 0.0, 1.0)
			s[0].visible = t < su; s[0].flip_h = lado < 0; s[0].position = m + Vector3(lado * (0.25 - 0.2 * t / su), 0.22, 0.42); s[0].rotation.z = lado * 0.25 * (1.0 - t / su)
			if passou(t, d, 0.08): Sfx.play("ml_scratch", 1.3, 0.7)
			if passou(t, d, su): Sfx.play("ml_agulha", 1.0, 1.1); Sfx.play("whoosh", 1.5, 0.8); w._spark(m + Vector3(lado * 0.4, 0.2, 0.4), ROSA, 1.2)
		"ml_scratch":
			var u := clampf((t - su) / float(a.active), 0.0, 1.0)
			s[0].visible = t < su + float(a.active) + 0.06
			var vai := sin(u * PI)
			s[0].position = (m + Vector3(lado * 0.1, 0, 0.42)).lerp(Vector3(f.pos.x + lado * 2.25, f.pos.y + 1.0, 0.42), vai)
			s[0].rotation.z = -lado * (t * 30.0 if u < 0.5 else -t * 30.0); s[0].scale = Vector3.ONE * clampf(t / 0.12, 0.0, 1.0) * (1.0 + 0.25 * vai)
			if passou(t, d, su): Sfx.play("ml_scratch", 1.0, 1.2)
			if passou(t, d, su + float(a.active) * 0.5): Sfx.play("ml_scratch", 1.35, 1.2); w._power_burst(s[0].position, AZUL, "ring", 1.4, f.facing)
			if u > 0.0 and u < 1.0 and int(t / 0.05) != int((t - d) / 0.05): w._spark(s[0].position + Vector3(0, -0.45, 0), CORES[int(t / 0.05) % 3], 0.7)
		"ml_patins":
			var on := t < su + float(a.active) + 0.14
			for k in 2:
				s[k].visible = on; s[k].no_depth_test = true; s[k].render_priority = -20
				s[k].position = Vector3(f.pos.x + (k * 0.5 - 0.25) + lado * 0.05, 0.07, 0.25); s[k].rotation = Vector3(-1.3, 0, 0); s[k].rotate_object_local(Vector3(0, 0, 1), -lado * t * 22.0)
			if passou(t, d, su): Sfx.play("kv_desliza", 1.1, 1.0); Sfx.play("ml_scratch", 0.9, 0.8)
			if t >= su and t < su + float(a.active) and int(t / 0.06) != int((t - d) / 0.06): w._spark(Vector3(f.pos.x - lado * 0.4, 0.08, 0.35), CORES[int(t / 0.06) % 3], 0.9)
		"ml_grave":
			var cai := pow(clampf(t / (su * 0.7), 0.0, 1.0), 2.0); var bum := exp(-maxf(t - su, 0.0) * 10.0) if t >= su else 0.0
			s[0].visible = true; s[0].position = Vector3(f.pos.x + lado * 0.72, 0.58 + 2.6 * (1.0 - cai), 0.3); s[0].scale = Vector3(1.0 + 0.2 * bum, 1.0 - 0.14 * bum, 1.0); s[0].modulate.a = 1.0 - clampf((t - su - 0.28) / 0.15, 0.0, 1.0)
			if passou(t, d, su * 0.7): Sfx.play("block", 0.5, 1.0); w._spark(Vector3(s[0].position.x, 0.08, 0.3), Color(0.8, 0.75, 0.7), 1.0)
			if passou(t, d, su):
				Sfx.play("ml_grave", 1.0, 1.4); w.shake = maxf(w.shake, 0.38)
				for k in 4: w.create_tween().tween_interval(0.05 * k + 0.001).finished.connect(func(): w._power_burst(Vector3(p.x0 + lado * (1.0 + 0.75 * k), 0.08, 0.2), CORES[k % 3], "ring", 1.9, int(lado)))
			if not p.has("x0"): p["x0"] = f.pos.x
		"ml_faixa":
			var some := t > su * 0.6 and f.spin_angle <= 0.0
			f.model.visible = not some
			if passou(t, d, su * 0.6): _blink(w, f); Sfx.play("ml_scratch", 1.6, 1.0)
			if f.spin_angle > 0.0 and not p.has("veio"): p["veio"] = true; _blink(w, f); Sfx.play("ml_scratch", 0.8, 1.0); Sfx.play("beat", 1.0, 1.0)


static func _blink(w, f: Fighter) -> void:
	var c := Vector3(f.pos.x, f.pos.y + 0.85, 0.35)
	w._power_burst(c, ROSA, "neon", 1.6, f.facing); w._power_burst(c, AZUL, "ring", 1.5, f.facing); w._power_burst(c, OURO, "note", 1.1, f.facing)


# ================================================================ poses
static func pose(g: Dictionary, f, kind: String, hs: float) -> void:
	var t: float = f.state_t; var a: Dictionary = f.cur_atk
	var su: float = a.startup; var fim: float = su + float(a.active)
	var sai := 1.0 - clampf((t - fim) / 0.2, 0.0, 1.0)
	g.guard = 0.0
	match kind:
		"ml_agulha":
			if t < su:
				var s := sin(t * 32.0); g.fpunch = 0.5 + 0.1 * s; g.fpang = 10.0; g.lean = -7.0 * t / su; g.hip = 8.0 * s; g.nod = 6.0
			else:
				var e := exp(-(t - su) * 5.0); g.fpunch = 0.5 + 0.5 * e; g.fpang = 4.0; g.lean = 15.0 * e; g.hip = 12.0 * e; g.hx = 0.07 * hs * e
		"ml_scratch":
			var u := clampf((t - su) / float(a.active), 0.0, 1.0)
			if t < su: g.fpunch = 0.35; g.fpang = 20.0; g.lean = -11.0 * t / su; g.hip = -14.0 * t / su
			else: g.fpunch = (0.5 + 0.5 * sin(u * PI)) * sai; g.fpang = 6.0; g.lean = (14.0 * cos(u * PI)) * sai; g.hip = 18.0 * cos(u * PI) * sai; g.nod = 6.0 * sin(t * 20.0) * sai
		"ml_patins":
			var k := clampf(t / su, 0.0, 1.0) * sai
			g.hy = -0.13 * hs * k; g.lean = 9.0 * k; g.fhy = 0.3 * hs * k; g.fhx = 0.2 * hs * k; g.bhy = 0.32 * hs * k; g.bhx = -0.3 * hs * k; g.hip = 9.0 * sin(t * 16.0) * k; g.nod = -6.0 * k
		"ml_grave":
			if t < su: var u := clampf(t / (su * 0.7), 0.0, 1.0); g.fpunch = 0.85 * u; g.fpang = lerpf(80.0, 60.0, u); g.lean = -7.0 * u; g.nod = -8.0 * u
			else: g.fpunch = 0.8 * sai; g.fpang = -35.0; g.lean = 13.0 * sai; g.hy = -0.17 * hs * sai; g.nod = 6.0 * sai
		"ml_faixa":
			var s: float = f.spin_angle
			if s <= 0.0: g.hip = 20.0 * sin(t * 18.0); g.fhy = 0.25 * hs; g.bhy = 0.2 * hs; g.lean = -4.0
			else: var e := smoothstep(0.03, 0.14, s) * (1.0 - smoothstep(0.32, 0.5, s)); g.fpunch = e; g.fpang = 8.0; g.lean = 15.0 * e; g.hip = 16.0 * e; g.hx = 0.09 * hs * e


static func _dj(g: Dictionary, t: float, hs: float, vel: float) -> void:
	# as duas mãos nos discos, corpo na batida
	var s := sin(t * (12.0 + 12.0 * vel)); var k := absf(sin(t * PI / BEAT))
	g.fpunch = 0.62 + 0.18 * s; g.fpang = -6.0; g.bpunch = 0.5 - 0.2 * s; g.lean = 7.0; g.hip = 13.0 * sin(t * PI / BEAT); g.nod = 5.0 + 9.0 * k; g.hy = -0.05 * hs * k


static func pose_super(g: Dictionary, cena: String, t: float, hs: float) -> void:
	g.guard = 0.0
	if cena == "pista":
		var s := sin(t * PI / BEAT)
		if t < PI_LUZ: var u := clampf(t / 0.25, 0.0, 1.0); g.fpunch = 0.95 * u; g.fpang = 82.0; g.nod = -10.0 * u; g.lean = -5.0 * u    # aponta para o globo
		elif t < PI_TODOS: g.hip = 20.0 * s; g.chest = -13.0 * s; g.lean = 5.0 * s; g.fhy = (0.26 + 0.2 * s) * hs; g.bhy = (0.26 - 0.2 * s) * hs; g.fhx = 0.12 * hs; g.bhx = -0.12 * hs; g.nod = 6.0 * s; g.hy = -0.05 * hs * absf(s)
		elif t < PI_FIM - 0.35: var u := clampf((t - PI_TODOS) / 0.4, 0.0, 1.0); g.fpunch = 0.9; g.fpang = 80.0; g.lean = -10.0 * u; g.nod = -9.0; g.hy = -0.03 * hs * absf(s)
		else: g.fpunch = 1.0; g.fpang = -20.0; g.lean = 16.0; g.hy = -0.12 * hs; g.hip = 12.0
		return
	if t < DR_CALA: _dj(g, t, hs, clampf((t - DR_SOBE) / (DR_CALA - DR_SOBE), 0.0, 1.0))
	elif t < DR_CAI: var u := clampf((t - DR_CALA) / 0.12, 0.0, 1.0); g.fpunch = 0.95 * u; g.fpang = 84.0; g.nod = -7.0 * u; g.lean = -4.0 * u     # dedo para cima: silêncio
	elif t < DR_BUM: var u := (t - DR_CAI) / (DR_BUM - DR_CAI); g.fpunch = 1.0; g.fpang = lerpf(84.0, -25.0, u); g.lean = 15.0 * u; g.hy = -0.12 * hs * u
	else: var s := sin(t * PI / BEAT); g.hip = 18.0 * s; g.fhy = 0.45 * hs; g.bhy = 0.45 * hs; g.fhx = 0.1 * hs; g.bhx = -0.1 * hs; g.nod = 9.0 * absf(s); g.hy = -0.06 * hs * absf(s)


static func pose_preso(g: Dictionary, kind: String, t: float, hs: float) -> void:
	g.guard = 0.0
	if kind == "pista":
		if t < PI_BATE: g.nod = -8.0 + 10.0 * sin(t * 7.0); g.lean = -4.0
		else:   # pula em cada quadrado que explode
			var u := fmod(t - PI_BATE, PI_PASSO) / PI_PASSO; var e := sin(u * PI) if t < PI_TODOS else 0.5 + 0.5 * sin(t * 30.0)
			g.tuck = 0.55 * e; g.fhy = 0.42 * hs * e; g.bhy = 0.42 * hs * e; g.fhx = 0.12 * hs; g.bhx = -0.12 * hs; g.lean = 9.0 * sin(t * PI / PI_PASSO); g.nod = -12.0 * e
	elif t < DR_CALA: g.fhy = 0.34 * hs; g.bhy = 0.34 * hs; g.nod = -9.0 + 5.0 * sin(t * 15.0); g.hip = 11.0 * sin(t * 9.0); g.lean = 7.0 * sin(t * 6.0); g.tuck = 0.3 * clampf(t, 0.0, 1.0)
	elif t < DR_CAI: g.nod = -20.0; g.tuck = 0.25; g.fhy = 0.12 * hs     # "ué, parou?" olhando para cima
	else: g.hy = -0.35 * hs; g.nod = 18.0; g.lean = 6.0


# ================================================================ supremos
static func monta(w, f: Fighter, c: Dictionary) -> void:
	var q: Fighter = f.cap_by
	c["lado"] = q.facing if is_instance_valid(q) else -f.facing
	c.spr.render_priority = 26; c.spr.visible = false
	if is_instance_valid(q) and q.model: q.model.show_fx("aura", false)
	if q == w.p1: w.stats.specials_hit += 1
	c["fundo"] = _quad(c, Vector2(40, 18), Color(0.05, 0.01, 0.13, 0.0), -60); c.fundo.position = Vector3(0, 5, -0.95)
	var fx := []
	for k in 5:   # fachos de luz do globo
		var b := _quad(c, Vector2(0.55, 7.0), Color(CORES[k % 3], 0.0), -50); fx.append(b)
	c["fachos"] = fx
	if c.kind == "pista":
		var ps := []
		for i in 18:
			var b := _quad(c, Vector2(0.86, 0.72), Color(CORES[i % 3], 0.0), -40); b.rotation.x = -PI / 2.0; b.position = Vector3((i % 9 - 4) * 0.9, 0.025, 0.5 - 0.78 * int(i / 9.0)); ps.append(b)
		c["pisos"] = ps
	else:
		c["mesa"] = SankaFX._obj(c, "ml_mesa", 0.78); c["nivel"] = []
		for k in 12: c.nivel.append(_quad(c, Vector2(0.34, 1.0), Color(CORES[k % 3], 0.0), -55))


static func _quad(c: Dictionary, tam: Vector2, cor: Color, pr: int) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = tam; m.mesh = q
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.albedo_color = cor; mt.render_priority = pr; m.material_override = mt; c.node.add_child(m); return m


static func update(w, f: Fighter, c: Dictionary, dt: float) -> void:
	var q: Fighter = f.cap_by
	if not is_instance_valid(q) or q.model == null: return
	var t: float = c.t; var dur := PI_FIM if c.kind == "pista" else DR_FIM; var lado := float(c.lado); var kx: float = q.pos.x - f.pos.x
	var ent := clampf(t / 0.35, 0.0, 1.0) * clampf((dur - t) / 0.2, 0.0, 1.0)
	c.fundo.material_override.albedo_color.a = (0.7 if c.kind == "pista" or t < DR_CALA or t > DR_CAI else 0.88) * ent
	if c.kind == "pista": _pista(w, f, q, c, dt, kx, lado, ent)
	else: _drop(w, f, q, c, dt, kx, lado, ent)


static func _luzes(c: Dictionary, t: float, cx: float, forca: float) -> void:
	for k in 5:
		var b: MeshInstance3D = c.fachos[k]; var an := (k - 2) * 0.42 + 0.3 * sin(t * 2.3 + k * 1.3)
		b.rotation.z = an; b.position = Vector3(cx + sin(an) * 3.4, 3.6 - cos(an) * 3.4 + 0.2, -0.8); b.material_override.albedo_color.a = forca * (0.55 + 0.45 * sin(t * 9.0 + k * 2.0))


## PISTA DE DANÇA: o globo desce, o chão acende e cada quadrado explode no ritmo embaixo do adversário
static func _pista(w, f: Fighter, q: Fighter, c: Dictionary, dt: float, kx: float, lado: float, ent: float) -> void:
	var t: float = c.t; var luz := clampf((t - PI_LUZ) / 0.25, 0.0, 1.0) * ent; var cx := kx * 0.5
	c.spr.visible = true; c.spr.position = Vector3(cx, lerpf(4.8, 2.95, smoothstep(0.0, 1.0, clampf(t / PI_LUZ, 0.0, 1.0))), -0.5); c.spr.scale.x = 1.0 + 0.04 * sin(t * 8.0); c.spr.modulate.a = ent
	_luzes(c, t, cx, 0.2 * luz)
	var kick := exp(-fmod(t, BEAT) * 8.0); var nb := int(t / BEAT)
	for i in 18:
		var b: MeshInstance3D = c.pisos[i]; b.position.x = cx + (i % 9 - 4) * 0.9
		var aceso := (i + nb) % 3 == 0
		var a := (0.75 if aceso else 0.28) * (0.6 + 0.4 * kick)
		if t >= PI_TODOS: a = 0.95 if absf(absf(b.position.x) - 4.0 * (1.0 - fmod(t - PI_TODOS, 0.4) / 0.4)) < 0.7 else 0.35
		b.material_override.albedo_color = Color(CORES[(i + nb) % 3], a * luz)
	if t > PI_LUZ and nb != int((t - dt) / BEAT): Sfx.play("beat", 1.0 + 0.12 * (nb % 2), 0.9)
	w._dr_uma(c, "luz", PI_LUZ, func(): w._popup("ACENDE A PISTA!", AZUL); w._screen_flash(0.25); Sfx.play("special", 1.3, 0.8); w.arena.excite(0.3))
	var pulo := 0.0
	for k in PI_N:
		var t0 := PI_BATE + PI_PASSO * k
		if t >= t0 and t < t0 + PI_PASSO: pulo = sin((t - t0) / PI_PASSO * PI)
		if passou(t, dt, t0):
			var p := Vector3(f.pos.x + [0.0, 0.25, -0.25][k % 3], 0.1, 0.4); var cr: Color = CORES[k % 3]
			w._power_burst(p, cr, "ring", 1.8 + 0.1 * k, int(lado)); w._power_burst(p + Vector3(0, 0.45, 0), cr, "neon", 1.4, int(lado)); w._power_burst(p + Vector3(0, 0.6, 0), cr, "star", 1.2, int(lado))
			f.model.set_flash(0.85, cr); w.shake = maxf(w.shake, 0.14 + 0.015 * k); Sfx.play("ml_grave", 1.5 + 0.08 * k, 0.8); Sfx.play("punch", 0.9 + 0.05 * k, 0.8)
			if k % 4 == 3: Sfx.play("ml_scratch", 1.1, 0.8)
	f.model.position.y = 0.42 * pulo if t < PI_TODOS else lerpf(0.0, 0.75, clampf((t - PI_TODOS) / 0.8, 0.0, 1.0)) + 0.04 * sin(t * 40.0)
	w._dr_uma(c, "todos", PI_TODOS, func(): w._popup("TODO MUNDO NA PISTA!", OURO); Sfx.play("ml_sobe", 2.0, 0.8))
	if t > PI_TODOS:
		f.model.set_flash(0.3 + 0.3 * sin(t * 40.0), CORES[int(t * 12.0) % 3])
		if int(t / 0.1) != int((t - dt) / 0.1): w._power_burst(Vector3(f.pos.x + randf_range(-0.5, 0.5), randf_range(0.1, 1.6), 0.35), CORES[randi() % 3], "star", 0.8, int(lado))
	BarmanFX._parceira(w, q, c, dt, PI_LUZ + 0.3, PI_TODOS)


## DROP FINAL: a música sobe, tudo cala e a batida cai em cima dele
static func _drop(w, f: Fighter, q: Fighter, c: Dictionary, dt: float, kx: float, lado: float, ent: float) -> void:
	var t: float = c.t; var u := clampf((t - DR_SOBE) / (DR_CALA - DR_SOBE), 0.0, 1.0); var mudo := t >= DR_CALA and t < DR_CAI
	c.mesa.visible = true; c.mesa.position = Vector3(kx + lado * 0.62, 0.39, 0.45); c.mesa.scale = Vector3.ONE * clampf(t / 0.2, 0.01, 1.0) * (1.0 + (0.05 * sin(t * 40.0) * u if t < DR_CALA else 0.0)); c.mesa.modulate.a = ent
	# a batida acelera na subida (0,40 s até 0,08 s)
	c["fase"] = float(c.get("fase", 0.0)) + dt / lerpf(0.4, 0.08, u) if t < DR_CALA else (float(c.fase) if t < DR_BUM else float(c.fase) + dt / BEAT)
	var nb := int(c.fase); var bateu := nb != int(c.get("nb", 0)); c["nb"] = nb
	var kick := exp(-fmod(float(c.fase), 1.0) * 5.0)
	_luzes(c, t, 0.0 if t >= DR_CAI else kx * 0.4, (0.05 + 0.2 * u) * ent * (0.0 if mudo else 1.0))
	for k in 12:
		var b: MeshInstance3D = c.nivel[k]; var h := (0.3 + 2.6 * u * (0.5 + 0.5 * sin(k * 2.1 + t * 11.0))) if not mudo else 0.04
		if t >= DR_BUM: h = 0.4 + 2.9 * kick * (0.5 + 0.5 * sin(k * 1.7 + nb))
		b.scale.y = h; b.position = Vector3(kx * 0.5 + (k - 5.5) * 0.52, h * 0.5, -0.85); b.material_override.albedo_color.a = 0.45 * ent
	w._dr_uma(c, "sobe", DR_SOBE, func(): Sfx.play("ml_sobe", 1.0, 1.0))
	if bateu and t < DR_CALA:
		var cr: Color = CORES[nb % 3]; Sfx.play("beat", 1.0 + 0.9 * u, 0.8)
		w._power_burst(Vector3(q.pos.x + lado * 0.6, 0.9, 0.5), cr, "note", 0.7, int(lado))
		if nb % 2 == 0: w._power_burst(Vector3(f.pos.x, f.pos.y + 0.9 + f.model.position.y, 0.4), cr, "ring", 1.2 + u, int(lado)); f.model.set_flash(0.5, cr); w.shake = maxf(w.shake, 0.05 + 0.08 * u)
	# o adversário vai subindo com o som, fica parado no ar e é esmagado
	var alto := 1.05 * u * u
	if t < DR_CAI: f.model.position.y = alto + (0.05 * sin(t * 30.0) * u if not mudo else 0.02 * sin(t * 5.0))
	w._dr_uma(c, "cala", DR_CALA, func(): w._popup("SHHH...", Color.WHITE); Sfx.play("ml_scratch", 0.6, 1.0))
	# a caixa gigante
	var cx: Sprite3D = c.spr; cx.visible = t >= DR_CAI - 0.02; cx.render_priority = 40; var hh: float = w.CAP_INFO.drop.h
	if t >= DR_CAI:
		var v := pow(clampf((t - DR_CAI) / (DR_BUM - DR_CAI), 0.0, 1.0), 2.0)
		cx.position = Vector3(0, lerpf(7.0, hh * 0.5 + 0.02, v), 0.45)
		f.model.position.y = lerpf(alto, 0.0, v); f.model.scale = Vector3(1.0 + 0.4 * v, 1.0 - 0.55 * v, 1.0)
		if t >= DR_BUM: cx.scale = Vector3(1.0 + 0.09 * kick, 1.0 - 0.07 * kick, 1.0)
		if bateu and t > DR_BUM + 0.05:
			Sfx.play("ml_grave", 1.0 + 0.15 * (nb % 3), 1.0); w._power_burst(Vector3(f.pos.x, 1.1, 0.5), CORES[nb % 3], "ring", 3.0, int(lado)); w._power_burst(Vector3(f.pos.x, 0.08, 0.2), CORES[(nb + 1) % 3], "ring", 3.8, int(lado)); w.shake = maxf(w.shake, 0.2)
	w._dr_uma(c, "bum", DR_BUM, func():
		w._popup("DROP!", ROSA); w._screen_flash(0.45); w.shake = maxf(w.shake, 0.7); c.fase = floorf(float(c.fase)) + 0.0; f.model.visible = false
		for d in [[ROSA, "ring", 4.4], [AZUL, "neon", 2.6], [OURO, "star", 2.4], [Color(0.8, 0.75, 0.7), "rock", 2.2]]: w._power_burst(Vector3(f.pos.x, 0.25, 0.5), d[0], String(d[1]), float(d[2]), int(lado))
		Sfx.play("ml_drop", 1.0, 1.5); Sfx.play("thunder", 0.8, 0.8); Sfx.play("crowd", 1.0, 0.8); w.arena.excite(0.5))
	BarmanFX._parceira(w, q, c, dt, DR_SOBE + 0.3, DR_CALA)


static func fim(w, f: Fighter, kind: String, mid: Vector3) -> void:
	w._popup("O BAILE É DELA!" if kind == "pista" else "SOLTA O GRAVE!", ROSA)
	for d in [[ROSA, "neon", 3.0], [AZUL, "ring", 4.2], [OURO, "star", 2.8], [ROSA, "note", 2.6]]: w._power_burst(mid + Vector3(0, 0.15, 0), d[0], String(d[1]), float(d[2]), f.facing)
	var olha: int = f.facing
	for k in 3: w.create_tween().tween_interval(0.08 * (k + 1)).finished.connect(func(): w._power_burst(mid + Vector3((k - 1) * 0.6, 0.35 * k, 0), CORES[k], "neon", 2.0, olha))
	w._power_burst(Vector3(mid.x, 0.06, 0.1), AZUL, "ring", 5.0, f.facing)
	w._screen_flash(0.5); w.shake = maxf(w.shake, 0.65); Sfx.play("ml_drop", 1.25, 1.3); Sfx.play("thunder", 1.1, 0.8); Sfx.play("crowd", 1.0, 0.8)
	if not w.sim_mode: w.cam_punch = 0.45; w.slow = 0.35; w.slow_t = 0.4


## câmera de cada momento: [alvo, distância]
static func camera(kind: String, t: float, kx: float, ox: float) -> Array:
	var meio := (kx + ox) * 0.5
	if kind == "pista": return [Vector3(meio, 1.65, 0), 5.2 if t < PI_TODOS else 4.7]
	if t < DR_CALA: return [Vector3(lerpf(kx, ox, 0.5), 1.5, 0), 5.0 - 0.25 * t]
	if t < DR_CAI: return [Vector3(lerpf(kx, ox, 0.7), 1.5, 0), 3.8]
	return [Vector3(lerpf(kx, ox, 0.6), 1.65, 0), 5.3]
