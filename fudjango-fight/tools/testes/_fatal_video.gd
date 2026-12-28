extends Node
## Vídeo dos fatality (com tela): para cada lutador de CHARS (ids por vírgula), luta CPU x CPU que já
## começa no último round com o adversário quase sem vida; imprime os quadros de começo e fim de cada
## golpe final para cortar o vídeo. Uso: xvfb-run godot --path . --write-movie x.avi --fixed-fps 30
## tools/testes/_fatal_video.tscn  (CHARS=mathias,kelvin ADV=leo). Saída: CORTE <id> <quadro> <quadro>.
var main: Node
var fila: Array = []
var atual := ""
var t := 0.0
var ini := -1


func _ready() -> void:
	fila = Array(OS.get_environment("CHARS").split(","))
	_proxima()


func _proxima() -> void:
	if main and is_instance_valid(main):
		main.queue_free()
		await get_tree().process_frame
	if fila.is_empty():
		get_tree().quit()
		return
	atual = String(fila.pop_front()); t = 0.0; ini = -1
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	var adv := OS.get_environment("ADV")
	if adv == "" or adv == atual: adv = "leo" if atual != "leo" else "ze"
	Game.match_cfg = {"mode": "arcade", "player": atual, "opponent": adv, "arena": OS.get_environment("ARENA") if OS.get_environment("ARENA") != "" else "sertao", "difficulty": 1, "autoplay": true}
	Game.progress["trailer_seen"] = true
	main.show_screen("fight")


func _process(dt: float) -> void:
	if atual == "": return
	t += dt
	var f = main.current if main and is_instance_valid(main) else null
	if f == null or not ("phase" in f): return
	if f.phase == "fight" and f.p1 and f.p2:
		f.wins[0] = 1   # fight.WINS_NEEDED = 2
		f.p2.hp = minf(f.p2.hp, 1.0)
		f.p1.hp = maxf(f.p1.hp, 900.0)
	if f.phase == "fatal_wait" and ini < 0:
		ini = Engine.get_frames_drawn()
	if f.phase == "match_end" and f.phase_t > 1.2 or t > 40.0:
		print("CORTE ", atual, " ", ini, " ", Engine.get_frames_drawn())
		atual = ""
		_proxima()
