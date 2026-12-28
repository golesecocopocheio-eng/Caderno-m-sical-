extends Node
## Tela PERSONAGENS (rodar COM TELA): os lutadores abrem, tudo dentro da tela, letras >= UI.MIN_LETRA,
## o toque no retrato escolhe o lutador, as setas trocam, as 3 abas abrem e o Voltar leva ao menu.
## FOTOS=pasta guarda imagens (IDS=a,b escolhe quais lutadores fotografar; ABA=0/1/2).
## Saída: GALERIA_RESULT ok=N falhas=M
var main: Node
var ok := 0
var falhas := 0


func check(cond: bool, nome: String) -> void:
	if cond: ok += 1
	else:
		falhas += 1
		print("FALHA: ", nome)


func espera(s: float) -> void:
	var t := 0.0
	while t < s:
		await get_tree().process_frame
		t += get_process_delta_time()


func toque_no(c: Control) -> void:
	var p := get_viewport().get_final_transform() * c.get_global_rect().get_center()
	for pr in [true, false]:
		var e := InputEventScreenTouch.new(); e.index = 0; e.position = p; e.pressed = pr
		Input.parse_input_event(e)
		await get_tree().process_frame
	await espera(0.1)


func menor_letra(n: Node) -> int:
	var m := 999
	for c in n.find_children("*", "Control", true, false):
		if (c is Label or c is Button) and c.is_visible_in_tree() and String(c.text) != "":
			m = mini(m, c.get_theme_font_size("font_size"))
	return m


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await espera(0.5)
	var fotos := OS.get_environment("FOTOS")
	if fotos != "":
		var ids := OS.get_environment("IDS").split(",", false)
		for id in ids:
			main.show_screen("characters", {"index": maxi(0, CharDB.ROSTER.find(id))})
			await espera(1.6)
			if OS.get_environment("ABA") != "":
				main.current._mostra_aba(int(OS.get_environment("ABA"))); await espera(0.4)
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [fotos, id])
			print("FOTO ", id)
	main.show_screen("characters", {}); await espera(1.5)
	var g = main.current
	var tela := get_viewport().get_visible_rect()
	for nome in ["Voltar", "Painel", "Botoes", "Faixa", "Nome"]:
		var c: Control = g.find_child(nome, true, false)
		check(c != null and tela.encloses(c.get_global_rect().grow(-1)), "%s dentro da tela" % nome)
	check(menor_letra(g) >= UI.MIN_LETRA, "letras >= %d (menor %d)" % [UI.MIN_LETRA, menor_letra(g)])
	check(g.retratos.size() == CharDB.ROSTER.size(), "um retrato por lutador (%d)" % g.retratos.size())
	# toque nos retratos (rolando a faixa até cada um)
	for i in CharDB.ROSTER.size():
		var b: Button = g.retratos[i]
		g.faixa.ensure_control_visible(b); await get_tree().process_frame; await get_tree().process_frame
		await toque_no(b)
		check(g.idx == i, "toque no retrato escolhe %s (idx %d)" % [CharDB.ROSTER[i], g.idx])
		check(g.f != null and g.f.char_id == CharDB.ROSTER[i] if "char_id" in g.f else g.f != null, "lutador %s abre" % CharDB.ROSTER[i])
	await espera(0.5)
	var antes: int = g.idx
	await toque_no(g.find_child("Seta1", true, false)); await espera(0.2)
	check(g.idx == (antes + 1) % CharDB.ROSTER.size(), "seta ▶ passa para o próximo")
	await toque_no(g.find_child("Seta-1", true, false)); await espera(0.2)
	check(g.idx == antes, "seta ◀ volta")
	for k in 3:
		await toque_no(g.abas[k]); await espera(0.3)
		check(g.aba == k and g.conteudo.get_child_count() > 0, "aba %s abre com texto" % g.ABAS[k])
	await toque_no(g.find_child("Voltar", true, false)); await espera(1.0)
	check(main.current.get_script().resource_path.ends_with("menu.gd"), "Voltar leva ao menu")
	print("GALERIA_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
