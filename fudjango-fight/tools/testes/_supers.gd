extends Node
## SUPREMOS IGUAIS: dano, golpes e energia do supremo de cada lutador, normal e transformado, como jogador e como
## adversário. Uso: godot --headless --path . --fixed-fps 60 tools/testes/_supers.tscn -> "SUPERS_RESULT ok=N falhas=M"
var ok := 0
var fails := 0


func _check(c: bool, t: String) -> void:
	if c: ok += 1
	else: fails += 1; print("  FALHA ", t)


func _ready() -> void:
	var nomes := {}
	for id in Elenco.ROSTER:
		var r := []
		for lado in [0, 1]:
			for forma in [false, true]: r.append(await _mede(id, lado, forma))
		print("SUPER %-10s dano %s energia roubada %s" % [id, r.map(func(x): return snappedf(x[0], 0.1)), r.map(func(x): return snappedf(x[1], 0.1))])
		for n in 4:
			var x: Array = r[n]
			_check(absf(float(x[0]) - Fighter.DANO_SUPER * (Fighter.TURBO_DANO if n % 2 == 1 else 1.0)) < 1.0, "%s: supremo tira %.0f" % [id, x[0]])
			_check(float(x[1]) < 1.0, "%s: supremo rouba %.0f de energia" % [id, x[1]])
		var nome := String(ClanSuperPowerSystem.special_name(id, "super"))
		_check(nome != "" and not nomes.has(nome), "%s: nome de supremo repetido (%s)" % [id, nome]); nomes[nome] = id
	# as mesmas funções para todos: golpes, assinatura, defesa, transformação, supremo e combo
	for id in Elenco.ROSTER:
		var k := ClanSuperPowerSystem.kit(id)
		for c in ["n", "sig", "def", "tr", "ult", "combo", "win"]: _check(k.has(c), "%s sem %s" % [id, c])
	print("SUPERS_RESULT ok=%d falhas=%d" % [ok, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _mede(id: String, lado: int, forma: bool) -> Array:
	seed(7)
	var vs := "leo" if id != "leo" else "ze"
	Game.match_cfg = {"mode": "training", "player": id if lado == 0 else vs, "opponent": vs if lado == 0 else id, "arena": "sertao", "difficulty": 1}
	var fight: Node = load("res://scripts/fight.gd").new(); add_child(fight)
	for i in 3: await get_tree().process_frame
	fight.sim_mode = true; fight.sim_dt = 1.0 / 60.0; fight.training = false; fight.timer = 99999.0; fight.phase = "fight"; fight.ai.mode = "idle"
	var a: Fighter = fight.p1 if lado == 0 else fight.p2
	var b: Fighter = fight.p2 if lado == 0 else fight.p1
	for f in [a, b]:
		f.training_dummy = false; f.inp.clear_presses(); f.inp.x = 0; f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0
	a.pos = Vector2(-0.6 if lado == 0 else 0.6, 0); b.pos = -a.pos
	a.facing = 1 if lado == 0 else -1; b.facing = -a.facing
	if forma: a.energy = 100.0; a._start_transform()
	for i in 90: await get_tree().process_frame
	a.energy = 100.0; b.energy = 50.0; b.hp = Fighter.MAX_HP
	a._start_special("super")
	var en := 0.0
	for i in 480:
		await get_tree().process_frame
		en = maxf(en, 50.0 - b.energy)
	var r := [Fighter.MAX_HP - b.hp, en]
	fight.queue_free(); await get_tree().process_frame
	return r
