class_name Cocos
extends RefCounted
## FASE BÔNUS: CHUVA DE COCOS NA PRAIA (pedido do Sanka, 28/12/2026: "Criar mais bônus, luta 8, outro conceito",
## ele escolheu "Chuva de cocos na praia"). Os bônus se alternam: no caminho dos 36 mundos a festa vem depois das
## fases 4, 16 e 28 e os cocos depois das 10, 22 e 34; no arcade, festa na 4ª, 12ª, 20ª luta e cocos na 8ª, 16ª.
##   1. Praia com quatro coqueiros carregados. O lutador escolhido joga sozinho (ninguém novo entra no jogo).
##   2. Os cocos balançam no cacho, caem e uma sombra no chão mostra onde vão cair. Quebre no ar com soco ou chute
##      (pulando pega os mais altos). Coco bom quebrado: pontos e sequência. Coco de OURO: muitos pontos.
##   3. Coco PODRE (escuro, com moscas): deixe cair. Quebrar um suja tudo e perde pontos. Coco na cabeça: TOINC!
##   4. 40 segundos, cada vez mais rápido. Resultado: pontos e recorde (Game.progress.bonus_cocos e cocos_recorde).

const DURACAO := 40.0
const INTRO := 3.2
const GRAVIDADE := 4.6            # mais devagar que de verdade, para dar tempo de chegar embaixo
const BALANCA := 0.55             # o coco balança no cacho antes de cair (aviso)
const RAIO := 0.2
const FOLGA := 0.14               # folga do acerto (soco/chute contra o coco)
const LIMITE_X := 5.6             # o jogador fica entre os coqueiros
const LONGE := 8.6                # o boneco invisível que dá a direção dos golpes fica bem longe
const CHANCE_PODRE := 0.24
const CHANCE_OURO := 0.06
## coqueiros: x, altura, inclinação (graus)
const COQUEIROS := [[-5.0, 4.3, 7.0], [-1.7, 4.7, -4.0], [1.8, 4.5, 5.0], [5.1, 4.2, -8.0]]
const Z_COQUEIRO := -1.5

var f                      # a luta (fight.gd)
var raiz: Node3D
var cocos: Array = []      # {"n": Node3D, "x", "y", "z", "vy", "vx", "tipo": "bom"|"podre"|"ouro", "fase": "balanca"|"cai", "t", "marca": MeshInstance3D, "cx"}
var cacos: Array = []      # pedaços voando {"n", "v", "r", "t"}
var copas: Array = []      # posição das copas (Vector3)
var mats := {}
var tempo := DURACAO
var prox := 1.2            # segundos até o próximo coco
var caidos := 0            # quantos cocos caíram no total
var quebrados := 0
var ouros := 0
var podres_quebrados := 0
var podres_desviados := 0
var na_cabeca := 0
var perdidos := 0
var combo := 0
var maior_combo := 0
var pontos := 0
var lado := 1              # para que lado o jogador bate (o boneco invisível fica desse lado)
var acabou := false
var placar: Control
var aviso := ""
var aviso_t := 0.0
var aviso_cor := Color.WHITE
var auto := false          # testes: o computador joga sozinho
var auto_bate_cd := 0.0
var rng := RandomNumberGenerator.new()
var venceu := false         # quebrou pelo menos metade dos cocos bons
var final: FinalBonus       # final próprio do lutador quando vence o bônus (final_bonus.gd)


func _init(luta) -> void:
	f = luta
	auto = f.sim_mode or f.cfg.get("autoplay", false)
	rng.seed = int(f.cfg.get("seed", Time.get_ticks_usec()))


