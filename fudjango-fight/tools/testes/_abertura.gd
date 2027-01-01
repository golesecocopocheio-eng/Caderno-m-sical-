extends Node
## Abertura dos superpoderes (rodar COM TELA): em 3 voltas os 24 lutadores aparecem, cada um com nome e
## poder na tela, o Fudjango não, o logo entra no fim de cada volta e o toque leva ao menu.
## FOTOS=pasta guarda imagens; UMA=1 roda só uma volta.  Saída: ABERTURA_RESULT ok=N falhas=M
var main: Node
var ok := 0
var falhas := 0


func check(cond: bool, nome: String) -> void:
	if cond: ok += 1
	else:
		falhas += 1
		print("FALHA: ", nome)


func _ready() -> void:
	Game.progress["trailer_seen"] = false
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	while main.current == null: await get_tree().process_frame
	var s = main.current
	check(str(s.name) == "splash", "abre na abertura")
	for id in Elenco.OPPONENTS:
		check(PoderesAbertura.DB.has(id) and PoderesAbertura.nome(id) != "", "%s tem poder na abertura" % id)
		for p in s._arquivos(id): check(ResourceLoader.exists(p), "%s: falta %s" % [id, p])
	var pasta := OS.get_environment("FOTOS")
	var uma := OS.has_environment("UMA")
	var n := 0; var pior := 0
	for volta in (1 if uma else 3):
		while s.no_titulo: await get_tree().process_frame
		var prox := 0.4
		while not s.no_titulo:
			var ms := Time.get_ticks_msec()
			await get_tree().process_frame
			pior = maxi(pior, Time.get_ticks_msec() - ms)
			if s.explodiu and s.luta_t > 2.8 and s.luta_t < 2.9:
				var pl = s.barra.get_parent().get_node("Poder")
				if not (pl.modulate.a > 0.9 and pl.text != ""): check(false, "nome do poder de %s" % s.id_atual)
			if pasta != "" and s.t >= prox:
				prox += float(OS.get_environment("PASSO")) if OS.has_environment("PASSO") else 0.5
				get_viewport().get_texture().get_image().save_jpg("%s/a_%03d.jpg" % [pasta, n], 0.85); n += 1
		check(s.vistos.size() == 8 * (volta + 1), "volta %d: %d lutadores vistos" % [volta + 1, s.vistos.size()])
		var t1: float = s.t
		print("volta %d: abertura em %.1f s, pior quadro %d ms" % [volta + 1, t1, pior])
		while s.t < t1 + 3.0: await get_tree().process_frame
		for p in ["impacto", "fudjango", "fight"]:
			var l: TextureRect = s.palco.find_child("Logo_" + p, true, false)
			check(l != null and l.texture != null and l.modulate.a > 0.95, "logo %s na tela" % p)
		if pasta != "": get_viewport().get_texture().get_image().save_jpg("%s/titulo_%d.jpg" % [pasta, volta], 0.92)
	check(not s.vistos.has("fujango"), "o Fudjango não aparece")
	var e := InputEventScreenTouch.new(); e.index = 0; e.position = Vector2(640, 400); e.pressed = true
	Input.parse_input_event(e)
	for i in 60: await get_tree().process_frame
	check(str(main.current.name) == "menu", "toque leva direto ao menu (%s)" % main.current.name)
	print("ABERTURA_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
