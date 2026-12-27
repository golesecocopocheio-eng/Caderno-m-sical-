extends Node
## Parado firme (etapa 1 da ficha de 27/12/2026): mede quanto cada lutador se mexe parado.
## Depois de assentar, por 4 s: quanto a cabeça sobe e desce, vai para os lados, quanto o
## boneco estica/encolhe (escala) e entorta (shear), e o ponto mais alto do contorno.
## Também mede a coluna e o pescoço do lutador (CHARS, padrão leo) parado, andando e golpeando.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_parado.tscn  (CHARS=a,b)
const DT := 1.0 / 60.0
const LIMITE := 0.004   # metros de sobe e desce aceitos parado (praticamente parado)

func _ready() -> void:
	var only := OS.get_environment("CHARS")
	var ids: Array = Array(only.split(",")) if only != "" else Elenco.ROSTER.duplicate()
	var bad := 0
	for id in ids:
		var r := _mede(id)
		print("PARADO %-10s cabeca_sobe=%.4f cabeca_lado=%.4f quadril_sobe=%.4f mao_sobe=%.4f escala=%.4f shear=%.4f topo=%.4f" % [id,
			r.hy, r.hx, r.py, r.my, r.sc, r.sh, r.top])
		if r.hy > LIMITE or r.top > LIMITE or r.sc > 0.001: bad += 1
	print("PARADO_RESULT lutadores=%d mexendo=%d" % [ids.size(), bad])
	for id in (Array(OS.get_environment("COLUNA").split(",")) if OS.get_environment("COLUNA") != "" else ["leo"]):
		_coluna(id)
	get_tree().quit()


func _mk(id: String) -> Fighter:
	var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1
	return f


func _par(id: String) -> Array:
	var f := _mk(id)
	var o := _mk("fujango"); o.pos = Vector2(4.0, 0); o.facing = -1
	f.opponent = o; o.opponent = f
	f.pos = Vector2(0, 0); f.state = "idle"; f.state_t = 0.0
	return [f, o]


func _mede(id: String) -> Dictionary:
	var fo := _par(id); var f: Fighter = fo[0]; var o: Fighter = fo[1]
	var hy := []; var hx := []; var py := []; var my := []; var sc := []; var sh := []; var top := []
	for i in 300:
		f.state_t += DT; f.anim_t += DT
		f._update_transform(); f._animate(DT)
		if i < 60: continue
		var hd: Vector3 = f.model.sprite_point("head"); var hp: Vector3 = f.model.sprite_point("hips")
		var mh: Vector3 = f.model.sprite_point("hand_f")
		hy.append(hd.y); hx.append(hd.x); py.append(hp.y); my.append(mh.y)
		sc.append(f.model.body.scale.y); sh.append(float(f.model.spv.shear)); top.append(_alto(f))
	var r := {"hy": _rng(hy), "hx": _rng(hx), "py": _rng(py), "my": _rng(my), "sc": _rng(sc), "sh": _rng(sh), "top": _rng(top)}
	f.queue_free(); o.queue_free()
	return r


## Coluna e pescoço do esqueleto (graus): tronco = quadril + inclinação + peito (0 = de pé, já
## descontada a inclinação do desenho que o "reto" desfaz); cabeça torta = inclinação da cabeça em relação
## à vertical (tronco + pescoço); tranco = maior pulo da cabeça de um quadro para o outro.
const ACOES := [["parado", "idle", ""], ["andando", "walk", ""], ["soco", "attack", "p1"], ["soco2", "attack", "p2"], ["soco_forte", "attack", "hp"],
	["chute", "attack", "k1"], ["chute_alto", "attack", "k2"], ["rasteira", "attack", "lk"], ["defesa", "block", ""], ["apanhando", "hitstun", ""],
["levantando", "getup", ""], ["vitoria", "victory", ""]]

func _coluna(id: String) -> void:
	var fo := _par(id); var f: Fighter = fo[0]; var o: Fighter = fo[1]
	var tot_n := 0.0
	for fz in ACOES:
		f.reset_round(0); f.model.reset_visual(); f.pos = Vector2(0, 0); f.opponent = o; f.facing = 1
		var tmax := 0.0; var nmax := 0.0; var pulo := 0.0; var prev := INF
		if fz[1] == "attack": f._start_attack(fz[2])
		else: f.set_state(fz[1])
		for i in 70:
			if fz[1] in ["attack", "special"] and f.state not in ["attack", "special"]: break
			f.state_t += DT; f.anim_t += DT
			if fz[1] == "walk": f.vel.x = 3.0
			if fz[1] in ["attack", "special"]:
				f._attack_update(DT) if fz[1] == "attack" else f._special_update(DT)
			f._update_transform(); f._animate(DT)
			var rp: Dictionary = f.model.rp
			var tronco: float = float(rp.hip) + float(rp.lean) + float(rp.chest) - f.model.reto
			var cab: float = tronco + float(rp.nod) + f.model.reto   # cabeça em relação à vertical
			tmax = maxf(tmax, absf(tronco)); nmax = maxf(nmax, absf(cab))
			if prev != INF: pulo = maxf(pulo, absf(cab - prev))
			prev = cab
		tot_n = maxf(tot_n, nmax)
		print("COLUNA %-8s %-11s tronco_max=%5.1f cabeca_torta_max=%5.1f cabeca_tranco=%4.1f" % [id, fz[0], tmax, nmax, pulo])
	print("COLUNA_RESULT %s cabeca_torta_max=%.1f" % [id, tot_n])
	f.queue_free(); o.queue_free()


## ponto mais alto do contorno do desenho (já com escala e giro)
func _alto(f: Fighter) -> float:
	var m = f.model; var hi := -INF
	for hp in m.hull:
		var b: int = hp[1]
		if b < 0 or b >= m.last_bones.size(): continue
		var p2: Vector2 = (m.last_bones[b] as Transform2D) * (hp[0] as Vector2)
		hi = maxf(hi, (m.quad.global_transform * Vector3(-p2.x if m.flip_now else p2.x, p2.y, 0.0)).y)
	return hi


func _rng(a: Array) -> float:
	if a.is_empty(): return 0.0
	return a.max() - a.min()
