extends Node
## Capturas dos cenários com uma luta computador x computador de verdade (com tela).
## Uso: xvfb-run godot --path . --rendering-driver opengl3 tools/testes/_cenarios.tscn -- --arenas=brasil,japao --out=/tmp/cen [--frames=90] [--leve]
## Salva <out>/<arena>.png (foto da luta) e, com --frames, <out>/<arena>_NNN.png para virar vídeo.
## Termina com CEN_RESULT.
var main: Node
var arenas: Array = []
var out := "/tmp/cen"
var frames := 0
var i := -1
var t := 0.0
var shot := 0
var ok := 0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--arenas="): arenas = a.substr(9).split(",")
		elif a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--frames="): frames = int(a.substr(9))
		elif a == "--leve": Game.settings["graphics"] = "leve"
	if arenas.is_empty(): arenas = ["brasil", "japao", "cuba", "egito"]
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	_proxima()

func _proxima() -> void:
	i += 1
	if i >= arenas.size():
		print("CEN_RESULT cenarios=%d ok=%d" % [arenas.size(), ok])
		get_tree().quit(); return
	Game.match_cfg = {"mode": "arcade", "player": Elenco.PADRAO, "opponent": "milly", "arena": arenas[i], "difficulty": 1, "autoplay": true, "weather": ""}
	main.show_screen("fight"); t = 0.0; shot = 0

func _process(dt: float) -> void:
	var f = main.current
	if f == null or not ("phase" in f): return
	if f.phase == "present" and f.phase_t < 4.0:
		f.phase_t = 4.1
	if f.phase != "fight": return
	if f.p1: f.p1.hp = maxf(f.p1.hp, 200.0)
	if f.p2: f.p2.hp = maxf(f.p2.hp, 200.0)
	t += dt
	if t > 2.5 and shot == 0:
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, arenas[i]])
		shot = 1
		if frames > 0: return
	if shot >= 1 and frames > 0 and shot <= frames:
		get_viewport().get_texture().get_image().save_png("%s/%s_%03d.png" % [out, arenas[i], shot])
		shot += 1
		return
	if shot >= 1 and (frames == 0 or shot > frames):
		ok += 1
		_proxima()
