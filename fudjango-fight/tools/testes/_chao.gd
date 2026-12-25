extends Node
## Mede se alguma parte do corpo desenhado passa para baixo do chão durante lutas IA x IA.
## Uso: godot --headless --path . --fixed-fps 30 tools/testes/_chao.tscn  (-- --so=a,b)
const PTS := ["head", "neck", "hips", "hand_f", "hand_b", "el_f", "el_b", "kn_f", "kn_b", "foot_f", "foot_b", "sh_f", "sh_b"]
var worst := {}   # estado -> [afundou (m), lutador]

func _ready() -> void:
	var ids: Array = CharDB.ROSTER
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--so="): ids = Array(a.split("=")[1].split(","))
	for k in ids.size():
		var id: String = ids[k]
		var vs: String = ids[(k + 7) % ids.size()]
		Game.match_cfg = {"mode": "quick", "player": id, "opponent": vs, "arena": "japao", "difficulty": 3}
		var fight: Node = load("res://scripts/fight.gd").new()
		add_child(fight)
		for i in 3: await get_tree().process_frame
		fight.sim_mode = true
		fight.p1_ai = AIBrain.new(fight.p1, 3)
		fight.touch.visible = false
		for fr in 1800:
			for f in [fight.p1, fight.p2]:
				_check(f)
			await get_tree().process_frame
			if fight.phase in ["over", "matchend"] or fight.p1.ko or fight.p2.ko and fr > 1500: break
		fight.queue_free()
		await get_tree().process_frame
	var bad := 0
	for st in worst:
		var w = worst[st]
		print("CHAO %-12s desce %.2f m (%s)" % [st, w[0], w[1]])
		if w[0] > 0.12: bad += 1
	print("CHAO_RESULT estados_afundando=%d" % bad)
	get_tree().quit()

func _check(f: Fighter) -> void:
	if f.model == null or not f.model.rigged: return
	var lo := INF
	for k in PTS:
		# braço de trás pintado junto com o corpo (Sanka, Barolo): a junta existe, mas nada é desenhado nela
		if k in ["hand_b", "el_b"] and not f.model.body.has_node("peca_bfa"): continue
		var p: Vector3 = f.model.sprite_point(k)
		if p != Vector3.INF: lo = minf(lo, p.y)
	if lo == INF: return
	# a junta mais baixa deveria estar pelo menos ~5 cm acima do chão (carne/roupa em volta)
	var sink := -(lo - 0.05)
	# deitado/levantando: vale o contorno de verdade do desenho (cabeça, costas, ombros)
	if f.state in ["knockdown", "getup", "defeat"] and absf(f.model.body.rotation_degrees.z) > 15.0:
		sink = maxf(sink, -f.model.outline_low())
		if OS.has_environment("CHAODBG") and -f.model.outline_low() > 0.05: print("DBG ", f.char_id, " ", f.state, " t=%.2f low=%.3f body.y=%.3f rot=%.1f" % [f.state_t, f.model.outline_low(), f.model.body.position.y, f.model.body.rotation_degrees.z])
	var st := f.state
	if not worst.has(st) or sink > worst[st][0]:
		worst[st] = [sink, f.char_id]