## monta os coqueiros e o placar; o adversário vira um boneco invisível bem longe (só para dar a direção dos golpes)
func monta() -> void:
	f.ai.mode = "idle"
	f.presented = true
	f.p2.training_dummy = true
	f.p2.sem_apoio = true
	f.p2.visible = false
	f.p2.data = f.p2.data.duplicate(); f.p2.data.name = "COQUEIRAL"
	f.p1_ai = null            # nos testes quem joga é o próprio bônus (controla)
	raiz = Node3D.new(); raiz.name = "cocos"; f.add_child(raiz)
	var a: Arena = f.arena
	mats.bom = a.mat(Color(0.42, 0.27, 0.12), 0.8)
	mats.bom_casca = a.mat(Color(0.3, 0.42, 0.14), 0.75)
	mats.podre = a.mat(Color(0.16, 0.18, 0.1), 0.95)
	mats.mancha = a.mat(Color(0.35, 0.4, 0.12), 0.95)
	mats.ouro = a.mat(Color(1.0, 0.78, 0.2), 0.25, 1.2)
	mats.ouro.metallic = 0.7
	mats.agua = a.mat(Color(0.95, 0.97, 1.0), 0.3, 0.6)
	mats.polpa = a.mat(Color(0.97, 0.96, 0.92), 0.6)
	mats.marca = StandardMaterial3D.new()
	mats.marca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mats.marca.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mats.marca.albedo_color = Color(1.0, 0.82, 0.25, 0.55)   # aviso amarelo no chão: o coco bom cai aqui
	mats.marca_podre = mats.marca.duplicate()
	mats.marca_podre.albedo_color = Color(0.55, 0.75, 0.1, 0.5)
	for c in COQUEIROS:
		_coqueiro(float(c[0]), float(c[1]), float(c[2]))
	placar = Placar.new(); placar.cocos = self
	UI.full_rect(placar); placar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placar.visible = false
	f.layer.add_child(placar)
	f.layer.move_child(placar, 1)


# ================================================================ cenário
func _coqueiro(x: float, h: float, inclina: float) -> void:
	var a: Arena = f.arena
	var base := Node3D.new(); base.position = Vector3(x, 0, Z_COQUEIRO); base.rotation_degrees.z = inclina
	raiz.add_child(base)
	var tronco := a.mat(Color(0.5, 0.38, 0.25), 0.9)
	var anel := a.mat(Color(0.38, 0.28, 0.18), 0.9)
	var n := 7
	for i in n:
		var c := CylinderMesh.new(); c.top_radius = 0.15; c.bottom_radius = 0.2 - i * 0.006; c.height = h / n + 0.04; c.radial_segments = 8
		a.add(c, tronco if i % 2 == 0 else anel, Vector3(sin(i * 0.3) * 0.05 * i, h / n * (i + 0.5), 0), Vector3(0, 0, -i * 1.2), Vector3.ONE, base)
	var folha := a.mat(Color(0.16, 0.4, 0.14), 0.85)
	var folha2 := a.mat(Color(0.24, 0.47, 0.16), 0.85)
	for k in 9:
		var piv := Node3D.new(); piv.position = Vector3(0, h, 0); piv.rotation_degrees = Vector3(0, k * 40.0 + 10.0, 0); base.add_child(piv)
		# folha em dois pedaços: sobe um pouco e cai na ponta (fica mais parecida com folha de coqueiro)
		var b := BoxMesh.new(); b.size = Vector3(0.3, 0.03, 1.2)
		a.add(b, folha if k % 2 == 0 else folha2, Vector3(0, 0.05, 0.55), Vector3(-8, 0, 0), Vector3.ONE, piv)
		var b2 := BoxMesh.new(); b2.size = Vector3(0.22, 0.03, 1.1)
		a.add(b2, folha2 if k % 2 == 0 else folha, Vector3(0, -0.28, 1.55), Vector3(38, 0, 0), Vector3.ONE, piv)
	# cacho fixo (enfeite)
	for k in 4:
		var co := SphereMesh.new(); co.radius = 0.17; co.height = 0.34
		a.add(co, mats.bom_casca if k % 2 == 0 else mats.bom, Vector3((k - 1.5) * 0.2, h - 0.25, 0.18), Vector3.ZERO, Vector3.ONE, base)
	# onde ficam os cocos que vão cair (a copa, já com a inclinação)
	var topo := base.transform * Vector3(0, h - 0.3, 0.25)
	copas.append(topo)


