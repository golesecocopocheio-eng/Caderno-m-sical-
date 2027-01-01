class_name AIBrain
extends RefCounted
## Inteligência artificial executada no próprio aparelho. 3 níveis (0, 1, 2); o modo história usa
## os valores do meio também (ex.: 1.4), misturando os dois níveis vizinhos.

const LEVELS := [
	{"react": 0.42, "block": 0.18, "parry": 0.0, "aggr": 0.45, "combo": 0.25, "special": 0.12, "dodge": 0.04, "anti_air": 0.15},
	{"react": 0.26, "block": 0.45, "parry": 0.05, "aggr": 0.6, "combo": 0.55, "special": 0.25, "dodge": 0.12, "anti_air": 0.4},
	{"react": 0.14, "block": 0.72, "parry": 0.18, "aggr": 0.75, "combo": 0.85, "special": 0.35, "dodge": 0.22, "anti_air": 0.7},
]

var me: Fighter
var lv := {}
var think_t := 0.0
var plan := ""
var plan_t := 0.0
var segue_ar := false; var segue_vai := false   # combo aéreo
var combo_left := 0
var press_t := 0.0
var mode := "fight"   # fight | idle | block | attack (modo treino)
var rng := RandomNumberGenerator.new()
var estilo := ""
var seq_ex := []          # combo exclusivo do lutador (botões em ordem)
var no_combo_ex := false  # está fazendo o combo exclusivo agora

## Estratégia de cada estilo de luta (padrão 9, etapa 4): soma ou tira um pouco dos números do nível.
## O nível (fácil, médio, difícil) continua mandando; o estilo só muda o jeito de lutar.
const ESTRATEGIA := {
	"rapido": {"aggr": 0.12, "combo": 0.1, "block": -0.05, "react": -0.03},          # pressiona de perto
	"pesado": {"aggr": -0.1, "block": 0.1, "parry": 0.03, "forte": 0.35},            # espera, defende e pune forte
	"acrobatico": {"jump": 0.2, "anti_air": 0.1},                                    # pula e ataca do alto
	"tecnico": {"block": 0.12, "parry": 0.08, "aggr": -0.05, "combo": 0.05},          # defende e revida
	"imprevisivel": {"special": 0.05, "dodge": 0.05, "solto": 0.5},                   # muda de ritmo
}


func _init(f: Fighter, level: float) -> void:
	me = f
	lv = nivel(level)
	rng.randomize()
	estilo = CombatData.style_id(f.char_id) if f.char_id != "" else ""
	var m: Dictionary = ESTRATEGIA.get(estilo, {})
	for k in m:
		if lv.has(k):
			lv[k] = clampf(float(lv[k]) + float(m[k]), 0.0 if k != "react" else 0.08, 0.95)
		else:
			lv[k] = float(m[k])
	if not f.kit.is_empty() and f.kit.has("combo"):
		seq_ex = (f.kit.combo.get("seq", []) as Array).duplicate()


## números do nível: inteiro = igual à tabela; com vírgula = mistura dos dois níveis vizinhos
static func nivel(level: float) -> Dictionary:
	var a := clampf(level, 0.0, 2.0)
	var i0 := mini(int(floor(a)), 1)
	var t := a - i0
	var r := {}
	for k in (LEVELS[0] as Dictionary):
		r[k] = lerpf(float(LEVELS[i0][k]), float(LEVELS[i0 + 1][k]), t)
	return r


