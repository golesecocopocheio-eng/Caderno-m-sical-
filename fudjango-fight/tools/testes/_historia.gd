extends Node
## Modo História (5.9.16): cenários pintados, progresso das 3 sagas, fase bônus do carro
## e escolha livre de lutador. Não mexe no save de verdade: guarda o progresso e devolve no fim.
## Saída: SAGAS_RESULT ok=N falhas=M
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
	_dados()
	_progresso()
	await _bonus_luta("fujango")
	await _bonus_luta("milly")
	await _festa_luta("leo")
	await _festa_luta("sanka")
	await _festa_luta("mathias")
	await _bonus_volta()
	await _escolha_arcade()
	await _mapa_saga3()
	Game.progress = backup
	print("SAGAS_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


## cada capítulo usa um mundo realista (36 capítulos, 36 mundos); sagas 1 e 2 sem repetir
func _dados() -> void:
	var usados := {}
	for i in StoryDB.WORLDS.size():
		var w: Dictionary = StoryDB.WORLDS[i]
		var a := String(w.arena)
		check(Arena.THEMES.has(a) and Arena.THEMES[a].get("realista", false), "capítulo %s usa mundo realista (%s)" % [w.id, a])
		if int(w.saga) < 2:
			check(not usados.has(a), "cenário %s sem repetir nas sagas 1 e 2" % a)
			usados[a] = true
		if not StoryDB.em_breve(i):
			check(String(w.boss) in CharDB.ROSTER, "chefe %s existe no elenco" % w.boss)
	check(usados.size() == 26, "26 cenários diferentes nas sagas 1 e 2 (%d)" % usados.size())
	check(StoryDB.WORLDS.size() == 36, "36 capítulos (26 antigos + 10 do Torneio Mundial)")
	check(String(StoryDB.WORLDS[35].boss) == CharDB.CHEFAO and not StoryDB.em_breve(35), "chefão final do Torneio é o Fudjango")
	for i in 35:
		check(String(StoryDB.WORLDS[i].boss) != CharDB.CHEFAO, "Fudjango só aparece no fim (capítulo %d)" % i)
	check(not (CharDB.CHEFAO in CharDB.ESCOLHA) and CharDB.ESCOLHA.size() == 24 and not ("curumim" in CharDB.ESCOLHA), "23 lutadores livres, Fudjango e os quatro guardados fora da escolha")
	check(StoryDB.WORLDS[34].name.begins_with("SEMIFINAL"), "luta 9 do Torneio é a semifinal")
	var bonus := []
	for i in StoryDB.WORLDS.size():
		if StoryDB.bonus_after(i): bonus.append(i)
	check(bonus == [3, 8, 12, 16, 20, 24, 29, 33], "bônus depois da 4ª, 8ª... luta de cada saga %s" % [bonus])
	# os ids antigos ficam iguais (o save guarda o número do capítulo)
	var ids := ["sertao", "praia", "submarino", "nuvens", "torre", "mata", "cachoeira", "templo", "baia", "terreiro", "pista", "lamacal", "deserto", "rio", "copa", "montanha", "toca", "ilha", "selva", "curral", "pantano", "estrada", "forro", "dojo", "palco", "morro"]
	for i in ids.size():
		check(String(StoryDB.WORLDS[i].id) == ids[i], "capítulo %d continua sendo %s" % [i, ids[i]])


## save antigo continua valendo; Saga 3 começa liberada e tem progresso próprio
func _progresso() -> void:
	Game.progress.story_chapter_cleared = 10
	Game.progress.erase("saga3_cleared")   # como um save da 5.9.15, que não tem a chave
	check(StoryDB.is_done(9) and not StoryDB.is_done(10), "save antigo: 10 capítulos vencidos")
	check(not StoryDB.is_locked(10) and StoryDB.is_locked(11), "save antigo: próximo capítulo liberado")
	check(not StoryDB.is_locked(26) and StoryDB.is_locked(27), "Saga 3 começa liberada")
	check(StoryDB.is_locked(35), "chefão bloqueado até vencer a semifinal")
	StoryDB.mark_done(26)
	check(int(Game.progress.saga3_cleared) == 1 and int(Game.progress.story_chapter_cleared) == 10, "vencer na Saga 3 não mexe nas sagas 1 e 2")
	Game.progress.saga3_cleared = 9
	check(StoryDB.current_of(2) == 35 and not StoryDB.is_locked(35), "semifinal vencida: chefão liberado")
	check(StoryDB.current_of(1) == 10, "Saga 2: capítulo atual é o 11")
	Game.progress.lutador_escolhido = "nao_existe"
	check(StoryDB.player_id() == Elenco.PADRAO, "lutador inválido volta para o lutador inicial")
	Game.progress.lutador_escolhido = "curumim"
	check(StoryDB.player_id() == Elenco.PADRAO, "save com o Curumim escolhido passa para o lutador inicial")
	Game.progress.lutador_escolhido = "fujango"
	check(StoryDB.player_id() == Elenco.PADRAO, "save com Fudjango escolhido passa para o lutador inicial")
	Game.progress.lutador_escolhido = "jurema"
	check(StoryDB.player_id() == "jurema", "lutador escolhido é lembrado")


## computador joga o bônus antigo (guardado) até destruir o carro
func _bonus_luta(id: String) -> void:
	Game.match_cfg = {"mode": "bonus", "player": id, "opponent": id, "arena": StoryDB.BONUS_ARENA, "difficulty": 1, "sim": true, "bonus_tipo": "carro"}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	check(f != null and "bonus" in f and f.bonus, "fase bônus abre (%s)" % id)
	if f == null or not ("bonus" in f): return
	check(not f.p2.visible and f.car != null, "carro no lugar do adversário (%s)" % id)
	var t := 0.0
	while f.result_panel == null and t < 60.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	check(f.result_panel != null, "fase bônus termina (%s)" % id)
	check(f.bonus_destroyed and f.car_stage == 4, "%s destrói o carro (estágio %d, lataria %d)" % [id, f.car_stage, int(f.p2.hp)])
	check(f.timer >= 0.0 and f.stats.fight_time <= StoryDB.BONUS_A_CADA * 0 + f.BONUS_TIME + 0.1, "dentro dos 30 segundos (%s)" % id)


## Festa da Banda (28/12/2026): banda no palco, ritmo, a sombra sai do quadro e luta
func _festa_luta(id: String) -> void:
	var festas0 := int(Game.progress.get("bonus_festas", 0))
	var carros0 := int(Game.progress.get("bonus_carros", 0))
	Game.match_cfg = {"mode": "bonus", "player": id, "opponent": id, "arena": StoryDB.FESTA_ARENA, "difficulty": 1, "sim": true}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	check(f != null and "festa" in f and f.festa != null, "festa abre no lugar do carro (%s)" % id)
	if f == null or not ("festa" in f) or f.festa == null: return
	var fe = f.festa
	check(f.car == null, "sem carro na festa (%s)" % id)
	var ids := []
	for b in fe.banda: ids.append(String(b.ap.char_id))
	var espera_banda := ["milly", "sanka", "roqueiro", "lucas", "mamacadela", "mathias"].filter(func(q): return q != id)
	ids.sort(); espera_banda.sort()
	check(ids == espera_banda, "banda certa sem repetir o jogador (%s): %s" % [id, ids])
	check(not f.p2.visible and f.p2.char_id == id and f.p2.model.sombra, "sombra escondida e é o próprio lutador (%s)" % id)
	check(fe.notas.size() >= 20, "notas do ritmo (%d)" % fe.notas.size())
	var viu_sombra := false
	var t := 0.0
	while f.result_panel == null and t < 120.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if f.phase == "fight" and f.p2.visible: viu_sombra = true
	check(f.result_panel != null, "festa termina com o resultado (%s)" % id)
	check(viu_sombra, "a sombra sai do quadro e luta (%s)" % id)
	check(fe.acertos > fe.notas.size() / 2 and fe.pontos > 0, "ritmo conta acertos e pontos (%d de %d, %d pontos)" % [fe.acertos, fe.notas.size(), fe.pontos])
	check(fe.acabou_luta and (f.p1.ko or f.p2.ko or f.timer <= 0.0), "luta com a sombra termina (%s)" % id)
	check(int(Game.progress.get("bonus_festas", 0)) == festas0 + 1 and int(Game.progress.get("bonus_carros", 0)) == carros0, "conta a festa e não mexe nos carros salvos")


## depois do bônus volta para o mapa da história, no modo história
func _bonus_volta() -> void:
	Game.match_cfg = {"mode": "bonus", "player": "leo", "opponent": "leo", "arena": StoryDB.BONUS_ARENA, "difficulty": 1, "sim": true,
		"bonus_ret": {"mode": "story", "wi": 3, "opponent": "leo", "arena": "peru", "difficulty": 2}}
	main.show_screen("fight")
	await espera(0.3)
	main.current._bonus_continue()
	await espera(1.2)
	check(main.current != null and str(main.current.name) == "story_map", "bônus volta ao mapa da história")
	check(Game.match_cfg.mode == "story" and not Game.match_cfg.has("bonus_ret"), "modo história restaurado depois do bônus")


## arcade com lutador livre: ladder sem o próprio lutador e chefão no fim
func _escolha_arcade() -> void:
	main.show_screen("select", {"mode": "arcade"})
	await espera(1.0)
	var s = main.current
	check(s != null and s.pick, "tela de escolha do arcade abre")
	if s == null: return
	check(not s.me_btns.has("fujango") and not s.me_btns.has("curumim") and s.me_btns.size() == 24, "Fudjango e Curumim fora da tela de escolha")
	s.me = "kelvin"; s._go(); s._confirma_auxiliar()   # 27/12/2026: o segundo passo é o auxiliar
	await espera(1.2)
	var c := Game.match_cfg
	check(c.mode == "arcade" and c.player == "kelvin", "arcade com o Kelvin")
	check(not ("kelvin" in (c.ladder as Array)) or (c.ladder as Array)[-1] == "kelvin", "Kelvin não luta contra ele mesmo")
	check((c.ladder as Array).size() == 8 and (c.ladder as Array)[-1] == "fujango", "8 lutas e o Gato Negro no fim")
	check(Arena.THEMES[c.arena].get("realista", false), "arcade começa num mundo realista")
	check(String(Game.progress.lutador_escolhido) == "kelvin", "escolha guardada")
	check(main.current != null and main.current.p1.char_id == "kelvin", "luta abre com o Kelvin")


## mapa abre na Saga 3 e a vaga do chefão não deixa jogar
func _mapa_saga3() -> void:
	Game.progress.saga3_cleared = 9
	main.show_screen("story_map", {"saga": 2})
	await espera(1.0)
	var m = main.current
	check(m != null and m.saga == 2, "mapa abre na Saga 3")
	if m == null: return
	m._select(34)
	await espera(0.2)
	m._play(34)
	await espera(1.2)
	check(main.current != null and str(main.current.name) == "cena", "semifinal abre a história")
	check(Game.match_cfg.opponent == "kelvin" and Game.match_cfg.player == StoryDB.player_id(), "semifinal com o lutador escolhido")
	# chefão final: Fudjango numa vida só e mais forte, sempre transformado
	Game.match_cfg = {"mode": "story", "world": 35, "player": "jurema", "opponent": CharDB.CHEFAO, "arena": StoryDB.WORLDS[35].arena, "difficulty": 2, "sim": true}
	main.show_screen("fight")
	await espera(1.0)
	var f = main.current
	check(f != null and "chefe_gato" in f and f.chefe_gato, "chefão da história usa o chefão final")
	if f == null or not ("chefe_gato" in f): return
	check(f.p2.vidas == 0 and f.p2.chefe, "chefão sem recargas e mais forte (vidas %d, chefe %s)" % [f.p2.vidas, f.p2.chefe])
	var t := 0.0
	while f.phase != "fight" and t < 10.0:
		await get_tree().process_frame; t += get_process_delta_time()
	await espera(0.5)
	check(f.p2.transformed, "chefão luta transformado")
