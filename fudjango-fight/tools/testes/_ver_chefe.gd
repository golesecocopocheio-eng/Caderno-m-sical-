extends Node
## Fotos do chefão com as recargas e das telas de escolha e história da Mama Cadela (FOTOS=pasta, com tela).
var pasta := OS.get_environment("FOTOS")
func _q(n: int) -> void:
	for i in n: await get_tree().process_frame
func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [pasta, nome], 0.9)
func _ready() -> void:
	var main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true; Game.progress.lutador_escolhido = "mamacadela"; Game.progress.story_chapter_cleared = 11
	await _q(5)
	main.show_screen("select", {"mode": "arcade"}); await _q(70); await _foto("a_escolha")
	main.show_screen("story_map", {"saga": 1}); await _q(70); await _foto("b_mapa")
	main.current._play(11); await _q(200); await _foto("c_historia")
	Game.match_cfg = {"mode": "arcade", "player": "mamacadela", "opponent": "fujango", "arena": "vietna", "difficulty": 1, "ladder": ["leo", "milly", "fujango"], "arcade_stage": 2}
	main.show_screen("fight"); await _q(60); await _foto("d_versus")
	var f = main.current; f._end_presentation() if f.phase == "present" else null
	while f.phase != "fight": await _q(1)
	f.touch.visible = false; await _q(30); await _foto("e_chefe")
	for k in 3:
		while f.p2.state in ["knockdown", "getup"] or f.p2.invuln > 0.0: await _q(1)
		f.p1.hp = 1000.0; f.p2.hp = 130.0; f.p1.pos.x = f.p2.pos.x - f.p1.facing * 1.0; f.p1.set_state("idle"); f.p1._start_attack("hp")
		await _q(45); await _foto("f_recarga_%d" % k); await _q(40)
	print("FOTOS_RESULT recargas=%d hp=%d" % [f.p2.vidas, f.p2.hp]); get_tree().quit()
