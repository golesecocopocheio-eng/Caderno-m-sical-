extends Node
## Teste da carga do turbo: cada um dos 27 lutadores, dentro da luta de verdade.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_carga.tscn   (ou -- --so=alexandre,ze)
## Verifica: segurar TRF sem energia começa a carga, a barra enche, soltar para, um toque no TRF
## transforma, e um golpe recebido no meio da carga interrompe. Imprime "CARGA_RESULT ok=N falhas=M".
## Com tela (xvfb-run) e -- --so=<id> --foto=/pasta: guarda uma foto do lutador carregando (um por vez).

var fight: Node
var p1: Fighter
var p2: Fighter
var events := []
var results := {}
var fails := 0
var foto := ""


func _ready() -> void:
	var ids: Array = CharDB.ROSTER
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--so="):
			ids = Array(a.split("=")[1].split(","))
		if a.begins_with("--foto="):
			foto = a.split("=")[1]
	for id in ids:
		await _test_char(id)
	var keys := ["comeca", "enche", "solta", "transforma", "golpe_para"]
	print("%-10s %s" % ["lutador", " ".join(keys.map(func(k): return "%-10s" % k))])
	for id in ids:
		var r: Dictionary = results[id]
		var row := []
		for k in keys:
			var ok: bool = r.get(k, false) == true
			if not ok: fails += 1
			row.append("%-10s" % ("ok" if ok else "FALHA"))
		print("%-10s %s" % [id, " ".join(row)])
	print("CARGA_RESULT ok=%d falhas=%d" % [ids.size() * keys.size() - fails, fails])
	get_tree().quit(1 if fails > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _reset() -> void:
	if p1.transformed:
		p1._end_transform()
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.block = false; f.inp.down = false; f.inp.charge = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP; f.invuln = 0.0
	p1.pos = Vector2(-2.0, 0); p2.pos = Vector2(2.0, 0)
	p1.facing = 1; p2.facing = -1
	p1.energy = 0.0; p2.energy = 0.0
	fight.ai.mode = "idle"
	fight.timer = 99999.0
	events.clear()


func _has(k: String) -> bool:
	for e in events:
		if e[0] == k: return true
	return false


func _test_char(id: String) -> void:
	var r := {}
	results[id] = r
	Game.match_cfg = {"mode": "training" if foto == "" else "quick", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	add_child(fight)
	await _frames(3)
	fight.sim_mode = true
	fight.sim_dt = 1.0 / 60.0
	fight.p1_ai = null
	fight.training = false
	p1 = fight.p1; p2 = fight.p2
	p1.power_event.connect(func(f, k, t): events.append([k, t]))
	while fight.phase != "fight":
		await _frames(1)
	# ---- segura TRF sem energia: começa a carga e a barra enche
	_reset()
	p1.inp.transform = true; p1.inp.charge = true
	await _frames(1)
	p1.inp.transform = false
	await _frames(5)
	r.comeca = p1.state == "charge" and _has("tr_charge")
	await _frames(80)
	if foto != "":   # só fotos: não confere nada
		fight.special_label.modulate.a = 1.0
		fight._update_buttons(p1, fight.touch)
		fight.sim_mode = false; fight._carga_prop(p1); fight.sim_mode = true   # a bebida só aparece fora do modo de teste
		await _frames(20)
		get_viewport().get_texture().get_image().save_jpg("%s/carga_%s.jpg" % [foto, id], 0.85)
		r.merge({"comeca": true, "enche": true, "solta": true, "transforma": true, "golpe_para": true})
		fight.queue_free()
		await _frames(3)
		return
	await _frames(90)   # cerca de 2,8 s segurando no total
	r.enche = p1.energy >= ClanSuperPowerSystem.TR_COST and p1.state == "charge"
	# ---- solta: para de carregar
	p1.inp.charge = false
	await _frames(3)
	r.solta = p1.state == "idle" and _has("tr_charge_end")
	# ---- toque no TRF: transforma
	p1.inp.transform = true
	await _frames(1)
	p1.inp.transform = false
	await _frames(70)
	r.transforma = p1.transformed
	# ---- golpe recebido no meio da carga interrompe
	_reset()
	p1.inp.transform = true; p1.inp.charge = true
	await _frames(1)
	p1.inp.transform = false
	await _frames(20)
	var antes := p1.hp
	var golpe: Dictionary = Fighter.ATK.p1.duplicate()
	p1.receive_hit(p2, golpe)
	await _frames(2)
	r.golpe_para = p1.state != "charge" and p1.hp < antes
	p1.inp.charge = false
	fight.queue_free()
	await _frames(3)
