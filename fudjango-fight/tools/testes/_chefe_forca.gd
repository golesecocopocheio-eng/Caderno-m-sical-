extends Node
## Força do chefão FUDJANGO: uma luta computador x computador contra o chefão final do Arcade.
## Uso (uma luta por vez): JOGADOR=leo DIF=1 godot --headless --path . --fixed-fps 60 tools/testes/_chefe_forca.tscn
## Saída: a linha SIM_RESULT da luta (wins=[jogador, chefão]).
func _ready() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	Game.progress["trailer_seen"] = true
	var j := OS.get_environment("JOGADOR") if OS.get_environment("JOGADOR") != "" else "leo"
	Game.match_cfg = {"mode": "arcade", "player": j, "opponent": "fujango", "arena": "cume_tempestade",
		"difficulty": int(OS.get_environment("DIF")) if OS.get_environment("DIF") != "" else 1, "sim": true,
		"ladder": ["ze", "milly", "fujango"], "arcade_stage": 2, "world": 0}
	add_child(main)
	await get_tree().process_frame
	main.show_screen("fight")
