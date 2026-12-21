extends Node
## Revisão geral: luta computador x computador com TODOS os lutadores (cada um uma vez de
## cada lado), até o fim (TERMINE -> FATALITY -> vitória), com tela de verdade.
## Saída: REV linhas e REV_RESULT.
var main: Node
var t := 0.0
var lutas := []
var i := -1
var ok := 0
var travou := []

func _ready() -> void:
	var ids: Array = Elenco.ROSTER.duplicate()
	for k in ids.size():
		lutas.append([ids[k], ids[(k + 11) % ids.size()]])
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	_proxima()

func _proxima() -> void:
	i += 1
	if i >= lutas.size():
		print("REV_RESULT lutas=%d terminaram=%d travaram=%s" % [lutas.size(), ok, travou])
		get_tree().quit(); return
	var l: Array = lutas[i]
	Game.match_cfg = {"mode": "arcade", "player": l[0], "opponent": l[1], "arena": "sertao", "difficulty": 1, "autoplay": true}
	main.show_screen("fight"); t = 0.0

func _process(dt: float) -> void:
	t += dt
	var f = main.current
	if f == null or not ("phase" in f): return
	if f.phase == "present" and f.phase_t > 0.5 and f.phase_t < 4.0:
		f.phase_t = 4.1   # pula a apresentação (acaba em 4,2 s)
	if f.phase == "fight" and f.p2:
		f.p2.hp = minf(f.p2.hp, 120.0)
	if f.phase == "match_end" and f.phase_t > 0.6:
		ok += 1; print("REV ok ", lutas[i]); _proxima()
	elif t > 70.0:
		travou.append(lutas[i]); print("REV TRAVOU ", lutas[i], " fase=", f.phase); _proxima()
