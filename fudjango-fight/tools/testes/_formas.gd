extends Node
## Formas do Gato Negro e do Rato Poderoso: alcance de cada golpe (m) dos dois lados, se acerta colado,
## se nada entra no chão e se a transformação vai e volta sem trocar a arte normal. FORMAS_RESULT.
const DT := 1.0 / 60.0
var fight; var p1: Fighter; var p2: Fighter
var ok := 0; var falhas := 0

func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA ", txt)

func prep(d: float, lado: int) -> void:
	for f in [p1, p2]:
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 100000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.buffer = ""; f.cur_atk = {}; f.running = false; f.dodge_z = 0.0
	p1.pos = Vector2(-d * 0.5 * lado, 0); p2.pos = Vector2(d * 0.5 * lado, 0); p1.facing = lado; p2.facing = -lado
	for i in 14: passo()

func passo() -> void:
	p1.step(DT); p2.step(DT); fight._separate()
	p1.inp.clear_presses(); p2.inp.clear_presses()

func _ready() -> void:
	await get_tree().process_frame
	var tem_cauda := false
	for id in ["gaston", "fujango"]:
		Game.match_cfg = {"mode": "training", "player": id, "opponent": "leo", "arena": "sertao", "difficulty": 1}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
		fight.sim_mode = true; fight.p1_ai = null; fight.training = false
		p1 = fight.p1; p2 = fight.p2
		p1.energy = 100.0; p1._start_transform(); p1.tr_t = 9999.0
		tem_cauda = tem_cauda or p1.model.sprite_point("cauda") != Vector3.INF
		for i in 60: passo()
		for par in [["punch", "A"], ["punch_h", "B"], ["kick", "X"], ["kick_h", "Y"]]:
			var alc := []
			for lado in [1, -1]:
				var melhor := 0.0
				var baixo := 9.0
				for k in range(9, 34):
					prep(k * 0.1, lado); p1.inp.set(par[0], true); var h: float = p2.hp
					for i in 50:
						passo(); baixo = minf(baixo, p1.model.outline_low())
					if p2.hp < h: melhor = k * 0.1
					if k == 9: chk(p2.hp < h, "%s %s colado, lado %d" % [id, par[1], lado])
				alc.append(melhor)
				chk(melhor >= 1.3, "%s %s alcance %.1f" % [id, par[1], melhor])
				chk(baixo > -0.12, "%s %s entra no chão %.2f" % [id, par[1], baixo])
			chk(absf(alc[0] - alc[1]) < 0.15, "%s %s lados diferentes %s" % [id, par[1], alc])
			print("alcance ", id, " ", par[1], " ", alc)
		p1.forma_fixa = false; p1._end_transform()
		chk(p1.model.art_id == id, id + " volta ao desenho normal")
		fight.free()
	print("FORMAS_RESULT ok=%d falhas=%d cauda=%s" % [ok, falhas, tem_cauda]); get_tree().quit()
