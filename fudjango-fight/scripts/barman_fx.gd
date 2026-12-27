class_name BarmanFX
extends RefCounted
## KELVIN SANTANA: desenho dos poderes novos (pedido do Sanka, 27/12/2026). `w` é a luta (fight.gd).
##   especiais: Tornado de Coqueteleira, Drink Flamejante, Escorregão do Balcão, Chuva de Gelo, Malabarismo Mortal
##   supremos: O Último Drink da Casa (captura "udrink") e Super Coqueteleira Humana (captura "chumana")
## Aqui é só o visual e o som; o acerto e o dano ficam em fighter.gd (_kv_update e _apoio_super).

const OURO := Color(1.0, 0.8, 0.3)
const AGUA := Color(0.35, 0.88, 0.95)
const ROSA := Color(1.0, 0.45, 0.65)
const GELO := Color(0.72, 0.92, 1.0)

# ---- O ÚLTIMO DRINK DA CASA (segundos)
const UD_BATE := 0.45      # começa a bater o drink
const UD_VOA := 1.1        # as garrafas aparecem voando em volta
const UD_LANCA := 2.9      # lança a sequência de drinks
const UD_PASSO := 0.3      # um drink a cada 0,3 s
const UD_N := 6
const UD_FINAL := 4.95     # arremessa a coqueteleira
const UD_COLA := 5.4       # ela para em cima do adversário e incha
const UD_FIM := 6.2        # explosão de coquetel
const UD_GARRAFAS := ["kv_garrafa", "campari", "garrafa_verde", "garrafa_fernet", "kv_garrafa", "campari"]
const UD_DRINKS := ["martini", "campari", "martini", "garrafa_verde", "martini", "garrafa_fernet"]

# ---- SUPER COQUETELEIRA HUMANA
const CH_CAIU := 0.4       # a coqueteleira gigante cai em cima do adversário
const CH_ANDA := 0.75      # Kelvin caminha até ela
const CH_APERTA := 1.75    # comprime, em três apertos
const CH_PEITO := 2.95     # traz para perto do corpo, com as duas mãos
const CH_SHAKE := 3.35     # sacode na altura do peito
const CH_GELA := 3.9       # começa a congelar
const CH_PARA := 5.75      # toda congelada: para o movimento
const CH_SOLTA := 6.15     # solta
const CH_FIM := 6.75       # só então explode
const CH_TAM := 0.47       # comprimida ainda é enorme (1,65 m, quase o tamanho dele)


static func maos(q: Fighter) -> Vector3:
	var a := q.model.sprite_point("hand_b"); var b := q.model.sprite_point("hand_f")
	if a == Vector3.INF or b == Vector3.INF: return Vector3(q.pos.x, q.pos.y + 1.3, 0)
	return (a + b) * 0.5


static func passou(t: float, dt: float, t0: float) -> bool:
	return t >= t0 and t - dt < t0


# ================================================================ especiais
static func especiais(w, dt: float) -> void:
	for f in [w.p1, w.p2]:
		if not is_instance_valid(f): continue
		var kind := String(f.cur_atk.get("kind", "")) if f.state == "special" else ""
		if not kind.begins_with("kv_"):
			limpa(w, f); continue
		if w.kv_props.has(f) and (w.kv_props[f].kind != kind or f.state_t < w.kv_props[f].t): limpa(w, f)
		if not w.kv_props.has(f): _monta_esp(w, f, kind)
		_anima_esp(w, f, w.kv_props[f], dt)


static func limpa(w, f: Fighter) -> void:
	if w.kv_props.has(f):
		w.kv_props[f].no.queue_free(); w.kv_props.erase(f)


