extends Node
## Arena de testes de mobilidade e combate (uso de desenvolvimento).
## Um lutador executa um roteiro completo; as poses-chave são salvas e um
## relatório de testes é gravado em <saida>_relatorio.txt.
## Uso: --screen=mobtest -- --mobchar=fujango --mobout=/tmp/mob [--mobvideo]

var f: Fighter
var dummy: Fighter
var cam: Camera3D
var lbl: Label
var t := 0.0
var fr := 0
var out := "/tmp/mob"
var video := false
var quick := false
var free := false
const DT := 1.0 / 30.0
var shots := []          # [tempo, rótulo]
var taken := {}
var report := []
var move_seen := {}
var close := false
var watch := {}          # teste de defesa em andamento
var slide_max := 0.0
var held := {}           # entradas mantidas: nome -> fim
var mark_x := 0.0
var combo_seq := []
var combo_t := 0.0
var combo_hits0 := 0
var far_hp := 0.0
var far_check := -1.0
var super_hp := 0.0
var super_check := -1.0
var combo_check := -1.0
var parried := false
var combo_max := 0
var far_log := ""

# roteiro: [tempo, ação]
const SCRIPT := [
	[0.5, "shot:Guarda (parado)"],
	[0.8, "walk:1:1.2"], [1.35, "shot:Andando"],
	[2.3, "walk:-1:0.9"], [2.8, "shot:Recuando"],
	[3.3, "run:1.1"], [3.95, "shot:Correndo"],
	[4.6, "jump:0"], [6.4, "jump:1"], [8.2, "jump:-1"],
	[9.9, "close"],
	[10.0, "punch"], [10.16, "punch"], [10.34, "kick"],
	[11.6, "fwd_punch"], [12.6, "down_punch"], [13.4, "kick"], [14.2, "down_kick"],
	[15.0, "jump:1"], [15.35, "kick"],
	[16.6, "test_high_block"], [17.8, "test_low_block"], [19.0, "test_low_standing"],
	[20.2, "dodge"], [20.32, "shot:Esquiva"],
	[20.7, "take_hit"],
	[21.0, "knockdown"], [21.35, "shot:Queda"], [21.9, "shot:No chão"], [22.12, "shot:Levantando"],
	[22.9, "shot:Guarda recuperada"],
	[23.3, "sweep"], [24.6, "special"],
	[26.4, "crouchwalk"], [26.9, "shot:Andando agachado"], [27.3, "crouchwalk_chk"], [27.5, "crouchwalk_end"],
	[27.7, "fastwalk"], [28.85, "shot:Caminhada acelerada"], [29.0, "fastwalk_end"],
	[29.4, "close"], [29.5, "elbow"], [29.75, "kick"], [30.6, "combo4"],
	[32.4, "parry_test"], [33.6, "far_whiff"], [34.6, "super"],
	[37.8, "victory"], [38.5, "shot:Vitória"], [38.9, "end"],
]
# golpes capturados no momento do impacto
const MOVES := {"p1": "Jab", "p2": "Cross (combo)", "k2": "Chute alto (combo)", "hp": "Gancho", "cp": "Uppercut",
	"k1": "Chute frontal", "lk": "Chute baixo", "jk": "Chute aéreo", "el": "Cotovelada", "kn": "Joelhada"}
const CLAW_NAMES := {"p1": "Arranhão rápido", "p2": "Arranhão de volta (combo)", "hp": "Arranhão duplo", "cp": "Garra agachado"}


