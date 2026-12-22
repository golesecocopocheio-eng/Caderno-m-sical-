extends Node
## Demonstração do kit de um lutador (uso em teste / vídeo): -- --char=fujango --vs=leo
var fight: Node
var p1: Fighter
var t := 0.0
var steps := []
var idx := 0

func _ready() -> void:
	var id := "fujango"; var vs := "leo"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="): id = a.split("=")[1]
		if a.begins_with("--vs="): vs = a.split("=")[1]
	Game.match_cfg = {"mode": "training", "player": id, "opponent": vs, "arena": "brasil", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	for i in 3: await get_tree().process_frame
	fight.sim_mode = true; fight.p1_ai = null; fight.ai.mode = "idle"
	fight.touch.visible = false
	if fight.train_panel: fight.train_panel.visible = false
	fight.announcer.text = ""; fight.sub_announcer.text = ""
	p1 = fight.p1
	p1.pos.x = -1.8; fight.p2.pos.x = 0.6
	p1.energy = 100
	if id == "fujango" and "--claw" in OS.get_cmdline_user_args():
		# Claw Power: normal -> aura laranja -> Supremo; cortes, garras cruzadas, investida e explosão final
		p1.pos.x = -1.2; fight.p2.pos.x = 0.4
		steps = [[0.3, "punch"], [0.8, "punch_h"], [1.6, "special"], [2.8, "near"], [3.0, "energy"], [3.1, "transform"],
			[4.3, "near"], [4.4, "spin"], [5.6, "near"], [5.7, "energy"], [5.8, "transform"], [7.0, "near"], [7.1, "dash"],
			[8.4, "near"], [8.5, "energy"], [8.6, "super"]]
		return
	if id == "alexandre":
		# roteiro do Alexandre: parado (mexe no cabelo), anda, corre, soco, agarrão, garrafada, CHATGPT!
		p1.pos.x = -2.6; fight.p2.pos.x = 1.2
		steps = [[5.6, "walk"], [6.4, "stop"], [6.5, "punch"], [7.4, "kick"], [8.3, "kick_h"], [9.4, "near"], [9.6, "energy"], [9.7, "special"],
			[12.2, "energy"], [12.3, "punch_h"], [13.6, "walk"], [14.2, "stop"]]
		return
	if "--vinil" in OS.get_cmdline_user_args():
		# só o poder de captura (ex.: o vinil da Milly)
		steps = [[0.5, "energy"], [0.6, "special"]]
		return
	if "--forma" in OS.get_cmdline_user_args():
		# transforma e solta os quatro golpes da forma
		steps = [[0.5, "energy"], [0.6, "transform"], [2.0, "near"], [2.1, "punch"], [2.8, "near"], [2.9, "punch_h"], [3.8, "near"], [3.9, "kick"], [4.8, "near"], [4.9, "kick_h"]]
		return
	if "--super" in OS.get_cmdline_user_args():
		# só o super (ex.: a capoeira do Evilásio)
		steps = [[0.5, "energy"], [0.6, "near"], [0.7, "super"]]
		return
	var seq: Array = p1.kit.combo.seq
	# roteiro: [tempo, ação]
	steps = [[0.6, "transform"], [1.8, "walk"], [2.3, "stop"]]
	var tt := 2.4
	for b in seq:
		steps.append([tt, b]); tt += 0.3
	steps.append_array([[tt + 1.4, "energy"], [tt + 1.5, "sig"], [tt + 3.2, "walk"], [tt + 3.6, "stop"], [tt + 3.8, "punch_h"],
		[tt + 4.8, "def"], [tt + 4.85, "p2punch"], [tt + 6.0, "energy"], [tt + 6.2, "walk"], [tt + 6.5, "stop"], [tt + 6.6, "super"]])

func _process(dt: float) -> void:
	if p1 == null: return
	t += dt
	p1.inp.clear_presses()
	while idx < steps.size() and t >= float(steps[idx][0]):
		var a: String = steps[idx][1]
		idx += 1
		match a:
			"walk": p1.inp.x = 1
			"stop": p1.inp.x = 0
			"energy": p1.energy = 100
			"transform": p1.inp.transform = true
			"sig":
				p1.inp.special = true
				match String(p1.kit.sig.kind):
					"dash": p1.inp.x = 1
					"spin": p1.inp.x = -1
					"sweep": p1.inp.down = true
			"def": p1.inp.block = true; p1.inp.special = true
			"p2punch": fight.p2._buffer("punch")
			"super": p1.inp.super_ = true
			"special": p1.inp.special = true
			"spin": p1.inp.special = true; p1.inp.x = -1
			"dash": p1.inp.special = true; p1.inp.x = 1
			"near": fight.p2.pos.x = p1.pos.x + (1.1 if p1.char_id == "fujango" else 1.7) * p1.facing; fight.p2.set_state("idle")
			_: p1.inp.set(a, true)
	if idx > 0 and String(steps[idx - 1][1]) in ["sig", "def", "spin", "dash"] and t - float(steps[idx - 1][0]) > 0.05:
		p1.inp.x = 0; p1.inp.down = false; p1.inp.block = false
	fight.p2.hp = maxf(fight.p2.hp, 300.0)
