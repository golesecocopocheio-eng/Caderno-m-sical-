extends Node
## Mede três defeitos de corpo (tarefa "Acertar os corpos de três lutadores"):
## 1) cabeça balançando: giro da cabeça em relação ao tronco (graus), máximo menos mínimo, em cada estado;
## 2) corpo afundando no chão caído/levantando: quanto o contorno do desenho e as juntas descem abaixo do chão (m).
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_tres_corpos.tscn  (CHARS=a,b)
const DT := 1.0 / 60.0
const PTS := ["head", "neck", "hips", "hand_f", "hand_b", "el_f", "el_b", "kn_f", "kn_b", "foot_f", "foot_b", "sh_f", "sh_b"]

func _ready() -> void:
	var only := OS.get_environment("CHARS")
	var ids: Array = Array(only.split(",")) if only != "" else Elenco.ROSTER.duplicate()
	for id in ids:
		var r := _mede(id)
		print("TRES %-10s %s" % [id, JSON.stringify(r)])
	get_tree().quit()

func _mk(id: String) -> Fighter:
	var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1
	return f

func _ang(f: Fighter) -> float:
	var hd: Vector3 = f.model.sprite_point("head"); var nk: Vector3 = f.model.sprite_point("neck"); var hp: Vector3 = f.model.sprite_point("hips")
	var a1 := atan2(hd.x - nk.x, hd.y - nk.y); var a2 := atan2(nk.x - hp.x, nk.y - hp.y)
	return rad_to_deg(wrapf(a1 - a2, -PI, PI))

func _mede(id: String) -> Dictionary:
	var f := _mk(id)
	var o := _mk("fujango"); o.pos = Vector2(4.0, 0); o.facing = -1
	f.opponent = o; o.opponent = f
	var res := {}
	for st in ["idle", "walk", "crouch", "block", "hitstun"]:
		f.reset_round(0); f.model.reset_visual(); f.pos = Vector2(0, 0)
		f.state = st; f.state_t = 0.0
		if st == "walk": f.vel = Vector2(2.0, 0)
		var a := []
		for i in 180:
			f.state_t += DT; f.anim_t += DT
			if st == "hitstun": f.state_t = fmod(f.state_t, 0.3)
			f._update_transform(); f._animate(DT)
			if i >= 30: a.append(_ang(f))
		res["cab_" + st] = snappedf(a.max() - a.min(), 0.1)
	# queda de verdade e levantar
	f.reset_round(0); f.model.reset_visual(); f.pos = Vector2(0, 0)
	f.set_state("knockdown"); f.vel = Vector2(-5.0, 7.0)
	var fundo := {"knockdown": 0.0, "getup": 0.0}; var junta := {"knockdown": 0.0, "getup": 0.0}
	var cab_g := []
	for i in 400:
		f.step(DT)
		var st: String = f.state
		if not st in ["knockdown", "getup"]:
			if i > 30: break
			continue
		if st == "getup": cab_g.append(_ang(f))
		if f.on_ground() and absf(f.model.body.rotation_degrees.z) > 15.0:
			fundo[st] = maxf(fundo[st], -f.model.outline_low())
		var lo := INF
		for k in PTS:
			var p: Vector3 = f.model.sprite_point(k)
			if p != Vector3.INF: lo = minf(lo, p.y)
		if lo != INF: junta[st] = maxf(junta[st], -(lo - 0.05))
	res["fundo_caido"] = snappedf(fundo.knockdown, 0.001); res["fundo_levanta"] = snappedf(fundo.getup, 0.001)
	res["junta_caido"] = snappedf(junta.knockdown, 0.001); res["junta_levanta"] = snappedf(junta.getup, 0.001)
	res["cab_getup"] = snappedf(cab_g.max() - cab_g.min(), 0.1) if not cab_g.is_empty() else -1.0
	f.queue_free(); o.queue_free()
	return res
