extends Node
## Chefão do Arcade: Fudjango x GATO NEGRO (sete vidas, sempre transformado).
## Bate no chefe até acabar as vidas e confere: começa transformado, perde 6 vidas sem cair,
## na sétima cai, a forma não acaba sozinha e a luta termina. Saída: CHEFE_RESULT.
var main: Node
var t := 0.0
var vidas_vistas := []
var forma_ok := true
var visto_transf := false

func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	Game.match_cfg = {"mode": "arcade", "player": "fujango", "opponent": "fujango", "arena": "sertao", "difficulty": 1,
		"autoplay": true, "ladder": ["leo", "milly", "fujango"], "arcade_stage": 2}
	main.show_screen("fight")

func _process(dt: float) -> void:
	t += dt
	var f = main.current
	if f == null or not ("phase" in f) or f.p2 == null: return
	if f.phase == "present" and f.phase_t > 0.5 and f.phase_t < 4.0:
		f.phase_t = 4.1
	if f.phase == "fight":
		var b = f.p2
		if b.transformed: visto_transf = true
		elif f.round_n == 1 and visto_transf and b.vidas > 1: forma_ok = false
		if vidas_vistas.is_empty() or vidas_vistas[-1] != b.vidas:
			vidas_vistas.append(b.vidas)
		b.hp = minf(b.hp, 60.0)   # acelera
	if f.phase == "match_end" and f.phase_t > 0.6:
		print("CHEFE_RESULT nome=%s vidas=%s transformado=%s forma_fixa_ok=%s fim=ok" % [f.p2.data.name, vidas_vistas, visto_transf, forma_ok])
		get_tree().quit()
	elif t > 150.0:
		print("CHEFE_RESULT TRAVOU fase=%s vidas=%s" % [f.phase, vidas_vistas]); get_tree().quit()
