extends Node
## Boca que acompanha a voz (Porco Aranha): cada fala mexe a boca no tempo certo, fecha no fim,
## e os outros lutadores não têm boca móvel. godot --headless --path . tools/testes/_boca.tscn
func _ready() -> void:
	var ok := 0; var falhas := 0; var recuos := 0
	Sfx.set_volumes(0.0, 1.0)
	for id in Elenco.ROSTER:
		var f := Fighter.new(); add_child(f); f.setup(id)
		if (f.model.boca_mat != null) == (id == "roqueiro"): ok += 1
		else: falhas += 1; print("FALHA boca em ", id)
		if id != "roqueiro": f.queue_free(); continue
		var tab: Dictionary = f.model.boca["falas"]
		for fala in tab:
			Sfx.voice(id, fala, 1.0, true)
			var s := String(tab[fala]); var t0 := Time.get_ticks_usec(); var vis := {}; var n := 0; var errada := 0; var atraso := 0.0; var recuo := 0.0
			while (Time.get_ticks_usec() - t0) / 1e6 < s.length() / 30.0 + 0.25:
				await get_tree().process_frame
				var ag: Array = Sfx.fala_agora(id)
				f.model._update_boca()
				if ag.is_empty(): continue
				n += 1; vis[f.model.boca_pos] = true
				# diferença entre o tempo do som e o relógio, e a posição da boca naquele instante da fala
				atraso = maxf(atraso, absf((Time.get_ticks_usec() - t0) / 1e6 - float(ag[1])))
				# o som anda em blocos: lê antes e depois de mexer a boca, vale o que tocou nesse meio-tempo
				var dep: Array = Sfx.fala_agora(id)
				# fala acabou entre as duas leituras: vale do instante lido até o fim da fala (boca fechada)
				var i := int(float(ag[1]) * 30.0); var j := int(float(dep[1]) * 30.0) if not dep.is_empty() else maxi(i, s.length())
				if not dep.is_empty() and j < i:   # virada do bloco de som: o tempo pode recuar um instante
					recuo = maxf(recuo, float(ag[1]) - float(dep[1])); recuos += 1
					var tr := i; i = j; j = tr
				var perto := s.substr(maxi(0, i - 1), j - i + 3) + ("0" if j >= s.length() - 1 or i < 1 else "")
				if not perto.contains(str(f.model.boca_pos)): errada += 1
			# 1 quadro solto por fala é a virada do bloco de som entre duas leituras; não se vê
			var bom: bool = n > 5 and errada <= 1 and atraso < 0.1 and recuo < 0.05 and vis.size() >= 3 and f.model.boca_pos == 0
			if bom: ok += 1
			else: falhas += 1; print("FALHA fala %s: erradas %d/%d atraso %.3f posicoes %s fim %d" % [fala, errada, n, atraso, vis.keys(), f.model.boca_pos])
		f.queue_free()
	print("BOCA_RESULT ok=%d falhas=%d recuos=%d" % [ok, falhas, recuos])
	get_tree().quit()
