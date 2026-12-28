extends Node
## Teste do Torneio contra todos: a escada tem todos os lutadores (menos você e o seu auxiliar),
## fase bônus a cada 5 lutas vencidas, o Torneio continua Torneio depois do bônus, Semifinal e Final no fim.
## O Arcade continua com bônus a cada 4 lutas.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_torneio.tscn   ->  "TORNEIO_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0
var fight


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func botoes(n: Node, lista: Array) -> Array:
	if n is Button: lista.append(n)
	for c in n.get_children(): botoes(c, lista)
	return lista


func textos(n: Node, lista: Array) -> Array:
	if n is Label: lista.append(n.text)
	for c in n.get_children(): textos(c, lista)
	return lista


func espera(seg: float) -> void:
	var t := 0.0
	while t < seg:
		await get_tree().process_frame
		t += get_process_delta_time()


func _barris_jogo(id: String) -> void:
	var main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	Game.match_cfg = {"mode": "bonus", "player": id, "opponent": id, "arena": StoryDB.BONUS_ARENA, "difficulty": 1, "sim": true,
		"bonus_ret": {"mode": "tournament", "st": 5, "opponent": "ze", "arena": "japao", "difficulty": 1}, "ladder": CharDB.ESCOLHA.duplicate(), "arena_seed": 0}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	chk(f != null and "bonus" in f and f.bonus and f.bonus_tipo == "barris", "bônus dos barris abre (%s)" % id)
	if f == null or not ("bonus" in f): main.queue_free(); return
	chk(f.barris.size() == 6 and f.car_parts.is_empty(), "6 barris e nenhum carro (%s)" % id)
	var t := 0.0
	while f.result_panel == null and t < 60.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	chk(f.result_panel != null, "fase dos barris termina (%s)" % id)
	chk(f.bonus_destroyed and f.barris_quebrados == 6, "%s quebra os 6 barris (quebrou %d, lataria %d)" % [id, f.barris_quebrados, int(f.p2.hp)])
	chk(f.stats.fight_time <= f.BONUS_TIME + 0.1, "dentro dos 30 segundos (%s)" % id)
	f._bonus_continue()
	chk(String(Game.match_cfg.mode) == "tournament" and int(Game.match_cfg.arcade_stage) == 5, "depois dos barris volta ao Torneio (%s)" % id)
	main.queue_free()
	await get_tree().process_frame


## monta a luta com a configuração de agora e mostra o resultado de vitória
func resultado_vitoria() -> Array:
	if is_instance_valid(fight): fight.free()
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	fight.stats.won = true
	fight._show_result()
	return botoes(fight.result_panel, [])