func _novo_coco() -> void:
	var tipo := "bom"
	var r := rng.randf()
	var passou := DURACAO - tempo
	if r < CHANCE_OURO and passou > 6.0: tipo = "ouro"
	elif r < CHANCE_OURO + CHANCE_PODRE and passou > 5.0: tipo = "podre"
	var copa: Vector3 = copas[rng.randi() % copas.size()]
	var nd := Node3D.new(); raiz.add_child(nd)
	var esf := SphereMesh.new(); esf.radius = RAIO; esf.height = RAIO * 2.1
	var m: StandardMaterial3D = mats.bom if tipo == "bom" else (mats.ouro if tipo == "ouro" else mats.podre)
	f.arena.add(esf, m, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.08, 1.0), nd)
	if tipo == "podre":
		for k in 3:   # manchas e moscas
			var mc := SphereMesh.new(); mc.radius = 0.07; mc.height = 0.1
			f.arena.add(mc, mats.mancha, Vector3(cos(k * 2.1) * 0.15, sin(k * 1.7) * 0.1, 0.12), Vector3.ZERO, Vector3.ONE, nd)
		for k in 2:
			var mo := SphereMesh.new(); mo.radius = 0.025; mo.height = 0.05
			var mosca: MeshInstance3D = f.arena.add(mo, f.arena.mat(Color(0.05, 0.05, 0.05)), Vector3(0.3, 0.2, 0), Vector3.ZERO, Vector3.ONE, nd)
			mosca.name = "mosca%d" % k
	else:
		var tp := SphereMesh.new(); tp.radius = 0.05; tp.height = 0.06   # "olhinhos" do coco
		f.arena.add(tp, mats.marca if tipo == "bom" else mats.bom, Vector3(0, 0.14, 0.13), Vector3.ZERO, Vector3.ONE, nd)
	var x := clampf(copa.x + rng.randf_range(-0.45, 0.45), -LIMITE_X, LIMITE_X)
	nd.position = Vector3(x, copa.y, copa.z)
	var mk := MeshInstance3D.new()
	var dm := CylinderMesh.new(); dm.top_radius = 0.32; dm.bottom_radius = 0.32; dm.height = 0.01
	mk.mesh = dm; mk.material_override = mats.marca_podre if tipo == "podre" else mats.marca
	mk.position = Vector3(x, 0.03, 0); mk.visible = false
	raiz.add_child(mk)
	cocos.append({"n": nd, "x": x, "y": copa.y, "z": copa.z, "z0": copa.z, "y0": copa.y, "vy": 0.0, "vx": rng.randf_range(-0.25, 0.25),
		"tipo": tipo, "fase": "balanca", "t": 0.0, "marca": mk, "cx": x})


# ================================================================ comandos (testes: o computador joga)
func controla() -> void:
	if not auto or f.phase != "fight":
		return
	var i = f.p1.inp
	i.clear_presses(); i.x = 0; i.block = false; i.down = false; i.up = false
	auto_bate_cd = maxf(auto_bate_cd - 1.0 / 60.0, 0.0)
	var p: Fighter = f.p1
	# alvo: o coco bom (ou de ouro) que cai primeiro
	var alvo = null
	var melhor := 99.0
	for c in cocos:
		if c.tipo == "podre": continue
		var falta := _falta_cair(c)
		if falta < melhor:
			melhor = falta; alvo = c
	# fugir de podre que vai cair em cima
	for c in cocos:
		if c.tipo != "podre" or c.fase != "cai": continue
		if absf(float(c.x) - p.pos.x) < 0.75 and float(c.y) < 3.2:
			i.x = -1 if float(c.x) > p.pos.x else 1
			if absf(p.pos.x) > LIMITE_X - 0.5: i.x = -int(signf(p.pos.x))
			return
	if alvo == null:
		return
	var s := 1 if float(alvo.x) >= p.pos.x else -1
	lado = s
	var quer := float(alvo.x) - s * 0.95
	var d := quer - p.pos.x
	if absf(d) > 0.18:
		i.x = 1 if d > 0 else -1
	# bate quando o coco passa na altura do soco, na frente do punho
	var frente := absf(float(alvo.x) - (p.pos.x + p.facing * 0.95)) < 0.55
	if alvo.fase == "cai" and frente and auto_bate_cd <= 0.0 and p.on_ground():
		# soco na altura do peito: bate um pouco antes, porque o golpe leva um instante para sair
		var ate := _ate_altura(alvo, 1.3 * p.model.body_scale())
		if ate >= 0.0 and ate <= 0.1:
			i.punch = true; auto_bate_cd = 0.3
		elif ate < 0.0 and float(alvo.y) > 0.45:
			i.kick = true; auto_bate_cd = 0.3


