class_name ComandoFX
extends RefCounted
## PODERES E SUPREMOS POR FICHA (27/12/2026). Cada lutador tem scripts/fichas/<id>.gd com:
##   CMDS  : {nome: ficha do poder}. tipo: lanca, arma, desliza, brota, chuva, chao, puxa, contra
##   CENAS : {nome: ficha da cena do supremo}: objetos com trilhas no tempo, acontecimentos e poses
## O dano total é sempre o de todos (Fighter.DANO_PODER dividido por "partes"; o supremo é DANO_SUPER).
## x das cenas: 0 = adversário; positivo = para trás dele; com "ref": "eu", 0 = quem soltou o supremo.

const FICHAS := [preload("res://scripts/fichas/lucas.gd"), preload("res://scripts/fichas/barolo.gd"), preload("res://scripts/fichas/alexandre.gd"),
	preload("res://scripts/fichas/mathias.gd"), preload("res://scripts/fichas/gaston.gd"), preload("res://scripts/fichas/nikoloco.gd"),
	preload("res://scripts/fichas/mamacadela.gd"), preload("res://scripts/fichas/evilasio.gd"), preload("res://scripts/fichas/fabio.gd"),
	preload("res://scripts/fichas/ze.gd"), preload("res://scripts/fichas/jurema.gd"), preload("res://scripts/fichas/leo.gd"),
	preload("res://scripts/fichas/jaguar.gd"), preload("res://scripts/fichas/pantera.gd"), preload("res://scripts/fichas/puma.gd"),
	preload("res://scripts/fichas/raposa.gd"), preload("res://scripts/fichas/jacare.gd"), preload("res://scripts/fichas/macaco.gd"),
	preload("res://scripts/fichas/touro.gd"), preload("res://scripts/fichas/carneiro.gd"), preload("res://scripts/fichas/roqueiro.gd")]
static var CMDS := _junta("CMDS")
static var CENAS := _junta("CENAS")


static func _junta(qual: String) -> Dictionary:
	var d := {}
	for s in FICHAS: d.merge(s.get_script_constant_map()[qual])
	return d


static func tem(kind: String) -> bool:
	return CMDS.has(kind)


static func custo(kind: String) -> int:
	return int(CMDS.get(kind, {}).get("custo", 25))


## golpe base do poder (os dos lutadores antigos continuam em Fighter.SPC)
static func spc(kind: String) -> Dictionary:
	if not CMDS.has(kind): return Fighter.SPC.get(kind, {})
	var c: Dictionary = CMDS[kind]
	var a := {"startup": 0.32, "active": 0.1, "recovery": 0.28, "partes": 1.0, "chip": 0.12, "hitstun": 0.5, "blockstun": 0.28, "push": 2.4, "hy": 1.0, "reach": 1.3,
		"knockdown": true, "sound": "special", "cm": true}
	a.merge(c.get("golpe", {}), true)
	a["dmg"] = Fighter.DANO_PODER / float(a.partes)
	if c.tipo == "contra": a["contra"] = true
	return a


static func passou(t: float, dt: float, t0: float) -> bool:
	return t >= t0 and t - dt < t0


static func mao(q: Fighter, k := "f") -> Vector3:
	var a := q.model.sprite_point("hand_" + k)
	return Vector3(q.pos.x + q.facing * 0.35, q.pos.y + 1.1, 0) if a == Vector3.INF else a