static func _monta_esp(w, f: Fighter, kind: String) -> void:
	var no := Node3D.new(); w.add_child(no)
	var p := {"kind": kind, "no": no, "t": -1.0, "s": []}
	var lista: Array = {"kv_tornado": [["kv_redemoinho", 2.5], ["kv_coqueteleira", 0.75]], "kv_fogo": [["kv_coqueteleira", 0.6], ["martini", 0.6], ["kv_onda_fogo", 0.36]],
		"kv_gelo": [["kv_cubo", 0.34], ["kv_cubo", 0.28]], "kv_malabar": [["garrafa_verde", 0.62], ["campari", 0.6]]}.get(kind, [])
	for d in lista:
		var s := Powers.sprite(String(d[0]), float(d[1])); s.visible = false; s.render_priority = 42; no.add_child(s); p.s.append(s)
	w.kv_props[f] = p


static func _anima_esp(w, f: Fighter, p: Dictionary, _dt: float) -> void:
	var t: float = f.state_t; var d: float = t - maxf(p.t, 0.0) if p.t >= 0.0 else t + 0.001
	p.t = t
	var lado := float(f.facing); var s: Array = p.s
	var a: Dictionary = f.cur_atk
	var m := maos(f)
	match String(p.kind):
		"kv_tornado":
			var u := clampf((t - float(a.startup)) / float(a.active), 0.0, 1.0)
			var on := t >= float(a.startup) * 0.5 and t < float(a.startup) + float(a.active) + 0.08
			s[0].visible = on; s[1].visible = on
			var fi := t * 26.0
			s[0].position = Vector3(f.pos.x, f.pos.y + 1.2, 0.35)
			s[0].scale = Vector3((0.75 + 0.35 * u) * (1.0 if sin(fi) > 0.0 else -1.0), 0.9 + 0.12 * u, 1.0)
			s[0].modulate.a = 0.8 * clampf(t / 0.12, 0.0, 1.0)
			s[1].position = Vector3(f.pos.x + cos(fi) * 1.05, f.pos.y + 1.25 + 0.15 * sin(fi * 0.5), sin(fi) * 0.6 + 0.1)
			s[1].rotation.z = -lado * 1.35 + sin(fi) * 0.3
			s[1].render_priority = 42 if sin(fi) > 0.0 else -42
			if int(t / 0.17) != int((t - d) / 0.17) and on:
				Sfx.play("kv_shake", 1.0 + 0.35 * u, 0.9); Sfx.play("whoosh", 1.0 + 0.4 * u, 0.5)
				w._spark(Vector3(f.pos.x + cos(fi) * 1.0, 0.12, 0.3), Color(0.85, 0.8, 0.7), 0.6)
		"kv_fogo":
			var su: float = a.startup
			# bate rápido, serve na taça, acende e lança
			s[0].visible = t < su * 0.42
			s[0].position = m + Vector3(0, 0.05 + 0.06 * sin(t * 60.0), 0.35); s[0].rotation.z = 0.5 * lado
			s[1].visible = t >= su * 0.42 and t < su
			s[1].position = m + Vector3(0, -0.04, 0.35)
			s[2].visible = t >= su * 0.62 and t < su
			s[2].position = m + Vector3(0, 0.3, 0.38); s[2].scale = Vector3((0.7 + 0.12 * sin(t * 50.0)), 0.9 + 0.2 * sin(t * 43.0), 1.0)
			if passou(t, d, 0.02): Sfx.play("kv_shake", 1.15, 1.0)
			if passou(t, d, su * 0.62):
				Sfx.play("kv_fogo", 1.7, 0.5); w._power_burst(m + Vector3(0, 0.5, 0.4), Color(1.0, 0.6, 0.15), "fire", 0.8, f.facing)
			if passou(t, d, su): Sfx.play("kv_fogo", 1.0, 1.2)
		"kv_escorrega":
			if passou(t, d, 0.06): Sfx.play("kv_desliza", 1.0, 1.1)
			if f.spin_angle <= 0.0 and t < 0.55 and int(t / 0.05) != int((t - d) / 0.05):
				w._spark(Vector3(f.pos.x - lado * 0.3, 0.08, 0.35), Color(0.75, 0.9, 1.0), 0.7)   # balcão molhado
		"kv_gelo":
			for k in 2:
				s[k].visible = t < 0.3 + 0.13 * (3 + k)
				s[k].position = m + Vector3((k - 0.5) * 0.24, 0.12 + 0.07 * sin(t * 24.0 + k * 2.0), 0.36)
			if passou(t, d, 0.04): Sfx.play("freeze", 1.5, 0.5)
			for k in 5:
				if passou(t, d, 0.3 + 0.13 * k): Sfx.play("kv_cubo", 0.9 + 0.08 * k, 0.9); Sfx.play("whoosh", 1.4, 0.4)
		"kv_malabar":
			for k in 2:
				var sai: float = [0.62, 0.92][k]
				s[k].visible = t < sai
				var v := clampf((t - 0.08) / (sai - 0.08), 0.0, 1.0)
				s[k].position = Vector3(f.pos.x + lado * lerpf([0.45, -0.45][k], 0.6, v), f.pos.y + 1.35 + 5.2 * v * (1.0 - v), 0.4)
				s[k].rotation.z = -lado * v * TAU * (2.0 + k)
				if passou(t, d, sai): Sfx.play("whoosh", 1.2, 0.8)
			if passou(t, d, 0.08): Sfx.play("whoosh", 1.6, 0.7); Sfx.play("bottle", 1.9, 0.35)


