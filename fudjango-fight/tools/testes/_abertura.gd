extends Node
## Abertura em batalha (rodar COM TELA): os 24 lutadores aparecem, o Fudjango não, todos os golpes pegam,
## o logo entra no fim, volta a passar e o toque leva ao menu.  FOTOS=pasta guarda imagens.
## Saída: ABERTURA_RESULT ok=N falhas=M
var main: Node
var ok := 0
var falhas := 0


func check(cond: bool, nome: String) -> void:
	if cond: ok += 1
	else:
		falhas += 1
		print("FALHA: ", nome)


func _ready() -> void:
	seed(int(OS.get_environment("SEMENTE")) if OS.has_environment("SEMENTE") else 27)
	Game.progress["trailer_seen"] = false
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	while main.current == null: await get_tree().process_frame
	var s = main.current
	check(str(s.name) == "splash", "abre na abertura")
	var pasta := OS.get_environment("FOTOS")
	var prox := 0.3; var n := 0; var pior := 0
	var dup := -1
	while not s.no_titulo and s.t < 90.0:
		var ms := Time.get_ticks_msec()
		await get_tree().process_frame
		pior = maxi(pior, Time.get_ticks_msec() - ms)
		if s.luta_i != dup and not s.dupla.is_empty():
			dup = s.luta_i
		if pasta != "" and s.t >= prox:
			prox += float(OS.get_environment("PASSO")) if OS.has_environment("PASSO") else 0.5
			get_viewport().get_texture().get_image().save_jpg("%s/a_%03d.jpg" % [pasta, n], 0.85); n += 1
	print("abertura em %.1f s, pior quadro %d ms, lutadores vistos %d, golpes certos %d" % [s.t, pior, s.vistos.size(), s.acertos])
	for id in Elenco.OPPONENTS: check(s.vistos.has(id), "%s aparece" % id)
	check(not s.vistos.has("fujango"), "o Fudjango não aparece")
	check(s.acertos >= 33, "golpes que pegam: %d de 36" % s.acertos)
	var t1: float = s.t
	while s.t < t1 + 3.0: await get_tree().process_frame
	for p in ["impacto", "fudjango", "fight"]:
		var l: TextureRect = s.palco.find_child("Logo_" + p, true, false)
		check(l != null and l.texture != null and l.modulate.a > 0.95, "logo %s na tela" % p)
	if pasta != "": get_viewport().get_texture().get_image().save_jpg(pasta + "/titulo.jpg", 0.92)
	if OS.has_environment("VOLTA"):
		while s.no_titulo: await get_tree().process_frame
		while s.t < 4.0: await get_tree().process_frame
		check(s.dupla.size() == 2, "a abertura passa de novo")
	var e := InputEventScreenTouch.new(); e.index = 0; e.position = Vector2(640, 400); e.pressed = true
	Input.parse_input_event(e)
	for i in 60: await get_tree().process_frame
	check(str(main.current.name) == "menu", "toque leva direto ao menu (%s)" % main.current.name)
	print("ABERTURA_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
