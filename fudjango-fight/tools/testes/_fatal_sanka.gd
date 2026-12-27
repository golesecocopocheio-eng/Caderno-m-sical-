extends Node
## Fatality do Sanka (Boas Vibrações): ele senta e canta, o adversário e a plateia dançam, no fim o adversário voa,
## o canto não é cortado e o Sanka volta para a comemoração. LADO=2 põe o Sanka do outro lado. Saída: BAILE_RESULT.
var main: Node
var t := 0.0
var ok := 0
var ruim := 0
var r := {"cena": 0.0, "danca": false, "escondido": false, "canto": false, "fala": false, "plateia": false}
var lado := 1
var visto := false
var fim := false

func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		ruim += 1; print("FALHA: ", txt)

func _ready() -> void:
	lado = 2 if OS.get_environment("LADO") == "2" else 1
	var adv := OS.get_environment("ADV") if OS.get_environment("ADV") != "" else "leo"
	chk(String(Elenco.info("sanka").name) == "SANKA BRUNELLI", "nome Sanka Brunelli")
	chk(not ResourceLoader.exists("res://assets/img/intro_sanka.png"), "desenho fora da apresentação")
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	Game.match_cfg = {"mode": "arcade", "player": "sanka" if lado == 1 else adv, "opponent": adv if lado == 1 else "sanka", "arena": "brasil", "difficulty": 1, "autoplay": true}
	Game.progress["trailer_seen"] = true
	main.show_screen("fight")

func _process(dt: float) -> void:
	t += dt
	var f = main.current
	if fim or f == null or not ("phase" in f) or f.p1 == null or f.p2 == null: return
	var s = f.p1 if lado == 1 else f.p2
	var a = f.p2 if lado == 1 else f.p1
	if f.phase == "fight":
		a.hp = minf(a.hp, 60.0); s.hp = maxf(s.hp, 900.0)
	if not f.baile.is_empty():
		visto = true
		r.cena = maxf(r.cena, f.baile.t)
		if not f.baile.has("fim") and f.baile.t > 0.5:
			r.danca = a.state == "victory" and a.model.mset.v == "dance" and a.model.visible
			r.escondido = not s.model.visible
			r.plateia = f.arena.baile_t > 0.0
			var fala: Array = Sfx.fala_agora("sanka")
			var diz := "" if fala.is_empty() else String(fala[0])
			if f.baile.t < 2.0: r.fala = r.fala or diz == "boas"
			elif f.baile.t > 2.7: r.canto = diz == "vitoria_5"
	if f.phase == "match_end" and f.phase_t > 1.0 or t > 90.0:
		fim = true
		chk(visto and r.cena > 9.0, "a cena toca a frase inteira (%.1f s)" % r.cena)
		chk(r.danca, "o adversário dança"); chk(r.plateia, "a plateia dança")
		chk(r.escondido, "só o desenho cantando aparece"); chk(r.fala, "ele diz Boas vibrações antes"); chk(r.canto, "a gravação do Sanka toca")
		chk(s.model.visible and s.state == "victory" and f.baile.is_empty(), "o Sanka volta para a comemoração")
		chk(String(a.model.mset.v) != "dance", "a pose do adversário volta ao normal")
		print("BAILE_RESULT ok=%d falhas=%d" % [ok, ruim]); get_tree().quit()
