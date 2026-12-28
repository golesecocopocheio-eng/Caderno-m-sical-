extends Node
## Tela VER PODERES (scripts/screens/vitrine.gd): cada lutador solta os 5 poderes e os 3 supremos certos, um de cada vez,
## e a demonstração chega ao fim. QUEM=ids (padrão: todos). FOTO=pasta (com tela) tira uma foto de cada poder.
## Saída: VITRINE_RESULT ok=N falhas=M
var ok := 0; var falhas := 0
func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)
func _ready() -> void:
	Game.progress["trailer_seen"] = true
	var foto := OS.get_environment("FOTO")
	if foto != "": DirAccess.make_dir_recursive_absolute(foto)
	var ids: Array = Array(OS.get_environment("QUEM").split(",")) if OS.get_environment("QUEM") != "" else Array(CharDB.ROSTER)
	for id in ids:
		var v: Node = load("res://scripts/screens/vitrine.gd").new()
		v.args = {"index": CharDB.ROSTER.find(id)}
		add_child(v)
		var visto := {}; var quadros := 0; var item := -1; var fotos := {}
		while not v.terminou and quadros < 60 * 120:
			await get_tree().process_frame
			quadros += 1
			if v.i != item: item = v.i
			if item >= v.lista.size(): continue
			if v.soltou and item >= 0 and not visto.has(item):
				var it: Array = v.lista[item]
				var p1: Fighter = v.p1
				if it[2]:
					if p1.state == "super" or p1.cinematic or p1.super_step > 0:
						visto[item] = true
						confere(p1.super_name(String(it[3])) == String(it[1]), "%s: supremo %s saiu %s" % [id, it[1], p1.super_name(String(it[3]))])
				elif p1.cur_name != "":
					visto[item] = true
					confere(p1.cur_name == String(p1.kit.cmds[it[3]]), "%s: poder %s saiu %s" % [id, it[1], p1.cur_name])
			if foto != "" and v.soltou and item >= 0 and v.t > (3.2 if v.lista[item][2] else 1.75) and not fotos.has(item):
				fotos[item] = true
				get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [foto, id, item])
		confere(v.terminou, "%s: a demonstração chegou ao fim (%d de %d)" % [id, v.i, v.lista.size()])
		confere(visto.size() == v.lista.size(), "%s: soltou %d de %d" % [id, visto.size(), v.lista.size()])
		print("%s: %d itens em %.1f s" % [id, v.lista.size(), quadros / 60.0])
		v.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	print("VITRINE_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
