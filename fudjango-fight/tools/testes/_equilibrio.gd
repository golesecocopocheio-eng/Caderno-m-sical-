extends Node
## EQUILÍBRIO: o computador (nível 2) luta contra ele mesmo, todos contra todos, um assalto por luta, e mede a taxa de
## vitória de cada um. PARTE=0/2 divide em processos; VOLTAS=1 (cada volta = 600 lutas). -> "EQ id vitorias lutas" e EQUILIBRIO_RESULT
func _ready() -> void:
	var esc: Array = Elenco.ROSTER.duplicate()
	var pt := OS.get_environment("PARTE").split("/") if OS.get_environment("PARTE") != "" else PackedStringArray(["0", "1"])
	var voltas := maxi(int(OS.get_environment("VOLTAS")), 1)
	seed(100 + int(pt[0]) + 1000 * int(OS.get_environment("SEMENTE")))
	if OS.get_environment("SEM_CHEFE") != "": esc = esc.filter(func(i): return i != "fujango")   # só os 24 que o jogador escolhe
	var foco: Array = Array(OS.get_environment("FOCO").split(",")) if OS.get_environment("FOCO") != "" else []
	var v := {}; var n := {}; var k := 0; var sem := 0; var quebras := [0]; var lancados := 0; var tempo := 0.0
	for id in esc: v[id] = 0.0; n[id] = 0
	for volta in voltas:
		for a in esc:
			for b in esc:
				if a == b or (foco.size() > 0 and not foco.has(a) and not foco.has(b)): continue
				k += 1
				if k % int(pt[1]) != int(pt[0]): continue
				Game.match_cfg = {"mode": "quick", "player": a, "opponent": b, "arena": "japao", "difficulty": 2, "sim": true}
				var fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
				for f in [fight.p1, fight.p2]: f.power_event.connect(func(_f, kd, _t): if kd == "quebra": quebras[0] += 1)
				var fim := false; var ar := false
				for q in 60 * 130:
					fight._process(1.0 / 60.0)
					if "ar_left" in fight.p1:
						var no: bool = fight.p1.get("ar_left") > 0 or fight.p2.get("ar_left") > 0
						if no and not ar: lancados += 1
						ar = no
					if fight.phase == "fight": tempo += 1.0 / 60.0
					if fight.wins[0] + fight.wins[1] > 0:
						fim = true; break
				n[a] += 1; n[b] += 1
				if not fim or fight.wins[0] == fight.wins[1]: v[a] += 0.5; v[b] += 0.5; sem += 1
				elif fight.wins[0] > 0: v[a] += 1
				else: v[b] += 1
				print("LUTA %s %s %d %.3f" % [a, b, 1 if fight.wins[0] > fight.wins[1] else (2 if fight.wins[1] > fight.wins[0] else 0), (fight.p1.hp - fight.p2.hp) / Fighter.MAX_HP])   # uma linha por luta: quem ganhou e a vida que sobrou
				fight.free()
	for id in esc: print("EQ %s %.1f %d" % [id, v[id], n[id]])
	print("EQUILIBRIO_RESULT sem_vencedor=%d quebras=%d lancados=%d segundos=%.0f" % [sem, quebras[0], lancados, tempo]); get_tree().quit()
