extends Node
## Voz oficial do Lucas Curumim: cada fala toca no momento certo e com o texto certo na tela.
## Uso: godot --headless --path . tools/testes/_voz_lucas.tscn   ->  "VOZLUCAS_RESULT ok=N falhas=M"
const FALAS := ["golpe", "golpe_2", "provoca", "provoca_2", "entrada", "vitoria", "vitoria_2", "vitoria_3", "vitoria_4"]
var ok := 0; var falhas := 0; var fight


func chk(c: bool, txt: String) -> void:
	if c: ok += 1; print("ok: ", txt)
	else: falhas += 1; print("FALHA: ", txt)


func nova(modo := "arcade") -> void:
	Game.match_cfg = {"mode": modo, "player": "lucas", "opponent": "leo", "arena": "sertao", "difficulty": 1}
	if modo in ["arcade", "tournament"]:   # como a tela de escolha monta: escada de lutas e fase atual
		Game.match_cfg["ladder"] = ["leo", "ze"]; Game.match_cfg["arcade_stage"] = 0
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	await get_tree().process_frame
	fight.ai.mode = "idle"; fight.phase = "fight"; fight.timer = 99999.0


func ouve(s: float) -> Array:
	var r := []; var fim := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < fim:
		await get_tree().process_frame
		var a: Array = Sfx.fala_agora("lucas")
		if not a.is_empty() and (r.is_empty() or r[-1] != a[0]): r.append(a[0])
	return r


func _ready() -> void:
	Sfx.set_volumes(0.7, 0.9)
	await get_tree().process_frame
	for t in FALAS:
		var p := "res://assets/audio/voz/lucas_%s.ogg" % t
		var s: AudioStream = load(p) if ResourceLoader.exists(p) else null
		chk(s != null and s.get_length() > 0.5 and s.get_length() < 2.5 and not s.loop and GanhosVoz.DB.has("lucas_" + t), "arquivo e volume: " + t)
	chk(Falas.provoca("lucas").size() == 2, "duas provocações, duas gravações")
	chk(Elenco.info("lucas").win_quotes.size() == 3, "três frases de vitória, três gravações")
	# entrada
	await nova("training")
	fight._present_card(fight.p1, true)
	var r: Array = await ouve(1.6)
	chk(r == ["entrada"], "apresentação %s" % [r])
	# gritos de golpe: os dois aparecem no sorteio
	var visto := {}
	for i in 12:
		Sfx.voice("lucas", "golpe", 0.9)
		for t in await ouve(1.1): visto[t] = true
	chk(visto.size() == 2 and visto.has("golpe") and visto.has("golpe_2"), "gritos de golpe %s" % visto)
	# provocações durante a luta
	visto = {}
	for i in 16:
		seed(i); fight.p1.set_state("idle"); fight.p2.set_state("idle")
		fight.taunt_t[fight.p2] = 99.0; fight.taunt_t[fight.p1] = 0.0
		fight._taunts(0.1)
		for t in await ouve(0.2): visto[t] = true
		await ouve(1.2)
		if fight.taunt_lbl.has(fight.p1) and is_instance_valid(fight.taunt_lbl[fight.p1]): fight.taunt_lbl[fight.p1].free()
	chk(visto.has("provoca") and visto.has("provoca_2"), "provocações %s" % visto)
	fight.queue_free(); await get_tree().process_frame
	# vitória: nunca fica mudo
	for w in [1, 2]:
		visto = {}
		for i in 24:
			seed(i); await nova()
			fight.wins = [w, 0]; fight._finish_round(0)
			var t: String = (await ouve(0.75) + ["nada"])[0]
			visto[t] = visto.get(t, 0) + 1
			fight.queue_free(); await get_tree().process_frame
		chk(not visto.has("nada") and visto.has("vitoria_2") and visto.has("vitoria_3") and visto.has("vitoria_4"), "vitória (%d rounds) %s" % [w, visto])
	chk(Sfx.fala_agora("curumim").is_empty(), "o Curumim Cara de Rato não usa a voz do Lucas")
	print("VOZLUCAS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit(1 if falhas else 0)
