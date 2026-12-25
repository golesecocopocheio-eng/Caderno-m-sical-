extends Node
## Teste do combate moderno (etapa 3 do padrão 9), nos 28 lutadores:
## golpe médio (frente + A, frente + X), contra-golpe (acertar quem está preparando um golpe)
## e punição (acertar quem está se recuperando de um golpe).
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_combate.tscn   ->  "COMBATE_RESULT ok=N falhas=M"
const DT := 1.0 / 60.0
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter
var eventos := []


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(id: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false); fight.sim_mode = true
	p1 = fight.p1; p2 = fight.p2; p2.training_dummy = false
	for f in [p1, p2]:
		f.cd = f.cd.duplicate(); f.cd.chaos = 0.0
		f.power_event.connect(func(ff, k, _t): eventos.append([ff, k]))


func zera(d: float) -> void:
	for f in [p1, p2]:
		if f.transformed: f._end_transform()
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.dodge_z = 0.0; f.buffer = ""; f.dir_hist = []
		f.cur_atk = {}; f.energy = 0.0; f.hits_done = 0; f.combo_done = []; f.jump_buf = 0.0; f.running = false
		f.def_t = 0.0; f.anim_t += 5.0
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
	eventos.clear()
	for i in 10: passo()


func passo() -> void:
	p1.step(DT); p2.step(DT); fight._separate(); fight._update_projectiles(DT)
	p1.inp.clear_presses(); p2.inp.clear_presses()


func teve(k: String) -> bool:
	for e in eventos:
		if e[0] == p1 and e[1] == k: return true
	return false


func _ready() -> void:
	for id in Elenco.ROSTER:
		monta(id)
		# golpe médio: frente + A longe = soco médio; frente + X longe = chute médio, mais forte que o X parado
		zera(4.0); p1.inp.x = 1; passo(); p1.inp.punch = true; passo()
		chk(p1.cur_name == "p2" and p1.cur_atk.get("medio", false), "%s: frente + A deu %s" % [id, p1.cur_name])
		zera(4.0); p1.inp.punch = true; passo()
		chk(p1.cur_name == "p1", "%s: A parado deu %s" % [id, p1.cur_name])
		zera(4.0); p1.inp.kick = true; passo(); var leve: float = p1.cur_atk.dmg
		zera(4.0); p1.inp.x = 1; passo(); p1.inp.kick = true; passo()
		chk(p1.cur_name == "k1" and p1.cur_atk.get("medio", false) and float(p1.cur_atk.dmg) > leve, "%s: frente + X deu %s dano %.0f (X parado %.0f)" % [id, p1.cur_name, float(p1.cur_atk.get("dmg", 0)), leve])
		# contra-golpe: o adversário começa o soco forte (B) e leva o A no meio da preparação
		var achou := false
		for d in [1.0, 1.2, 1.4]:
			zera(d); p2.inp.punch_h = true; passo()
			p1.inp.punch = true
			var h := p2.hp
			for i in 30:
				passo()
				if p2.hp < h: break
			if teve("contragolpe"): achou = true; break
		chk(achou, "%s: contra-golpe não saiu" % id)
		# punição: o adversário erra o chute forte (Y) de longe e leva o golpe na recuperação
		zera(3.2); p2.inp.kick_h = true; passo()
		while p2.state == "attack" and p2._phase() < 2.05: passo()
		p1.pos.x = p2.pos.x - 1.0
		p1.inp.punch = true
		for i in 20: passo()
		chk(teve("punicao"), "%s: punição não saiu (estado do adversário %s)" % [id, p2.state])
		# golpe normal num adversário parado não é contra-golpe nem punição
		zera(1.1); p1.inp.punch = true
		for i in 20: passo()
		chk(not teve("contragolpe") and not teve("punicao") and p2.hp < 1000.0, "%s: soco normal virou %s" % [id, eventos])
	fight.free()
	print("COMBATE_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
