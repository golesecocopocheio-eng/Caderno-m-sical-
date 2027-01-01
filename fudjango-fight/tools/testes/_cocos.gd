extends Node
## Chuva de Cocos (28/12/2026): bônus da 8ª, 16ª... luta. O computador joga o bônus inteiro com vários lutadores.
##   godot --headless --path . tools/testes/_cocos.tscn            (CHARS=leo,sanka escolhe os lutadores)
## Saída: COCOS_TESTE ok=N falhas=M (e uma linha COCOS_RESULT por lutador)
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


func _ready() -> void:
	backup = Game.progress.duplicate(true)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	_ordem()
	var ids := ["leo", "sanka", "mathias", "milly", "touro", "macaco", "gaston", "lucas"]
	if OS.has_environment("CHARS"): ids = OS.get_environment("CHARS").split(",")
	for id in ids:
		await _cocos_luta(String(id))
	await _volta()
	Game.progress = backup
	print("COCOS_TESTE ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


## qual bônus vem em cada luta: alternando, a festa primeiro (história) e festa na 4ª, 12ª, 20ª / cocos na 8ª, 16ª (arcade)
func _ordem() -> void:
	var lista := []
	var tipos := []
	for i in StoryDB.WORLDS.size():
		if StoryDB.bonus_after(i):
			lista.append("%d:%s" % [i + 1, StoryDB.bonus_tipo(i)]); tipos.append(StoryDB.bonus_tipo(i))
	var alterna := tipos.size() >= 2
	for k in tipos.size():
		if tipos[k] != ("festa" if k % 2 == 0 else "cocos"): alterna = false
	check(alterna and tipos.count("cocos") >= 1, "bônus da história alternam festa e cocos (fase:tipo) %s" % [lista])
	print("BONUS_ORDEM ", lista)
	var arc := []
	for st in [4, 8, 12, 16, 20]: arc.append(StoryDB.bonus_tipo_arcade(st))
	check(arc == ["festa", "cocos", "festa", "cocos", "festa"], "ordem dos bônus no arcade %s" % [arc])
	check(StoryDB.bonus_nome("cocos") == "Chuva de Cocos" and StoryDB.bonus_nome("festa") == "Festa da Banda", "nomes dos bônus")


func _cocos_luta(id: String) -> void:
	var c0 := int(Game.progress.get("bonus_cocos", 0))
	var festas0 := int(Game.progress.get("bonus_festas", 0))
	var carros0 := int(Game.progress.get("bonus_carros", 0))
	Game.match_cfg = {"mode": "bonus", "player": id, "opponent": id, "arena": StoryDB.COCOS_ARENA, "difficulty": 1, "sim": true, "bonus_tipo": "cocos", "seed": 7}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	check(f != null and "cocos" in f and f.cocos != null, "chuva de cocos abre (%s)" % id)
	if f == null or not ("cocos" in f) or f.cocos == null: return
	var co = f.cocos
	check(f.festa == null and f.car == null, "sem festa e sem carro (%s)" % id)
	check(not f.p2.visible and co.copas.size() == 4, "lutador sozinho com 4 coqueiros (%s)" % id)
	var t := 0.0
	var max_x := 0.0
	while f.result_panel == null and t < 70.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		max_x = maxf(max_x, absf(f.p1.pos.x))
	check(f.result_panel != null, "chuva de cocos termina com o resultado (%s)" % id)
	check(f.stats.fight_time <= co.DURACAO + 0.2, "dentro dos 40 segundos (%.1f)" % f.stats.fight_time)
	check(co.caidos >= 40, "cocos caindo (%d)" % co.caidos)
	var bons: int = co.caidos - co.podres_quebrados - co.podres_desviados
	check(co.quebrados * 10 >= bons * 3 and co.pontos > 0, "%s quebra cocos (%d de %d bons, %d pontos)" % [id, co.quebrados, bons, co.pontos])
	check(co.podres_desviados > co.podres_quebrados, "%s deixa os podres caírem (%d caíram, %d quebrados)" % [id, co.podres_desviados, co.podres_quebrados])
	check(max_x <= co.LIMITE_X + 0.01, "fica entre os coqueiros (%.2f)" % max_x)
	check(int(Game.progress.get("bonus_cocos", 0)) == c0 + 1 and int(Game.progress.get("bonus_festas", 0)) == festas0 and int(Game.progress.get("bonus_carros", 0)) == carros0,
		"conta a chuva de cocos sem mexer nas festas e carros salvos (%s)" % id)
	check(int(Game.progress.get("cocos_recorde", 0)) >= co.pontos, "recorde guardado")


## da história para o bônus de cocos e de volta para o mapa
func _volta() -> void:
	Game.match_cfg = {"mode": "story", "player": "leo", "opponent": "evilasio", "arena": "dunas_entardecer", "difficulty": 1, "sim": true}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	f._go_bonus({"mode": "story", "wi": 12}, false, "cocos")
	await espera(0.5)
	check(Game.match_cfg.mode == "bonus" and Game.match_cfg.get("bonus_tipo", "") == "cocos" and Game.match_cfg.arena == StoryDB.COCOS_ARENA, "vai para a chuva de cocos na praia")
	check(main.current != null and "cocos" in main.current and main.current.cocos != null, "abre a chuva de cocos")
	main.current._bonus_continue()
	await espera(1.2)
	check(Game.match_cfg.mode == "story" and not Game.match_cfg.has("bonus_tipo") and not Game.match_cfg.has("bonus_ret"), "volta ao modo história sem sobrar o tipo do bônus")
	check(main.current != null and str(main.current.name) == "story_map", "volta ao mapa da história")
	# a festa continua sendo o bônus padrão
	Game.match_cfg = {"mode": "story", "player": "leo", "opponent": "jaguar", "arena": "ruinas", "difficulty": 1, "sim": true}
	main.show_screen("fight")
	await espera(0.3)
	main.current._go_bonus({"mode": "story", "wi": 8}, false, "festa")
	await espera(0.5)
	check(main.current != null and main.current.festa != null and main.current.cocos == null, "luta 4: continua a festa")
	main.current._bonus_continue()
	await espera(1.0)
