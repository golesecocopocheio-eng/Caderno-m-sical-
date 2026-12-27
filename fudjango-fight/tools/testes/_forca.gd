extends Node
## MESMA FORÇA (Sanka, 26/12/2026): mede na luta de verdade quanta vida cada golpe tira, em todos os lutadores.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_forca.tscn  ->  "FORCA_RESULT ok=N falhas=M"
class Parado extends AIBrain:
	func update(_dt: float, _pr: Array) -> void: pass

const ESPERADO := {"p1": 40.0, "hp": 85.0, "k1": 60.0, "k2": 80.0, "poder": 90.0, "super": 330.0}
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", txt)


func _tira(tipo: String, turbo: bool) -> float:
	var melhor := 0.0
	for d in ([1.6, 1.0, 2.6, 0.75] if tipo in ["projectile", "dash", "spin", "sweep"] else [1.0, 0.75, 1.3]):   # a distância certa muda de golpe para golpe
		for p in fight.projectiles: p.node.queue_free()
		fight.projectiles.clear(); fight._start_round(); fight.phase = "fight"; fight.phase_t = 0.0
		p1.set_state("idle"); p2.set_state("idle"); p2.pos.x = d * 0.5; p1.pos.x = -d * 0.5
		p1.facing = 1; p2.facing = -1; p1.energy = 100.0; p2.hp = 1000.0; p1.hp = 1000.0
		if turbo:
			p1.transformed = true; p1.tr_t = 99.0
		var pegou := false
		if ESPERADO.has(tipo) and tipo != "super": p1._start_attack(tipo)
		else: p1._start_special(tipo)
		for q in 420:
			fight._passos(1)
			if p2.hp < 1000.0: pegou = true
			if turbo: p1.tr_t = 99.0
			if q > 30 and p1.state in ["idle", "walk"] and fight.projectiles.is_empty() and p2.state not in ["captured", "superhit"] and (pegou or q > 160): break
		melhor = maxf(melhor, 1000.0 - p2.hp)
	return melhor


func _ready() -> void:
	seed(7)
	var esc: Array = Array(OS.get_environment("IDS").split(",")) if OS.get_environment("IDS") != "" else Elenco.ROSTER
	for id in esc:
		Game.match_cfg = {"mode": "arcade", "ladder": ["leo", "ze", "fujango"], "arcade_stage": 0, "player": id, "opponent": "leo" if id != "leo" else "ze", "arena": "japao", "difficulty": 0}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
		p1 = fight.p1; p2 = fight.p2; fight.ai = Parado.new(p2, 0); fight.apoio_ligado = false; fight.presented = true
		var linha := []
		for turbo in [false, true]:
			for t in ["p1", "hp", "k1", "k2", "projectile", "dash", "spin", "sweep", "super"]:
				var v := _tira(t, turbo)
				var e: float = float(ESPERADO.get(t, ESPERADO.poder)) * (1.2 if turbo else 1.0)
				chk(absf(v - e) < 1.5, "%s %s%s tirou %.0f, esperado %.0f" % [id, t, " no turbo" if turbo else "", v, e])
				linha.append("%.0f" % v)
		print("FORCA %s %s" % [id, " ".join(linha)])
		fight.free()
	print("FORCA_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