# ================================================================ supremos
static func monta(w, f: Fighter, c: Dictionary) -> void:
	var q: Fighter = f.cap_by
	c["lado"] = q.facing if is_instance_valid(q) else -f.facing
	c.spr.visible = false; c.spr.render_priority = 40
	if is_instance_valid(q) and q.model: q.model.show_fx("aura", false)
	if q == w.p1: w.stats.specials_hit += 1
	if c.kind == "udrink":
		var gs := []
		for n in UD_GARRAFAS:
			var g := Powers.sprite(n, 0.78 if n == "kv_garrafa" else 0.6); g.visible = false; c.node.add_child(g); gs.append(g)
		c["garrafas"] = gs
		var ds := []
		for n in UD_DRINKS:
			var g := Powers.sprite(n, 0.62); g.visible = false; g.render_priority = 42; c.node.add_child(g); ds.append(g)
		c["drinks"] = ds
	else:
		var gelo := Powers.sprite("kv_coqueteleira_gelo", float(w.CAP_INFO.chumana.h)); gelo.modulate.a = 0.0; gelo.position.z = 0.02; gelo.render_priority = 41
		c.spr.add_child(gelo); c["gelo"] = gelo


static func update(w, f: Fighter, c: Dictionary, dt: float) -> void:
	var q: Fighter = f.cap_by
	if not is_instance_valid(q) or q.model == null: return
	if c.kind == "udrink": _ultimo_drink(w, f, q, c, dt)
	else: _coqueteleira_humana(w, f, q, c, dt)


static func fim(w, f: Fighter, c_kind: String, mid: Vector3) -> void:
	var gelada := c_kind == "chumana"
	var p := mid + Vector3(0, 0.15, 0)
	w._popup("BRINDE GELADO!" if gelada else "SAIDEIRA!", GELO if gelada else OURO)
	for d in ([[GELO, "gelo", 3.4], [Color.WHITE, "glass", 3.0], [AGUA, "splash", 2.8], [GELO, "ring", 4.2], [Color(0.85, 0.9, 1.0), "star", 2.4]] if gelada \
			else [[ROSA, "splash", 3.2], [AGUA, "splash", 2.6], [OURO, "fire", 3.0], [Color(0.85, 0.97, 1.0), "glass", 2.8], [OURO, "ring", 4.2], [Color(1, 0.95, 0.7), "bubble", 2.6]]):
		w._power_burst(p, d[0], String(d[1]), float(d[2]), f.facing)
	w._power_burst(Vector3(mid.x, 0.06, 0.1), GELO if gelada else ROSA, "ring", 5.0, f.facing)
	for k in 3:
		w.get_tree().create_timer(0.07 * (k + 1)).timeout.connect(func():
			w._power_burst(p + Vector3((k - 1) * 0.6, 0.35 * k, 0), [GELO, Color.WHITE, AGUA][k] if gelada else [OURO, AGUA, ROSA][k], "glass" if gelada else "splash", 2.0, f.facing))
	w._screen_flash(0.55)
	Sfx.play("kv_explode", 1.0 if gelada else 0.85, 1.4); Sfx.play("thunder", 0.9, 0.9); Sfx.play("bottle", 1.2, 1.0); Sfx.play("crowd", 1.0, 0.8)
	w.shake = maxf(w.shake, 0.7)
	if not w.sim_mode:
		w.cam_punch = 0.45; w.slow = 0.35; w.slow_t = 0.4