# ================================================================ golpes
static func golpe(f: Fighter, a: Dictionary, kind: String, t: float, dt: float) -> void:
	var c: Dictionary = CMDS[kind]; var o := f.opponent
	var su: float = a.startup; var ae: float = su + float(a.active); var fim: float = ae + float(a.recovery)
	match String(c.tipo):
		"lanca":
			var ts: Array = c.tiros
			if f.hits_done < ts.size() and t >= su + float(ts[f.hits_done][0]):
				var pa := a.duplicate(); pa["projectile"] = true; pa["knockdown"] = f.hits_done == ts.size() - 1; pa["pcolor"] = c.cor[f.hits_done % 3]
				pa.merge(ts[f.hits_done][1], true); f.hits_done += 1
				f.emit_signal("spawn_projectile", f, pa)
		"arma":   # um acerto em cada balanço da arma
			for k in c.balancos.size():
				var t0: float = su + float(c.balancos[k])
				if t >= t0 and t <= t0 + 0.16 and f.multi_t < t0:
					var r := a.duplicate(); r["knockdown"] = k == c.balancos.size() - 1; r["hits"] = 1
					if f._try_hit(r) != "miss": f.multi_t = t
			f.vel.x = f.facing * float(a.get("speed", 0.0)) if t >= su and t <= ae else move_toward(f.vel.x, 0, 24 * dt)
		"desliza":
			if t >= su and t <= ae and f.hits_done == 0:
				f.vel.x = f.facing * float(a.speed) * f.speed_mul * (1.0 - 0.42 * (t - su) / float(a.active))
				if f._try_hit(a) != "miss": f.multi_t = t
			else: f.vel.x = move_toward(f.vel.x, 0, 24 * dt)
		"brota", "chuva":
			var n := int(c.get("n", 1)); var passo := float(c.get("passo", 0.0)); var antes := float(c.get("antes", 0.26))
			for k in n:
				var t0 := su + passo * k
				if passou(t, dt, t0 - antes): a["lx%d" % k] = o.pos.x   # mira onde ele está; andando dá para sair
				if passou(t, dt, t0):
					var dx := (o.pos.x - f.pos.x) * f.facing
					if absf(o.pos.x - float(a.get("lx%d" % k, 99.0))) < float(c.get("raio", 0.62)) and dx > -0.3 and o.pos.y < 1.3:
						var r := a.duplicate(); r.reach = dx + 0.3; r.hy = o.pos.y + 0.9; r["knockdown"] = k == n - 1
						if k == n - 1 and c.get("joga", false): r["launch"] = true
						f._try_hit(r)
		"chao":
			if t >= su and t <= ae and f.hits_done == 0 and o.pos.y < 0.35: f._try_hit(a)
		"puxa":
			if f.hits_done == 0:
				if t >= su and t <= ae:
					var p := a.duplicate(); p.dmg = float(a.dmg) * 0.35; p.reach = 4.4; p.push = 0.0; p.hitstun = 0.62; p["knockdown"] = false
					var r := f._try_hit(p)
					if r == "hit" and o.state == "hitstun": f.multi_t = t
					elif r != "miss": f.hits_done = 9
			elif f.hits_done < 9:
				f.spin_angle = maxf(t - f.multi_t, 0.001)
				if f.spin_angle < 0.36 and o.state == "hitstun":
					o.pos.x = move_toward(o.pos.x, f.pos.x + f.facing * 1.2, 11.0 * dt); o.vel.x = 0.0
				elif f.hits_done == 1 and f.spin_angle < 0.52:
					var v := a.duplicate(); v.dmg = float(a.dmg) * 0.65; v.reach = 1.75; v.push = 3.0
					f._try_hit(v)
				fim = f.multi_t + 0.78
		"contra":
			# espera de braços abertos: se levar um golpe de perto, responde na hora; se não, dá o tapa no fim
			var tr := float(a.get("respondeu", -1.0))
			if tr >= 0.0:
				f.spin_angle = maxf(t - tr, 0.001); f.invuln = maxf(f.invuln, 0.05)
				if f.spin_angle >= 0.16 and f.hits_done == 0 and f.spin_angle < 0.34:
					var v := a.duplicate(); v.erase("contra"); v.reach = 2.6; f.facing = 1 if o.pos.x > f.pos.x else -1
					f._try_hit(v)
				fim = tr + 0.55
			elif t >= ae and t <= ae + 0.12 and f.hits_done == 0: f._try_hit(a)
	if t >= fim:
		f.spin_angle = 0.0
		f.set_state("idle")


## chamado quando alguém bate de perto em quem está na postura da Resposta Pronta
static func responde(f: Fighter, quem: Fighter) -> bool:
	if f.cur_atk.has("respondeu") or f.state_t < 0.06 or f.state_t > float(f.cur_atk.startup) + float(f.cur_atk.active): return false
	f.cur_atk["respondeu"] = f.state_t
	quem.stagger(0.55)
	return true


static func projetil(w, pr: Dictionary, dt: float) -> void:
	var a: Dictionary = pr.atk; var no: Node3D = pr.node; var t: float = pr.t
	var c := clampf(t / 0.1, 0.35, 1.0) * float(a.get("psize", 1.0)) * (1.0 + float(a.get("cresce", 0.0)) * minf(t, 0.6))
	no.scale = Vector3(c, c, 1.0)
	no.rotation.z -= float(a.get("gira", 9.0)) * dt * pr.dir
	if a.get("quica", false): no.position.y += 0.1 * absf(sin(t * 13.0))
	if int(t * 16.0) != int((t - dt) * 16.0): w._spark(Vector3(pr.x - pr.dir * 0.3, maxf(pr.y + randf_range(-0.2, 0.2), 0.08), 0.3), pr.col, 0.6)


# ================================================================ desenho dos poderes
static func especiais(w, _dt: float) -> void:
	for f in [w.p1, w.p2]:
		if not is_instance_valid(f): continue
		var kind := String(f.cur_atk.get("kind", "")) if f.state == "special" else ""
		if not tem(kind):
			_limpa(w, f); continue
		if w.cm_props.has(f) and (w.cm_props[f].kind != kind or f.state_t < w.cm_props[f].t): _limpa(w, f)
		if not w.cm_props.has(f):
			var c: Dictionary = CMDS[kind]; var no := Node3D.new(); w.add_child(no); var p := {"kind": kind, "no": no, "t": -1.0, "s": []}
			for d in c.get("pecas", []):
				var s := Powers.sprite(String(d[0]), float(d[1])); s.visible = false; s.render_priority = 42; no.add_child(s); p.s.append(s)
			w.cm_props[f] = p
		_anima(w, f, w.cm_props[f])


static func _limpa(w, f: Fighter) -> void:
	if w.cm_props.has(f):
		w.cm_props[f].no.queue_free(); w.cm_props.erase(f)


