extends Node
## Teste do FATALITY e da comemoração: luta computador x computador com vida baixa,
## grava as fases (TERMINE -> FATALITY -> vitória). Uso: P1=ze P2=gorila (variáveis de ambiente).
## Saída: FATAL_RESULT.
var main: Node
var fases := []
var t := 0.0

func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	var a := OS.get_environment("P1"); var b := OS.get_environment("P2")
	Game.match_cfg = {"mode": "arcade", "player": a if a != "" else "ze", "opponent": b if b != "" else "gorila", "arena": "sertao", "difficulty": 1, "autoplay": true}
	Game.progress["trailer_seen"] = true
	main.show_screen("fight")

func _process(dt: float) -> void:
	t += dt
	var f = main.current
	if f == null or not ("phase" in f): return
	if f.phase == "fight" and f.p1 and f.p2:
		f.p2.hp = minf(f.p2.hp, 60.0)   # acaba rápido; p1 vence
		f.p1.hp = maxf(f.p1.hp, 900.0)
	if fases.is_empty() or fases[-1] != f.phase:
		fases.append(f.phase); print("FASE ", f.phase, " t=%.1f" % t)
	if f.phase == "match_end" and f.phase_t > 1.5 or t > 60.0:
		print("FATAL_RESULT ok=", "fatality" in fases and "match_end" in fases, " fases=", fases)
		get_tree().quit()
