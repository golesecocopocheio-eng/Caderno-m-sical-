extends Node
## Fotos da quebra de guarda e do combo aéreo dentro da luta (com tela). Uso: fotosm.sh _ver_ar
var fight; var n := 0
func _q(k: int) -> void:
	for i in k: await get_tree().process_frame
func _foto(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("SAIDA") + "/ar_%s.jpg" % nm if OS.has_environment("SAIDA") else "/home/claude/shots/m/ar_%s.jpg" % nm)
func _ready() -> void:
	Game.match_cfg = {"mode": "arcade", "ladder": ["touro", "fujango"], "arcade_stage": 0, "player": "mamacadela", "opponent": "touro", "arena": "salinas", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new(); add_child(fight); await _q(5)
	if fight.phase == "present": fight._end_presentation()
	fight.ai.mode = "idle"; fight.phase = "fight"; fight.timer = 999.0; fight.taunt_t = {fight.p1: 999.0, fight.p2: 999.0}
	var a: Fighter = fight.p1; var b: Fighter = fight.p2
	fight.apelido_cd[a] = 999.0
	for f in [a, b]: f.set_state("idle")
	a.pos.x = -0.5; b.pos.x = 0.6; await _q(30)
	b.guarda = 40.0; b.guarda_t = 9.0; await _q(3); await _foto("1_guarda")
	b._gasta_guarda({"blockstun": 0.3}); b._gasta_guarda({"blockstun": 0.3}); await _q(14); await _foto("2_quebra")
	await _q(70); a.pos.x = -0.45; b.pos.x = 0.5; b.set_state("idle")
	a.inp.down = true; a.buffer = "punch_h"; a.buffer_t = 0.2; a._ground_control(0.0); a.inp.down = false
	for q in 70:
		if a.state == "attack" and a.on_ground(): a.jump_buf = 0.2
		if a.state == "jump" and b.pos.y - a.pos.y < 1.2 and a.vel.y < 8.0: a.buffer = "punch"; a.buffer_t = 0.1
		elif a.state == "attack" and not a.on_ground() and a.hits_done > 0: a.buffer = "kick"; a.buffer_t = 0.1
		await _q(1)
		if q in [14, 22, 30]: await _foto("3_%d" % q)
	print("FOTOS_RESULT ok"); get_tree().quit()