static func _sons(lista: Array, t: float, d: float, base := 0.0) -> void:
	for s in lista:
		if passou(t, d, base + float(s[0])): Sfx.play(String(s[1]), float(s[2]), float(s[3]))


static func _anima(w, f: Fighter, p: Dictionary) -> void:
	var c: Dictionary = CMDS[p.kind]
	var t: float = f.state_t; var d: float = t - maxf(p.t, 0.0) if p.t >= 0.0 else t + 0.001
	p.t = t
	var lado := float(f.facing); var s: Array = p.s; var a: Dictionary = f.cur_atk; var su: float = a.startup; var at: float = a.active
	var m := mao(f); var cor: Array = c.cor; var o := f.opponent
	_sons(c.get("sons", []), t, d)
	match String(c.tipo):
		"lanca":
			if s.size() > 0:
				s[0].visible = t < su; s[0].position = m + Vector3(0, 0.08, 0.4); s[0].rotation.z = -lado * t * float(c.get("gira_mao", 6.0)); s[0].scale = Vector3.ONE * clampf(t / 0.12, 0.0, 1.0)
			for k in c.tiros.size():
				if passou(t, d, su + float(c.tiros[k][0])): w._spark(m + Vector3(lado * 0.3, 0.05, 0.4), cor[k % 3], 1.1)
		"arma":
			# cada balanço leva a arma de cima (atrás) para baixo (na frente); o seguinte volta
			var ang := -0.9; var ult := -9.0
			for k in c.balancos.size():
				var u := clampf((t - su - float(c.balancos[k]) + 0.06) / 0.2, 0.0, 1.0)
				if u > 0.0: ang = lerpf(-0.9, 2.1, smoothstep(0.0, 1.0, u)) if k % 2 == 0 else lerpf(2.1, -0.5, smoothstep(0.0, 1.0, u)); ult = su + float(c.balancos[k])
				if passou(t, d, su + float(c.balancos[k])): w.shake = maxf(w.shake, 0.08); w._power_burst(Vector3(f.pos.x + lado * 1.35, f.pos.y + 1.0, 0.45), cor[k % 3], String(c.fx), 1.4, f.facing)
			for k in s.size():
				var h: float = s[k].texture.get_height() * s[k].pixel_size; var an := ang + 0.5 * k
				s[k].visible = t < su + at + 0.14; s[k].flip_v = c.get("ponta", "baixo") == "baixo"
				s[k].rotation.z = -lado * an; s[k].position = m + Vector3(lado * sin(an), cos(an), 0) * h * 0.38 + Vector3(0, 0, 0.4 - 0.02 * k); s[k].scale = Vector3.ONE * clampf(t / 0.1, 0.0, 1.0)
		"desliza":
			if s.size() > 0:
				s[0].visible = t < su + at + 0.14; s[0].flip_h = lado < 0; s[0].no_depth_test = true; s[0].render_priority = int(c.get("camada", 40))
				s[0].position = Vector3(f.pos.x + lado * 0.05, f.pos.y + float(c.get("altura", 0.1)), 0.3); s[0].rotation.z = lado * 0.05 * sin(t * 30.0) if not c.get("rola", false) else -lado * maxf(t - su, 0.0) * 16.0; s[0].scale = Vector3.ONE * clampf(t / 0.1, 0.0, 1.0)
			if t >= su and t < su + at and int(t / 0.06) != int((t - d) / 0.06):
				w._spark(Vector3(f.pos.x - lado * 0.45, 0.1, 0.35), cor[int(t / 0.06) % 3], 0.9)
				if int(t / 0.12) != int((t - d) / 0.12): w._power_burst(Vector3(f.pos.x - lado * 0.5, 0.15, 0.3), cor[int(t / 0.06) % 3], String(c.fx), 0.7, f.facing)
		"brota", "chuva":
			var antes := float(c.get("antes", 0.26))
			for k in int(c.get("n", 1)):
				var t0 := su + float(c.get("passo", 0.0)) * k
				if passou(t, d, t0 - antes): p["x%d" % k] = o.pos.x; w._power_burst(Vector3(o.pos.x, 0.06, 0.2), cor[k % 3], "ring", 0.9, f.facing)
				if not p.has("x%d" % k): continue
				var x: float = p["x%d" % k]; var sp: Sprite3D = s[k % s.size()] if s.size() > k else s[0]; var hh: float = sp.texture.get_height() * sp.pixel_size
				if c.tipo == "brota":   # sai do chão, passa por ele e cai de volta
					var u := (t - t0 + 0.05) / 0.62; sp.visible = u >= 0.0 and u < 1.0
					sp.position = Vector3(x + lado * 0.35 * u, -hh * 0.5 + (hh + 1.15) * sin(clampf(u, 0.0, 1.0) * PI), 0.4); sp.rotation.z = -lado * PI * smoothstep(0.35, 0.75, u)
					if c.get("jorra", false): sp.position = Vector3(x, hh * (minf(1.6 * sin(clampf(u, 0.0, 1.0) * PI), 1.0) - 0.5), 0.4); sp.rotation.z = 0.0; sp.scale.x = 1.0 + 0.12 * sin(t * 40.0)   # jato que não sai do chão
				else:
					var u := (t - t0 + antes) / antes; var v := (t - t0) / 0.3
					sp.visible = u >= 0.0 and v < 1.0
					sp.position = Vector3(x, lerpf(4.6, 1.45, clampf(u, 0.0, 1.0) * clampf(u, 0.0, 1.0)), 0.42) if v < 0.0 else Vector3(x + 0.5 * v * (1 if k % 2 == 0 else -1), 1.45 + 1.2 * v - 3.2 * v * v, 0.42); sp.rotation.z = t * 9.0 + k; sp.modulate.a = 1.0 - clampf(v, 0.0, 1.0)
				if passou(t, d, t0):
					w._power_burst(Vector3(x, 0.15 if c.tipo == "brota" else 1.4, 0.35), cor[k % 3], String(c.fx), 1.7, f.facing); w.shake = maxf(w.shake, 0.14)
		"chao":
			var u := clampf(t / su, 0.0, 1.0); var bate := u * u * u; var ini := m + Vector3(lado * 0.1, 0.35, 0.4)
			if s.size() > 0:
				var hh: float = s[0].texture.get_height() * s[0].pixel_size
				s[0].visible = true; s[0].flip_h = lado < 0; s[0].position = ini.lerp(Vector3(f.pos.x + lado * 0.8, hh * 0.48, 0.4), bate); s[0].rotation.z = lado * 0.5 * sin(u * PI)
				var bum := exp(-maxf(t - su, 0.0) * 11.0) if t >= su else 0.0; s[0].scale = Vector3(1.0 + 0.2 * bum, 1.0 - 0.16 * bum, 1.0) * clampf(t / 0.12, 0.0, 1.0); s[0].modulate.a = 1.0 - clampf((t - su - 0.3) / 0.12, 0.0, 1.0)
			if not p.has("x0"): p["x0"] = f.pos.x
			if passou(t, d, su):
				w.shake = maxf(w.shake, 0.34); var x0: float = p.x0; var olha: int = f.facing; var efx := String(c.fx)
				for k in 4: w.create_tween().tween_interval(0.05 * k + 0.001).finished.connect(func(): w._power_burst(Vector3(x0 + lado * (0.9 + 0.75 * k), 0.12, 0.25), cor[k % 3], efx if k % 2 == 0 else "ring", 1.7, olha))
		"puxa":
			var pega: bool = f.spin_angle > 0.0; var fora := t < su + 0.12 or (pega and f.spin_angle < 0.42)
			var ini := m + Vector3(lado * 0.05, 0, 0.4)
			var alvo := Vector3(o.pos.x - lado * 0.1, o.pos.y + 1.05, 0.4) if pega else Vector3(f.pos.x + lado * minf(4.4, maxf((o.pos.x - f.pos.x) * lado, 1.5)), 1.1, 0.4)
			alvo = ini.lerp(alvo, clampf((t - su * 0.55) / (su * 0.45), 0.0, 1.0))
			var comp := maxf(ini.distance_to(alvo), 0.05)
			s[0].visible = t >= su * 0.55 and fora; s[0].position = (ini + alvo) * 0.5; s[0].rotation.z = atan2(alvo.y - ini.y, alvo.x - ini.x)
			s[0].scale = Vector3(comp / maxf(s[0].texture.get_width() * s[0].pixel_size, 0.01), 1.0 + 0.2 * sin(t * 60.0), 1.0)
			if s.size() > 1: s[1].visible = s[0].visible; s[1].flip_h = lado < 0; s[1].position = alvo + Vector3(lado * 0.08, -0.1, 0.03)
			if pega and f.spin_angle - d < 0.012: w._popup(String(c.get("grito", "VEM CÁ!")), cor[0]); _sons(c.get("sons_puxa", []), 0.001, 0.002)
			if pega and passou(f.spin_angle, d, 0.36): w._power_burst(m + Vector3(lado * 0.5, 0.1, 0.4), cor[1], String(c.fx), 1.5, f.facing); Sfx.play("punch", 0.9, 1.0)
		"contra":
			if s.size() > 0:
				s[0].visible = t < su + at or f.spin_angle > 0.0; var onde: Array = c.get("onde", [-0.72, 0.98]); s[0].flip_h = c.has("onde") and lado < 0; s[0].position = Vector3(f.pos.x + lado * float(onde[0]), f.pos.y + f.model.sprite_h * float(onde[1]), 0.4); s[0].scale = Vector3.ONE * clampf(t / 0.1, 0.0, 1.0) * (1.0 + 0.05 * sin(t * 18.0))
			if f.spin_angle > 0.0 and not p.has("ja"):
				p["ja"] = true; w._popup(String(c.grito), cor[0]); w._power_burst(Vector3(f.pos.x, f.pos.y + 1.1, 0.4), cor[0], "ring", 2.2, f.facing); w._power_burst(Vector3(f.pos.x, f.pos.y + 1.1, 0.4), cor[1], "star", 1.4, f.facing); Sfx.play("cm_plim", 1.2, 1.0)


