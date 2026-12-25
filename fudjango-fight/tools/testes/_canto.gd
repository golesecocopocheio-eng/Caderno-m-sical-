extends Node
## Teste do canto do Sanka (Super Disco e vitória). Saída: CANTO_RESULT.
## godot --headless --path . --fixed-fps 60 tools/testes/_canto.tscn
## Prévia em vídeo: VER=super ou VER=vitoria com --write-movie arquivo.avi (sem --headless)
var fight; var erros := []


func confere(c: bool, t: String) -> void:
	if not c: erros.append(t)


func monta(id: String, outro: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "versus", "player": id, "opponent": outro, "arena": "praia", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight)


func tocando(id: String) -> String:
	var p = Sfx.voice_players.get(id)
	return String(Sfx.voice_tipo.get(id, "")) if p and p.playing else ""


func _ready() -> void:
	Game.progress["trailer_seen"] = true
	var ver := OS.get_environment("VER")
	if ver != "":
		await _video(ver); get_tree().quit(); return
	# sorteio: só no fim da luta, perto de 1 em 4; nos rounds do meio e nos outros lutadores nunca
	var saiu := 0; var meio := 0; var outros := 0
	monta("sanka", "leo"); fight.set_process(false)
	for i in 200:
		fight.wins = [1, 0]; fight._finish_round(0)
		if fight.canto_frase != "": meio += 1
	for i in 400:
		fight.wins = [2, 0]; fight._finish_round(0)
		if fight.canto_frase != "": saiu += 1
	monta("kelvin", "leo"); fight.set_process(false)
	for i in 100:
		fight.wins = [2, 0]; fight._finish_round(0)
		if fight.canto_frase != "": outros += 1
	confere(saiu > 60 and saiu < 140, "sorteio fora do esperado: %d de 400" % saiu)
	confere(meio == 0 and outros == 0, "saiu fora de hora: meio %d, outros %d" % [meio, outros])
	# espera os 600 cronômetros das vozes acima passarem
	await get_tree().create_timer(1.0).timeout
	# toca na vitória e para ao sair da luta
	monta("sanka", "leo"); fight.set_process(false)
	fight.wins = [2, 0]
	for i in 200:
		fight._finish_round(0)
		if fight.canto_frase != "": break
	await get_tree().create_timer(0.7).timeout
	Sfx.voice("sanka", "vitoria_canto", 1.0, true)
	await get_tree().process_frame
	confere(tocando("sanka") == "vitoria_canto", "canto da vitória não tocou")
	var dv: float = Sfx.voice_players["sanka"].stream.get_length()
	fight.free(); fight = null
	confere(tocando("sanka") == "", "canto continuou depois de sair da luta")
	# poder
	Sfx.voice("sanka", "ult")
	await get_tree().process_frame
	confere(tocando("sanka") == "ult", "canto do poder não tocou")
	var du: float = Sfx.voice_players["sanka"].stream.get_length()
	print("CANTO_RESULT ok=%s sorteio=%d/400 vitoria=%.1fs poder=%.1fs erros=%s" % [erros.is_empty(), saiu, dv, du, erros])
	get_tree().quit()


func _video(ver: String) -> void:
	monta("sanka", "leo")
	while fight.phase != "fight": await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	if ver == "super":
		fight.p1.pos.x = -0.7; fight.p2.pos.x = 0.7
		fight.p1.energy = 100.0
		fight.p1._start_special("super")
		await get_tree().create_timer(5.6).timeout
	else:
		# sorteia de novo até sair o canto
		fight.p2.hp = 0.0; fight.wins = [2, 0]; fight.stats.won = true
		for s in 60:
			fight._finish_round(0)
			if fight.canto_frase != "": break
		await get_tree().create_timer(10.6).timeout
