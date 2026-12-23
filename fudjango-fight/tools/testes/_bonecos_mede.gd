extends Node
## Mede os bonecos parados e caindo (revisão técnica dos bonecos, 5.9.16).
## Parado (4 s): quanto a cabeça e o quadril balançam para os lados, quanto o tronco
## fica torto em relação à vertical e a altura das mãos (acima do ombro = braço levantado).
## Queda: depois de bater no chão, a que altura fica o ponto mais baixo do corpo deitado
## (acima de ~6 cm parece "flutuando").
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_bonecos_mede.tscn  (CHARS=a,b)
const DT := 1.0 / 60.0

func _ready() -> void:
	var only := OS.get_environment("CHARS")
	var ids: Array = Array(only.split(",")) if only != "" else Elenco.ROSTER.duplicate()
	var bad := 0
	for id in ids:
		var r := _mede(id)
		print("BONECO %-10s balanco_cabeca=%.3f balanco_quadril=%.3f torto_med=%.1f torto_max=%.1f mao_f=%.2f mao_b=%.2f mao_no_rosto=%d queda_flutua=%.3f queda_ate_assentar=%.2f" % [id,
			r.head, r.hips, r.tilt, r.tiltmax, r.hf, r.hb, r.face, r.gap, r.settle])
		if r.head > 0.03 or r.gap > 0.06:   # balança para os lados ou fica flutuando deitado
			bad += 1
	print("BONECOS_RESULT lutadores=%d balancando_ou_flutuando=%d" % [ids.size(), bad])
	get_tree().quit()


func _mk(id: String) -> Fighter:
	var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1
	return f


func _mede(id: String) -> Dictionary:
	var f := _mk(id)
	var o := _mk("fujango"); o.pos = Vector2(4.0, 0); o.facing = -1
	f.opponent = o; o.opponent = f
	f.pos = Vector2(0, 0); f.state = "idle"; f.state_t = 0.0
	var hx := []; var px := []; var tilt := 0.0; var tmax := 0.0; var n := 0
	var hf := -INF; var hb := -INF; var face := 0
	var h: float = f.model.sprite_h
	for i in 240:
		f.state_t += DT; f.anim_t += DT
		f._update_transform(); f._animate(DT)
		if i < 60: continue   # deixa assentar
		var hd: Vector3 = f.model.sprite_point("head"); var hp: Vector3 = f.model.sprite_point("hips")
		var nk: Vector3 = f.model.sprite_point("neck")
		hx.append(hd.x); px.append(hp.x)
		var ang := rad_to_deg(atan2(nk.x - hp.x, nk.y - hp.y))
		tilt += absf(ang); tmax = maxf(tmax, absf(ang)); n += 1
		for k in ["f", "b"]:
			var hand: Vector3 = f.model.sprite_point("hand_" + k); var sh: Vector3 = f.model.sprite_point("sh_" + k)
			var rel := (hand.y - sh.y) / h
			if k == "f": hf = maxf(hf, rel)
			else: hb = maxf(hb, rel)
			if absf(hand.x - hd.x) < 0.12 * h and absf(hand.y - hd.y) < 0.12 * h: face += 1
	var res := {"head": _rng(hx), "hips": _rng(px), "tilt": tilt / maxf(n, 1), "tiltmax": tmax, "hf": hf, "hb": hb, "face": 1 if face > 30 else 0}
	# queda de verdade (gravidade do jogo), como um chute que derruba
	f.reset_round(0); f.model.reset_visual(); f.pos = Vector2(0, 0)
	f.set_state("knockdown"); f.vel = Vector2(-5.0, 7.0)
	var gap := 0.0; var settle := -1.0
	for i in 70:
		f.step(DT)
		if f.state != "knockdown": break
		if f.on_ground() and f.state_t > 0.88:
			# já deitado e parado (depois do quique): o corpo deveria encostar no chão
			var lo: float = f.model.outline_low() - f.global_position.y
			gap = maxf(gap, lo)
		if f.on_ground() and settle < 0.0 and absf(f.model.body.rotation_degrees.z) > 80.0:
			settle = f.state_t
	res["gap"] = gap; res["settle"] = settle
	f.queue_free(); o.queue_free()
	return res


func _rng(a: Array) -> float:
	if a.is_empty(): return 0.0
	return a.max() - a.min()
