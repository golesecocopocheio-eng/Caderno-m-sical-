extends Node
## Vídeo curto da tela PERSONAGENS (use com --write-movie): troca de lutador pelos retratos e abas.
var main: Node
func espera(s: float) -> void:
	var t := 0.0
	while t < s:
		await get_tree().process_frame
		t += get_process_delta_time()

func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await espera(0.3)
	main.show_screen("characters", {"index": CharDB.ROSTER.find("sanka")})
	await espera(2.6)
	var g = main.current
	for id in ["mathias", "kelvin", "milly"]:
		g._show(CharDB.ROSTER.find(id)); await espera(2.0)
	g._mostra_aba(1); await espera(1.2)
	g._mostra_aba(2); await espera(1.4)
	get_tree().quit()
