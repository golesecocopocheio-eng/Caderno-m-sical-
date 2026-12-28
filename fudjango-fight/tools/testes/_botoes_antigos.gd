extends Node
## Botões antigos (SP, ULT, TRF, DEF) mais fáceis no celular (28/12/2026). -> ANTIGOS_RESULT ok=N falhas=M
## Confere: toque um pouco fora do círculo ainda pega o botão; deslizar do golpe não solta SP/ULT/TRF;
## SP cinza e aviso "SEM ENERGIA" sem barra; SP tocado no meio de um golpe sai logo depois.
var fight; var ok := 0; var falhas := 0; var tc: TouchControls; var p1: Fighter


func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)


func q(n := 1) -> void:
	for i in n: await get_tree().process_frame


func toque(idx: int, p: Vector2, on: bool) -> void:
	var ev := InputEventScreenTouch.new(); ev.index = idx; ev.position = p; ev.pressed = on
	tc._input(ev)


func arrasta(idx: int, p: Vector2) -> void:
	var ev := InputEventScreenDrag.new(); ev.index = idx; ev.position = p
	tc._input(ev)


func parado() -> void:
	p1.set_state("idle"); p1.vel = Vector2.ZERO; p1.pos = Vector2(-1.5, 0); fight.p2.pos = Vector2(1.5, 0); p1.facing = 1
	p1.buffer = ""


func _ready() -> void:
	Game.progress["trailer_seen"] = true
	for eu in ["ze", "sanka", "kelvin", "mathias"]:
		if fight: fight.queue_free(); await q()
		Game.match_cfg = {"mode": "quick", "player": eu, "opponent": "leo" if eu != "leo" else "ze", "arena": "beco_neon", "difficulty": 1}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.presented = true
		while fight.phase != "fight": await q()
		p1 = fight.p1; tc = fight.touch
		fight.ai.mode = "idle"; fight.timer = 9999.0
		await q(2)
		if OS.get_environment("FOTO") != "":   # foto da tela (rodar com tela, sem --headless)
			p1.energy = 60.0; await q(20)
			p1.energy = 10.0; await q(3)
			var pu: Vector2 = tc.buttons.ult.pos; toque(5, pu, true); await q(3)
			get_viewport().get_texture().get_image().save_png(OS.get_environment("FOTO")); get_tree().quit(); return
		# 1) área de toque: 1,35 raio fora do centro ainda pega o botão
		for n in ["sp", "ult", "tr", "def", "a"]:
			var b: Dictionary = tc.buttons[n]
			for dirv in [Vector2(1, 0), Vector2(0, 1), Vector2(-0.7, -0.7)]:
				var pt: Vector2 = b.pos + dirv.normalized() * b.r * 1.35
				var achou: String = tc._button_at(pt)
				# vale o mais perto: se outro botão está mais perto, também está certo
				var mais_perto: String = n
				for m in tc.buttons:
					if m != "pause" and pt.distance_to(tc.buttons[m].pos) < pt.distance_to(b.pos): mais_perto = m
				confere(achou == mais_perto, "%s: toque perto de %s pegou '%s' (esperado %s)" % [eu, n, achou, mais_perto])
		# 2) deslizar do A para ULT, SP e TRF não aperta esses (energia cheia)
		parado(); p1.energy = 100.0; tc.furia_ready = true
		for alvo in ["ult", "sp", "tr"]:
			tc.begin_frame()
			toque(4, tc.buttons.a.pos, true)
			await q()
			arrasta(4, tc.buttons[alvo].pos)
			confere(not tc.was_pressed(alvo), "%s: deslizar do A para %s apertou sem querer" % [eu, alvo])
			toque(4, tc.buttons[alvo].pos, false)
			await q(2)
		# deslizar entre golpes continua valendo (A -> B)
		tc.begin_frame(); toque(4, tc.buttons.a.pos, true); await q(); tc.begin_frame()
		arrasta(4, tc.buttons.b.pos)
		confere(tc.was_pressed("b"), "%s: deslizar do A para o B deixou de valer" % eu)
		toque(4, tc.buttons.b.pos, false)
		for i in 120:
			await q()
			if p1.state == "idle": break
		# 3) sem energia: SP cinza; tocar SP e ULT mostra o aviso
		parado(); p1.energy = 0.0
		await q(3)
		confere(not tc.sp_ready, "%s: SP devia ficar cinza sem energia" % eu)
		confere(not tc.furia_ready, "%s: ULT devia ficar cinza sem energia" % eu)
		for n in ["sp", "ult"]:
			toque(6, tc.buttons[n].pos, true); await q(); toque(6, tc.buttons[n].pos, false)
			confere(tc.falta.has(n), "%s: tocar %s sem energia não avisou" % [eu, n])
		toque(6, tc.buttons.tr.pos, true); await q(); toque(6, tc.buttons.tr.pos, false)
		confere(not tc.falta.has("tr"), "%s: TRF sem energia é para carregar, não devia avisar falta" % eu)
		p1.energy = 100.0
		await q(3)
		confere(tc.sp_ready, "%s: SP devia acender com energia" % eu)
		# 4) SP tocado no meio de um soco sai logo depois (memória do toque)
		for i in 60:
			await q()
			if p1.state == "idle": break
		parado(); p1.energy = 100.0
		tc.begin_frame(); toque(7, tc.buttons.a.pos, true); await q(); toque(7, tc.buttons.a.pos, false)
		var atacou := false
		for i in 10:
			await q()
			if p1.state == "attack": atacou = true; break
		confere(atacou, "%s: A não soltou o soco" % eu)
		if atacou:
			# toca o SP perto do fim do soco (até 0,3 s antes de acabar)
			while p1.state == "attack" and p1.state_t < 0.05: await q()
			toque(7, tc.buttons.sp.pos, true); await q(); toque(7, tc.buttons.sp.pos, false)
			var saiu := false
			for i in 90:
				await q()
				if p1.state == "special": saiu = true; break
			confere(saiu, "%s: SP tocado no meio do soco se perdeu" % eu)
		for i in 200:
			await q()
			if p1.state == "idle": break
	print("ANTIGOS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
