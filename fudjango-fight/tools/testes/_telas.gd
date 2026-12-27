extends Node
## Telas com toque de dedo (rodar COM TELA, sem --headless: o modo sem tela não entrega toques).
## Confere: "toque para continuar" e o botão CONTINUAR avançam a narração; todo botão Voltar
## volta; o botão voltar do celular volta uma tela; na luta, pausa e "Continuar" pelo toque;
## nenhuma letra dos menus menor que UI.MIN_LETRA.  Saída: TELAS_RESULT ok=N falhas=M
var main: Node
var ok := 0
var falhas := 0
var backup := {}


func check(cond: bool, nome: String) -> void:
	if cond:
		ok += 1
	else:
		falhas += 1
		print("FALHA: ", nome)


func espera(s: float) -> void:
	var t := 0.0
	while t < s:
		await get_tree().process_frame
		t += get_process_delta_time()


func tela() -> String:
	return str(main.current.name) if main.current else "-"


## um dedo encosta e solta no ponto (coordenadas da tela do jogo)
func toque(p: Vector2) -> void:
	var xf := get_viewport().get_final_transform()
	var q := xf * p
	for pr in [true, false]:
		var e := InputEventScreenTouch.new(); e.index = 0; e.position = q; e.pressed = pr
		Input.parse_input_event(e)
		await get_tree().process_frame


func toque_no(c: Control) -> void:
	await toque(c.get_global_rect().get_center())


func achar_botao(n: Node, texto: String) -> Button:
	if n is Button and n.is_visible_in_tree() and String(n.text) == texto:
		return n
	for c in n.get_children():
		var r := achar_botao(c, texto)
		if r: return r
	return null


func menor_letra(n: Node) -> int:
	var m := 999
	if (n is Label or n is Button) and n.is_visible_in_tree() and String(n.get("text")) != "":
		m = int(n.get_theme_font_size("font_size"))
	for c in n.get_children():
		m = mini(m, menor_letra(c))
	return m


## nome do primeiro botão que passa da borda da tela ("" = nenhum)
func fora_da_tela(n: Node) -> String:
	var r := get_viewport().get_visible_rect().grow(1.0)
	for b in n.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not r.encloses(b.get_global_rect()):
			return "%s %s" % [b.text if b.text != "" else b.tooltip_text, b.get_global_rect()]
	return ""


func abrir(nome: String, args := {}) -> void:
	main.show_screen(nome, args)
	await espera(0.9)


func voltar_celular() -> void:
	main.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await espera(0.9)


