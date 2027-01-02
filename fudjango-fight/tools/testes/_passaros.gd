extends Node
## Som dos pássaros (5.10.70): em cada mundo realista, luta computador x computador por alguns segundos.
## Mundos com pássaros ou gaivotas têm de piar; os outros (morcegos, sem bichos) não. Golpe forte faz o bando piar na hora.
## Uso: godot --headless --path . tools/testes/_passaros.tscn [-- --seg=14 --mundos=a,b]
## Termina com PASSAROS_RESULT.
var main: Node
var mundos: Array = []
var seg := 14.0
var i := -1
var t := 0.0
var ok := 0
var falhas := 0
var susto_feito := false
var susto_antes := 0
var susto_t := -1.0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seg="): seg = float(a.substr(6))
		elif a.begins_with("--mundos="): mundos = a.substr(9).split(",")
	if mundos.is_empty():
		for k in Arena.THEMES:
			if Arena.THEMES[k].get("realista", false): mundos.append(k)
	for s in ["passaro_a", "passaro_b", "passaro_c", "gaivota_a", "gaivota_b"]:
		_confere(Sfx.streams.has(s), "som %s carregado" % s)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	_proxima()

func _confere(c: bool, o_que: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA ", o_que)

func _proxima() -> void:
	i += 1
	if i >= mundos.size():
		print("PASSAROS_RESULT mundos=%d ok=%d falhas=%d" % [mundos.size(), ok, falhas])
		get_tree().quit(); return
	Game.match_cfg = {"mode": "arcade", "player": Elenco.PADRAO, "opponent": "milly", "arena": mundos[i], "difficulty": 1, "autoplay": true, "weather": ""}
	main.show_screen("fight"); t = 0.0; susto_feito = false; susto_t = -1.0

func _process(dt: float) -> void:
	var f = main.current
	if f == null or not ("phase" in f) or f.arena == null: return
	if f.phase == "present" and f.phase_t < 4.0:
		f.phase_t = 4.1
	if f.phase != "fight": return
	if f.p1: f.p1.hp = maxf(f.p1.hp, 200.0)
	if f.p2: f.p2.hp = maxf(f.p2.hp, 200.0)
	var ar: Arena = f.arena
	t += dt
	var bichos := String(Arena.THEMES[mundos[i]].get("bichos", ""))
	var deve := Arena.SONS_BICHOS.has(bichos)
	# susto: com o bando no céu, um golpe forte faz piar em menos de meio segundo
	if deve and not susto_feito and t > 4.0 and ar.passaros.any(func(b): return b.s.visible):
		susto_feito = true; susto_antes = ar.piados; susto_t = 0.0
		Sfx.ambiente_player.stop()
		ar.excite(1.0)
	if susto_t >= 0.0:
		susto_t += dt
		if ar.piados > susto_antes:
			_confere(susto_t < 0.5, "%s: piou %.2f s depois do golpe forte" % [mundos[i], susto_t]); susto_t = -1.0
		elif susto_t > 0.5:
			_confere(false, "%s: não piou depois do golpe forte" % mundos[i]); susto_t = -1.0
	if t < seg: return
	if deve:
		_confere(ar.piados >= 2, "%s (%s): piou %d vezes em %.0f s" % [mundos[i], bichos, ar.piados, seg])
	else:
		_confere(ar.piados == 0, "%s (%s): não devia piar (%d)" % [mundos[i], bichos, ar.piados])
	print("PASSAROS %s bichos=%s piados=%d" % [mundos[i], bichos, ar.piados])
	_proxima()
