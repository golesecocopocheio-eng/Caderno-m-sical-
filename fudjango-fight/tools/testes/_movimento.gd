extends Node
## Teste do movimento (etapa 5 do padrão 9), nos 28 lutadores, pelo caminho do toque:
## recuo rápido (trás, trás), andar para trás normal continua igual, e reação ao impacto
## proporcional à força do golpe (golpe forte empurra e segura mais que o fraco), a 60 e 30 quadros.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_movimento.tscn   ->  "MOVIMENTO_RESULT ok=N falhas=M"
const DT := 1.0 / 60.0
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(id: String, op: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "training", "player": id, "opponent": op, "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	p1 = fight.p1; p2 = fight.p2
	for f in [p1, p2]:
		f.cd = f.cd.duplicate(); f.cd.chaos = 0.0
	for i in 90: fight._process(DT)


func zera(d := 4.0) -> void:
	for f in [p1, p2]:
		if f.transformed: f._end_transform()
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.dodge_z = 0.0; f.buffer = ""; f.dir_hist = []
		f.cur_atk = {}; f.energy = 0.0; f.hits_done = 0; f.combo_done = []; f.running = false
		f.prev_dir = 0; f.last_back_tap = -9.0; f.last_fwd_tap = -9.0
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0; fight.relogio = 0.0
	fight.touch.held = {}; fight.touch.pressed_now = {}; fight.touch.stick_vec = Vector2.ZERO; fight.touch.stick_touch = -1
	for i in 5: fight._process(DT)


func dir(x: float, segundos: float, fps: float) -> void:
	fight.touch.stick_vec = Vector2(x, 0); fight.touch.stick_touch = 0 if x != 0.0 else -1
	for i in int(round(segundos * fps)): fight._process(1.0 / fps)


func _ready() -> void:
	for id in Elenco.ROSTER:
		monta(id, "fabio" if id != "fabio" else "leo")
		for fps in [60.0, 30.0]:
			var t := " (%d qps)" % int(fps)
			# trás, trás: recuo rápido
			zera(); var x0: float = p1.pos.x
			dir(-1, 0.1, fps); dir(0, 0.1, fps); dir(-1, 0.04, fps)
			chk(p1.state == "recuo", "%s: trás, trás deu %s%s" % [id, p1.state, t])
			dir(0, 0.4, fps)
			var andou: float = x0 - p1.pos.x
			chk(andou > 0.8 and andou < 2.0, "%s: recuo andou %.2f m%s" % [id, andou, t])
			chk(p1.state == "idle", "%s: depois do recuo ficou %s%s" % [id, p1.state, t])
			# segurar para trás: anda normal, sem recuo
			zera(); x0 = p1.pos.x
			dir(-1, 0.5, fps)
			chk(p1.state == "walk", "%s: segurando trás deu %s%s" % [id, p1.state, t])
		# reação proporcional: golpe forte (82) empurra e segura mais que o fraco (38), batendo este lutador
		var r := []
		for dano in [38.0, 82.0]:
			zera(1.1)
			var golpe := {"dmg": dano, "hitstun": 0.4, "push": 1.8, "hy": 1.2, "limb": "hand_n", "uid": 1, "mid": "teste"}
			p2.receive_hit(p1, golpe)
			r.append([absf(p2.vel.x), p2.stun_t])
		chk(r[1][0] > r[0][0] * 1.2 and r[1][1] > r[0][1], "%s: forte empurrou %.2f e segurou %.2f; fraco %.2f e %.2f" % [id, r[1][0], r[1][1], r[0][0], r[0][1]])
	fight.free()
	print("MOVIMENTO_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