# ================================================================ poses dos poderes
static func pose(g: Dictionary, f, kind: String, hs: float) -> void:
	var c: Dictionary = CMDS[kind]; var t: float = f.state_t; var a: Dictionary = f.cur_atk
	var su: float = a.startup; var fim: float = su + float(a.active); var sai := 1.0 - clampf((t - fim) / 0.2, 0.0, 1.0); var u := clampf(t / su, 0.0, 1.0)
	g.guard = 0.0
	match String(c.tipo):
		"lanca":
			if t < su: g.fpunch = 0.5 * u; g.fpang = lerpf(30.0, 95.0, u); g.lean = -11.0 * u; g.hip = -10.0 * u; g.nod = 4.0 * u
			else:
				var ult := 9.0
				for ti in c.tiros: if t >= su + float(ti[0]): ult = t - su - float(ti[0])
				var e := exp(-ult * 6.0); g.fpunch = 0.45 + 0.55 * e; g.fpang = lerpf(45.0, 2.0, e); g.lean = 15.0 * e; g.hip = 13.0 * e; g.hx = 0.08 * hs * e; g.hy = -0.05 * hs * e
				for k in ["fpunch", "lean", "hip"]: g[k] *= sai
		"arma":
			var v := 0.0; var lado := 1.0
			for k in c.balancos.size():
				var w := clampf((t - su - float(c.balancos[k]) + 0.06) / 0.2, 0.0, 1.0)
				if w > 0.0: v = w; lado = 1.0 if k % 2 == 0 else -1.0
			g.fpunch = 0.85 * maxf(u, 0.3) * sai; g.fpang = (lerpf(95.0, -25.0, v) if lado > 0.0 else lerpf(-25.0, 80.0, v)) if t >= su - 0.06 else lerpf(30.0, 95.0, u)
			g.lean = (lerpf(-12.0, 17.0, v) if lado > 0.0 else lerpf(17.0, -8.0, v)) * sai; g.hip = g.lean * 0.9; g.hy = -0.07 * hs * sin(v * PI) * sai
		"desliza":
			var k := u * sai
			match String(c.get("corpo", "surfa")):
				"barriga": g.lean = (-15.0 * u if t < su else -19.0) * sai; g.hx = (0.0 if t < su else 0.26) * hs * sai; g.fhx = -0.2 * hs * k; g.bhx = -0.22 * hs * k; g.fhy = 0.18 * hs * k; g.bhy = 0.18 * hs * k; g.nod = 9.0 * k
				"deita": g.hy = -0.42 * hs * k; g.kick = k; g.kang = 80.0; g.lean = -34.0 * k; g.nod = 12.0 * k; g.fhy = 0.12 * hs * k
				_: g.hy = -0.17 * hs * k; g.lean = 6.0 * k + 5.0 * sin(t * 14.0) * k; g.fhy = 0.26 * hs * k; g.fhx = 0.2 * hs * k; g.bhy = 0.28 * hs * k; g.bhx = -0.28 * hs * k; g.nod = -5.0 * k
			var sobe := float(c.get("cima", 0.0)) * hs * k; g.hy += sobe; g.fhy += sobe; g.bhy += sobe   # em cima do barril
		"brota", "chuva":
			if t < su: g.fpunch = 0.9 * u; g.fpang = lerpf(-20.0, 86.0, u); g.lean = -7.0 * u; g.nod = -8.0 * u; g.hy = -0.03 * hs * u
			else: g.fpunch = 0.9 * sai; g.fpang = 84.0 if c.tipo == "brota" else 84.0 - 60.0 * absf(sin((t - su) * 16.0)); g.lean = -9.0 * sai; g.nod = -9.0 * sai
		"chao":
			if t < su: g.fpunch = 0.9; g.fpang = lerpf(40.0, 100.0, u); g.lean = -13.0 * u; g.nod = -7.0 * u
			else: g.fpunch = 0.95 * sai; g.fpang = -42.0; g.lean = 23.0 * sai; g.hy = -0.22 * hs * sai; g.hx = 0.08 * hs * sai; g.nod = -6.0 * sai
		"puxa":
			var s: float = f.spin_angle
			if s <= 0.0: g.fpunch = (lerpf(0.3, 1.0, u * u)) * sai; g.fpang = lerpf(70.0, 4.0, u); g.lean = lerpf(-10.0, 12.0, u * u) * sai; g.hx = 0.07 * hs * u * sai
			elif s < 0.34: var e := clampf(s / 0.12, 0.0, 1.0); g.fpunch = lerpf(1.0, 0.3, e); g.fpang = 12.0; g.lean = -18.0 * e; g.hx = -0.1 * hs * e; g.hy = -0.11 * hs * e; g.hip = -10.0 * e
			else: var e := smoothstep(0.34, 0.42, s) * (1.0 - smoothstep(0.55, 0.75, s)); g.knee = e if c.get("fecho", "") == "joelho" else 0.0; g.fpunch = e if g.knee == 0.0 else 0.2 * e; g.fpang = 5.0; g.lean = 17.0 * e if g.knee == 0.0 else -8.0 * e; g.hip = 14.0 * e; g.hx = 0.12 * hs * e
		"contra":
			var s: float = f.spin_angle
			if s > 0.0: var e := smoothstep(0.08, 0.18, s) * (1.0 - smoothstep(0.34, 0.52, s)); g.fpunch = e; g.fpang = 6.0; g.lean = -10.0 * (1.0 - e) + 18.0 * e; g.hip = 17.0 * e; g.hx = 0.13 * hs * e
			elif t < fim: g.fpunch = 0.55; g.fpang = 24.0; g.bhy = 0.3 * hs; g.bhx = -0.25 * hs; g.lean = -7.0; g.nod = -6.0 + 2.0 * sin(t * 9.0)     # "pode vir": braços abertos
			else: var e := exp(-(t - fim) * 7.0); g.fpunch = e; g.fpang = 4.0; g.lean = 16.0 * e; g.hip = 13.0 * e; g.hx = 0.09 * hs * e


