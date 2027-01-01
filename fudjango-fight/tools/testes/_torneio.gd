extends Node
## Teste do Torneio contra todos: a escada tem todos os lutadores (menos você e o seu auxiliar),
## a cada 5 vitórias um prêmio para a luta seguinte (vida extra, barra de poder cheia ou golpes mais fortes),
## Semifinal e Final no fim. O Arcade continua com o bônus a cada 4 lutas e sem prêmio.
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
	# ---- o Torneio inteiro, vencendo todas e escolhendo os prêmios em rodízio
	var n := lad.size()
	var premios_vistos := 0
	var ordem := ["forca", "vida", "poder"]
	var esperado_premio := ""
	for st in n:
		c = Game.match_cfg
		chk(String(c.mode) == "tournament" and int(c.arcade_stage) == st and String(c.opponent) == String(lad[st]),
			"luta %d: modo %s, fase %s, adversário %s (esperado %s)" % [st + 1, c.mode, c.arcade_stage, c.opponent, lad[st]])
		chk(String(c.get("premio", "")) == esperado_premio, "luta %d: prêmio %s (esperado \"%s\")" % [st + 1, c.get("premio", ""), esperado_premio])
		var bs := resultado_vitoria()
		# o prêmio vale nesta luta e só nela
		chk(fight.premio == esperado_premio, "luta %d: a luta não pegou o prêmio" % (st + 1))
		chk(is_equal_approx(fight.p1.premio_forca, fight.PREMIO_FORCA if esperado_premio == "forca" else 1.0)
			and is_equal_approx(fight.p1.premio_vida, fight.PREMIO_VIDA if esperado_premio == "vida" else 1.0)
			and is_equal_approx(fight.p2.premio_forca, 1.0) and is_equal_approx(fight.p2.premio_vida, 1.0),
			"luta %d: efeito do prêmio errado" % (st + 1))
		var nomes := []
		for b in bs: nomes.append(b.text)
		var venceu := st + 1
		if venceu == n:
			var tt := textos(fight.result_panel, [])
			chk(tt.has("CAMPEÃO DA COPA DO SERTÃO!"), "depois de vencer todos não virou campeão: %s" % [tt])
			chk(not nomes.has("Vida extra"), "prêmio depois da final")
			break
		var com_premio: bool = venceu % int(fight.TORNEIO_PREMIO_A_CADA) == 0
		var prox := "Final" if venceu == n - 1 else ("Semifinal" if venceu == n - 2 else "Luta %d de %d" % [venceu + 1, n])
		if com_premio:
			chk(nomes.slice(0, 3) == ["Vida extra", "Barra de poder cheia", "Golpes mais fortes"] and not nomes.has("Revanche"),
				"depois de %d lutas deviam vir os 3 prêmios: %s" % [venceu, nomes])
			var tt := textos(fight.result_panel, [])
			chk(tt.has("PRÊMIO!") and String(tt[1]).contains(prox), "tela do prêmio não diz a próxima luta (%s): %s" % [prox, tt])
			esperado_premio = ordem[premios_vistos % 3]
			premios_vistos += 1
			var rotulo: String = {"forca": "Golpes mais fortes", "vida": "Vida extra", "poder": "Barra de poder cheia"}[esperado_premio]
			for b in bs: if b.text == rotulo: b.pressed.emit()
		else:
			chk(nomes[0] == prox, "depois de %d lutas o botão devia ser \"%s\": %s" % [venceu, prox, nomes])
			chk(not nomes.has("Vida extra"), "prêmio fora de hora depois de %d lutas" % venceu)
			esperado_premio = ""
			bs[0].pressed.emit()
	chk(premios_vistos == (n - 1) / 5, "prêmios no Torneio: %d" % premios_vistos)
	print("torneio: %d lutas, %d prêmios" % [n, premios_vistos])
	# ---- efeito de verdade: golpe com e sem prêmio
	for caso in [["", 100.0], ["forca", 125.0], ["vida", 75.0]]:
		Game.match_cfg = {"mode": "tournament", "player": "leo", "ladder": lad, "arcade_stage": 1, "opponent": "ze", "arena": "sertao", "difficulty": 1, "arena_seed": 0, "premio": caso[0]}
		if is_instance_valid(fight): fight.free()
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
		var bate: Fighter = fight.p1 if caso[0] != "vida" else fight.p2
		var apanha: Fighter = fight.p2 if caso[0] != "vida" else fight.p1
		apanha.hp = 1000.0; apanha.combo_taken = 0; apanha.set_state("idle")
		apanha.receive_hit(bate, {"dmg": 100.0, "uid": -1, "hitstun": 0.3, "push": 1.0, "launch": 0.0})
		chk(is_equal_approx(1000.0 - apanha.hp, caso[1]), "prêmio \"%s\": golpe de 100 tirou %.1f (esperado %.1f)" % [caso[0], 1000.0 - apanha.hp, caso[1]])
	# ---- barra de poder cheia no começo de cada round
	Game.match_cfg = {"mode": "tournament", "player": "leo", "ladder": lad, "arcade_stage": 1, "opponent": "ze", "arena": "sertao", "difficulty": 1, "arena_seed": 0, "premio": "poder"}
	if is_instance_valid(fight): fight.free()
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	chk(fight.p1.energy >= 100.0 and fight.p2.energy == 0.0, "barra de poder cheia: %d x %d" % [fight.p1.energy, fight.p2.energy])
	# ---- prêmio não vale no Arcade
	Game.match_cfg = {"mode": "arcade", "player": "leo", "ladder": lad, "arcade_stage": 1, "opponent": "ze", "arena": "sertao", "difficulty": 1, "arena_seed": 0, "premio": "forca"}
	if is_instance_valid(fight): fight.free()
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	chk(fight.premio == "" and is_equal_approx(fight.p1.premio_forca, 1.0), "prêmio vazou para o Arcade")
	# ---- Arcade não mudou: bônus (Festa da Banda) depois da 4ª, não da 5ª
	var lad_a := ["ze", "gaston", "barolo", "jaguar", "pantera", "fabio", "kelvin", CharDB.CHEFAO]
	for st in [3, 4]:
		Game.match_cfg = {"mode": "arcade", "player": "leo", "ladder": lad_a, "arcade_stage": st, "opponent": lad_a[st], "arena": "sertao", "difficulty": 1, "arena_seed": 0}
		var ba := resultado_vitoria()
		var tem := false
		for b in ba: if String(b.text).begins_with("FASE BÔNUS"): tem = true
		chk(tem == (st == 3), "arcade: bônus depois de %d lutas = %s" % [st + 1, tem])
	if is_instance_valid(fight): fight.free()
	Game.progress = salvo; Game.save_data()
	print("TORNEIO_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
