extends Node
## Final de bônus de cada lutador (28/12/2026): quem vence a festa ganha a cena própria antes do resultado.
## Não mexe no save de verdade: guarda o progresso e devolve no fim.
##   godot --headless --path . tools/testes/_final_bonus.tscn          (FINAL_TESTE_RESULT ok=N falhas=M)
##   godot --path . --write-movie final.avi --fixed-fps 30 tools/testes/_final_bonus.tscn -- --video=sanka
var main: Node
var ok := 0
var falhas := 0
var backup := {}
var video := ""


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
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--video="): video = String(a).split("=")[1]
	backup = Game.progress.duplicate(true)
	Game.progress["trailer_seen"] = true
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	if video != "":
		await _vence(video, true, false)
	else:
		await _vence("sanka", true, false)    # cena inteira
		await _vence("sanka", true, true)     # pula com um toque
		await _vence("sanka", false, false)   # perdeu: sem final
		await _vence("leo", true, false)      # ainda sem final próprio: resultado direto
		await _sem_final()
		check(FinalBonus.tem("sanka") and not FinalBonus.tem("fujango"), "lista de finais")
		for id in FinalBonus.LISTA:
			check(Elenco.OPPONENTS.has(id), "final é de lutador escolhível (%s)" % id)
			var d: Dictionary = FinalBonus.LISTA[id]
			check(ResourceLoader.exists("res://assets/img/fx/%s.png" % String(d.arte)), "arte do final existe (%s)" % id)
			check(ResourceLoader.exists("res://assets/audio/voz/%s_%s.ogg" % [id, String(d.canto)]), "canto do final existe (%s)" % id)
	Game.progress = backup
	print("FINAL_TESTE_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()


## abre a festa e pula direto para o fim da luta com a sombra, ganhando ou perdendo
func _vence(id: String, ganhou: bool, pular: bool) -> void:
	var festas0 := int(Game.progress.get("bonus_festas", 0))
	Game.match_cfg = {"mode": "bonus", "player": id, "opponent": id, "arena": StoryDB.FESTA_ARENA, "difficulty": 1, "autoplay": true}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	var fe = f.festa
	if true:
		fe.sombra_saiu = true
		f.p2.visible = true
		fe.venceu = ganhou; fe.acabou_luta = true
		f.phase = "bonus_end"; f.phase_t = 0.0
	var viu_final := false
	var cantou := false
	var sentados := 0
	var t := 0.0
	var tocou := false
	while f.result_panel == null and t < 200.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if f.phase == "bonus_final":
			viu_final = true
			var fin: FinalBonus = fe.final
			if fin.t < 0.1:
				check(not f.p1.visible and not f.hud.visible and not f.touch.visible, "lutadores, barra e botões escondidos no final")
			if fin.cantou and not cantou:
				cantou = true
				check(String(Sfx.voice_tipo.get(id, "")) == String(fin.d.canto), "toca a gravação aprovada (%s)" % id)
			var s := 0
			for p in fin.plateia: s += int(p.sentou)
			sentados = maxi(sentados, s)
			if pular and fin.t > 3.0 and not tocou:
				tocou = true
				fin.f.cfg.erase("autoplay")   # simula o toque de um jogador
				Input.action_press("ui_accept")
				await get_tree().process_frame
				Input.action_release("ui_accept")
	check(f.result_panel != null, "termina com o resultado (%s, venceu=%s, pulou=%s)" % [id, ganhou, pular])
	check(int(Game.progress.get("bonus_festas", 0)) == festas0 + 1, "conta a festa uma vez só (%s)" % id)
	var espera_final := ganhou and FinalBonus.tem(id)
	check(viu_final == espera_final, "final aparece só quando vence e o lutador tem final (%s, venceu=%s)" % [id, ganhou])
	if espera_final and video == "":
		var fin: FinalBonus = fe.final
		check(cantou, "o lutador canta no final (%s)" % id)
		check(sentados == fin.plateia.size() and sentados >= 7, "a plateia chega e senta (%d)" % sentados)
		check(fin.aplaudiu, "aplausos no fim (%s)" % id)
		check(f.p1.visible, "lutador volta a aparecer depois do final")
		check(not is_instance_valid(fin.raiz), "cena do final é retirada")
		if pular:
			check(fin.pulou and t < 9.0, "toque pula o final (%.1f s)" % t)
		else:
			check(not fin.pulou and t > fin.dur - 0.5, "final inteiro (%.1f s de %.1f)" % [t, fin.dur])


## "sem_final" (testes antigos) não mostra o final
func _sem_final() -> void:
	Game.match_cfg = {"mode": "bonus", "player": "sanka", "opponent": "sanka", "arena": StoryDB.FESTA_ARENA, "difficulty": 1, "autoplay": true, "sem_final": true}
	main.show_screen("fight")
	await espera(0.3)
	var f = main.current
	f.festa.sombra_saiu = true; f.festa.venceu = true; f.festa.acabou_luta = true
	f.phase = "bonus_end"; f.phase_t = 0.0
	var viu := false
	var t := 0.0
	while f.result_panel == null and t < 30.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if f.phase == "bonus_final": viu = true
	check(not viu and f.result_panel != null, "sem_final vai direto ao resultado")