func update(dt: float, projectiles: Array) -> void:
	me.cpu_escolhe = true
	var i := me.inp
	i.clear_presses()
	var o := me.opponent
	if o == null:
		return
	if mode == "idle":
		i.x = 0; i.block = false
		return
	if mode == "block":
		i.x = 0; i.block = true
		return
	var d := absf(o.pos.x - me.pos.x)
	var toward := 1 if o.pos.x > me.pos.x else -1
	# carga do turbo (TRF segurado): continua enquanto o adversário está longe e quieto
	if me.state == "charge" and me.gole_t > 0.0:
		i.charge = true   # o gole do Kelvin chefão vai até o fim, a não ser que leve um golpe
		return
	if me.state == "charge":
		var perigo := d < 2.6 or o.state in ["special", "super"] or me.energy >= ClanSuperPowerSystem.TR_COST + 10.0
		i.charge = not perigo
		return
	i.charge = false
	think_t -= dt
	plan_t -= dt
	press_t -= dt

	# combo aéreo: lançou, sobe atrás e bate
	if me.state == "attack" and me.cur_atk.get("lancou", false):
		if o.ar_left > 0 and not segue_ar:
			segue_ar = true; segue_vai = rng.randf() < lv.combo + 0.15
		if segue_vai: i.jump = true
		return
	segue_ar = false
	if o.ar_left > 0 and not o.on_ground() and d < 1.9 and press_t <= 0.0:
		if me.state == "jump" and o.pos.y - me.pos.y < 1.2:
			i.punch = o.ar_left > 1; i.kick = not i.punch; press_t = 0.09
			return
	# continuar combo
	if combo_left > 0 and me.state == "attack" and me.hits_done > 0 and press_t <= 0:
		# combo exclusivo do lutador: aperta o próximo botão da sequência dele
		if no_combo_ex and me.combo_done.size() < seq_ex.size() and ClanSuperPowerSystem.combo_prefix(me.char_id, me.combo_done):
			i.set(String(seq_ex[me.combo_done.size()]), true)
			combo_left -= 1
			press_t = 0.08
			return
		no_combo_ex = false
		if me.cur_atk.has("chain_p") and rng.randf() < 0.5:
			i.punch = true
		elif me.cur_atk.has("chain_k"):
			i.kick = true
		elif me.cur_atk.has("chain_p"):
			i.punch = true
		combo_left -= 1
		press_t = 0.08
		return

	var threat := o.state in ["attack", "special", "super"] and d < 2.6
	var proj_threat := false
	for p in projectiles:
		if p.owner != me and absf(p.x - me.pos.x) < 3.2 and signf(me.pos.x - p.x) == signf(p.dir):
			proj_threat = true

	if think_t > 0:
		_hold(i, toward)
		return
	var solto := float(lv.get("solto", 0.0))   # imprevisível: ritmo irregular
	think_t = lv.react * rng.randf_range(0.7 - solto * 0.4, 1.3 + solto)
	if mode == "attack":
		plan = "approach" if d > 1.4 else "poke"
		_hold(i, toward)
		return

	# furiosa com a provocação: esquece a defesa e vai para cima
	if me.furia_t > 0.0 and me.can_act():
		if d > 1.2: plan = "approach"; _hold(i, toward)
		else: _attack(i, toward, d)
		return
	# defesa especial (DEF + SP) quando o adversário ataca de perto
	if (threat or proj_threat) and me.can_act() and me.energy >= ClanSuperPowerSystem.DEF_COST and me.def_cd <= 0.0 and not me.kit.is_empty() and rng.randf() < lv.block * 0.35:
		i.block = true; i.special = true
		return
	if (threat or proj_threat) and me.can_act():
		var r := rng.randf()
		if r < lv.dodge and not proj_threat:
			i.block = true; i.block_pressed = true; i.x = -toward
			plan = ""; return
		if r < lv.block + lv.dodge:
			plan = "block"; plan_t = 0.45
			if rng.randf() < lv.parry:
				i.block_pressed = true
			_hold(i, toward); return
		if proj_threat and rng.randf() < 0.5:
			if rng.randf() < 0.5:
				i.down = true; plan = ""; return   # agacha e a magia passa por cima
			i.jump = true; i.x = toward; return
	# anti-aéreo
	if o.state == "jump" and d < 2.4 and rng.randf() < lv.anti_air and me.can_act():
		if me.energy >= 25 and rng.randf() < 0.5:
			i.special = true; i.x = -toward
		else:
			i.kick = true
		return
	# punir golpe errado
	if o.state in ["stagger"] or (o.state in ["attack", "special"] and o._phase() >= 2.0 and d < 1.5):
		_attack(i, toward, d); return
	if me.energy >= 100 and d < 4.0 and rng.randf() < 0.6:
		i.super_ = true; return
	# transformação: com energia sobrando e um pouco de distância
	if not me.transformed and not me.kit.is_empty() and me.energy >= ClanSuperPowerSystem.TR_COST + 10.0 and d > 2.2 and rng.randf() < 0.35:
		i.transform = true; return
	if me.transformed and not me.supreme and me.kit.has("tr2") and me.energy >= ClanSuperPowerSystem.TR_COST + 10.0 and d > 2.0 and rng.randf() < 0.3:
		i.transform = true; return
	# explosão em área (ex.: CHATGPT!): só de perto e sem repetir sem parar
	var burster: bool = ClanSuperPowerSystem.remap_special(me.char_id, "projectile") == "burst"
	if burster and d < 2.3 and me.energy >= 30 and me.burst_cd <= 0.0 and me.can_act() and rng.randf() < lv.special:
		i.special = true; i.x = 0; i.down = false; return
	if d > 3.4 and not me.transformed and not me.kit.is_empty() and me.energy < ClanSuperPowerSystem.TR_COST and o.state in ["idle", "walk", "block", "crouch"] and rng.randf() < lv.special * 0.5:
		i.transform = true; i.charge = true; return
	if d > 3.2:
		var r2 := rng.randf()
		if burster:
			plan = "approach"; _hold(i, toward); return
		if r2 < lv.special * 0.6 and me.energy >= 20:
			i.special = true; i.x = 0; return
		if r2 < lv.special and me.energy >= 20:
			i.special = true; i.x = toward; return
		if r2 < lv.special + 0.02 + float(lv.get("jump", 0.0)) * 0.3:   # 26/12/2026: sem pular à toa
			i.jump = true; i.x = toward; plan = "jumpin"; return
		plan = "approach"
	elif d > 1.15:
		if rng.randf() < float(lv.get("jump", 0.0)) * 0.12 and me.can_act():
			i.jump = true; i.x = toward; plan = "jumpin"; return   # acrobático: entra pulando
		plan = "approach" if rng.randf() < lv.aggr + 0.15 else ("retreat" if rng.randf() < 0.12 else "wait")   # menos vaivém
		plan_t = 0.4
	else:
		if rng.randf() < lv.aggr:
			_attack(i, toward, d); return
		plan = "block" if rng.randf() < lv.block else "retreat"
		plan_t = 0.35
	_hold(i, toward)


