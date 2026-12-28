extends Node
## Apresentação antes da luta com os poderes de cada lutador (28/12/2026).
## Fotos: FOTO=pasta (com tela) tira fotos do cartão de cada lutador. QUEM=ids (padrão: todos os escolhíveis).
## Sem FOTO: confere que o cartão mostra os 5 poderes e os 3 supremos certos -> APRESENTAR_RESULT ok=N falhas=M
var ok := 0; var falhas := 0
func confere(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)
func q(n := 1) -> void:
	for i in n: await get_tree().process_frame
func _ready() -> void:
	Game.progress["trailer_seen"] = true
	var foto := OS.get_environment("FOTO")
	if foto != "": DirAccess.make_dir_recursive_absolute(foto)
	var ids: Array = Array(OS.get_environment("QUEM").split(",")) if OS.get_environment("QUEM") != "" else Array(CharDB.ESCOLHA)
	for id in ids:
		var vs := "leo" if id != "leo" else "ze"
		Game.match_cfg = {"mode": "quick", "player": id, "opponent": vs, "arena": "beco_neon", "difficulty": 1}
		var fight: Node = load("res://scripts/fight.gd").new(); add_child(fight)
		var tirou := {}
		while fight.phase == "present":
			await q()
			if foto != "":
				for m in [[0.6, "a"], [1.7, "b"], [3.2, "c"]]:
					if fight.phase_t > m[0] and not tirou.has(m[1]):
						tirou[m[1]] = true
						get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [foto, id, m[1]])
			elif fight.card_for == 1 and fight.card and not tirou.has("chk"):
				tirou["chk"] = true
				var txt := _textos(fight.card) + (_textos(fight.card_pod) if fight.card_pod else "")
				var k: Dictionary = Elenco.kit(id)
				for mv in k.get("cmds", {}):
					var nm := String(k.spc.get(String(k.cmds[mv]), {}).get("name", ""))
					confere(nm != "" and txt.contains(nm), "%s: poder %s no cartão" % [id, nm])
				confere(txt.contains(String(k.get("ult", {}).get("name", "?"))), "%s: supremo no cartão" % id)
				for v in k.get("ults", {}):
					confere(txt.contains(String(k.ults[v].name)), "%s: supremo %s no cartão" % [id, k.ults[v].name])
		fight.queue_free(); await q(2)
	if foto == "": print("APRESENTAR_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
func _textos(n: Node) -> String:
	var s := ""
	if n is Label: s += (n as Label).text + "\n"
	for c in n.get_children(): s += _textos(c)
	return s