func _input_test() -> void:
	# comandos de especial (↓↘→ etc.) e dois jogadores sem conflito
	var res := []
	var seqs := {"↓↘→ + SP": [[0, true], [1, true], [1, false]], "↓↙← + SP": [[0, true], [-1, true], [-1, false]],
		"→→ + SP": [[1, false], [0, false], [1, false]], "↓ + SP": [[0, true], [0, true], [0, true]], "SP parado": [[0, false], [0, false], [0, false]]}
	var expect := {"↓↘→ + SP": "projectile", "↓↙← + SP": "spin", "→→ + SP": "dash", "↓ + SP": "sweep", "SP parado": "projectile"}
	for nm in seqs.keys():
		var a := Fighter.new(); add_child(a); a.setup("fujango")
		var b := Fighter.new(); add_child(b); b.setup("curumim")
		a.opponent = b; b.opponent = a; a.reset_round(-1.5); b.reset_round(1.5); a.set_state("idle"); b.set_state("idle")
		a.energy = 100
		for st in seqs[nm]:
			a.inp.clear_presses(); a.inp.x = int(st[0]) * a.facing; a.inp.down = bool(st[1])
			for k in 3: a.step(DT); b.step(DT)
		a.inp.special = true
		a.step(DT)
		var got: String = a.cur_atk.get("kind", "-") if a.state == "special" else "nenhum (" + a.state + ")"
		res.append("comando %s -> %s  [%s]" % [nm, got, "OK" if got == expect[nm] else "FALHOU"])
		a.queue_free(); b.queue_free()
	# dois jogadores: cada controle mexe só no seu lutador
	var tc1 := TouchControls.new(); tc1.side = 0; add_child(tc1)
	var tc2 := TouchControls.new(); tc2.side = 1; add_child(tc2)
	tc1.size = Vector2(1280, 720); tc2.size = Vector2(1280, 720)
	tc1.pressed_now["a"] = true
	tc2.pressed_now["y"] = true
	var ok := tc1.was_pressed("a") and not tc1.was_pressed("y") and tc2.was_pressed("y") and not tc2.was_pressed("a")
	res.append("dois jogadores: botões separados por lado  [%s]" % ("OK" if ok else "FALHOU"))
	var t1 := tc1._mine(Vector2(100, 500)) and not tc1._mine(Vector2(1100, 500))
	var t2 := tc2._mine(Vector2(1100, 500)) and not tc2._mine(Vector2(100, 500))
	res.append("dois jogadores: toques separados por metade da tela  [%s]" % ("OK" if t1 and t2 else "FALHOU"))
	res.append("controle 1 -> J1 (dispositivo %d), controle 2 -> J2 (dispositivo %d)" % [tc1._joy_dev(), tc2._joy_dev()])
	for l in res: print(l)
	get_tree().quit()


func _power_sheet() -> void:
	# mostra os 28 poderes lado a lado (conferência visual)
	var ar := Arena.new(); add_child(ar); ar.build(false, "noite", "")
	var ids: Array = CharDB.ROSTER
	for i in ids.size():
		var pw := Powers.get_for(ids[i])
		var nd := Powers.build(pw.shape, pw.color, 1)
		add_child(nd)
		nd.position = Vector3((i % 7) * 1.25 - 3.75, 3.4 - (i / 7) * 1.05, 0)
		var lb := Label3D.new(); lb.text = CharDB.get_char(ids[i)].name; lb.font_size = 22; lb.pixel_size = 0.004
		lb.position = nd.position + Vector3(0, -0.42, 0); add_child(lb)
	cam = Camera3D.new(); add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.85, 6.4); cam.look_at(Vector3(0, 1.85, 0), Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out + "_poderes.jpg", 0.9)
	get_tree().quit()


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mobout="): out = a.split("=")[1]
	if "--powersheet" in OS.get_cmdline_user_args():
		set_process(false)
		_power_sheet()
		return
	if "--inputtest" in OS.get_cmdline_user_args():
		_input_test()
		set_process(false)
		return
	var cid := "fujango"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mobchar="): cid = a.split("=")[1]
		if a.begins_with("--mobout="): out = a.split("=")[1]
	video = "--mobvideo" in OS.get_cmdline_user_args()
	quick = "--mobquick" in OS.get_cmdline_user_args()
	var ar := Arena.new(); add_child(ar); ar.build(false, "sertao", "")
	f = Fighter.new(); add_child(f); f.setup(cid)
	dummy = Fighter.new(); add_child(dummy); dummy.setup("curumim")
	f.opponent = dummy; dummy.opponent = f
	f.struck.connect(func(_a, _d, res, _atk, _p): if far_check > 0: far_log += "%s:%s(%s) " % [f.cur_name, res, f.state])
	dummy.struck.connect(func(_a, _d, res, _atk, _p): if res == "parry": parried = true)
	f.reset_round(-2.5); dummy.reset_round(4.5)
	f.set_state("idle"); dummy.set_state("idle")
	cam = Camera3D.new(); cam.fov = 40; add_child(cam); cam.current = true
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 50, UI.ORANGE, true, 12); lbl.position = Vector2(30, 20); layer.add_child(lbl)
	report.append("RELATÓRIO DE TESTES — %s" % CharDB.get_char(cid).name)
	report.append("pulo: altura relativa %.2f, preparação %.2fs" % [f.jump_mul, Fighter.PREJUMP_T])