func _ready() -> void:
	backup = Game.progress.duplicate(true)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await espera(0.5)
	check(not ProjectSettings.get_setting("application/config/quit_on_go_back", true), "voltar do celular não fecha o jogo")

	# narração: toque na tela, botão CONTINUAR e Voltar
	await abrir("story_text", {"lines": ["linha um", "linha dois", "linha três"], "chars": ["lucas"], "next": "story_map"})
	var st = main.current
	await espera(0.6)
	await toque(Vector2(640, 300))
	await espera(0.3)
	check(st.idx == 1, "toque na tela avança a narração (idx %d)" % st.idx)
	var cont := achar_botao(st, "CONTINUAR ▶")
	check(cont != null, "botão CONTINUAR na narração")
	if cont:
		await espera(0.4)
		await toque_no(cont)
		await espera(0.3)
		check(st.idx == 2, "botão CONTINUAR avança pelo toque (idx %d)" % st.idx)
	check(menor_letra(st) >= UI.MIN_LETRA, "letras da narração >= %d (menor %d)" % [UI.MIN_LETRA, menor_letra(st)])
	var vb := achar_botao(st, "◀ Voltar")
	check(vb != null, "botão Voltar na narração")
	if vb:
		await toque_no(vb); await espera(0.9)
		check(tela() == "story_map", "Voltar da narração vai ao mapa (%s)" % tela())

	# mapa: letras e voltar do celular
	if tela() != "story_map": await abrir("story_map")
	check(menor_letra(main.current) >= UI.MIN_LETRA, "letras do mapa >= %d (menor %d)" % [UI.MIN_LETRA, menor_letra(main.current)])
	await voltar_celular()
	check(tela() == "menu", "voltar do celular: mapa -> menu (%s)" % tela())
	check(menor_letra(main.current) >= UI.MIN_LETRA, "letras do menu >= %d (menor %d)" % [UI.MIN_LETRA, menor_letra(main.current)])
	check(fora_da_tela(main.current) == "", "botões do menu dentro da tela: " + fora_da_tela(main.current))
	await voltar_celular()
	check(tela() == "menu", "voltar do celular no menu não sai do jogo")

	# escolha de lutador (história, arcade, torneio) e luta rápida: Voltar à vista pelo toque
	for modo in ["story", "arcade", "tournament", "quick", "versus", "training"]:
		await abrir("select", {"mode": modo})
		var b := achar_botao(main.current, "◀ Voltar")
		check(b != null and b.get_global_rect().position.y < 120, "Voltar fixo no alto da escolha (%s)" % modo)
		check(menor_letra(main.current) >= UI.MIN_LETRA, "letras da escolha >= %d (%s, menor %d)" % [UI.MIN_LETRA, modo, menor_letra(main.current)])
		var sel = main.current
		check(sel.find_children("*", "ScrollContainer", true, false).is_empty(), "escolha sem rolagem (%s)" % modo)
		check(fora_da_tela(sel) == "", "tudo dentro da tela na escolha (%s): %s" % [modo, fora_da_tela(sel)])
		for id in CharDB.ESCOLHA:
			await toque_no(sel.me_btns[id])
			check(sel.me == id, "toque escolhe %s (%s)" % [id, modo])
		if not sel.pick:
			for id in ["ze", "lucas"]:
				await toque_no(sel.opp_btns[id])
				check(sel.opp == id and sel.me != id, "toque escolhe o adversário %s (%s)" % [id, modo])
			await toque_no(sel.mundo_btn); await espera(0.2)
			check(sel.mundos.visible and fora_da_tela(sel.mundos) == "", "os %d mundos cabem na tela sem rolar (%s): %s" % [sel.ARENAS.size(), modo, fora_da_tela(sel.mundos)])
			await toque_no(sel.arena_btns["cachoeira"]); await espera(0.4)
			check(sel.arena == "cachoeira" and not sel.mundos.visible, "toque escolhe o mundo (%s)" % modo)
		if b:
			await toque_no(b); await espera(0.9)
			check(tela() == "menu", "Voltar da escolha pelo toque (%s -> %s)" % [modo, tela()])
	for nome in ["settings", "characters", "story_map", "online"]:
		await abrir(nome)
		await voltar_celular()
		check(tela() == "menu", "voltar do celular: %s -> menu (%s)" % [nome, tela()])

	# luta: pausa e Continuar pelo toque, e voltar do celular
	Game.match_cfg = {"mode": "quick", "player": Elenco.PADRAO, "opponent": "ze", "arena": "brasil", "difficulty": 0}
	await abrir("fight")
	var f = main.current
	var t := 0.0
	while f.phase != "fight" and t < 12.0:
		if f.phase == "present" and f.phase_t > 0.5 and f.phase_t < 4.0: f.phase_t = 4.1
		await get_tree().process_frame; t += get_process_delta_time()
	await espera(0.3)
	check(f.touch.visible, "controles de toque à vista na luta")
	var pp: Vector2 = f.touch.buttons["pause"].pos
	await toque(f.touch.get_global_transform_with_canvas() * pp)
	await espera(0.3)
	check(f.paused, "toque no botão de pausa pausa a luta")
	var c := achar_botao(f, "Continuar")
	check(c != null, "botão Continuar na pausa")
	if c:
		await toque_no(c); await espera(0.3)
		check(not f.paused, "Continuar pelo toque volta à luta")
	await voltar_celular()
	check(f.paused, "voltar do celular pausa a luta")
	await voltar_celular()
	check(not f.paused, "voltar do celular de novo tira a pausa")

	Game.progress = backup
	print("TELAS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
