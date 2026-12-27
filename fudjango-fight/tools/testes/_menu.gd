extends Node
## Menu principal (rodar COM TELA): sem lutador na frente, botões grandes, dentro da tela, sem um
## cobrir o outro, e cada um abre a tela certa pelo toque.  FOTO=caminho.png guarda a imagem.
## Saída: MENU_RESULT ok=N falhas=M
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


func toque(p: Vector2) -> void:
	var q := get_viewport().get_final_transform() * p
	for pr in [true, false]:
		var e := InputEventScreenTouch.new(); e.index = 0; e.position = q; e.pressed = pr
		Input.parse_input_event(e)
		await get_tree().process_frame


func botoes() -> Array:
	return main.current.find_child("Opcoes", true, false).get_children()


func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await espera(0.5)
	main.show_screen("menu", {}); await espera(4.0)
	check(main.current.find_children("*", "Fighter", true, false).is_empty(), "nenhum lutador no menu")
	var bs := botoes()
	check(bs.size() == 9, "9 opções (%d)" % bs.size())
	var tela := get_viewport().get_visible_rect()
	var todos: Array = bs.duplicate()
	todos.append(main.current.find_child("Sair", true, false))
	for i in todos.size():
		var r: Rect2 = todos[i].get_global_rect()
		check(tela.encloses(r), "%s dentro da tela %s" % [todos[i].text, r])
		if i < bs.size(): check(r.size.x >= 300 and r.size.y >= 100, "%s grande %s" % [todos[i].text, r.size])
		for j in range(i + 1, todos.size()):
			check(not r.intersects(todos[j].get_global_rect()), "%s não cobre %s" % [todos[i].text, todos[j].text])
	if OS.get_environment("FOTO") != "":
		get_viewport().get_texture().get_image().save_png(OS.get_environment("FOTO"))
	var destino := ["select", "select", "select", "online", "select", "select", "characters", "trailer", "settings"]
	var modo := ["quick", "story", "arcade", "", "tournament", "training", "", "", ""]
	for i in destino.size():
		main.show_screen("menu", {}); await espera(1.0)
		var b: Button = botoes()[i]
		var txt := b.text
		await toque(b.get_global_rect().get_center()); await espera(1.0)
		check(str(main.current.name) == destino[i], "%s abre %s (%s)" % [txt, destino[i], main.current.name])
		if modo[i] != "": check(str(main.current.args.get("mode", "")) == modo[i], "%s modo %s" % [txt, modo[i]])
	print("MENU_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