# ================================================================ cenas dos supremos
static func cena_info(n: String) -> Dictionary:
	return {"cap": n, "dur": CENAS[n].dur, "dist": CENAS[n].get("dist", 2.7)} if CENAS.has(n) else {}


static func cap_info(n: String) -> Dictionary:
	var c: Dictionary = CENAS.get(n, {})
	return {"img": "sk_loop", "h": 0.2, "txt": String(c.get("txt", "")), "col": c.get("cor", [Color.WHITE])[0]}


## valor da trilha [[tempo, valor], ...] no tempo t (suave entre os pontos)
static func trilha(l: Array, t: float) -> float:
	if t <= float(l[0][0]): return float(l[0][1])
	for i in range(1, l.size()):
		if t < float(l[i][0]):
			var a: Array = l[i - 1]; var u := (t - float(a[0])) / maxf(float(l[i][0]) - float(a[0]), 0.0001)
			var modo := String(l[i][2]) if l[i].size() > 2 else "suave"
			u = u * u if modo == "cai" else (1.0 - (1.0 - u) * (1.0 - u) if modo == "sobe" else (u if modo == "reto" else smoothstep(0.0, 1.0, u)))
			return lerpf(float(a[1]), float(l[i][1]), u)
	return float(l[-1][1])


static func _v(d: Dictionary, k: String, t: float, padrao: float) -> float:
	var v := trilha(d[k], t) if d.has(k) else padrao
	for wb in d.get("treme", {}).get(k, []):   # [tamanho, frequência, de, até]
		if t >= float(wb[2]) and t <= float(wb[3]): v += float(wb[0]) * sin(t * float(wb[1]))
	return v