static func _parceira(w, q: Fighter, c: Dictionary, dt: float, entra: float, sai: float) -> void:
	# a parceira (Milly) mixa atrás dele, como nos outros supremos
	var t: float = c.t; var lado := float(c.lado)
	var cfg := Apoio.de(q.char_id, "super", q.super_var) if Apoio.parceiro_na_luta(q) != "" and w.apoio_ligado else {}
	if t >= entra and not c.has("ap") and not cfg.is_empty():
		c["ap"] = Apoio.criar(String(cfg.quem), 0.01, w); c["ap_t"] = 0.0
		c["ap_x"] = clampf(q.pos.x - lado * 1.35, -Fighter.ARENA_HALF - 0.6, Fighter.ARENA_HALF + 0.6)
		w._power_burst(Vector3(c.ap_x, 0.5, 0.3), Color(0.95, 0.4, 1.0), "ring", 1.4, int(lado)); Sfx.play("scratch", 1.2, 0.6)
	if is_instance_valid(c.get("ap")):
		var ap: Fighter = c.ap
		c.ap_t = float(c.ap_t) + dt
		var ue := clampf(float(c.ap_t) / 0.2, 0.0, 1.0)
		ap.scale = Vector3.ONE * maxf(float(cfg.get("escala", 0.5)) * ue * (1.0 + 0.25 * sin(ue * PI)), 0.01)
		ap.model.dj = {"fase": "remix", "beat": fmod(t, 0.32) / 0.32, "vel": 0.5, "f": c.ap_t, "t": 0.0}
		Apoio.animar(ap, float(c.ap_x), -0.1, int(lado), dt)
		if int(t / 0.32) != int((t - dt) / 0.32) and t < sai: Sfx.play("beat", 1.1, 0.6)


