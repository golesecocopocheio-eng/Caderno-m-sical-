extends Node
## Quebra de guarda e combo aéreo, iguais para todos os lutadores.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_combo_ar.tscn -> "COMBO_AR_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0; var fight
func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", txt)
func _passo(n: int, defende := false, pula := false) -> void:
	for i in n:
		fight.p2.inp.block = defende; fight.p2.inp.x = 0
		if pula: fight.p1.jump_buf = 0.2
		fight.p1.step(1.0 / 60.0)
		fight.p2.step(1.0 / 60.0)
func _zera(d := 0.95) -> void:
	for f in [fight.p1, fight.p2]:
		f.set_state("idle"); f.vel = Vector2.ZERO; f.pos.y = 0.0; f.hp = Fighter.MAX_HP; f.combo_taken = 0; f.invuln = 0.0
		f.guarda = Fighter.GUARDA_MAX; f.guarda_t = 0.0; f.ar_left = 0; f.buffer = ""; f.jump_buf = 0.0; f.energy = 0.0; f.def_t = 0.0; f.furia_t = 0.0
		f.inp = Fighter.FInput.new()
	fight.p1.pos.x = -d * 0.5; fight.p2.pos.x = d * 0.5
func _ready() -> void:
	var danos := {}
	for id in Elenco.ROSTER:
		Game.match_cfg = {"mode": "quick", "player": id, "opponent": "ze" if id != "ze" else "leo", "arena": "japao", "difficulty": 1, "sim": true}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false); fight.phase = "fight"
		var a: Fighter = fight.p1; var b: Fighter = fight.p2
		# ---- lança
		_zera(); a.inp.down = true; a.buffer = "punch_h"; a.buffer_t = 0.2; a._ground_control(0.0); a.inp.down = false
		chk(a.cur_atk.get("lanca", false), id + ": ↓+B não é o lançador")
		var subiu := false; var alto := 0.0
		for q in 40:
			_passo(1)
			if b.ar_left > 0: subiu = true
			alto = maxf(alto, b.pos.y)
			if subiu and a.state == "attack": break
		chk(subiu, id + ": não lançou")
		danos[id] = snappedf(Fighter.MAX_HP - b.hp, 0.1)
		# ---- o pulo sai direto e o golpe aéreo acerta
		var pulou := false; var g0 := b.combo_taken; var acertos := 0
		for q in 60:
			if a.state == "attack" and a.on_ground() and not pulou: a.jump_buf = 0.2
			if a.state in ["prejump", "jump"]: pulou = true
			if a.state == "jump" and b.pos.y - a.pos.y < 1.2 and a.vel.y < 8.0: a.buffer = "punch"; a.buffer_t = 0.1
			elif a.state == "attack" and not a.on_ground() and a.hits_done > 0: a.buffer = "kick"; a.buffer_t = 0.1
			_passo(1); alto = maxf(alto, b.pos.y)
			if b.combo_taken > g0 + acertos: acertos = b.combo_taken - g0
			if b.on_ground() and q > 10: break
		chk(pulou, id + ": o pulo não saiu do lançador"); chk(acertos >= 1, id + ": nenhum golpe aéreo acertou")
		chk(alto < 3.2, "%s: subiu demais (%.2f)" % [id, alto])
		# ---- limite no ar: nunca passa de AR_MAX
		_zera(); b.set_state("knockdown"); b.pos.y = 1.0; b.vel = Vector2(0, 5); b.ar_left = Fighter.AR_MAX
		var n := 0
		for q in 12:
			var h: float = b.hp
			b.receive_hit(a, {"dmg": 40.0, "hitstun": 0.3, "push": 1.0, "uid": 900 + q}); _passo(1)
			if b.hp < h: n += 1
		chk(n == Fighter.AR_MAX, "%s: levou %d golpes no ar" % [id, n])
		# quem cai de um golpe comum continua sem poder levar golpe no ar
		_zera(); b.set_state("knockdown"); b.pos.y = 1.0; b.vel = Vector2(0, 5)
		chk(b.receive_hit(a, {"dmg": 40.0}) == "whiff", id + ": queda comum virou combo aéreo")
		# ---- quebra de guarda: três pesados defendidos seguidos
		_zera(); var quebrou := 0; b.inp.block = true; b.set_state("block"); b.block_press_t = 9.0
		for q in 6:
			a.pos.x = -0.5; b.pos.x = 0.5; b.inp.block = true
			if b.state != "blockstun": b.set_state("block")
			b.block_press_t = 9.0
			var hh: Dictionary = Fighter.ATK.hp.duplicate(); b.receive_hit(a, hh)
			if b.state == "stagger": quebrou = q + 1; break
		chk(quebrou == 3, "%s: guarda quebrou no golpe %d" % [id, quebrou])
		chk(is_equal_approx(b.guarda, Fighter.GUARDA_MAX), id + ": guarda não encheu depois da quebra")
		_passo(70); chk(b.state != "stagger", id + ": não saiu do tonto")
		# leve gasta pouco e volta sozinha
		_zera(); b.inp.block = true; b.set_state("block"); b.block_press_t = 9.0; b.receive_hit(a, Fighter.ATK.p1.duplicate())
		var g1: float = b.guarda; chk(g1 < 100.0 and g1 > 85.0, "%s: soco leve gastou %.0f" % [id, 100.0 - g1])
		_passo(120); chk(b.guarda > 99.0, id + ": a guarda não voltou")
		fight.free()
	var vals := {}
	for id in danos: vals[danos[id]] = true
	chk(vals.size() == 1, "dano do lançador diferente: %s" % str(danos))
	print("COMBO_AR_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
