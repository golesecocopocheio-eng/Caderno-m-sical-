extends Node
## Vídeo de amostra da Chuva de Cocos (só para gravar; não muda nada no jogo):
##   godot --path . --write-movie cocos.avi --fixed-fps 30 tools/testes/_cocos_video.tscn -- --quem=leo --seg=52
var main: Node
var seg := 52.0
var t := 0.0
var backup := {}


func _ready() -> void:
	var quem := "leo"
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--quem="): quem = String(a).split("=")[1]
		if String(a).begins_with("--seg="): seg = float(String(a).split("=")[1])
	backup = Game.progress.duplicate(true)
	Game.progress["trailer_seen"] = true
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	Game.match_cfg = {"mode": "bonus", "player": quem, "opponent": quem, "arena": StoryDB.COCOS_ARENA, "difficulty": 1, "autoplay": true, "bonus_tipo": "cocos", "seed": 3}
	main.show_screen("fight")


func _process(dt: float) -> void:
	t += dt
	if t > seg:
		Game.progress = backup
		get_tree().quit()