## O ÚLTIMO DRINK DA CASA: bate o drink girando, garrafas voam em volta, lança uma sequência de drinks e fecha
## com a coqueteleira inchando em cima do adversário até a grande explosão de coquetel
static func _ultimo_drink(w, f: Fighter, q: Fighter, c: Dictionary, dt: float) -> void:
	var t: float = c.t; var lado := float(c.lado); var kx: float = q.pos.x - f.pos.x
	var sh: Sprite3D = c.spr; var m := maos(q) - Vector3(f.pos.x, 0, 0)
	var forca := clampf((t - UD_BATE) / (UD_LANCA - UD_BATE), 0.0, 1.0)
	sh.visible = true
	if t < UD_FINAL:
		sh.position = m + Vector3(0, -0.2 - 0.1 * forca, 0.4)   # as mãos na parte de cima: o rosto fica livre
		sh.rotation.z = -lado * (0.5 + 0.35 * sin(t * 24.0)) if t < UD_LANCA else -lado * 0.35
		sh.scale = Vector3.ONE * (clampf(t / 0.2, 0.0, 1.0) + 0.25 * forca)
		if t >= UD_LANCA:   # enquanto lança os drinks, a coqueteleira fica na outra mão
			var mb := q.model.sprite_point("hand_b")
			if mb != Vector3.INF: sh.position = sh.position.lerp(mb - Vector3(f.pos.x, -0.12, -0.4), clampf((t - UD_LANCA) / 0.15, 0.0, 1.0))
			sh.scale = Vector3.ONE * lerpf(1.25, 0.85, clampf((t - UD_LANCA) / 0.15, 0.0, 1.0))
	elif t < UD_COLA:
		var v := clampf((t - UD_FINAL) / (UD_COLA - UD_FINAL), 0.0, 1.0)
		var de: Vector3 = c.get_or_add("de", Vector3(kx, 2.2, 0.4))
		sh.position = de.lerp(Vector3(0, 1.75, 0.5), v) + Vector3(0, 1.5 * v * (1.0 - v) * 2.0, 0)
		sh.rotation.z = -lado * v * TAU * 2.0
		sh.scale = Vector3.ONE * lerpf(1.25, 1.5, v)
	else:
		var v := clampf((t - UD_COLA) / (UD_FIM - UD_COLA), 0.0, 1.0)
		sh.position = Vector3(sin(t * 70.0) * 0.05 * v, 1.75 + sin(t * 55.0) * 0.04 * v, 0.5)
		sh.rotation.z = sin(t * 48.0) * 0.22 * v
		sh.scale = Vector3.ONE * (1.5 + 1.5 * v * v + 0.12 * sin(t * 30.0) * v)
		sh.modulate = Color.WHITE.lerp(Color(1.0, 0.55, 0.35), v * (0.6 + 0.4 * sin(t * 36.0)))
	if t >= UD_BATE and t < UD_LANCA and int(t / 0.17) != int((t - dt) / 0.17):
		Sfx.play("kv_shake", 1.0 + 0.4 * forca, 1.0)
		w._power_burst(sh.global_position, [ROSA, AGUA, OURO][int(t * 7.0) % 3], "bubble", 0.7 + 0.5 * forca, int(lado))
	# garrafas voando em volta dele
	for k in UD_GARRAFAS.size():
		var g: Sprite3D = c.garrafas[k]
		var nasce := UD_VOA + 0.16 * k
		var some := UD_LANCA + UD_PASSO * k
		g.visible = t >= nasce and t < some
		if g.visible:
			var u := clampf((t - nasce) / 0.35, 0.0, 1.0)
			var an := t * (3.2 + 2.2 * forca) + k * TAU / 6.0
			g.position = Vector3(kx + cos(an) * 1.15 * u, 1.35 + 0.45 * sin(an * 1.0 + k) * u + 0.2 * u, sin(an) * 0.65)
			g.rotation.z = -an * 1.6; g.scale = Vector3.ONE * u; g.render_priority = 39 if sin(an) > 0.0 else -39
		if passou(t, dt, nasce):
			Sfx.play("bottle", 1.4 + 0.1 * k, 0.5); w._power_burst(Vector3(q.pos.x, 1.4, 0.3), OURO, "star", 0.8, int(lado))
		# cada garrafa vira um drink lançado no adversário
		var d: Sprite3D = c.drinks[k]
		var vd := (t - some) / 0.28
		d.visible = vd >= 0.0 and vd < 1.0
		if d.visible:
			d.position = Vector3(kx + lado * 0.5, 1.45, 0.45).lerp(Vector3(-lado * 0.12, 1.0 + 0.25 * (k % 3), 0.45), vd) + Vector3(0, 0.35 * sin(vd * PI), 0)
			d.rotation.z = -lado * vd * 7.0
		if passou(t, dt, some): Sfx.play("whoosh", 1.2 + 0.06 * k, 0.8)
		if passou(t, dt, some + 0.28):
			var pt := Vector3(f.pos.x, f.pos.y + 1.0 + 0.25 * (k % 3), 0.45)
			w._power_burst(pt, [AGUA, ROSA, OURO][k % 3], "splash", 1.5, int(lado)); w._power_burst(pt, Color(0.85, 0.97, 1.0), "glass", 1.1, int(lado))
			w._spark(pt, OURO, 1.2); f.model.set_flash(0.8, [AGUA, ROSA, OURO][k % 3]); w.shake = maxf(w.shake, 0.16 + 0.02 * k)
			Sfx.play("bottle", 0.95 + 0.07 * k, 0.9); Sfx.play("punch", 0.9 + 0.05 * k, 0.8)
	w._dr_uma(c, "p1", UD_VOA, func(): w._popup("SHAKE!", AGUA))
	w._dr_uma(c, "p2", UD_LANCA, func(): w._popup("OPEN BAR!", ROSA))
	w._dr_uma(c, "p3", UD_FINAL, func(): w._popup("O ÚLTIMO DRINK!", OURO); Sfx.play("whoosh", 0.7, 1.0))
	w._dr_uma(c, "p4", UD_COLA, func(): Sfx.play("special", 1.5, 0.9); Sfx.play("kv_fogo", 1.3, 0.7))
	_parceira(w, q, c, dt, UD_VOA + 0.4, UD_FINAL)