## quanto falta para o coco descer até a altura h (negativo: já passou)
func _ate_altura(c: Dictionary, h: float) -> float:
	var y := float(c.y)
	var vy := float(c.vy)
	if y < h: return -1.0
	return (vy + sqrt(maxf(vy * vy + 2.0 * GRAVIDADE * (y - h), 0.0))) / GRAVIDADE


func _falta_cair(c: Dictionary) -> float:
	var y := float(c.y)
	var vy := float(c.vy)
	var t := (vy + sqrt(maxf(vy * vy + 2.0 * GRAVIDADE * (y - RAIO), 0.0))) / GRAVIDADE
	if c.fase == "balanca": t += BALANCA - float(c.t)
	return t


# ================================================================ a cada passo
func tick(dt: float) -> void:
	aviso_t = maxf(aviso_t - dt, 0.0)
	var p: Fighter = f.p1
	# para que lado bater: para onde o jogador andou por último
	if not auto and p.inp.x != 0:
		lado = int(p.inp.x)
	p.pos.x = clampf(p.pos.x, -LIMITE_X, LIMITE_X)
	f.p2.pos = Vector2(LONGE * lado, 0); f.p2.vel = Vector2.ZERO
	f.p2.ko = false; f.p2.hp = Fighter.MAX_HP; f.p2.energy = 0
	if f.phase == "fight" and not acabou:
		prox -= dt
		if prox <= 0.0:
			_novo_coco()
			var passou := DURACAO - tempo
			prox = lerpf(1.05, 0.5, clampf(passou / DURACAO, 0.0, 1.0)) * rng.randf_range(0.8, 1.2)
	_move_cocos(dt)
	_move_cacos(dt)
	if placar:
		placar.queue_redraw()


func _move_cocos(dt: float) -> void:
	var p: Fighter = f.p1
	var batendo: bool = p.hitbox_active and p.last_hit_pos != Vector3.INF
	var cabeca := Vector2(p.pos.x, p.pos.y + 1.55 * p.model.body_scale())
	for c in cocos.duplicate():
		var nd: Node3D = c.n
		c.t = float(c.t) + dt
		if c.fase == "balanca":
			nd.position = Vector3(float(c.cx) + sin(float(c.t) * 40.0) * 0.05, float(c.y0), float(c.z0))
			if float(c.t) >= BALANCA:
				c.fase = "cai"; c.t = 0.0
				c.marca.visible = true
				caidos += 1
			continue
		c.vy = float(c.vy) - GRAVIDADE * dt
		c.y = float(c.y) + float(c.vy) * dt
		c.x = clampf(float(c.x) + float(c.vx) * dt, -LIMITE_X, LIMITE_X)
		c.z = move_toward(float(c.z), 0.0, dt * 2.6)
		nd.position = Vector3(float(c.x), float(c.y), float(c.z))
		nd.rotation.z += dt * 3.0 * signf(float(c.vx) + 0.01)
		for k in 2:
			var mo = nd.get_node_or_null("mosca%d" % k)
			if mo: mo.position = Vector3(cos(c.t * 17.0 + k * 3.0) * 0.32, 0.15 + sin(c.t * 23.0 + k) * 0.12, sin(c.t * 13.0 + k) * 0.2)
		# sombra no chão: cresce e escurece quando o coco chega perto
		var mk: MeshInstance3D = c.marca
		mk.position.x = float(c.x)
		var perto := clampf(1.0 - (float(c.y) - RAIO) / 4.0, 0.25, 1.0)
		mk.scale = Vector3(perto, 1, perto)
		if acabou:
			continue
		var pc := Vector2(float(c.x), float(c.y))
		# golpe acertou o coco?
		if batendo and float(c.z) > -0.6:
			var hp := Vector2(p.last_hit_pos.x, p.last_hit_pos.y)
			if hp.distance_to(pc) < p.last_hit_r + RAIO + FOLGA:
				_quebra(c)
				continue
		# caiu na cabeça (ou no corpo de quem pulou)
		if float(c.z) > -0.3 and absf(pc.x - p.pos.x) < 0.38 * p.model.body_scale() + RAIO and pc.y < cabeca.y + 0.15 and pc.y > p.pos.y + 0.4:
			_cabeca(c)
			continue
		if float(c.y) <= RAIO:
			_chao(c)


