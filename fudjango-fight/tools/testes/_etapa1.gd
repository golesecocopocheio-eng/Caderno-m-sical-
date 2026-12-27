extends Node
## Testes da Etapa 1 (combate), nos 27 lutadores: golpe sem saída, ULT/SP sem energia, defesa andando,
## alcance próprio dos golpes, pulo durante o golpe e combos exclusivos.
## godot --headless --path . --fixed-fps 60 tools/testes/_etapa1.tscn
const DT := 1.0 / 60.0
const BTN := ["punch", "punch_h", "kick", "kick_h"]
const NM := {"punch": "A", "punch_h": "B", "kick": "X", "kick_h": "Y"}
const MAX_SEQ := 12        # golpes seguidos sem poder agir
var fight; var p1: Fighter; var p2: Fighter
var ok := {}; var ruim := {}; var falhas := []
var combo_ok := false


func anota(t: String, certo: bool, txt: String) -> void:
	ok[t] = int(ok.get(t, 0)) + (1 if certo else 0); ruim[t] = int(ruim.get(t, 0)) + (0 if certo else 1)
	if not certo: falhas.append("%s: %s" % [t, txt])


func monta(id: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	fight.sim_mode = true; fight.p1_ai = null; fight.training = false
	p1 = fight.p1; p2 = fight.p2; p2.training_dummy = false
	p1.power_event.connect(func(_f, k, _t): if k == "combo": combo_ok = true)


func zera(d: float, en := 0.0) -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		if f.transformed: f._end_transform()
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 100000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.def_t = 0.0; f.def_cd = 0.0; f.stun_t = 0.0; f.dodge_z = 0.0; f.dodge_cd = 0.0
		f.buffer = ""; f.dir_hist = []; f.anim_t += 5.0; f.cur_atk = {}; f.running = false; f.cinematic = false; f.super_victim = false
		f.mix_t = 0.0; f.cap_kind = ""; f.burst_cd = 0.0; f.energy = 0.0; f.hits_done = 0; f.combo_done = []
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
	for i in 20: passo()
	p1.energy = en


func passo() -> void:
	p1.step(DT); p2.step(DT); fight._separate(); fight._update_projectiles(DT)
	p1.inp.clear_presses(); p2.inp.clear_presses()


## Aperta os botões sem parar; o adversário leva o 1º golpe e depois segura DEF (agachado contra golpe baixo).
## Devolve [maior sequência, segundos presos, contra-atacou].
func pressao(botoes: Array, extra := "", semente := 0, revida := false) -> Array:
	zera(1.1)
	var rng := RandomNumberGenerator.new(); rng.seed = semente
	var n := 0; var maior := 0; var t := 0.0; var preso := 0.0; var bateu := false
	for i in 900:
		if i % 5 == 0:
			p1.inp.set(botoes[rng.randi() % botoes.size()] if semente > 0 else botoes[(i / 5) % botoes.size()], true)
			if semente > 0: p1.inp.down = rng.randf() < 0.3
		if extra != "" and i % 5 == 2: p1.inp.set(extra, true)
		p1.energy = minf(p1.energy, 15.0)
		var baixo: bool = p1.state == "attack" and p1.cur_atk.get("low", false)
		p2.inp.block = maior > 0 and not revida; p2.inp.down = p2.inp.block and baixo
		if revida and maior > 0 and p2.can_act(): p2.inp.punch = true
		var h := p2.hp; var antes := p2.state
		passo()
		if p2.state == "attack": bateu = true
		if p2.state in ["hitstun", "stagger"]: t += DT
		else:
			t = 0.0
			# 5.10.36: defendeu, caiu ou ficou livre = a sequência acabou. Sem isto, a tontura da quebra de guarda (que
			# vem depois de defender, sem tirar vida) emendava a contagem com a sequência de antes da defesa
			if p2.state in ["idle", "walk", "crouch", "block", "blockstun", "knockdown", "getup"]: n = 0
		preso = maxf(preso, t)
		if p2.hp < h - 0.01:
			n = n + 1 if antes in ["hitstun", "stagger"] else 1
			maior = maxi(maior, n)
	return [maior, preso, bateu]


func alcance(b: String, sem_bonus := false) -> float:
	var melhor := 0.0
	for k in range(9, 40):
		var d := k * 0.1
		zera(d); p1.inp.set(b, true); var h := p2.hp
		for i in 60:
			passo()
			if sem_bonus and p1.state == "attack": p1.cur_atk.reach = Fighter.ATK[p1.cur_name].reach + CombatData.ajuste(p1.char_id, "alcance", 0.0)   # sem o bônus do golpe, com o ajuste do lutador
			if p2.hp < h: break
		if p2.hp < h: melhor = d
	return melhor


func _ready() -> void:
	await get_tree().process_frame
	var so := OS.get_environment("SO")
	for id in (Elenco.ROSTER if so == "" else [so]):
		monta(id)
		var linha := []
		# 1 golpe sem saída
		var pior := 0; var pt := 0.0
		var casos := [["punch"], ["punch_h"], ["kick"], ["kick_h"], ["punch", "kick"], ["punch_h", "kick"], ["punch", "punch_h"], ["punch", "kick_h"]]
		for c in casos:
			for ex in ["", "super_", "special"]:
				var r := pressao(c, ex)
				anota("1 sem saida (defesa)", r[0] <= MAX_SEQ and r[1] < 4.0, "%s %s+%s %d golpes %.1f s" % [id, c, ex, r[0], r[1]])
				if r[0] > pior: pior = r[0]
				pt = maxf(pt, r[1])
			anota("1 contra-ataque", pressao(c, "", 0, true)[2], "%s %s nunca conseguiu bater" % [id, c])
		for s in 6:
			var r := pressao(BTN, ["", "super_", "special"][s % 3], s + 1)
			anota("1 sem saida (botoes ao acaso)", r[0] <= MAX_SEQ and r[1] < 4.0, "%s ao acaso %d: %d golpes %.1f s" % [id, s, r[0], r[1]])
			if r[0] > pior: pior = r[0]
			pt = maxf(pt, r[1])
		linha.append("pior %d golpes/%.1f s" % [pior, pt])
		# 2 ULT/SP
		for b in ["super_", "special"]:
			for en in [0.0, 100.0]:
				zera(1.1); p1.inp.punch = true
				var i := 0
				while p1.hits_done == 0 and i < 60:
					passo(); i += 1
				p1.energy = en
				var e0 := p1.energy
				for j in 5:
					p1.inp.set(b, true); passo()
				if en == 0.0:
					anota("2 sem energia nao cancela", p1.state == "attack", "%s %s -> %s" % [id, b, p1.state])
				else:
					anota("2 com energia sai", p1.state in ["special", "super"] and p1.energy < e0, "%s %s -> %s" % [id, b, p1.state])
		# 3 defesa andando
		for x in [-1, 1]:
			zera(2.2); p1.inp.x = x
			for i in 15: passo()
			p1.inp.block = true; p1.inp.block_pressed = true; passo()
			var s := p1.state
			for i in 5: passo()
			anota("3 defende andando", s == "block" and p1.state == "block", "%s dir %d -> %s" % [id, x, s])
		zera(1.2); p1.inp.x = -1
		for i in 12: passo()
		p1.inp.block = true; p1.inp.block_pressed = true
		for i in 14: passo()
		p2.pos.x = p1.pos.x + 1.1; p2.inp.punch_h = true
		var h1 := p1.hp; var bl := false
		for i in 50:
			passo(); bl = bl or p1.state == "blockstun"
		anota("3 golpe defendido andando", bl and p1.hp >= h1 - 0.01, "%s vida %.0f" % [id, p1.hp - h1])
		zera(2.2); p1.inp.block = true; p1.inp.block_pressed = true; p1.inp.x = -1; passo()
		anota("3 esquiva continua", p1.state == "dodge", "%s -> %s" % [id, p1.state])
		# 4 alcance
		var al := []
		for i in 4:
			var bonus := float(p1.kit.n[i][1].get("reach", 0.0))
			if bonus == 0.0: continue
			var com := alcance(BTN[i]); var sem := alcance(BTN[i], true)
			al.append("%s %+.2f: %.1f->%.1f" % [NM[BTN[i]], bonus, sem, com])
			anota("4 alcance", (com > sem) if bonus > 0 else (com < sem), "%s %s bonus %+.2f: %.1f -> %.1f" % [id, NM[BTN[i]], bonus, sem, com])
		linha.append("alcance " + ", ".join(al) if al.size() > 0 else "sem ajuste de alcance")
		# 5 pulo
		for b in BTN:
			zera(4.0); p1.inp.set(b, true)
			for i in 6: passo()
			var em: bool = p1.state == "attack"
			p1.inp.jump = true
			var completo := 0.0; var pulou := false
			for i in 80:
				if p1.state == "attack": completo = p1.state_t
				passo(); pulou = pulou or p1.state == "jump"
			anota("5 pulo no golpe", em and pulou, "%s %s" % [id, NM[b]])
		zera(4.0); p1.inp.jump = true; passo(); passo(); passo(); passo(); passo()
		anota("5 pulo normal", p1.state == "jump", id)
		# 6 combo exclusivo
		combo_ok = false
		for d in [0.9, 1.1, 1.3]:
			for ritmo in [2, 4, 6]:
				if combo_ok: break
				zera(d)
				var seq: Array = p1.kit.combo.seq; var k := 0; var uid = null
				var esp := 0
				for i in 160:
					if k == 0 or (k < seq.size() and p1.state == "attack" and p1.hits_done > 0 and p1.buffer == "" and p1.combo_done.size() == k):
						esp += 1
						if k == 0 or esp >= ritmo:
							p1.inp.set(seq[k], true); k += 1; esp = 0
					passo()
		anota("6 combo exclusivo sai", combo_ok, id)
		print("%-10s %s" % [id, " | ".join(linha)])
	print("---- RESULTADO")
	var tot := 0; var tr := 0
	for t in ok:
		print("%-32s ok %d  falhas %d" % [t, ok[t], ruim[t]]); tot += ok[t]; tr += ruim[t]
	print("---- FALHAS")
	for f in falhas.slice(0, 60): print(f)
	print("ETAPA1_RESULT ok=%d falhas=%d" % [tot, tr])
	get_tree().quit(1 if tr > 0 else 0)