func _hold(n: String, dur: float) -> void:
	held[n] = t + dur


func _do(act: String) -> void:
	var p := act.split(":")
	var i := f.inp
	match p[0]:
		"shot": _shot_at(t, p[1])
		"walk": _hold("x%s" % p[1], float(p[2]))
		"run": _hold("run", float(p[1]))
		"jump":
			i.jump = true
			if p[1] != "0": _hold("x%s" % p[1], 0.12)
			var tf := 2.0 * Fighter.JUMP_V * f.jump_mul / Fighter.GRAVITY
			var nm: String = {"0": "parado", "1": "para frente", "-1": "para trás"}[p[1]]
			if not move_seen.has("jump" + p[1]):
				move_seen["jump" + p[1]] = true
				_shot_at(t + 0.05, "Pulo %s: preparação" % nm)
				_shot_at(t + Fighter.PREJUMP_T + 0.07, "Pulo %s: impulso" % nm)
				_shot_at(t + Fighter.PREJUMP_T + tf * 0.5, "Pulo %s: no ar" % nm)
				_shot_at(t + Fighter.PREJUMP_T + tf * 0.85, "Pulo %s: descendo" % nm)
				_shot_at(t + Fighter.PREJUMP_T + tf + 0.06, "Pulo %s: aterrissagem" % nm)
		"close":
			close = true
			f.pos.x = -1.0; f.facing = 1; dummy.pos.x = 0.25
		"punch": i.punch = true
		"kick": i.kick = true
		"fwd_punch":
			_hold("x1", 0.1); i.punch = true
		"down_punch":
			_hold("down", 0.3); i.punch = true
		"down_kick":
			_hold("down", 0.3); i.kick = true
		"test_high_block":
			_hold("block", 0.9); _defense_test("Defesa alta x jab", "punch", true)
		"test_low_block":
			_hold("block", 0.9); _hold("down", 0.9); _defense_test("Defesa baixa x chute baixo", "down_kick", true)
		"test_low_standing":
			_hold("block", 0.9); _defense_test("Defesa em pé x chute baixo (deve falhar)", "down_kick", false)
		"dodge":
			i.block = true; i.block_pressed = true; _hold("x-1", 0.1)
		"take_hit":
			f.set_state("idle"); f.receive_hit(dummy, Fighter.ATK.p2)
			_shot_at(t + 0.08, "Recebendo golpe")
			report.append("recebe golpe: estado %s" % f.state)
		"sweep":
			f.set_state("idle"); _hold("down", 0.3); i.down = true; i.special = true
			_shot_at(t + 0.34, "Rasteira")
		"special":
			f.set_state("idle"); f.energy = 100.0
			i.special = true
			_shot_at(t + 0.45, "Poder especial")
		"knockdown": f.receive_hit(dummy, Fighter.ATK.k2)
		"crouchwalk":
			f.set_state("idle"); close = false; dummy.pos.x = f.pos.x + 4.0
			mark_x = f.pos.x; _hold("down", 1.0); _hold("x1", 1.0)
		"crouchwalk_end":
			pass
		"crouchwalk_chk":
			var dxc := (f.pos.x - mark_x) * f.facing
			report.append("TESTE D — andar agachado: andou %.2f m  [%s]" % [dxc, "OK" if dxc > 0.3 and f.state == "crouch" else "FALHOU"])
		"fastwalk":
			mark_x = f.pos.x; _hold("x1", 1.3)
		"fastwalk_end":
			var v := absf(f.vel.x) / f.speed_mul
			report.append("TESTE A/B — caminhada acelerada: %.2f m/s (normal 3.00)  [%s]" % [v, "OK" if v > 3.6 and not f.running else "FALHOU"])
		"elbow":
			f.set_state("idle"); _hold("x1", 0.1); i.punch = true
		"combo4":
			close = true; f.set_state("idle"); f.pos.x = dummy.pos.x - 1.1 * f.facing; dummy.set_state("idle"); combo_max = 0; combo_seq = ["punch", "punch", "punch_h", "kick_h"]; combo_t = t; combo_hits0 = f.hits_done
			_shot_at(t + 0.75, "Combo de 4 golpes")
		"parry_test":
			# o adversário ataca e o lutador aperta DEFESA no último instante (contra-ataque)
			close = true; f.set_state("idle"); dummy.set_state("idle"); f.pos.x = dummy.pos.x - _gap() * f.facing
			watch = {"name": "TESTE G — contra-ataque (defesa no tempo certo)", "act": "punch", "fire": t + 0.05, "expect": true, "result": "", "parry": true}
		"far_whiff":
			close = false; f.set_state("idle"); dummy.set_state("idle"); f.pos.x = dummy.pos.x - 3.0 * f.facing
			far_hp = dummy.hp; i.punch = true; far_check = t + 0.5
		"super":
			close = false; free = true; f.set_state("idle"); dummy.set_state("idle"); f.pos.x = dummy.pos.x - 1.4 * f.facing
			dummy.hp = Fighter.MAX_HP; dummy.ko = false; dummy.invuln = 0.0
			f.energy = Fighter.MAX_EN; i.super_ = true; super_hp = dummy.hp; super_check = t + 2.8
			_shot_at(t + 0.6, "Supergolpe")
		"victory": f.set_state("victory")
		"end": _finish()


