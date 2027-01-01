extends Node
## Fotos do mapa do Modo História RPG (com tela): um mundo por foto e a primeira cena de um lutador.
## xvfb-run godot --path . tools/testes/_mapa_rpg.tscn -- --pasta=/tmp/fotos --eu=sanka -> MAPA_RESULT
var main: Node


func _ready() -> void:
	var pasta := "/tmp/mapa_rpg"; var eu := "sanka"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pasta="): pasta = a.split("=")[1]
		if a.begins_with("--eu="): eu = a.split("=")[1]
	DirAccess.make_dir_recursive_absolute(pasta)
	var backup := Game.progress.duplicate(true)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	Game.progress.lutador_escolhido = eu
	Game.progress.rpg_fases = 9
	await get_tree().create_timer(0.5).timeout
	var n := 0
	for k in StoryDB.SAGAS.size():
		main.show_screen("story_map", {"saga": k})
		await get_tree().create_timer(1.2).timeout
		get_viewport().get_texture().get_image().save_jpg("%s/mapa_mundo%d.jpg" % [pasta, k + 1], 0.85)
		n += 1
	main._swap("cena", {"quadros": Roteiro.prologo(eu), "theme": Roteiro.fundo_prologo(eu), "me": eu, "boss": StoryDB.oponente(0, eu), "next": "story_map", "title": StoryDB.TITLE})
	for k in 3:
		await get_tree().create_timer(2.0).timeout
		get_viewport().get_texture().get_image().save_jpg("%s/historia_%s_%d.jpg" % [pasta, eu, k + 1], 0.85)
		main.current._proximo(); n += 1
	Game.progress = backup
	print("MAPA_RESULT fotos=%d pasta=%s" % [n, pasta])
	get_tree().quit()
