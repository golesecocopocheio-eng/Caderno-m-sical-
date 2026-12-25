extends Node
## Teste do relógio fixo da luta (etapa 1 do padrão 9).
## 1) O tempo da luta anda igual com 60, 45, 30 quadros por segundo, com tremida e com travada.
## 2) O mesmo combo, apertado no mesmo instante, dá o mesmo resultado em qualquer velocidade de tela,
##    nos 28 lutadores (os botões entram pelo mesmo caminho do toque na tela).
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_relogio.tscn   ->  "RELOGIO_RESULT ok=N falhas=M"
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func monta(id: String, op: String) -> void:
	if fight: fight.free()
	Game.match_cfg = {"mode": "training", "player": id, "opponent": op, "arena": "sertao", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
	p1 = fight.p1; p2 = fight.p2
	p1.cd = p1.cd.duplicate(); p1.cd.chaos = 0.0   # estilo imprevisível sorteia o tempo: desligado para comparar
	for i in 90: fight._process(1.0 / 60.0)          # sai da abertura do round


func zera() -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	for f in [p1, p2]:
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = 1000.0; f.invuln = 0.0
		f.combo_taken = 0; f.ko = false; f.stun_t = 0.0; f.dodge_z = 0.0; f.buffer = ""; f.dir_hist = []
		f.cur_atk = {}; f.energy = 0.0; f.hits_done = 0; f.combo_done = []; f.jump_buf = 0.0; f.running = false
	p1.pos = Vector2(-0.55, 0); p2.pos = Vector2(0.55, 0); p1.facing = 1; p2.facing = -1
	p2.training_dummy = true
	fight.hitstop = 0.0; fight.slow = 1.0; fight.slow_t = 0.0; fight.relogio = 0.0


## Roda 1 segundo e meio de luta com a tela a "fps" quadros por segundo.
## Botões apertados em múltiplos de 1/15 s (cabem certinho em 60, 45 e 30 quadros).
func combo(id: String, fps: float) -> Array:
	monta(id, "fabio" if id != "fabio" else "leo")   # luta nova: o boneco começa na mesma pose
	zera()
	var toques := {0: "a", 2: "a", 5: "b", 9: "x", 12: "y"}   # em quinze avos de segundo
	var quadros := int(1.6 * fps)
	var maior := 0
	for q in quadros:
		var t15 := q * 15.0 / fps
		if absf(t15 - round(t15)) < 0.001 and toques.has(int(round(t15))):
			fight.touch.pressed_now[toques[int(round(t15))]] = true
		fight._process(1.0 / fps)
		maior = maxi(maior, p2.combo_taken)
	return [int(round(p2.hp)), maior]


func _ready() -> void:
	# ---- 1) tempo da luta igual em qualquer tela
	monta("kelvin", "milly")
	for caso in [["60 qps", 60.0, 0.0], ["45 qps", 45.0, 0.0], ["30 qps", 30.0, 0.0], ["60 qps com tremida", 60.0, 0.003]]:
		zera(); p1.inp = Fighter.FInput.new()
		var rng := RandomNumberGenerator.new(); rng.seed = 7
		var t0: float = p1.anim_t; var real := 0.0; var duplos := 0; var vazios := 0
		while real < 10.0:
			var d: float = 1.0 / float(caso[1]) + rng.randf_range(-float(caso[2]), float(caso[2]))
			var antes: float = p1.anim_t
			fight._process(d); real += d
			var n := int(round((p1.anim_t - antes) * 60.0))
			if float(caso[1]) == 60.0:
				if n == 2: duplos += 1
				if n == 0: vazios += 1
		var andou: float = p1.anim_t - t0
		chk(absf(andou - real) < 2.5 / 60.0, "%s: luta andou %.3f s em %.3f s reais" % [caso[0], andou, real])
		if float(caso[1]) == 60.0:
			chk(duplos + vazios <= 12, "%s: %d quadros com passo dobrado e %d sem passo (tela tremeria)" % [caso[0], duplos, vazios])
		print("relogio %s: luta %.3f s, real %.3f s, dobrados %d, vazios %d" % [caso[0], andou, real, duplos, vazios])
	# travada de meio segundo: no máximo 4 passos (a luta não dispara)
	zera()
	var a0: float = p1.anim_t
	fight._process(0.5)
	chk(int(round((p1.anim_t - a0) * 60.0)) <= 4, "travada de 0,5 s fez %d passos" % int(round((p1.anim_t - a0) * 60.0)))
	# ---- 2) mesmo combo, mesmo resultado
	var ids: Array = Elenco.ROSTER
	var iguais := 0
	for id in ids:
		var r60 := combo(id, 60.0); var r45 := combo(id, 45.0); var r30 := combo(id, 30.0)
		var igual: bool = r60 == r45 and r60 == r30
		if igual: iguais += 1
		chk(igual, "%s: combo deu vida %d/%d/%d e sequência %d/%d/%d (60/45/30 qps)" % [id, r60[0], r45[0], r30[0], r60[1], r45[1], r30[1]])
		chk(r60[0] < 1000, "%s: combo não acertou nada" % id)
		print("combo %s: 60 qps %s | 45 qps %s | 30 qps %s" % [id, r60, r45, r30])
	print("COMBO_IGUAL %d de %d" % [iguais, ids.size()])
	fight.free()
	print("RELOGIO_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
