extends Node
## O canto do Sanka: no Super Disco (depois da fala) e na vitória da luta (sorteado com as frases).
## Uso: godot --headless --path . tools/testes/_canto.tscn   ->  "CANTO_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0; var fight


func chk(c: bool, txt: String) -> void:
	if c: ok += 1; print("ok: ", txt)
	else: falhas += 1; print("FALHA: ", txt)


func nova(id: String, modo := "training") -> void:
	Game.match_cfg = {"mode": modo, "player": id, "opponent": "leo", "arena": "sertao", "difficulty": 1}
	if modo in ["arcade", "tournament"]:   # como a tela de escolha monta: escada de lutas e fase atual
		Game.match_cfg["ladder"] = ["leo", "ze"]; Game.match_cfg["arcade_stage"] = 0
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	await get_tree().process_frame
	fight.ai.mode = "idle"; fight.phase = "fight"; fight.timer = 99999.0
	fight.p1.pos = Vector2(-1.0, 0); fight.p2.pos = Vector2(0.2, 0); fight.p1.set_state("idle")


## toca o jogo por s segundos e devolve as falas que passaram, em ordem
func ouve(id: String, s: float) -> Array:
	var r := []; var fim := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < fim:
		await get_tree().process_frame
		var a: Array = Sfx.fala_agora(id)
		if not a.is_empty() and (r.is_empty() or r[-1] != a[0]): r.append(a[0])
	return r


func _ready() -> void:
	Sfx.set_volumes(0.7, 0.9)
	await get_tree().process_frame
	# poder de verdade, com o adversário na frente
	await nova("sanka")
	fight.p1.energy = 100.0; fight.p1._start_special("super")
	var r: Array = await ouve("sanka", 7.0)
	chk(r.has("ult") and r.has("canto") and r.find("canto") > r.find("ult"), "super: fala e depois canta %s" % [r])
	chk(r.count("canto") == 1, "super: canta uma vez só")
	chk(not Sfx.fala_agora("sanka").has("canto"), "super: o canto termina")
	# outra fala no lugar: o canto não entra por cima
	Sfx.voice("sanka", "ult", 1.0, true); Sfx.canta_depois("sanka", "canto"); await ouve("sanka", 0.5)
	Sfx.voice("sanka", "fatal", 1.0, true); r = await ouve("sanka", 4.0)
	chk(not r.has("canto"), "outra fala cancela o canto %s" % [r])
	# sair da luta para o canto, mas não corta fala comum
	Sfx.voice("sanka", "vitoria_5", 1.0, true); await ouve("sanka", 0.5)
	fight.queue_free(); await ouve("sanka", 0.2)
	chk(Sfx.fala_agora("sanka").is_empty(), "sair da luta para o canto")
	# vitória da luta: o refrão aparece no sorteio e as frases de antes continuam
	var visto := {}
	for i in 60:
		seed(i); await nova("sanka", "arcade")
		fight.wins = [2, 0]; fight._finish_round(0)
		var t: String = (await ouve("sanka", 0.75) + ["nada"])[0]
		visto[t] = visto.get(t, 0) + 1
		fight.queue_free(); await get_tree().process_frame
	chk(visto.has("vitoria_5") and visto.has("vitoria_2") and visto.has("vitoria_3") and visto.has("vitoria_4") and not visto.has("nada"), "vitória da luta: sorteio %s" % visto)
	# fim de round comum: nunca o refrão (o round seguinte começa em 2,8 s)
	visto = {}
	for i in 25:
		seed(i); await nova("sanka", "arcade")
		fight.wins = [1, 0]; fight._finish_round(0)
		var t: String = (await ouve("sanka", 0.75) + ["nada"])[0]
		visto[t] = visto.get(t, 0) + 1
		fight.queue_free(); await get_tree().process_frame
	chk(not visto.has("vitoria_5") and not visto.has("nada"), "fim de round: sem refrão %s" % visto)
	# os outros não cantam
	for id in Elenco.ROSTER:
		if id != "sanka" and Elenco.info(id).has("canto"): chk(false, "%s não devia ter canto" % id)
	print("CANTO_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit(1 if falhas else 0)
