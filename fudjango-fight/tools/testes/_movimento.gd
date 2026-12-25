extends Node
## Demonstração de movimento (para comparar antes/depois): um lutador (CHAR) faz uma sequência fixa
## de comandos (parado, anda, socos, chutes, recua, pula, agacha, apanha, cai e levanta) contra um
## boneco parado. Grave com: CHAR=kelvin --write-movie /tmp/m/f.png --fixed-fps 30
## Cada lutador e cada versão do jogo recebem exatamente os mesmos comandos.
var f: Fighter
var d: Fighter
var t := 0.0
var lbl: Label
var cam: Camera3D
# [início, comando]
const ROTEIRO := [
	[0.0, "parado"], [1.6, "anda"], [2.45, "parado"], [3.7, "p1"], [4.25, "p2"], [4.9, "hp"],
	[5.8, "k1"], [6.6, "k2"], [7.6, "recua"], [8.45, "parado"], [9.2, "pulo"], [10.6, "agacha"],
	[11.5, "parado"], [11.8, "leve"], [12.6, "forte"], [13.6, "queda"], [17.2, "fim"],
]
const FIM := 17.2

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(30, 8); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.62, 0.48, 0.33); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fl.material_override = fm; add_child(fl)
	var cid := OS.get_environment("CHAR") if OS.get_environment("CHAR") != "" else "kelvin"
	var did := OS.get_environment("DUMMY") if OS.get_environment("DUMMY") != "" else "curumim"
	f = Fighter.new(); add_child(f); f.setup(cid)
	d = Fighter.new(); add_child(d); d.setup(did)
	f.opponent = d; d.opponent = f
	f.reset_round(-2.2); d.reset_round(2.4)
	f.set_state("idle"); d.set_state("idle")
	cam = Camera3D.new(); cam.fov = 30; add_child(cam); cam.current = true
	_cam()
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 30, UI.ORANGE, true, 8); lbl.position = Vector2(20, 10); layer.add_child(lbl)

func _cmd() -> String:
	var c := "parado"
	for r in ROTEIRO:
		if t >= float(r[0]): c = r[1]
	return c

var feito := {}
func _uma_vez(k: String) -> bool:
	if feito.has(k): return false
	feito[k] = true; return true

func _process(dt):
	t += dt
	if t >= FIM:
		if mede: _relatorio()
		get_tree().quit(); return
	var c := _cmd()
	lbl.text = "%s  —  %s" % [f.char_id, c]
	if OS.has_environment("DBG") and int(t * 30) % 15 == 0: print("%.2f %s fx=%.2f fy=%.2f dx=%.2f face=%d st=%s" % [t, c, f.pos.x, f.pos.y, d.pos.x, f.facing, f.state])
	f.inp.clear_presses(); d.inp.clear_presses()
	f.inp.x = 0; f.inp.down = false
	match c:
		"anda": f.inp.x = f.facing
		"recua": f.inp.x = -f.facing
		"agacha": f.inp.down = true
		"pulo": if _uma_vez("pulo"): f.inp.jump = true; f.inp.x = f.facing
		"p1": if _uma_vez(c): f.inp.punch = true
		"p2": if _uma_vez(c): f.inp.punch = true
		"hp": if _uma_vez(c): f.inp.punch_h = true
		"k1": if _uma_vez(c): f.inp.kick = true
		"k2": if _uma_vez(c): f.inp.kick_h = true
		"leve": if _uma_vez(c): f.receive_hit(d, Fighter.ATK["p1"])
		"forte": if _uma_vez(c): f.receive_hit(d, Fighter.ATK["hp"])
		"queda": if _uma_vez(c): f.receive_hit(d, Fighter.ATK["k2"])
	if c == "pulo" and t > 9.25: f.inp.x = 0
	f.step(dt); d.step(dt)
	# o boneco fica no lugar (só para servir de alvo)
	d.pos.x = 2.4
	# ninguém sai do quadro
	f.pos.x = clampf(f.pos.x, -3.6, 1.5)
	_cam()
	if mede: _mede(c, dt)

