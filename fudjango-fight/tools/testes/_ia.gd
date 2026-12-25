extends Node
## Teste da IA por estilo (etapa 4 do padrão 9): o computador luta contra o computador, 28 lutadores,
## e mede o jeito de lutar de cada estilo (pulos, golpes fortes, defesa, combo exclusivo).
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_ia.tscn   ->  "IA_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0
var exclusivos := 0


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func _ready() -> void:
	var por_estilo := {}
	for id in Elenco.ROSTER:
		var est := CombatData.style_id(id)
		if not por_estilo.has(est): por_estilo[est] = {"pulo": 0, "forte": 0, "golpes": 0, "defesa": 0, "quadros": 0, "n": 0}
		var m: Dictionary = por_estilo[est]
		for rival in ["fabio", "ze", "milly"]:
			if rival == id: continue
			Game.match_cfg = {"mode": "quick", "player": id, "opponent": rival, "arena": "japao", "difficulty": 2, "sim": true}
			var fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
			var p1: Fighter = fight.p1
			p1.power_event.connect(func(_f, k, _t): if k == "combo": exclusivos += 1)
			var antes := ""; var nome := ""
			for q in 1800:   # 60 s de luta
				fight._process(1.0 / 60.0)
				if fight.phase != "fight": continue
				m.quadros += 1
				if p1.state == "block": m.defesa += 1
				if p1.state == "prejump" and antes != "prejump": m.pulo += 1
				if p1.state == "attack" and (antes != "attack" or p1.cur_name != nome):
					m.golpes += 1
					if p1.cur_name in ["hp", "k2"]: m.forte += 1
				antes = p1.state; nome = p1.cur_name
			m.n += 1
			fight.free()
	for est in por_estilo:
		var m: Dictionary = por_estilo[est]
		var minutos := float(m.quadros) / 3600.0
		print("IA %s: pulos/min %.1f, golpes fortes %.0f%%, defesa %.0f%% do tempo, golpes/min %.1f" % [est, m.pulo / minutos, 100.0 * m.forte / maxf(m.golpes, 1), 100.0 * m.defesa / maxf(m.quadros, 1), m.golpes / minutos])
		por_estilo[est]["pm"] = m.pulo / minutos
		por_estilo[est]["fp"] = float(m.forte) / maxf(m.golpes, 1)
		por_estilo[est]["dp"] = float(m.defesa) / maxf(m.quadros, 1)
	print("IA combos exclusivos completos: %d" % exclusivos)
	chk(exclusivos > 0, "a IA nunca fez combo exclusivo")
	if por_estilo.has("pesado") and por_estilo.has("rapido"):
		chk(por_estilo.pesado.fp > por_estilo.rapido.fp, "pesado não usa mais golpe forte que o rápido")
	if por_estilo.has("acrobatico") and por_estilo.has("pesado"):
		chk(por_estilo.acrobatico.pm > por_estilo.pesado.pm, "acrobático não pula mais que o pesado")
	if por_estilo.has("tecnico") and por_estilo.has("rapido"):
		chk(por_estilo.tecnico.dp > por_estilo.rapido.dp, "técnico não defende mais que o rápido")
	print("IA_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