func _attack(i: Fighter.FInput, toward: int, d: float) -> void:
	var r := rng.randf()
	if me.energy >= 25 and r < lv.special * 0.7:
		i.special = true
		i.down = d < 2.2
		i.x = toward if not i.down else 0
		return
	# combo exclusivo do lutador (mais vezes nos níveis altos)
	if seq_ex.size() >= 2 and rng.randf() < lv.combo * 0.35:
		i.set(String(seq_ex[0]), true)
		no_combo_ex = true
		combo_left = seq_ex.size() - 1
		press_t = 0.1
		return
	no_combo_ex = false
	var r2 := rng.randf()
	var forte := float(lv.get("forte", 0.0))   # pesado: prefere os golpes fortes
	if d < 1.25 and rng.randf() < lv.combo * 0.22:
		i.down = true; i.punch_h = true       # lança para o combo aéreo
		combo_left = 0; press_t = 0.1
		return
	if r2 < 0.15:
		i.down = true; i.kick = true          # chute baixo
	elif r2 < 0.3 + forte * 0.5:
		i.x = toward; i.punch_h = true        # soco forte
	elif r2 < 0.3 + forte:
		i.kick_h = true                       # chute forte
	elif r < 0.55:
		i.punch = true
	else:
		i.kick = true
	combo_left = 2 if rng.randf() < lv.combo else 0
	press_t = 0.1


func _hold(i: Fighter.FInput, toward: int) -> void:
	i.down = false
	match plan:
		"approach":
			i.x = toward; i.block = false
			if me.state == "jump" and absf(me.opponent.pos.x - me.pos.x) < 1.8:
				i.kick = true
		"jumpin":
			if me.state == "jump" and absf(me.opponent.pos.x - me.pos.x) < 1.9:
				i.kick = true; plan = ""
		"retreat":
			i.x = -toward; i.block = false
		"block":
			i.x = 0; i.block = plan_t > 0
			# golpe baixo -> defende agachado; golpe aéreo -> defende em pé
			var oo := me.opponent
			var oa: Dictionary = oo.cur_atk if oo.state in ["attack", "special"] else {}
			i.down = i.block and oa.get("low", false) and rng.randf() < 0.35 + lv.block * 0.6
			if plan_t <= 0: plan = ""
		"poke":
			i.x = 0
			if me.can_act():
				var r2 := rng.randf()
				i.punch = r2 < 0.3
				i.punch_h = r2 >= 0.3 and r2 < 0.5
				i.kick = r2 >= 0.5 and r2 < 0.78
				i.kick_h = r2 >= 0.78
				plan = ""
		_:
			i.x = 0; i.block = false