func _ready() -> void:
	var salvo: Dictionary = Game.progress.duplicate(true)   # o teste não deixa marca no progresso
	await get_tree().process_frame
	# ---- a escolha monta a escada com todos
	var sel = load("res://scripts/screens/select.gd").new()
	sel.me = "leo"; sel.auxiliar = "milly"
	sel._start_tournament()
	var c := Game.match_cfg
	var lad: Array = c.ladder.duplicate()
	var esperado := CharDB.ESCOLHA.duplicate(); esperado.erase("leo"); esperado.erase("milly")
	chk(String(c.mode) == "tournament", "modo depois da escolha: %s" % c.mode)
	chk(lad.size() == esperado.size(), "escada com %d lutas (esperado %d)" % [lad.size(), esperado.size()])
	var faltam := []
	for id in esperado:
		if not lad.has(id): faltam.append(id)
	chk(faltam.is_empty(), "faltam na escada: %s" % [faltam])
	chk(not lad.has("leo") and not lad.has("milly"), "você ou o auxiliar estão na escada")
	chk(not lad.has(CharDB.CHEFAO), "o chefão Fudjango entrou no Torneio")
	var unicos := {}
	for id in lad: unicos[id] = true
	chk(unicos.size() == lad.size(), "lutador repetido na escada")
	chk(c.opponent == lad[0] and int(c.arcade_stage) == 0, "primeira luta errada")
	sel.free()
	# ---- o Torneio inteiro, vencendo todas
	var n := lad.size()
	var bonus_vistos := 0
	for st in n:
		c = Game.match_cfg
		chk(String(c.mode) == "tournament" and int(c.arcade_stage) == st and String(c.opponent) == String(lad[st]),
			"luta %d: modo %s, fase %s, adversário %s (esperado %s)" % [st + 1, c.mode, c.arcade_stage, c.opponent, lad[st]])
		var bs := resultado_vitoria()
		var nomes := []
		for b in bs: nomes.append(b.text)
		var venceu := st + 1
		if venceu == n:
			var tt := textos(fight.result_panel, [])
			chk(tt.has("CAMPEÃO DA COPA DO SERTÃO!"), "depois de vencer todos não virou campeão: %s" % [tt])
			chk(not nomes.has("FASE BÔNUS: quebre os barris!"), "bônus depois da final")
			break
		var com_bonus := venceu % StoryDB.TORNEIO_BONUS_A_CADA == 0
		var prox := "Final" if venceu == n - 1 else ("Semifinal" if venceu == n - 2 else "Luta %d de %d" % [venceu + 1, n])
		if com_bonus:
			bonus_vistos += 1
			chk(nomes[0] == "FASE BÔNUS: quebre os barris!" and nomes.has("Pular o bônus"), "depois de %d lutas devia vir o bônus dos barris: %s" % [venceu, nomes])
			var tt := textos(fight.result_panel, [])
			chk(String(tt[1]).contains(prox), "aviso do bônus não diz a próxima luta (%s): %s" % [prox, tt[1]])
			bs[0].pressed.emit()
			chk(String(Game.match_cfg.mode) == "bonus" and String(Game.match_cfg.bonus_ret.mode) == "tournament", "o bônus do Torneio não abriu")
			chk(String(Game.match_cfg.arena) == StoryDB.BONUS_ARENA, "arena do bônus errada")
			# termina o bônus e continua
			if is_instance_valid(fight): fight.free()
			fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
			chk(fight.bonus and fight.bonus_tipo == "barris" and fight.barris.size() == fight.BARRIS_TOTAL, "a fase bônus do Torneio não montou os barris")
			fight._bonus_continue()
		else:
			chk(nomes[0] == prox, "depois de %d lutas o botão devia ser \"%s\": %s" % [venceu, prox, nomes])
			chk(not nomes.has("FASE BÔNUS: quebre os barris!"), "bônus fora de hora depois de %d lutas" % venceu)
			bs[0].pressed.emit()
	chk(bonus_vistos == (n - 1) / StoryDB.TORNEIO_BONUS_A_CADA, "fases bônus no Torneio: %d" % bonus_vistos)
	print("torneio: %d lutas, %d fases bônus" % [n, bonus_vistos])
	# ---- pular o bônus também continua no Torneio
	Game.match_cfg = {"mode": "tournament", "player": "leo", "ladder": lad, "arcade_stage": 4, "opponent": lad[4], "arena": "sertao", "difficulty": 1, "arena_seed": 0}
	var bs2 := resultado_vitoria()
	for b in bs2:
		if b.text == "Pular o bônus": b.pressed.emit()
	chk(String(Game.match_cfg.mode) == "tournament" and int(Game.match_cfg.arcade_stage) == 5, "pular o bônus saiu do Torneio")
	# ---- Arcade não mudou: bônus depois da 4ª, não da 5ª
	var lad_a := ["ze", "gaston", "barolo", "jaguar", "pantera", "fabio", "kelvin", CharDB.CHEFAO]
	for st in [3, 4]:
		Game.match_cfg = {"mode": "arcade", "player": "leo", "ladder": lad_a, "arcade_stage": st, "opponent": lad_a[st], "arena": "sertao", "difficulty": 1, "arena_seed": 0}
		var ba := resultado_vitoria()
		var tem := false
		for b in ba: if b.text == "FASE BÔNUS: destrua o carro!": tem = true
		chk(tem == (st == 3), "arcade: bônus depois de %d lutas = %s" % [st + 1, tem])
	if is_instance_valid(fight): fight.free()
	# ---- o computador joga a fase dos barris de verdade (com a tela do jogo)
	for id in ["leo", "kelvin"]:
		await _barris_jogo(id)
	Game.progress = salvo; Game.save_data()
	print("TORNEIO_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
