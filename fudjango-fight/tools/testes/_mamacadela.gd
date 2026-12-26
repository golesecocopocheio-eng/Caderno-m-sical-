extends Node
## Mama Cadela dentro da luta: fotos (FOTOS=pasta) de cada pose. Uso: com tela (xvfb).
class Parado extends AIBrain:
	func update(_dt: float, _pr: Array) -> void: pass

var fight; var p1: Fighter; var p2: Fighter
var pasta := OS.get_environment("FOTOS")

func _luta(a: String, b: String) -> void:
	Game.match_cfg = {"mode": "arcade", "ladder": [b, "fujango"], "arcade_stage": 0, "player": a, "opponent": b, "arena": "alemanha", "difficulty": 0}
	fight = load("res://scripts/fight.gd").new(); add_child(fight)
	p1 = fight.p1; p2 = fight.p2; fight.ai = Parado.new(p2, 0); fight.presented = true; fight.touch.visible = false
	await _q(10); fight._end_presentation() if fight.phase == "present" else null
	fight.phase = "fight"; fight.announcer.text = ""; fight.sub_announcer.text = ""
	p1.set_state("idle"); p2.set_state("idle")

func _q(n: int) -> void:
	for i in n: await get_tree().process_frame

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [pasta, nome], 0.9)

func _zera(d := 1.3) -> void:
	for f in [p1, p2]:
		f.hp = 1000.0; f.ko = false; f.energy = 100.0; f.cur_atk = {}; f.set_state("idle"); f.invuln = 0.0; f.hypno_t = 0.0; f.stun_t = 0.0; f.combo_taken = 0; f.vel = Vector2.ZERO
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); fight.slow = 1.0; fight.slow_t = 0.0
	await _q(25)

func _ready() -> void:
	await _luta("mamacadela", OS.get_environment("RIVAL") if OS.get_environment("RIVAL") != "" else "touro")
	await _zera(2.4); await _foto("00_parada")
	p1.inp.x = 0.0
	for g in [["p1", 7], ["hp", 14], ["k1", 10], ["k2", 9], ["k2", 13], ["lk", 9]]:
		await _zera(1.25); p1._start_attack(g[0]); await _q(g[1]); await _foto("1_%s_%d" % [g[0], g[1]])
	await _zera(2.6); p1._start_special("projectile"); await _q(26); await _foto("2_hipnose_a"); await _q(34); await _foto("2_hipnose_b"); await _q(20); await _foto("2_hipnose_c")
	await _zera(1.5); p1._start_special("super")
	for k in 60:
		await _q(1)
		if p1.super_step >= 1: break
	for k in 6: await _q(20); await _foto("3_super_%d" % k)
	await _q(120)
	await _zera(4.0); fight.apelido_cd.clear(); fight.apelido_de.clear(); fight._apelido(p1); await _q(25); await _foto("4_apelido_a"); await _q(55); await _foto("4_apelido_b"); await _q(12); await _foto("4_apelido_c")
	await _zera(1.2); p2._start_attack("hp"); await _q(26); await _foto("4_resposta")
	await _zera(2.4); p1._start_transform(); await _q(60); await _foto("5_turbo")
	await _zera(2.4); p1.set_state("knockdown"); p1.vel = Vector2(-3, 6); await _q(55); await _foto("6_caida")
	fight.queue_free(); await _q(3)
	await _luta("sanka", "touro"); await _zera(2.0); p1._start_special("sweep"); await _q(22); await _foto("7_sanka_onda_a"); await _q(16); await _foto("7_sanka_onda_b")
	print("FOTOS_RESULT ok"); get_tree().quit()