# ---- medidas (MEDE=1, sem tela): afundar/flutuar na queda, abertura das pernas, trancos
var mede := OS.has_environment("MEDE")
var afunda := 0.0; var flutua := 0.0; var abre := 0.0; var abre_parado := 0.0; var costas := 0.0; var tronco_min := INF; var tronco_max := -INF
var prev := {}; var prev2 := {}; var tranco := {}; var nt := {}
func _mede(c: String, dt: float) -> void:
	var m: FighterModel = f.model
	var h: float = m.sprite_h
	var chao: float = f.global_position.y
	var lo: float = _baixo(m, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])   # contorno de verdade (sem folga)
	if f.state in ["knockdown", "getup"] and f.on_ground() and lo != INF:
		afunda = maxf(afunda, chao - lo)
		if OS.has_environment("AFUNDA") and chao - lo > 0.02: print("AFUNDA t=%.2f st=%s st_t=%.2f cm=%.1f" % [t, f.state, f.state_t, (chao - lo) * 100.0])
		if f.state == "knockdown" and f.state_t > 0.6:
			flutua = maxf(flutua, lo - chao)
			# costas: o ponto mais baixo do tronco, da cabeça e do quadril (deitado deve encostar)
			costas = maxf(costas, _baixo(m, [0, 1, 2]) - chao)
			var tb := _costas(m) - chao
			tronco_min = minf(tronco_min, tb); tronco_max = maxf(tronco_max, tb)
	var fa: Vector3 = m.sprite_point("foot_f"); var fb: Vector3 = m.sprite_point("foot_b")
	if f.state == "walk":
		abre = maxf(abre, absf(fa.x - fb.x) / h)
		if OS.has_environment("PASSO"): print("PASSO t=%.2f vel=%.2f abre=%.2f pf=%s pb=%s" % [t, f.vel.x, absf(fa.x - fb.x) / h, m.feet.f.stepping, m.feet.b.stepping])
	if f.state == "idle" and c == "parado":
		abre_parado = absf(fa.x - fb.x) / h
	# tranco: variação da aceleração das partes do corpo (cabeça, quadril, mãos) fora dos golpes
	for k in ["head", "hips", "hand_f", "hand_b", "foot_f", "foot_b"]:
		var p: Vector3 = m.sprite_point(k) - Vector3(f.pos.x, 0, 0)
		if prev.has(k) and prev2.has(k) and f.state in ["idle", "walk", "intro", "crouch", "getup"]:
			var acc: Vector3 = (p - 2.0 * prev[k] + prev2[k]) / (dt * dt)
			var grupo: String = f.state + ("_pes" if k.begins_with("foot") else ("_maos" if k.begins_with("hand") else "_corpo"))
			tranco[grupo] = float(tranco.get(grupo, 0.0)) + acc.length() / h
			nt[grupo] = int(nt.get(grupo, 0)) + 1
		prev2[k] = prev.get(k, p); prev[k] = p

func _baixo(m: FighterModel, ossos: Array) -> float:
	var lo := INF
	for hp in m.hull:
		var b: int = hp[1]
		if not (b in ossos) or b >= m.last_bones.size(): continue
		var p2: Vector2 = (m.last_bones[b] as Transform2D) * (hp[0] as Vector2)
		lo = minf(lo, (m.quad.global_transform * Vector3(-p2.x if m.flip_now else p2.x, p2.y, 0.0)).y)
	return lo

## ponto mais baixo das costas/cabeça (sem a frente do corpo e sem capa/objeto atrás, quando o jogo sabe separar)
func _costas(m: FighterModel) -> float:
	var lo := INF
	for hp in m.hull:
		var b: int = hp[1]
		if not (b in [0, 1, 2]) or b >= m.last_bones.size(): continue
		if m.has_method("_folga_extra") and m._folga_extra(hp) > 0.0: continue
		var p2: Vector2 = (m.last_bones[b] as Transform2D) * (hp[0] as Vector2)
		lo = minf(lo, (m.quad.global_transform * Vector3(-p2.x if m.flip_now else p2.x, p2.y, 0.0)).y)
	return lo

func _relatorio() -> void:
	var tr := ""
	for g in tranco.keys():
		tr += " tranco_%s=%.2f" % [g, float(tranco[g]) / maxf(float(nt[g]), 1.0)]
	print("MOV_RESULT %s afunda_cm=%.1f flutua_cm=%.1f costas_no_ar_cm=%.1f costas_chao_cm=%.1f..%.1f pernas_abertas=%.2f parado=%.2f%s" % [f.char_id, afunda * 100.0 * 1.9 / f.model.sprite_h, flutua * 100.0 * 1.9 / f.model.sprite_h, costas * 100.0 * 1.9 / f.model.sprite_h, tronco_min * 100.0 * 1.9 / f.model.sprite_h, tronco_max * 100.0 * 1.9 / f.model.sprite_h, abre, abre_parado, tr])

func _cam():
	cam.position = Vector3(-0.3, 1.3, 8.6); cam.look_at(Vector3(-0.3, 1.0, 0), Vector3.UP)
