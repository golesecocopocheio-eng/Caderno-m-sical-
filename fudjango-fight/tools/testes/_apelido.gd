extends Node
## Provocação da Mama Condessa: o adversário a chama de Mama Cadela, ela fica furiosa, vai para cima e responde.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_apelido.tscn -> "APELIDO_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0; var fight
func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", txt)
func _luta(a: String, b: String) -> void:
	if fight: fight.queue_free(); await get_tree().process_frame
	Game.match_cfg = {"mode": "arcade", "ladder": [b, "fujango"], "arcade_stage": 0, "player": a, "opponent": b, "arena": "alemanha", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	for i in 5: await get_tree().process_frame
	if fight.phase == "present": fight._end_presentation()
	fight.ai.mode = "idle"; fight.phase = "fight"; fight.timer = 99999.0; fight.taunt_t = {fight.p1: 999.0, fight.p2: 999.0}
	for f in [fight.p1, fight.p2]: f.set_state("idle")
	fight.p1.pos.x = -2.2; fight.p2.pos.x = 2.2
func _leg(f) -> String:
	return String(fight.taunt_lbl[f].text) if fight.taunt_lbl.has(f) and is_instance_valid(fight.taunt_lbl[f]) else ""
func _ready() -> void:
	for id in Elenco.ROSTER:
		if id == "mamacadela": continue
		for lado in 2:
			await _luta("mamacadela" if lado == 0 else id, id if lado == 0 else "mamacadela")
			var m: Fighter = fight.p1 if lado == 0 else fight.p2
			var o: Fighter = fight.p2 if lado == 0 else fight.p1
			if lado == 1: fight.ai.mode = ""
			chk(String(m.data.name) == "MAMA CONDESSA", id + ": nome na tela")
			var d0 := absf(o.pos.x - m.pos.x); var disse := false; var resp := false; var furia := false; var perto := d0
			if lado == 0: m.energy = 100.0; m._start_special("projectile")
			else: fight._apelido(m)
			for q in 420:
				await get_tree().process_frame
				if "CADELA" in _leg(o): disse = true
				if "SOU UMA DAMA" in _leg(m): resp = true
				if resp and not furia and m.furia_t > 0.0: chk(disse, id + ": respondeu antes de ser provocada")
				if m.furia_t > 0.0: furia = true
				if furia: perto = minf(perto, absf(o.pos.x - m.pos.x))
			chk(disse, id + ": não provocou"); chk(resp, id + ": ela não respondeu"); chk(furia, id + ": não ficou furiosa")
			chk(perto < d0 - 0.8, "%s lado %d: não foi para cima (%.2f -> %.2f)" % [id, lado, d0, perto])
	await _luta("mamacadela", "mamacadela"); fight._apelido(fight.p1)
	chk(fight.apelido_de.is_empty(), "ela contra ela mesma não provoca")
	print("APELIDO_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