func _tira(c: Dictionary) -> void:
	cocos.erase(c)
	if is_instance_valid(c.n): c.n.queue_free()
	if is_instance_valid(c.marca): c.marca.queue_free()


func _pedacos(at: Vector3, m: Material, n: int, forca: float) -> void:
	for k in n:
		var b := BoxMesh.new(); b.size = Vector3(0.12, 0.08, 0.1) * rng.randf_range(0.7, 1.3)
		var mi: MeshInstance3D = f.arena.add(b, m if k % 2 == 0 else mats.polpa, at, Vector3.ZERO, Vector3.ONE, raiz)
		var ang := rng.randf_range(0.2, PI - 0.2)
		cacos.append({"n": mi, "v": Vector3(cos(ang) * forca, sin(ang) * forca + 1.0, rng.randf_range(-1.0, 1.5)),
			"r": Vector3(rng.randf_range(-9, 9), rng.randf_range(-9, 9), rng.randf_range(-9, 9)), "t": 0.0})


func _move_cacos(dt: float) -> void:
	for d in cacos.duplicate():
		var n: Node3D = d.n
		d.t = float(d.t) + dt
		d.v.y -= 9.0 * dt
		n.position += d.v * dt
		n.rotation += d.r * dt
		if n.position.y < 0.05 and d.v.y < 0:
			n.position.y = 0.05
			d.v = Vector3(d.v.x * 0.4, -d.v.y * 0.25, d.v.z * 0.4); d.r *= 0.4
		if float(d.t) > 1.6:
			cacos.erase(d); n.queue_free()


func _quebra(c: Dictionary) -> void:
	var at := Vector3(float(c.x), float(c.y), float(c.z))
	match String(c.tipo):
		"podre":
			podres_quebrados += 1
			combo = 0
			pontos = maxi(pontos - 150, 0)
			_aviso("ECA! COCO PODRE  -150", Color(0.6, 0.85, 0.2))
			Sfx.play("cm_splat", 0.9, 0.8)
			_pedacos(at, mats.podre, 6, 3.0)
			f._spark(at, Color(0.45, 0.55, 0.1), 1.0)
			f.p1.stun_t = 0.0
		"ouro":
			ouros += 1; quebrados += 1
			combo += 1; maior_combo = maxi(maior_combo, combo)
			pontos += 500 + mini(combo, 20) * 10
			f.p1.energy = minf(f.p1.energy + Fighter.MAX_EN * 0.25, Fighter.MAX_EN)
			_aviso("COCO DE OURO!  +500", Color(1.0, 0.85, 0.2))
			Sfx.play("cm_plim", 1.0, 0.9); Sfx.play("cm_vidro", 1.3, 0.4)
			_pedacos(at, mats.ouro, 8, 4.0)
			f._power_burst(at, Color(1.0, 0.85, 0.25), "ring", 1.2, 1)
			f.arena.excite(0.6)
		_:
			quebrados += 1
			combo += 1; maior_combo = maxi(maior_combo, combo)
			var ganho := 100 + mini(combo, 20) * 10
			pontos += ganho
			_aviso("CRAC!  +%d" % ganho if combo < 3 else "CRAC! x%d  +%d" % [combo, ganho], Color(1.0, 0.95, 0.75))
			Sfx.play("cm_splash", rng.randf_range(0.95, 1.15), 0.7); Sfx.play("punch", 1.4, 0.35)
			_pedacos(at, mats.bom, 6, 3.2)
			f._spark(at, Color(0.9, 0.97, 1.0), 0.9)
			f.arena.excite(0.25)
	_tira(c)


