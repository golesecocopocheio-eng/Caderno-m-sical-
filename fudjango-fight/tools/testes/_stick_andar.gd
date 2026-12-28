extends Node
## Teste do direcional de andar no celular (28/12/2026, pedido do Sanka: "ajustar stick de andar pra frente pra trás").
## Arrasta o dedo de verdade no direcional (toque e arrasto) e confere, em todos os lutadores:
## andar para frente e para trás com o dedo um pouco torto (sem pular nem agachar sem querer), trocar de frente para trás
## com arrasto curto, dedo tremendo na borda sem corrida nem recuo sem querer, e que pular, agachar, pular na diagonal,
## corrida (frente, frente) e recuo (trás, trás) continuam funcionando.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_stick_andar.tscn   ->  "STICK_RESULT ok=N falhas=M"
const DT := 1.0 / 60.0
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter; var tc: TouchControls
var c := Vector2.ZERO; var r := 0.0
var viu := {}   # estados que apareceram durante um trecho


func chk(cond: bool, txt: String) -> void:
	if cond: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(id: String, op: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "training", "player": id, "opponent": op, "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	p1 = fight.p1; p2 = fight.p2; tc = fight.touch
	for f in [p1, p2]:
		f.cd = f.cd.duplicate(); f.cd.chaos = 0.0
	for i in 90: fight._process(DT)
	tc._layout(); c = tc.stick_center; r = tc.stick_radius


func zera() -> void:
	for f in [p1, p2]:
		if f.transformed: f._end_transform()
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.dodge_z = 0.0; f.buffer = ""; f.dir_hist = []
		f.cur_atk = {}; f.energy = 0.0; f.running = false; f.prev_dir = 0; f.last_back_tap = -9.0; f.last_fwd_tap = -9.0
		f.furia_ida = 0.0
	p1.pos = Vector2(-2.5, 0); p2.pos = Vector2(2.5, 0); p1.facing = 1; p2.facing = -1
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0; fight.relogio = 0.0
	if tc.stick_touch != -1: tc._touch_up(tc.stick_touch)
	tc.held = {}; tc.pressed_now = {}
	for i in 5: fight._process(DT)


func passo(n: int) -> void:
	for i in n:
		fight._process(DT); viu[p1.state] = true
		if p1.running: viu["corrida"] = true


func toca(p: Vector2) -> void: tc._touch_down(0, p)
func move(p: Vector2) -> void: tc._stick_move(p)
func solta() -> void: tc._touch_up(0)
## ponto a uma fração do raio, num ângulo (graus; 0 = frente/direita, positivo = para cima)
func em(frac: float, graus: float) -> Vector2:
	var a := deg_to_rad(graus)
	return c + Vector2(cos(a), -sin(a)) * r * frac


func _ready() -> void:
	var ids: Array = Elenco.ROSTER
	if OS.has_environment("CHARS"): ids = OS.get_environment("CHARS").split(",")
	for id in ids:
		monta(id, "fabio" if id != "fabio" else "leo")
		# 1) frente com o dedo 35° para cima (o polegar escorrega): anda, não pula
		zera(); viu = {}; var x0 := p1.pos.x
		toca(c); move(em(0.5, 35)); move(em(1.0, 35)); passo(40)
		chk(p1.pos.x > x0 + 0.6 and not viu.has("prejump") and not viu.has("jump"), "%s: frente torta para cima andou %.2f, estados %s" % [id, p1.pos.x - x0, viu.keys()])
		solta(); passo(15)
		# 2) trás com o dedo 35° para baixo: anda para trás, não agacha
		zera(); viu = {}; x0 = p1.pos.x
		toca(c); move(em(0.5, 215)); move(em(1.0, 215)); passo(40)
		chk(x0 - p1.pos.x > 0.5 and not viu.has("crouch"), "%s: trás torta para baixo andou %.2f, estados %s" % [id, x0 - p1.pos.x, viu.keys()])
		solta(); passo(15)
		# 3) trocar de frente para trás sem levantar o dedo: arrasta bem para frente e volta só 1 raio
		zera(); viu = {}
		toca(c); for k in 6: move(c + Vector2(r * 0.3 * (k + 1), 0))
		passo(20)
		var xf := c.x + r * 1.8
		for k in 5: move(Vector2(xf - r * 0.2 * (k + 1), c.y))
		passo(20)
		chk(p1.inp.x == -1 and p1.vel.x < -0.5, "%s: voltando 1 raio depois de ir para frente: inp.x %d vel %.2f" % [id, p1.inp.x, p1.vel.x])
		solta(); passo(15)
		# 4) dedo tremendo na borda do andar para trás por 1 s: anda para trás sem recuo; para frente sem corrida
		zera(); viu = {}
		toca(c); move(em(0.25, 180))
		for k in 60:
			move(em(0.2 if k % 2 == 0 else 0.26, 180)); passo(1)
		chk(not viu.has("recuo"), "%s: dedo tremendo para trás deu recuo sem querer (%s)" % [id, viu.keys()])
		solta(); passo(15)
		zera(); viu = {}
		toca(c); move(em(0.25, 0))
		for k in 60:
			move(em(0.2 if k % 2 == 0 else 0.26, 0)); passo(1)
		chk(not viu.has("corrida"), "%s: dedo tremendo para frente deu corrida sem querer" % id)
		solta(); passo(15)
		# 5) continuam valendo: pular reto, pular na diagonal para frente, agachar
		zera(); viu = {}
		toca(c); move(em(1.0, 90)); passo(8)
		chk(viu.has("prejump") or viu.has("jump"), "%s: para cima não pulou (%s)" % [id, viu.keys()])
		solta(); passo(60)
		zera(); viu = {}; x0 = p1.pos.x
		toca(c); move(em(1.0, 45)); passo(8)
		var pulou := viu.has("prejump") or viu.has("jump")
		solta(); passo(50)
		chk(pulou and p1.pos.x > x0 + 0.5, "%s: diagonal para cima e frente: pulou %s andou %.2f" % [id, pulou, p1.pos.x - x0])
		zera(); viu = {}
		toca(c); move(em(1.0, 270)); passo(10)
		chk(p1.state == "crouch", "%s: para baixo deu %s" % [id, p1.state])
		solta(); passo(15)
		# 6) recuo (trás, trás) e corrida (frente, frente) de propósito continuam funcionando
		zera(); viu = {}
		toca(c); move(em(1.0, 180)); passo(6); solta(); passo(5); toca(c); move(em(1.0, 180)); passo(3)
		chk(viu.has("recuo"), "%s: trás, trás não deu recuo (%s)" % [id, viu.keys()])
		solta(); passo(40)
		zera(); viu = {}
		toca(c); move(em(1.0, 0)); passo(6); solta(); passo(5); toca(c); move(em(1.0, 0)); passo(10)
		chk(viu.has("corrida"), "%s: frente, frente não deu corrida" % id)
		solta(); passo(15)
	fight.free()
	print("STICK_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