static func monta(w, f: Fighter, c: Dictionary) -> void:
	var q: Fighter = f.cap_by; var ce: Dictionary = CENAS[c.kind]
	c["lado"] = q.facing if is_instance_valid(q) else -f.facing
	c.spr.visible = false
	c["ap_escala"] = 0.9
	if is_instance_valid(q) and q.model: q.model.show_fx("aura", false)
	f.model.show_fx("aura", false)   # a aura cheia do adversário tamparia a cena
	if q == w.p1: w.stats.specials_hit += 1
	c["fundo"] = MillyFX._quad(c, Vector2(40, 18), Color(ce.get("noite", Color(0.05, 0.02, 0.1)), 0.0), -60); c.fundo.position = Vector3(0, 5, -0.95)
	var ob := {}
	for n in ce.objs:
		var d: Dictionary = ce.objs[n]; var s := Powers.sprite(String(d.img), float(d.h)); s.visible = false; s.render_priority = int(d.get("camada", 42)); c.node.add_child(s); ob[n] = s
	c["ob"] = ob


static func update(w, f: Fighter, c: Dictionary, dt: float) -> void:
	var q: Fighter = f.cap_by
	if not is_instance_valid(q) or q.model == null: return
	var ce: Dictionary = CENAS[c.kind]; var t: float = c.t; var dur := float(ce.dur); var lado := float(c.lado); var kx: float = q.pos.x - f.pos.x; var cor: Array = ce.cor
	c.fundo.material_override.albedo_color.a = float(ce.get("escuro", 0.6)) * clampf(t / 0.35, 0.0, 1.0) * clampf((dur - t) / 0.2, 0.0, 1.0)
	for n in ce.objs:
		var d: Dictionary = ce.objs[n]; var s: Sprite3D = c.ob[n]; var de := float(d.get("de", 0.0)); var ate := float(d.get("ate", 99.0))
		s.visible = t >= de and t < ate
		if not s.visible: continue
		var e := _v(d, "s", t, 1.0); var base := kx if String(d.get("ref", "")) == "eu" else 0.0
		s.position = Vector3(base + lado * _v(d, "x", t, 0.0), _v(d, "y", t, 1.0), float(d.get("z", 0.42)))
		s.rotation.z = -lado * _v(d, "r", t, 0.0); s.scale = Vector3(maxf(e * _v(d, "sx", t, 1.0), 0.01), maxf(e * _v(d, "sy", t, 1.0), 0.01), 1.0); s.modulate.a = clampf(_v(d, "a", t, 1.0), 0.0, 1.0)
		if d.has("vira"): s.flip_h = (lado < 0) == bool(d.vira)   # "vira": false = olhando para quem soltou
	var o: Dictionary = ce.get("opp", {})
	var r := _v(o, "r", t, 0.0); var es := _v(o, "s", t, 1.0); var ox := lado * _v(o, "x", t, 0.0); var oy := _v(o, "y", t, 0.0)
	f.model.visible = _v(o, "vis", t, 1.0) > 0.5
	w._spin_model(f, -lado * r, es, f.model.sprite_h * 0.5 * es + oy); f.model.position.x += ox
	f.model.scale = Vector3(es * _v(o, "sx", t, 1.0), es * _v(o, "sy", t, 1.0), 1.0)
	for ev in ce.ev:
		if not passou(t, dt, float(ev[0])): continue
		match String(ev[1]):
			"bate":   # [t, "bate", efeito, cor, tamanho]
				var cr: Color = cor[int(ev[3])]; var pt := Vector3(f.pos.x + ox, f.pos.y + oy + f.model.sprite_h * 0.55, 0.45)
				w._power_burst(pt, cr, String(ev[2]), float(ev[4]), int(lado)); w._power_burst(pt, cor[(int(ev[3]) + 1) % cor.size()], "ring", float(ev[4]) * 0.9, int(lado)); w._spark(pt, cr, 1.3)
				f.model.set_flash(0.85, cr); w.shake = maxf(w.shake, 0.12 + 0.04 * float(ev[4])); Sfx.play("punch", 0.85 + 0.2 * randf(), 0.9)
			"pop": w._popup(String(ev[2]), cor[int(ev[3])])
			"fx":     # [t, "fx", x, y, efeito, cor, tamanho, "eu"?]
				w._power_burst(Vector3(f.pos.x + lado * float(ev[2]) + (kx if ev.size() > 7 else 0.0), float(ev[3]), 0.45), cor[int(ev[5])], String(ev[4]), float(ev[6]), int(lado))
			"som": Sfx.play(String(ev[2]), float(ev[3]), float(ev[4]))
			"tela": w._screen_flash(float(ev[2])); w.arena.excite(0.3)
			"treme": w.shake = maxf(w.shake, float(ev[2]))
			"voz": if not w.sim_mode: Sfx.voice(q.char_id, String(ev[2]), 1.0, true)
	for rt in ce.get("ritmo", []):   # [de, até, passo, som, tom, volume, efeito?, x, y]
		if t >= float(rt[0]) and t < float(rt[1]) and int((t - float(rt[0])) / float(rt[2])) != int((t - dt - float(rt[0])) / float(rt[2])):
			var n := int((t - float(rt[0])) / float(rt[2])); Sfx.play(String(rt[3]), float(rt[4]) * [1.0, 1.12, 0.9, 1.26][n % 4], float(rt[5]))
			if rt.size() > 6: w._power_burst(Vector3(f.pos.x + kx + lado * float(rt[7]), float(rt[8]), 0.45), cor[n % cor.size()], String(rt[6]), 0.9, int(lado))
	var pa: Array = ce.get("auxiliar", [0.9, dur - 1.2])
	BarmanFX._parceira(w, q, c, dt, float(pa[0]), float(pa[1]))


