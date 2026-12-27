extends Node
## Sanka: turbante sempre; cabelo solto só no supremo e no Modo Boas Vibrações. -> VISUAL_RESULT ok=N falhas=M (FOTO=1 com tela: grava a troca)
var fight; var p1: Fighter; var p2: Fighter; var ok := 0; var falhas := 0
func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)
func q(n := 1) -> void:
	for i in n: await get_tree().process_frame
func _ready() -> void:
	Game.match_cfg = {"mode": "quick", "player": "sanka", "opponent": "leo", "arena": "pier_por_do_sol", "difficulty": 1, "partner": "jurema"}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.presented = true
	while fight.phase != "fight": await q()
	p1 = fight.p1; p2 = fight.p2; fight.ai.mode = "idle"; fight.timer = 60.0; fight.touch.visible = false; await q(10)
	print("T normal %d" % Engine.get_process_frames())
	var alto: float = p1.model.sprite_h
	for g in ["p1", "hp", "k1", "k2"]:
		p1._start_attack(g); await q(5); confere(p1.model.art_id == "sanka", "golpe " + g); await q(35)
	for k in ["projectile", "dash", "spin", "sweep", "sk_cordas", "sk_loop", "sk_joelhos", "sk_fora", "sk_rebobina"]:
		p1.energy = 100.0; p1.pos.x = -1.5; p2.pos.x = 0.6; p2.set_state("idle"); p1.set_state("idle"); await q(2)
		p1._start_special(k); await q(12); confere(p1.model.art_id == "sanka" and p1.model.visual_id == "", "poder %s: turbante" % k); await q(110)
	for v in ["", "frente", "tras"]:
		p2.hp = Fighter.MAX_HP; p1.pos.x = -1.0; p2.pos.x = 0.6; p1.energy = 100.0; p2.set_state("idle"); p2.invuln = 0.0; p1.set_state("idle"); await q(2)
		p1.ult_pedido = v; p1.cpu_escolhe = true; p1._start_special("super"); p1.cpu_escolhe = false; await q(45)
		print("T super %d" % Engine.get_process_frames())
		confere(p1.super_var == v and p1.model.art_id == "sanka_3", "super %s: cabelo solto (%s)" % [v, p1.model.art_id])
		var n := 0
		while (p1.state == "super" or p2.state != "idle") and n < 900: await q(); n += 1
		await q(60); confere(p1.model.art_id == "sanka" and absf(p1.model.sprite_h - alto) < 0.001, "depois do super volta o turbante")
	p1.energy = 100.0; p1._start_transform(); await q(120); print("T turbo %d" % Engine.get_process_frames())
	confere(p1.transformed and p1.model.art_id == "sanka_2", "turbo: cabelo solto"); p1._end_transform(); await q(5)
	confere(p1.model.art_id == "sanka", "fim do turbo: turbante")
	print("VISUAL_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