## SUPER COQUETELEIRA HUMANA: caminha até a coqueteleira gigante, comprime, traz ao peito com as duas mãos,
## sacode em círculos, ela congela, ele para, solta e só então ela explode e o adversário voa longe
static func _coqueteleira_humana(w, f: Fighter, q: Fighter, c: Dictionary, dt: float) -> void:
	var t: float = c.t; var lado := float(c.lado)
	var sh: Sprite3D = c.spr; var h: float = w.CAP_INFO.chumana.h
	var m := maos(q) - Vector3(f.pos.x, 0, 0)
	sh.visible = true
	var cai := pow(clampf(t / CH_CAIU, 0.0, 1.0), 2.0)
	w._dr_uma(c, "caiu", CH_CAIU, func():
		f.model.visible = false
		w._power_burst(Vector3(f.pos.x, 0.08, 0.2), Color(0.9, 0.9, 0.95), "ring", 3.4, int(lado)); w._power_burst(Vector3(f.pos.x, 0.3, 0.3), Color(0.8, 0.75, 0.65), "rock", 1.8, int(lado))
		Sfx.play("bell", 0.5, 0.9); Sfx.play("thunder", 0.8, 0.8); w.shake = maxf(w.shake, 0.55))
	# três apertos
	var u := clampf((t - CH_APERTA) / (CH_PEITO - CH_APERTA), 0.0, 1.0) * 3.0
	var passo := floorf(minf(u, 2.999)); var fr := smoothstep(0.3, 0.8, u - passo)
	var tam := lerpf(1.0, CH_TAM, clampf((passo + (fr if u < 3.0 else 1.0)) / 3.0, 0.0, 1.0))
	var ap := sin(clampf((u - passo - 0.15) / 0.75, 0.0, 1.0) * PI) if u > 0.0 and u < 3.0 else 0.0
	for k in 3:
		w._dr_uma(c, "ap%d" % k, CH_APERTA + (k + 0.4) * (CH_PEITO - CH_APERTA) / 3.0, func():
			Sfx.play("block", 0.6 + 0.15 * k, 1.1); Sfx.play("punch", 0.7 + 0.15 * k, 0.8); w.shake = maxf(w.shake, 0.28)
			w._power_burst(sh.global_position + Vector3(0, 0, 0.2), Color.WHITE, "ring", 2.4 - 0.4 * k, int(lado))
			if k == 0: w._popup("COMPRIME!", OURO))
	var chao := Vector3(0, h * 0.5 * tam + 6.0 * (1.0 - cai), 0.45)
	# junto do corpo: deitada na diagonal na altura do peito, entre as duas mãos (o rosto dele aparece)
	var peito := m + Vector3(0, -0.14, 0.4)
	var leva := smoothstep(0.0, 1.0, clampf((t - CH_PEITO) / (CH_SHAKE - CH_PEITO), 0.0, 1.0))
	var gira_z := -lado * 1.32 * leva
	sh.scale = Vector3(tam * (1.0 - 0.16 * ap), tam * (1.0 + 0.06 * ap), 1.0)
	if t < CH_SOLTA:
		var forca := clampf((t - CH_SHAKE) / 1.0, 0.0, 1.0) * (1.0 - clampf((t - CH_PARA + 0.12) / 0.12, 0.0, 1.0))
		sh.position = chao.lerp(peito, leva)
		sh.rotation.z = gira_z + forca * 0.3 * sin(t * 27.0) + (sin(t * 34.0) * 0.035 if t > CH_CAIU and t < CH_PEITO else 0.0)
		if forca > 0.0 and int(t / 0.17) != int((t - dt) / 0.17):
			Sfx.play("kv_shake", 0.8 + 0.25 * forca, 1.1); w.shake = maxf(w.shake, 0.09)
			w._power_burst(sh.global_position + Vector3(randf_range(-0.6, 0.6), randf_range(-0.3, 0.4), 0.2), GELO if t > CH_GELA else OURO, "bubble", 0.8, int(lado))
	else:
		# soltou: sai das mãos, flutua até a frente e treme antes de explodir
		var v := smoothstep(0.0, 1.0, clampf((t - CH_SOLTA) / 0.35, 0.0, 1.0))
		var de: Vector3 = c.get_or_add("de", sh.position)
		var tr := clampf((t - CH_SOLTA - 0.2) / 0.4, 0.0, 1.0)
		sh.position = de.lerp(Vector3(0.0, 1.15, 0.5), v) + Vector3(sin(t * 80.0) * 0.05 * tr, sin(t * 67.0) * 0.04 * tr, 0)
		sh.rotation.z = lerpf(-lado * 1.32, 0.0, v); sh.scale *= 1.0 + 0.14 * tr
	# congela aos poucos durante o shake; completa antes de ele parar
	var gelo := clampf((t - CH_GELA) / (CH_PARA - 0.15 - CH_GELA), 0.0, 1.0)
	c.gelo.modulate.a = gelo
	if gelo > 0.0 and gelo < 1.0 and int(t / 0.22) != int((t - dt) / 0.22):
		w._spark(sh.global_position + Vector3(randf_range(-0.7, 0.7), randf_range(-0.4, 0.5), 0.3), GELO, 0.9)
	w._dr_uma(c, "pega", CH_PEITO, func(): Sfx.play("whoosh", 0.7, 0.9))
	w._dr_uma(c, "shake", CH_SHAKE, func(): w._popup("SHAKE! SHAKE! SHAKE!", OURO))
	for k in 3: w._dr_uma(c, "fr%d" % k, CH_GELA + 0.6 * k, func(): Sfx.play("freeze", 0.8 + 0.2 * k, 0.8))
	w._dr_uma(c, "gelou", CH_PARA, func():
		w._popup("CONGELOU!", GELO); w._power_burst(sh.global_position + Vector3(0, 0, 0.3), GELO, "ring", 2.8, int(lado)); w._power_burst(sh.global_position, Color.WHITE, "star", 1.6, int(lado))
		Sfx.play("freeze", 0.6, 1.2); Sfx.play("bell", 1.6, 0.4))
	w._dr_uma(c, "solta", CH_SOLTA, func(): w._popup("SAÚDE!", OURO); Sfx.play("whoosh", 0.6, 1.0))
	_parceira(w, q, c, dt, CH_ANDA + 0.4, CH_PARA)


## câmera de cada momento: [alvo, distância]
static func camera(kind: String, t: float, kx: float, ox: float) -> Array:
	var meio := (kx + ox) * 0.5
	if kind == "udrink":
		if t < UD_LANCA - 0.1: return [Vector3(lerpf(kx, ox, 0.2), 1.4, 0), 4.1 - 0.25 * t]
		if t < UD_COLA: return [Vector3(meio, 1.35, 0), 4.9]
		return [Vector3(lerpf(kx, ox, 0.72), 1.4, 0), 4.2]
	if t < CH_APERTA - 0.2: return [Vector3(meio, 1.75, 0), 5.6]
	if t < CH_PEITO: return [Vector3(meio, 1.55, 0), 4.9]
	if t < CH_PARA: return [Vector3(lerpf(kx, ox, 0.12), 1.35, 0), 3.9 - 0.18 * (t - CH_PEITO)]
	return [Vector3(meio, 1.4, 0), 4.9]