func _cabeca(c: Dictionary) -> void:
	na_cabeca += 1
	combo = 0
	var perde := 100 if c.tipo == "podre" else 50
	pontos = maxi(pontos - perde, 0)
	_aviso("TOINC!  -%d" % perde, Color(1.0, 0.55, 0.3))
	Sfx.play("cm_boing", 1.0, 0.9)
	var p: Fighter = f.p1
	if p.on_ground() and p.state in ["idle", "walk", "walk_b", "crouch"]:
		p.set_state("hitstun"); p.stun_t = 0.5
	f._spark(Vector3(float(c.x), float(c.y), 0.2), Color(1, 0.9, 0.4), 0.7)
	f.shake = 0.15
	if c.tipo == "podre": _pedacos(Vector3(float(c.x), float(c.y), float(c.z)), mats.podre, 4, 2.0)
	_tira(c)


func _chao(c: Dictionary) -> void:
	var at := Vector3(float(c.x), RAIO, float(c.z))
	if c.tipo == "podre":
		podres_desviados += 1
		Sfx.play("cm_splat", 0.7, 0.4)
		_pedacos(at, mats.podre, 3, 1.2)
	else:
		perdidos += 1
		combo = 0
		_aviso("CAIU NA AREIA", Color(0.8, 0.8, 0.85))
		Sfx.play("kick", 0.6, 0.35)
		f._spark(at, Color(0.9, 0.82, 0.6), 0.6)
	_tira(c)


func _aviso(t: String, c: Color) -> void:
	aviso = t; aviso_t = 0.75; aviso_cor = c


func logica(dt: float) -> void:
	match f.phase:
		"bonus_intro":
			if f.phase_t < 0.05 and not placar.visible:
				f.p1.reset_round(0.0); f.p1.set_state("intro")
				f.hud.visible = false
				placar.visible = true
			if f.phase_t > 0.2 and f.announcer.text == "":
				f._announce("CHUVA DE COCOS!", "Quebre os cocos no ar com soco e chute. Deixe os PODRES caírem!")
			if f.phase_t > INTRO:
				f.announcer.text = ""; f.sub_announcer.text = ""
				f.p1.set_state("idle")
				f.timer = DURACAO; tempo = DURACAO
				f.phase = "fight"; f.phase_t = 0.0
				Sfx.play("cm_apito", 1.0, 0.8)
		"fight":
			if not f.p1.cinematic:
				tempo -= dt
				f.timer = maxf(tempo, 0.0)
				f.stats.fight_time += dt
			if tempo <= 0.0:
				acabou = true
				tempo = 0.0; f.timer = 0.0
				f.phase = "bonus_end"; f.phase_t = 0.0
				Sfx.play("cm_apito", 0.8, 0.9)
				var bom := quebrados >= maxi(caidos - _total_podres(), 1) / 2
				venceu = bom
				f._announce("TEMPO!", "%d cocos quebrados" % quebrados, UI.ORANGE)
				if bom:
					Sfx.play("crowd", 1.1, 0.9); f.arena.excite(1.0)
				Game.vibrate(200)
		"bonus_end":
			if f.phase_t > 0.3 and f.phase_t < 0.4:
				f.p1.set_state("victory")
			if f.phase_t > 2.6 and f.result_panel == null:
				# venceu: entra o final próprio do lutador (na praia), depois o resultado
				if venceu and final == null and FinalBonus.tem(String(f.p1.char_id)) and not f.cfg.get("sem_final", false):
					final = FinalBonus.new(f, String(f.p1.char_id), "praia")
					final.comeca(raiz, null)
					placar.visible = false
					f.phase = "bonus_final"; f.phase_t = 0.0
				else:
					_resultado()
		"bonus_final":
			if final.tick(dt):
				final.limpa()
				f.phase = "bonus_end"; f.phase_t = 3.0
				_resultado()


func _total_podres() -> int:
	return podres_quebrados + podres_desviados


