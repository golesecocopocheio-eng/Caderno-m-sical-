extends Node
## Teste da CENA do fatality (FatalityFX, 5.10.54): para cada lutador (CHARS=ids separados por vírgula;
## vazio = todos do ROSTER menos o Sanka, que tem a cena do canto), luta CPU x CPU com vida baixa até o
## golpe final e confere: a cena começou, passou por carga -> golpe -> final, o objeto do lutador apareceu
## (quando tem), o adversário sumiu ou foi achatado, a câmera lenta desligou e a luta chegou ao resultado.
## Saída: FATAL_CENA_RESULT ok=N falhas=N.
var main: Node
var fila: Array = []
var atual := ""
var t := 0.0
var viu := {}
var ok := 0
var falhas := 0


func _ready() -> void:
	var ch := OS.get_environment("CHARS")
	if ch != "":
		fila = Array(ch.split(","))
	else:
		for id in Elenco.ROSTER:
			if FatalityFX.tem_cena(id): fila.append(id)
	_proxima()


func _proxima() -> void:
	if main and is_instance_valid(main):
		main.queue_free()
		await get_tree().process_frame
	if fila.is_empty():
		print("FATAL_CENA_RESULT ok=", ok, " falhas=", falhas)
		get_tree().quit()
		return
	atual = String(fila.pop_front())
	t = 0.0; viu = {"cena": false, "etapas": [], "prop": false, "sumiu": false}
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	var adv := "leo" if atual != "leo" else "ze"
	Game.match_cfg = {"mode": "arcade", "player": atual, "opponent": adv, "arena": "sertao", "difficulty": 1, "autoplay": true}
	Game.progress["trailer_seen"] = true
	main.show_screen("fight")


func _confere(cond: bool, txt: String) -> void:
	if cond: ok += 1
	else:
		falhas += 1; print("FALHA ", atual, ": ", txt)


func _process(dt: float) -> void:
	if atual == "": return
	t += dt
	var f = main.current if main and is_instance_valid(main) else null
	if f == null or not ("phase" in f): return
	if f.phase == "fight" and f.p1 and f.p2:
		f.p2.hp = minf(f.p2.hp, 60.0)   # acaba rápido; p1 vence
		f.p1.hp = maxf(f.p1.hp, 900.0)
	var c = f.get("fatal_cena")
	if c and is_instance_valid(c):
		viu.cena = true
		if not (c.etapa in viu.etapas): viu.etapas.append(c.etapa)
		if c.prop and is_instance_valid(c.prop): viu.prop = true
		if f.p2.model and (not f.p2.model.visible or f.p2.model.scale.y < 0.3): viu.sumiu = true
	if f.phase == "match_end" and f.phase_t > 0.6 or t > 70.0:
		var F := Fatalities.of(atual)
		_confere(viu.cena, "a cena do fatality não começou")
		_confere("carga" in viu.etapas and "golpe" in viu.etapas and "final" in viu.etapas, "etapas %s" % [viu.etapas])
		_confere(not F.has("prop") or viu.prop, "objeto %s não apareceu" % F.get("prop", ""))
		_confere(viu.sumiu or not f.p2.model.visible or f.p2.model.scale.y < 0.3, "adversário não sumiu")
		_confere(is_equal_approx(Engine.time_scale, 1.0), "câmera lenta ficou ligada")
		_confere(f.phase == "match_end", "não chegou ao resultado (fase %s)" % f.phase)
		print("LUTADOR ", atual, " etapas=", viu.etapas, " t=%.1f" % t)
		atual = ""
		_proxima()
