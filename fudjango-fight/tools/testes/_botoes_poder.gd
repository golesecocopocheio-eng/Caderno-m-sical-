extends Node
## Botões de poder da tela (28/12/2026): cada lutador escolhível com os 5 poderes de comando tem os 5 botões com os
## nomes certos, e um toque em cada um solta aquele poder. -> BOTOES_RESULT ok=N falhas=M
var fight; var ok := 0; var falhas := 0


func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)


func q(n := 1) -> void:
	for i in n: await get_tree().process_frame


func _ready() -> void:
	Game.progress["trailer_seen"] = true
	for eu in Elenco.OPPONENTS:
		if fight: fight.queue_free(); await q()
		Game.match_cfg = {"mode": "quick", "player": eu, "opponent": "ze" if eu != "ze" else "leo", "arena": "beco_neon", "difficulty": 1}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.presented = true
		while fight.phase != "fight": await q()
		var p1: Fighter = fight.p1; var tc: TouchControls = fight.touch
		fight.ai.mode = "idle"; fight.timer = 9999.0
		confere(p1.kit.has("cmds"), "%s tem os 5 poderes" % eu)
		await q(2)
		if OS.get_environment("FOTO") != "":   # foto da tela com os botões (rodar com tela, sem --headless)
			p1.energy = 60.0; await q(30); get_viewport().get_texture().get_image().save_png(OS.get_environment("FOTO")); get_tree().quit(); return
		confere(tc.poder_nome.size() == 5 and tc._poder_ativo(), "%s: 5 botões de poder (%d)" % [eu, tc.poder_nome.size()])
		for b in TouchControls.PODERES:
			var kd := String(p1.kit.cmds[b])
			confere(String(tc.poder_nome.get("p_" + b, "")) == String(p1.kit.spc.get(kd, {}).get("name", kd)), "%s: nome do botão %s" % [eu, b])
			p1.set_state("idle"); p1.energy = 100.0; p1.vel = Vector2.ZERO; p1.pos = Vector2(-1.5, 0); fight.p2.pos = Vector2(1.0, 0); p1.facing = 1
			var meio: Vector2 = tc.poder_btn["p_" + b].pos
			var ev := InputEventScreenTouch.new(); ev.index = 3; ev.position = meio; ev.pressed = true
			tc._input(ev)
			var saiu := ""
			for i in 20:
				await q()
				if p1.state == "special": saiu = p1.cur_name; break
			ev = InputEventScreenTouch.new(); ev.index = 3; ev.position = meio; ev.pressed = false; tc._input(ev)
			confere(saiu == kd, "%s: botão %s soltou %s (esperado %s)" % [eu, b, saiu, kd])
			for i in 150:
				await q()
				if p1.state == "idle": break
	print("BOTOES_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
