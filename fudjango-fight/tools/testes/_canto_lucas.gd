extends Node
## O canto do Lucas Curumim: A Maré Tá Cheia (lucas_especial) e Vaca Preta (lucas_vaca).
## Uso: godot --headless --path . tools/testes/_canto_lucas.tscn   ->  "CANTO_LUCAS_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0; var fight


func chk(c: bool, txt: String) -> void:
	if c: ok += 1; print("ok: ", txt)
	else: falhas += 1; print("FALHA: ", txt)


## provoca: segundos até a provocação espontânea (fala sorteada no meio da luta); 999 = não provoca.
## O tempo da luta anda por quadro e o som pelo relógio: com --fixed-fps a provocação viria antes da hora.
func poder(id: String, kind: String, s: float, provoca := 999.0) -> Dictionary:
	Game.match_cfg = {"mode": "training", "player": id, "opponent": "leo", "arena": "brasil", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	await get_tree().process_frame
	fight.ai.mode = "idle"; fight.phase = "fight"; fight.timer = 99999.0
	fight.p1.pos = Vector2(-1.0, 0); fight.p2.pos = Vector2(0.4, 0); fight.p1.set_state("idle")
	fight.taunt_t[fight.p1] = provoca; fight.taunt_t[fight.p2] = 999.0
	fight.p1.energy = 100.0; fight.p1._start_special(kind)
	var r := {"falas": [], "ate": 0.0, "musica": 0.0, "primeira_ate": 0.0}; var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000):
		await get_tree().process_frame
		var a: Array = Sfx.fala_agora(id)
		if not a.is_empty():
			if r.falas.is_empty() or r.falas[-1] != a[0]: r.falas.append(a[0])
			r.ate = maxf(r.ate, float(a[1]))
			if r.falas.size() == 1: r.primeira_ate = maxf(r.primeira_ate, float(a[1]))
			r.musica = minf(r.musica, AudioServer.get_bus_volume_db(Sfx.bus_musica))
	r["calou"] = Sfx.fala_agora(id).is_empty()
	fight.queue_free(); await get_tree().process_frame
	return r


func _ready() -> void:
	Sfx.set_volumes(0.7, 0.9)
	await get_tree().process_frame
	for v in ["especial", "vaca"]:
		chk(GanhosVoz.DB.has("lucas_" + v) and ResourceLoader.exists("res://assets/audio/voz/lucas_%s.ogg" % v), "áudio e volume: " + v)
	var r: Dictionary = await poder("lucas", "sweep", 5.0)
	chk(r.falas == ["especial"] and r.ate > 3.3 and r.calou, "Maré: canta uma vez, inteiro %s" % r)
	chk(r.musica < -7.0, "Maré: a música abaixa (%.1f dB)" % r.musica)
	r = await poder("lucas", "dash", 3.5)
	chk(r.falas == ["vaca"] and r.ate > 1.9 and r.calou, "Vaca Preta: canta uma vez, inteiro %s" % r)
	# a provocação espontânea não corta o canto: espera ele acabar
	r = await poder("lucas", "sweep", 5.0, 0.5)
	chk(r.falas.size() >= 1 and r.falas[0] == "especial" and r.primeira_ate > 3.3, "Maré: provocação espera o canto acabar %s" % r)
	r = await poder("sanka", "dash", 1.5)
	chk(not r.falas.has("vaca") and not r.falas.has("especial"), "Sanka: igual a antes %s" % r)
	for id in Elenco.ROSTER:
		for k in Elenco.info(id).get("kit", {}).get("spc", {}).values():
			if id != "lucas" and k.has("voz"): chk(false, "%s não devia ter canto no poder" % id)
	print("CANTO_LUCAS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit(1 if falhas else 0)
