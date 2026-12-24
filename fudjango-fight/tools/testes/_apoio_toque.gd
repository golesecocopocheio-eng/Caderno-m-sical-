extends Node
## Super Disco da Destruição pelo botão de toque ULT (como no celular): toca no botão com o dedo e
## confere que o adversário vira disco, a Milly aparece sozinha, faz o remix e sai da arena.
## Uso (com tela, tamanho de celular): godot --path . --resolution 1600x720 tools/testes/_apoio_toque.tscn
##   -> "APOIO_TOQUE_RESULT ok=N falhas=M"
var fight: Node
var ok := 0
var fails := 0


func _ready() -> void:
	Game.match_cfg = {"mode": "training", "player": "sanka", "opponent": "leo", "arena": "brasil", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	for i in 900:   # passa a apresentação do round
		await get_tree().process_frame
		if fight.phase == "fight" and fight.touch.visible and i > 30: break
	var tc: TouchControls = fight.touch
	var p1: Fighter = fight.p1
	var p2: Fighter = fight.p2
	fight.ai.mode = "idle"
	p1.pos.x = -1.0; p2.pos.x = 0.4; p1.energy = 100.0
	await _frames(20)
	var b = tc.buttons["ult"]
	_touch(1, b.pos, true); await _frames(3)
	_touch(1, b.pos, false)
	var disco := false; var milly := false; var saiu := false
	for i in 400:
		await get_tree().process_frame
		if p2.state == "captured" and p2.cap_kind == "remix": disco = true
		if fight.caps.has(p2) and is_instance_valid(fight.caps[p2].get("ap")): milly = true
		if disco and p2.state != "captured" and p1.state == "idle": saiu = true; break
	await _frames(5)
	var sobrou := 0
	for ch in fight.get_children():
		if String(ch.name).begins_with("apoio_"): sobrou += 1
	_check(disco, "toque no ULT: adversário virou disco")
	_check(milly, "toque no ULT: Milly apareceu sozinha")
	_check(saiu and sobrou == 0, "toque no ULT: disco explodiu, Milly saiu e o Sanka voltou a lutar")
	_check(p2.hp < Fighter.MAX_HP, "toque no ULT: dano %d" % (Fighter.MAX_HP - p2.hp))
	print("APOIO_TOQUE_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _check(cond: bool, txt: String) -> void:
	if cond: ok += 1
	else: fails += 1
	print("  %s %s" % ["ok   " if cond else "FALHA", txt])


func _frames(n: int) -> void:
	for i in n: await get_tree().process_frame


func _touch(idx: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = idx; e.position = p; e.pressed = down
	Input.parse_input_event(e)
