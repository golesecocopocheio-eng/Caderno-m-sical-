extends Node
## Cenas de anime do modo história: todos os capítulos abrem, avançam até o fim e seguem para o lugar certo.
## godot --headless --path . --fixed-fps 60 tools/testes/_cena.tscn -> CENA_RESULT. Vídeo: VER=34 MOM=antes EU=sanka
var main: Node; var ok := 0; var falhas := 0; var backup := {}


func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)


func abre(i: int, m: String, me: String) -> Node:
	var w: Dictionary = StoryDB.WORLDS[i]
	main._swap("cena", {"quadros": Roteiro.quadros(i, m, me), "theme": w.arena, "me": me, "boss": StoryDB.oponente(i, me), "next": "story_map", "next_args": {"saga": w.saga}, "title": w.name})
	await get_tree().process_frame
	return main.current


func _ready() -> void:
	backup = Game.progress.duplicate(true)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	var ver := OS.get_environment("VER")
	if ver != "":
		var eu := OS.get_environment("EU") if OS.get_environment("EU") != "" else "sanka"
		if ver == "intro": main._swap("cena", {"quadros": Roteiro.prologo(eu), "theme": StoryDB.WORLDS[0].arena, "me": eu, "boss": StoryDB.oponente(0, eu), "next": "story_map", "title": StoryDB.TITLE})
		else: await abre(int(ver), OS.get_environment("MOM") if OS.get_environment("MOM") != "" else "antes", eu)
		var c = main.current; var n: int = c.quadros.size()
		for k in n:
			await get_tree().create_timer(minf(1.6 + c.texto.text.length() / 46.0, 3.8)).timeout
			if k < n - 1: c._proximo()
		get_tree().quit(); return
	_textos_de_todos()
	for i in StoryDB.WORLDS.size():
		for m in ["antes", "depois"]:
			var c := await abre(i, m, "sanka")
			confere(c.quadros.size() >= (2 if m == "antes" else 1), "capítulo %d %s tem quadros" % [i, m])
			for q in c.quadros:
				confere(String(q[1]).length() <= 330 and (String(q[0]) in ["", "eu", "boss"] or q[0] in CharDB.ROSTER), "capítulo %d %s: quadro %s" % [i, m, q])
				if q.size() > 3: confere(ResourceLoader.exists("res://assets/mundos/%s_far.jpg" % q[3]), "fundo %s" % q[3])
			var n := 0
			while main.current == c and not c.done and n < 60:
				c._avancar(); n += 1
				await get_tree().process_frame
				if not c.done:
					confere(c.fundo.texture != null, "capítulo %d %s: fundo" % [i, m])
					confere(c.texto.get_line_count() * c.texto.get_line_height() <= 150, "capítulo %d %s: texto cabe (%d linhas)" % [i, m, c.texto.get_line_count()])
			confere(c.done, "capítulo %d %s chega ao fim" % [i, m])
			await get_tree().create_timer(0.6).timeout
	confere(str(main.current.name) == "story_map", "depois da cena abre o mapa")
	# do mapa: abre a cena e a cena abre a luta
	main.current._play(0); await get_tree().create_timer(0.8).timeout
	confere(str(main.current.name) == "cena", "capítulo abre com a cena")
	main.current._finish(); await get_tree().create_timer(1.0).timeout
	confere(str(main.current.name) == "fight", "a cena termina na luta")
	# a primeira cena com um lutador novo é o começo da história dele
	Game.progress.rpg_prologos = []
	main._swap("select", {"mode": "story"}); await get_tree().create_timer(0.8).timeout
	main.current.me = "mathias"; main.current._start_story(); await get_tree().create_timer(0.8).timeout
	confere(str(main.current.name) == "cena" and main.current.quadros == Roteiro.prologo("mathias"), "começo da história do Mathias abre")
	confere("mathias" in Game.progress.rpg_prologos, "começo visto fica guardado")
	Game.progress = backup
	print("CENA_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


## RPG (28/12/2026): os 24 lutadores livres têm história, e todos os textos de todas as fases servem para cada um
func _textos_de_todos() -> void:
	for eu in CharDB.ESCOLHA:
		var h: Dictionary = Roteiro.HISTORIAS.get(eu, {})
		confere(not h.is_empty(), "%s tem história" % eu)
		confere((h.get("mundos", []) as Array).size() == 5, "%s tem cena no fim dos mundos 1 a 5" % eu)
		confere(not (h.get("prologo", []) as Array).is_empty() and not (h.get("kelvin", []) as Array).is_empty() and not (h.get("fudjango", []) as Array).is_empty(), "%s: começo, Kelvin e Fudjango" % eu)
		var todas: Array = Roteiro.prologo(eu) + Roteiro.final(eu)
		for i in StoryDB.WORLDS.size():
			var op := StoryDB.oponente(i, eu)
			confere(op != eu and op in CharDB.ROSTER, "%s na fase %d enfrenta %s" % [eu, i + 1, op])
			todas += Roteiro.quadros(i, "antes", eu) + Roteiro.quadros(i, "depois", eu)
		for q in todas:
			confere(String(q[1]).length() <= 160 and String(q[1]).length() > 1 and (String(q[0]) in ["", "eu", "boss"] or q[0] in CharDB.ROSTER), "%s: quadro %s" % [eu, q])
			confere(not String(q[1]).to_lower().contains("saudade") or eu != "mathias", "Mathias sem saudade")
		confere(ResourceLoader.exists("res://assets/mundos/%s_far.jpg" % Roteiro.fundo_prologo(eu)), "%s: fundo do começo" % eu)
