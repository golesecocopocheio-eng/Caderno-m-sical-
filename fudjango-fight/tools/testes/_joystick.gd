extends Node
## Teste do direcional de toque: arrasta o dedo no direcional e confere se o lutador anda, pula,
## agacha e volta ao repouso; aperta os botões e confere os golpes. (uso em teste, com tela)
var fight: Node
var log := []

func _ready() -> void:
	Game.match_cfg = {"mode": OS.get_environment("MODE") if OS.has_environment("MODE") else "training", "player": OS.get_environment("CHAR") if OS.has_environment("CHAR") else "fujango", "opponent": "leo", "arena": "japao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	for i in 900:   # passa a apresentação do round
		await get_tree().process_frame
		if fight.phase == "fight" and fight.touch.visible and i > 30: break
	var tc: TouchControls = fight.touch
	var p1: Fighter = fight.p1
	fight.p2.pos.x = 4.0
	print("JOY tela=", get_viewport().get_visible_rect().size, " centro=", tc.stick_center, " raio=", tc.stick_radius, " fase=", fight.phase, " visivel=", tc.visible)
	var c: Vector2 = tc.stick_center
	var r: float = tc.stick_radius
	# 1) frente
	var x0 := p1.pos.x
	await _drag(c, c + Vector2(r * 0.9, 0), 40)
	print("JOY dbg side=", tc.side, " size=", tc.size, " stick_touch=", tc.stick_touch, " vec=", tc.stick_vec, " dir=", tc.direction(), " inp.x=", p1.inp.x, " can_act=", p1.can_act())
	_ok("andar para frente", p1.pos.x > x0 + 0.3, "x %.2f -> %.2f estado %s" % [x0, p1.pos.x, p1.state])
	await _release(); await _frames(12)
	_ok("soltar = repouso", p1.state == "idle" and absf(p1.vel.x) < 0.5, "estado %s vel %.2f" % [p1.state, p1.vel.x])
	# 2) trás
	x0 = p1.pos.x
	await _drag(c, c - Vector2(r * 0.9, 0), 40)
	_ok("recuar", p1.pos.x < x0 - 0.3, "x %.2f -> %.2f" % [x0, p1.pos.x])
	await _release(); await _frames(10)
	# 3) baixo
	await _drag(c, c + Vector2(0, r * 0.9), 15)
	_ok("agachar", p1.state == "crouch", "estado %s" % p1.state)
	await _release(); await _frames(10)
	# 4) cima
	var maxy := 0.0
	_touch(0, c, true); await _frames(1)
	_dragto(0, c - Vector2(0, r * 0.9))
	for i in 40:
		maxy = maxf(maxy, p1.pos.y); await get_tree().process_frame
	await _release(); await _frames(40)
	_ok("pular e aterrissar", maxy > 0.5 and p1.on_ground(), "altura %.2f no chão %s" % [maxy, p1.on_ground()])
	# 5) botões
	for bn in ["a", "x", "def", "sp"]:
		fight.p2.pos.x = p1.pos.x + 1.2
		p1.energy = 100
		var b = tc.buttons[bn]
		_touch(1, b.pos, true); await _frames(3)
		var st := p1.state
		_touch(1, b.pos, false); await _frames(30)
		_ok("botão " + bn, st in ["attack", "block", "special"], "estado %s" % st)
	var falhas := log.filter(func(l): return not l[1]).size()
	print("JOY_RESULT ok=%d falhas=%d" % [log.size() - falhas, falhas])
	get_tree().quit()

func _ok(nm: String, cond: bool, info: String) -> void:
	log.append([nm, cond]); print("JOY %s %s (%s)" % ["ok   " if cond else "FALHA", nm, info])

func _frames(n: int) -> void:
	for i in n: await get_tree().process_frame

func _touch(idx: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = idx; e.position = p; e.pressed = down
	Input.parse_input_event(e)

func _dragto(idx: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new(); e.index = idx; e.position = p
	Input.parse_input_event(e)

func _drag(a: Vector2, b: Vector2, hold: int) -> void:
	_touch(0, a, true); await _frames(2)
	for k in 5:
		_dragto(0, a.lerp(b, (k + 1) / 5.0)); await get_tree().process_frame
	await _frames(hold)

func _release() -> void:
	_touch(0, Vector2.ZERO, false); await _frames(1)