## distância de luta colada: corpos encostados, como o jogo deixa ficar
func _gap() -> float:
	return f.model.body_radius() + dummy.model.body_radius() + 0.1


func _defense_test(name: String, dummy_act: String, expect_block: bool) -> void:
	watch = {"name": name, "act": dummy_act, "fire": t + 0.2, "expect": expect_block, "result": ""}
	_shot_at(t + 0.45, name)


func _shot_at(tt: float, label: String) -> void:
	shots.append([tt, label])


func _apply_inputs() -> void:
	var i := f.inp
	i.x = 0; i.down = false; i.block = false
	for n in held.keys():
		if t > float(held[n]):
			held.erase(n); continue
		match n:
			"x1": i.x = f.facing
			"x-1": i.x = -f.facing
			"run":
				i.x = f.facing; f.running = true
			"down": i.down = true
			"block": i.block = true


func _process(_d: float) -> void:
	f.inp.clear_presses(); dummy.inp.clear_presses()
	dummy.inp.x = 0; dummy.inp.down = false; dummy.inp.block = false
	for ev in SCRIPT:
		if t >= float(ev[0]) and t < float(ev[0]) + DT:
			_do(ev[1])
	_apply_inputs()
	# combo: aperta o próximo botão quando o golpe atual chega na fase de recuperação
	if not combo_seq.is_empty() and f.state == "attack" and f._phase() >= 1.6 and t - combo_t > 0.05:
		var b: String = combo_seq.pop_front()
		if combo_seq.size() == 3: pass
		f.inp.set(b, true); combo_t = t
		if combo_seq.is_empty():
			combo_check = t + 0.9
	elif not combo_seq.is_empty() and combo_seq.size() == 4 and f.can_act():
		f.inp.set(combo_seq.pop_front(), true); combo_t = t
	if combo_check > 0 or not combo_seq.is_empty():
		combo_max = maxi(combo_max, dummy.combo_taken)
	if combo_check > 0 and t >= combo_check:
		combo_check = -1.0
		var n := combo_max
		report.append("TESTE F — combo de 4 golpes: %d acertos seguidos  [%s]" % [n, "OK" if n >= 4 else "FALHOU"])
	if far_check > 0 and t >= far_check:
		far_check = -1.0
		report.append("TESTE K — soco fora do alcance (3 m): %s  [%s]" % ["errou" if dummy.hp == far_hp else "acertou " + far_log + str(absf(dummy.pos.x - f.pos.x)), "OK" if dummy.hp == far_hp else "FALHOU"])
	if super_check > 0 and OS.has_environment("SUPDBG") and fr % 3 == 0:
		print("t=%.2f st=%s step=%d en=%.0f dx=%.2f dst=%s dinv=%.2f buf=%s" % [t, f.state, f.super_step, f.energy, (dummy.pos.x - f.pos.x) * f.facing, dummy.state, dummy.invuln, f.buffer])
	if super_check > 0 and t >= super_check:
		super_check = -1.0
		var dmg := super_hp - dummy.hp
		report.append("TESTE J — supergolpe: %.0f de dano  [%s]" % [dmg, "OK" if dmg > 100 else "FALHOU"])
	# adversário de teste
	if free:
		pass   # adversário parado onde está (teste do supergolpe)
	elif close:
		if dummy.can_act(): dummy.pos.x = f.pos.x + float(f.facing) * _gap()
	else:
		dummy.pos.x = maxf(dummy.pos.x, f.pos.x + 2.6)
	if watch and watch.result == "" and t >= float(watch.fire) and t < float(watch.fire) + DT:
		dummy.set_state("idle")
		if watch.get("parry", false):
			f.inp.block = true; f.inp.block_pressed = true; _hold("block", 0.4)
		if watch.act == "punch":
			dummy.inp.punch = true
		else:
			dummy.inp.down = true; dummy.inp.kick = true
	var before := _planted()
	f.step(DT); dummy.step(DT)
	_check_slide(before)
	if watch and watch.result == "" and t > float(watch.fire) + 0.7:
		watch.result = "o golpe não chegou"
		report.append("%s: %s  [FALHOU]" % [watch.name, watch.result])
	if watch and watch.result == "" and t > float(watch.fire) + 0.05:
		if watch.get("parry", false):
			if parried: watch.result = "contra-atacou"
			elif f.state in ["hitstun", "knockdown"]: watch.result = "levou o golpe"
			elif f.state == "blockstun": watch.result = "só defendeu"
		elif f.state == "blockstun": watch.result = "defendeu"
		elif f.state in ["hitstun", "knockdown"]: watch.result = "levou o golpe"
		if watch.result != "":
			var ok: bool = (watch.result in ["defendeu", "contra-atacou"]) == bool(watch.expect)
			report.append("%s: %s  [%s]" % [watch.name, watch.result, "OK" if ok else "FALHOU"])
	# captura do impacto de cada golpe
	if f.state == "special" and not move_seen.has("sp_" + String(f.cur_atk.get("kind", ""))):
		move_seen["sp_" + String(f.cur_atk.get("kind", ""))] = true
		report.append("especial %s: executado" % f.cur_atk.get("kind", ""))
	if f.state == "attack" and MOVES.has(f.cur_name) and not move_seen.has(f.cur_name) and f._phase() >= 1.0:
		move_seen[f.cur_name] = true
		var nm: String = MOVES[f.cur_name]
		if f.char_id in Fighter.CLAW_USERS and CLAW_NAMES.has(f.cur_name): nm = CLAW_NAMES[f.cur_name]
		_shot_at(t, nm)
		report.append("golpe %s (%s): executado" % [f.cur_name, MOVES[f.cur_name]])
	t += DT; fr += 1
	var fy := f.pos.y * 0.6
	cam.position = Vector3(f.pos.x + 0.4 * f.facing, 1.2 + fy, 4.8)
	cam.look_at(Vector3(f.pos.x + 0.4 * f.facing, 0.95 + fy, 0), Vector3.UP)
	if quick:
		return   # modo rápido (sem imagens): só o relatório
	if video:
		if fr % 2 == 0:
			await RenderingServer.frame_post_draw
			var im2 := get_viewport().get_texture().get_image()
			im2.resize(640, 360)
			im2.save_jpg("%s_v%04d.jpg" % [out, fr / 2], 0.8)
		return
	for s in shots:
		if not taken.has(s[1]) and t >= float(s[0]):
			taken[s[1]] = true
			lbl.text = s[1]
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.save_jpg("%s_%02d.jpg" % [out, taken.size() - 1], 0.85)
			break


func _planted() -> Dictionary:
	var r := {}
	if f.model and f.model.rigged:
		for k in ["f", "b"]:
			var ft: Dictionary = f.model.feet.get(k, {})
			if not ft.is_empty() and not ft.stepping and not is_nan(float(ft.planted)):
				r[k] = float(ft.planted)
	return r


func _check_slide(before: Dictionary) -> void:
	# pé apoiado não pode deslizar enquanto não está dando passo
	var now := _planted()
	for k in before.keys():
		if now.has(k) and f.state in ["idle", "walk", "crouch", "block"]:
			slide_max = maxf(slide_max, absf(float(now[k]) - float(before[k])))


func _finish() -> void:
	report.append("deslizamento máximo de pé apoiado (andando/parado): %.4f m" % slide_max)
	report.append("capturas: %d" % taken.size())
	var fa := FileAccess.open(out + "_relatorio.txt", FileAccess.WRITE)
	for l in report: fa.store_line(l)
	fa.close()
	for l in report: print(l)
	get_tree().quit()