static func fim(w, f: Fighter, kind: String, mid: Vector3) -> void:
	var ce: Dictionary = CENAS[kind]; var cor: Array = ce.cor; var fx := String(ce.get("fx", "star")); var olha: int = f.facing
	w._popup(String(ce.grito), cor[0])
	for d in [[cor[0], fx, 3.2], [cor[1], fx, 2.5], [cor[2 % cor.size()], "star", 2.4], [cor[0], "ring", 4.2]]: w._power_burst(mid + Vector3(0, 0.15, 0), d[0], String(d[1]), float(d[2]), olha)
	for k in 3: w.create_tween().tween_interval(0.08 * (k + 1)).finished.connect(func(): w._power_burst(mid + Vector3((k - 1) * 0.6, 0.35 * k, 0), cor[k % cor.size()], fx, 2.0, olha))
	w._power_burst(Vector3(mid.x, 0.06, 0.1), cor[1], "ring", 5.0, olha)
	w._screen_flash(0.5); w.shake = maxf(w.shake, 0.65); Sfx.play("thunder", 1.0, 1.0); Sfx.play("crowd", 1.0, 0.8); Sfx.play(String(ce.get("som_fim", "kv_explode")), 1.0, 1.2)
	if not w.sim_mode: w.cam_punch = 0.45; w.slow = 0.35; w.slow_t = 0.4


static func camera(kind: String, t: float, kx: float, ox: float) -> Array:
	var l: Array = CENAS[kind].get("cam", [[0.0, 0.5, 1.6, 5.1]]); var c: Array = l[0]   # [de, entre os dois (0 = quem solta), altura, distância]
	for x in l: if t >= float(x[0]): c = x
	return [Vector3(lerpf(kx, ox, float(c[1])), float(c[2]), 0), float(c[3])]


static func _pose_de(l: Array, t: float) -> Array:
	var r: Array = l[0]
	for x in l: if t >= float(x[0]): r = x
	return [String(r[1]), t - float(r[0])]


static func pose_super(g: Dictionary, cena: String, t: float, hs: float) -> void:
	g.guard = 0.0
	var p := _pose_de(CENAS[cena].eu, t); _p(g, p[0], p[1], t, hs)


