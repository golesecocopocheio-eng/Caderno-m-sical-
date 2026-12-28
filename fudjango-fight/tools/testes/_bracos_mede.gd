extends Node
## Mede braços e pernas tortos nos golpes (5.10.52+): para cada lutador e golpe (socos, chutes, rasteira),
## percorre o golpe quadro a quadro e anota o quanto cada joelho e cotovelo dobra A MAIS que no desenho
## (graus) e se a junta dobra para o lado contrário do desenho ("torcida"). Também anota onde fica a mão ou
## o pé que bate no meio do golpe (para conferir que o alcance não mudou). Sem tela. Nada muda no jogo.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_bracos_mede.tscn  (CHARS=id1,id2 filtra)
## Imprime uma linha por lutador/golpe e BRACOS_RESULT <média joelho de apoio> <média joelho que chuta> <média cotovelo> <torcidas>.
const GOLPES := ["p1", "p2", "hp", "k1", "k2", "lk", "cp"]

static func _dobra(a: Vector2, b: Vector2, c: Vector2) -> float:
	# ângulo com sinal entre o osso de cima (a->b) e o de baixo (b->c), em graus
	return rad_to_deg(wrapf((c - b).angle() - (b - a).angle(), -PI, PI))

func _ready() -> void:
	var only := OS.get_environment("CHARS")
	var ids: Array = Array(only.split(",")) if only != "" else Elenco.ROSTER.duplicate()
	var soma := {"apoio": 0.0, "chuta": 0.0, "cot": 0.0}; var n := {"apoio": 0, "chuta": 0, "cot": 0}; var torcidas := 0
	for id in ids:
		for g in GOLPES:
			var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1
			var m = f.model
			if not m.rigged:
				f.free(); continue
			var rv: Dictionary = m.rpiv
			var art := {"kf": _dobra(rv.fhip, rv.fknee, rv.fankle), "kb": _dobra(rv.bhip, rv.bknee, rv.bankle),
				"ef": _dobra(rv.fsh, rv.fel, rv.fhand), "eb": _dobra(rv.bsh, rv.bel, rv.bhand)}
			# parado um pouco, depois o golpe
			f.state = "idle"; f.state_t = 0.0
			for q in 20:
				f.state_t += 1.0 / 60.0; f.anim_t += 1.0 / 60.0; f._animate(1.0 / 60.0)
			f.state = "attack"; f.state_t = 0.0; f._start_attack(g)
			var tot: float = float(f.cur_atk.startup) + float(f.cur_atk.active) + float(f.cur_atk.recovery)
			var mx := {"kf": 0.0, "kb": 0.0, "ef": 0.0, "eb": 0.0}; var tor := {"kf": 0, "kb": 0, "ef": 0, "eb": 0}
			var alvo := Vector2.ZERO
			var q := 0
			while f.state_t < tot and q < 200:
				f.state = "attack"; f.state_t += 1.0 / 60.0; f.anim_t += 1.0 / 60.0; f.vel = Vector2.ZERO; f.pos.y = 0.0
				f._animate(1.0 / 60.0); q += 1
				var p: Dictionary = m.pts
				var now := {"kf": _dobra(p.hip_f, p.kn_f, p.foot_f), "kb": _dobra(p.hip_b, p.kn_b, p.foot_b),
					"ef": _dobra(p.sh_f, p.el_f, p.hand_f), "eb": _dobra(p.sh_b, p.el_b, p.hand_b)}
				for k in now:
					var a0: float = art[k]; var a1: float = now[k]
					mx[k] = maxf(mx[k], absf(a1) - absf(a0))
					if absf(a1) > 12.0 and absf(a0) > 4.0 and signf(a1) != signf(a0): tor[k] += 1
				var ph: float = f._phase()
				if OS.get_environment("QUADROS") != "":
					print("Q %s %s ph=%.2f kf=%.0f kb=%.0f ef=%.0f hy=%.3f hype=%.3f pek=%.2f hx=%.3f" % [id, g, ph, now.kf - art.kf, now.kb - art.kb, now.ef - art.ef, m.rp.hy, m.hy_pe, m.pe_k, m.rp.hx])
				if ph >= 1.4 and ph < 1.6 and alvo == Vector2.ZERO:
					var lw: Vector3 = f.limb_world(String(f.cur_atk.get("limb", "hand_n"))) - f.position
					alvo = Vector2(lw.x, lw.y)
			var chute: bool = g in ["k1", "k2", "lk"]
			var ap: float = mx.kb if chute else maxf(mx.kf, mx.kb)
			soma.apoio += ap; n.apoio += 1
			if chute: soma.chuta += mx.kf; n.chuta += 1
			else: soma.cot += mx.ef; n.cot += 1
			var t_tot: int = int(tor.kf + tor.kb + tor.ef + tor.eb); torcidas += t_tot
			print("BR %s %s apoio=%.0f chuta=%.0f cot_f=%.0f cot_b=%.0f torc=%d,%d,%d,%d alvo=%.2f,%.2f" % [id, g, ap, mx.kf if chute else 0.0, mx.ef, mx.eb, tor.kf, tor.kb, tor.ef, tor.eb, alvo.x, alvo.y])
			f.free()
	print("BRACOS_RESULT apoio=%.1f chuta=%.1f cot=%.1f torcidas=%d" % [soma.apoio / maxi(n.apoio, 1), soma.chuta / maxi(n.chuta, 1), soma.cot / maxi(n.cot, 1), torcidas])
	get_tree().quit()
