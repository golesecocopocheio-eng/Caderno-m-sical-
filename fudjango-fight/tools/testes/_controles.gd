extends Node
## Teste dos controles (etapa 2 do padrão 9), nos 28 lutadores, pelo mesmo caminho do toque na tela:
## cada botão responde no primeiro toque, dois botões juntos não se perdem (vale o mais forte),
## esquiva só com DEF e direção juntas, a 60 e a 30 quadros por segundo.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_controles.tscn   ->  "CONTROLES_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(id: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	p1 = fight.p1; p2 = fight.p2
	for i in 90: fight._process(1.0 / 60.0)


func zera(d := 3.0, en := 0.0) -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		if f.transformed: f._end_transform()
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.dodge_z = 0.0; f.dodge_cd = 0.0; f.buffer = ""; f.dir_hist = []
		f.cur_atk = {}; f.energy = 0.0; f.hits_done = 0; f.combo_done = []; f.jump_buf = 0.0; f.running = false
		f.def_cd = 0.0; f.def_t = 0.0; f.burst_cd = 0.0; f.block_press_t = 9.0; f.dir_t = 9.0
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0; fight.relogio = 0.0
	fight.touch.held = {}; fight.touch.pressed_now = {}
	for i in 6: fight._process(1.0 / 60.0)
	p1.energy = en


## Aperta os botões num quadro só e roda alguns quadros. Devolve o estado e o golpe.
func toca(botoes: Array, fps: float, quadros := 2) -> Array:
	for b in botoes: fight.touch.pressed_now[b] = true
	for i in quadros: fight._process(1.0 / fps)
	return [p1.state, p1.cur_name]


func _ready() -> void:
	for id in Elenco.ROSTER:
		monta(id)
		for fps in [60.0, 30.0]:
			var t := " (%d qps)" % int(fps)
			# cada botão responde no primeiro toque
			for par in [["a", "p1"], ["b", "hp"], ["x", "k1"], ["y", "k2"]]:
				zera(); var r := toca([par[0]], fps)
				chk(r[0] == "attack" and r[1] == par[1], "%s: botão %s deu %s%s" % [id, par[0], r, t])
			zera(3.0, 100.0); var u := toca(["ult"], fps)
			chk(u[0] in ["super", "special"], "%s: ULT com barra cheia deu %s%s" % [id, u, t])
			zera(4.0, 100.0); var sp := toca(["sp"], fps)
			chk(sp[0] in ["special", "super", "skill"] or p1.energy < 100.0, "%s: SP deu %s%s" % [id, sp, t])
			# dois botões juntos: vale o mais forte
			zera(); var ab := toca(["a", "b"], fps)
			chk(ab[1] == "hp", "%s: A+B juntos deu %s%s" % [id, ab, t])
			zera(); var xy := toca(["x", "y"], fps)
			chk(xy[1] == "k2", "%s: X+Y juntos deu %s%s" % [id, xy, t])
			zera(3.0, 100.0); var ua := toca(["ult", "a"], fps)
			chk(ua[0] in ["super", "special"], "%s: ULT+A com barra cheia deu %s%s" % [id, ua, t])
			zera(3.0, 0.0); var ua2 := toca(["ult", "a"], fps)
			chk(ua2[0] == "attack" and ua2[1] == "p1", "%s: ULT+A sem barra deu %s (o soco devia sair)%s" % [id, ua2, t])
		# esquiva: DEF e direção no mesmo toque -> esquiva; direção bem antes do DEF -> defesa
		zera()
		fight.touch.held["def"] = true; fight.touch.pressed_now["def"] = true
		fight.touch.stick_vec = Vector2(-1, 0); fight.touch.stick_touch = 0
		fight._process(1.0 / 60.0)
		chk(p1.state == "dodge", "%s: DEF + trás juntos deu %s" % [id, p1.state])
		zera()
		fight.touch.stick_vec = Vector2(-1, 0); fight.touch.stick_touch = 0
		for i in 6: fight._process(1.0 / 60.0)
		fight.touch.held["def"] = true; fight.touch.pressed_now["def"] = true
		fight._process(1.0 / 60.0)
		chk(p1.state == "block", "%s: andando para trás e depois DEF deu %s (devia defender)" % [id, p1.state])
		fight.touch.stick_vec = Vector2.ZERO; fight.touch.stick_touch = -1; fight.touch.held = {}
	fight.free()
	print("CONTROLES_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