static func pose_preso(g: Dictionary, kind: String, t: float, hs: float) -> void:
	g.guard = 0.0
	var ce: Dictionary = CENAS[kind]; var p := _pose_de(ce.preso, t); _p(g, p[0], p[1], t, hs)
	var ult := 9.0
	for ev in ce.ev: if String(ev[1]) == "bate" and t >= float(ev[0]): ult = t - float(ev[0])
	if ult < 0.4: var e := exp(-ult * 9.0); g.lean -= 19.0 * e; g.nod -= 14.0 * e; g.hx -= 0.07 * hs * e


## poses com nome, usadas nas fichas
static func _p(g: Dictionary, n: String, u: float, t: float, hs: float) -> void:
	var k := clampf(u / 0.18, 0.0, 1.0); var s := sin(t * 10.0)
	match n:
		"aponta": g.fpunch = 0.95 * k; g.fpang = 84.0; g.nod = -9.0 * k; g.lean = -5.0 * k
		"manda": var e := exp(-u * 3.0); g.fpunch = 0.6 + 0.4 * e; g.fpang = 6.0; g.lean = 6.0 + 12.0 * e; g.hip = 14.0 * e; g.hx = 0.09 * hs * e; g.hy = -0.05 * hs * e
		"toca": g.hip = 9.0 * s; g.chest = -6.0 * s; g.nod = 6.0 * absf(s); g.lean = 3.0 * s; g.hy = -0.035 * hs * absf(s)
		"danca": g.hip = 18.0 * s; g.chest = -12.0 * s; g.lean = 6.0 * s; g.fhy = (0.22 + 0.17 * s) * hs; g.bhy = (0.22 - 0.17 * s) * hs; g.fhx = 0.1 * hs; g.bhx = -0.1 * hs; g.hy = -0.05 * hs * absf(s); g.nod = 6.0 * s
		"levanta": g.fpunch = 0.9 * k; g.fpang = 78.0; g.bhy = 0.45 * hs * k; g.bhx = -0.12 * hs * k; g.lean = -9.0 * k; g.nod = -10.0 * k; g.hy = 0.012 * hs * sin(t * 26.0)
		"empurra": var e := smoothstep(0.0, 0.25, u); g.fpunch = 0.5 + 0.5 * e; g.fpang = 2.0; g.bpunch = 0.5 + 0.45 * e; g.lean = lerpf(-8.0, 19.0, e); g.hx = 0.13 * hs * e; g.hy = -0.09 * hs * e
		"puxa": g.fpunch = 0.55; g.fpang = 14.0; g.lean = -16.0 * k + 3.0 * s; g.hx = -0.08 * hs * k; g.hy = -0.09 * hs * k
		"bebe": g.fpunch = 0.72 * k; g.fpang = 40.0; g.lean = -8.0 * k; g.nod = -14.0 * k + 2.0 * sin(t * 18.0)
		"ri": g.lean = -9.0 + 3.0 * sin(t * 22.0); g.nod = -10.0 + 4.0 * sin(t * 22.0); g.chest = 3.0 * sin(t * 22.0); g.bhy = 0.1 * hs
		"mexe": g.fpunch = 0.6 + 0.12 * sin(t * 13.0); g.fpang = 5.0 + 16.0 * cos(t * 13.0); g.lean = 6.0 + 4.0 * cos(t * 13.0); g.hip = 7.0 * sin(t * 13.0)
		"bate": var v := fmod(u, 0.34) / 0.34; var e := exp(-v * 4.0); g.fpunch = 0.4 + 0.6 * e; g.fpang = lerpf(70.0, -10.0, e); g.lean = lerpf(-6.0, 17.0, e); g.hip = 14.0 * e; g.hy = -0.07 * hs * e
		"abaixa": g.hy = -0.34 * hs * k; g.lean = 9.0 * k; g.nod = -10.0 * k; g.fhy = 0.1 * hs * k
		"medo": g.lean = -8.0; g.nod = -9.0 + 3.0 * sin(t * 15.0); g.fhy = 0.12 * hs; g.bhy = 0.08 * hs; g.hx = 0.012 * hs * sin(t * 60.0)
		"soca": var v := fmod(u, 0.7) / 0.7; var e := sin(clampf(v * 2.2, 0.0, 1.0) * PI); g.fpunch = e; g.fpang = 4.0; g.lean = 14.0 * e; g.hip = 12.0 * e; g.hx = 0.1 * hs * e
		"voa": g.tuck = 0.5; g.fhy = 0.42 * hs; g.bhy = 0.42 * hs; g.fhx = 0.12 * hs; g.bhx = -0.12 * hs; g.nod = -14.0; g.lean = 10.0 * sin(t * 14.0)
		"tonto": g.lean = 11.0 * sin(t * 6.0); g.nod = 14.0 * sin(t * 6.0 + 0.8); g.hy = -0.06 * hs; g.hip = 7.0 * sin(t * 6.0 + 1.5)
		"senta": g.hy = -0.36 * hs; g.tuck = 0.28; g.kick = 0.3; g.kang = 62.0; g.lean = -3.0; g.nod = 4.0 * sin(t * 5.0)