func _resultado() -> void:
	Game.progress.bonus_cocos = int(Game.progress.get("bonus_cocos", 0)) + 1
	var recorde_antes := int(Game.progress.get("cocos_recorde", 0))
	Game.progress.cocos_recorde = maxi(recorde_antes, pontos)
	var bons := maxi(caidos - _total_podres() - cocos.size(), 0)
	if quebrados * 2 >= bons: Sfx.play("jingle_win")
	if auto:
		print("COCOS_RESULT caidos=%d quebrados=%d ouro=%d podres_quebrados=%d podres_desviados=%d cabeca=%d perdidos=%d combo=%d pontos=%d lutador=%s" % [
			caidos, quebrados, ouros, podres_quebrados, podres_desviados, na_cabeca, perdidos, maior_combo, pontos, f.p1.char_id])
	Game.save_data()
	var rp := Control.new(); UI.full_rect(rp)
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.35); UI.full_rect(bg); rp.add_child(bg)
	var p := UI.panel(Color(0.04, 0.1, 0.12, 0.92), UI.ORANGE)
	p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 0.5; p.anchor_bottom = 0.5
	p.offset_left = -60; p.offset_right = 600; p.offset_top = -220; p.offset_bottom = 220
	rp.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(UI.label("CHUVA DE COCOS", 50, UI.ORANGE, true))
	var msg := "Cocos quebrados: %d   (de ouro: %d)" % [quebrados, ouros]
	msg += "\nMaior sequência: %d.   Podres que você deixou cair: %d" % [maior_combo, podres_desviados]
	if podres_quebrados > 0 or na_cabeca > 0:
		msg += "\nPodres quebrados: %d.   Na cabeça: %d" % [podres_quebrados, na_cabeca]
	msg += "\nPontos: %d   (recorde: %d)%s" % [pontos, int(Game.progress.cocos_recorde), "  NOVO RECORDE!" if pontos > recorde_antes and pontos > 0 else ""]
	var ml := UI.label(msg, 24)
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml.custom_minimum_size = Vector2(560, 0)
	v.add_child(ml)
	var bn := UI.button("Continuar"); bn.pressed.connect(f._bonus_continue); v.add_child(bn)
	var bm := UI.button("Menu principal"); bm.pressed.connect(func(): Game.goto("menu")); v.add_child(bm)
	f.layer.add_child(rp)
	f.result_panel = rp
	f.announcer.text = ""; f.sub_announcer.text = ""


## câmera aberta: a praia inteira, os quatro coqueiros e o chão onde os cocos caem
func camera() -> Array:
	if final and f.phase == "bonus_final":
		return final.camera()
	if f.phase in ["bonus_intro", "fight", "bonus_end"]:
		var x := clampf(f.p1.pos.x * 0.25, -1.2, 1.2)
		return [Vector3(x, 2.4, 9.6), Vector3(x, 1.95, -0.6), 2.5]
	return []


# ================================================================ placar na tela
class Placar extends Control:
	var cocos

	func _draw() -> void:
		if cocos == null: return
		var s := size
		var fonte: Font = UI.BODY_FONT
		draw_rect(Rect2(Vector2(s.x * 0.3, 8), Vector2(s.x * 0.4, 64)), Color(0, 0, 0, 0.45))
		var tt := str(int(ceil(maxf(cocos.tempo, 0.0))))
		var tc := Color(1, 0.3, 0.2) if cocos.tempo < 10.0 else UI.CREAM
		draw_string(fonte, Vector2(s.x * 0.5 - 30, 56), tt, HORIZONTAL_ALIGNMENT_CENTER, 60, 44, tc)
		draw_string(fonte, Vector2(s.x * 0.31, 50), "%d pontos" % cocos.pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1, 1, 1, 0.95))
		draw_string(fonte, Vector2(s.x * 0.56, 50), "Cocos: %d   x%d" % [cocos.quebrados, cocos.combo], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1, 0.9, 0.6))
		if cocos.aviso_t > 0.0:
			var a: float = clampf(cocos.aviso_t / 0.3, 0.0, 1.0)
			var w := fonte.get_string_size(cocos.aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x
			draw_rect(Rect2(Vector2(s.x * 0.5 - w * 0.5 - 14, 172), Vector2(w + 28, 46)), Color(0, 0, 0, 0.45 * a))
			draw_string(fonte, Vector2(s.x * 0.5 - w * 0.5, 206), cocos.aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(cocos.aviso_cor, a))
