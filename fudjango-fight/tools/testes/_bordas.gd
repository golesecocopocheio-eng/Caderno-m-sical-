extends Node
## Fotos dos cenários com os lutadores encostados na parede esquerda, no meio e na parede direita.
## Uso: xvfb-run godot --path . --rendering-driver opengl3 --resolution 960x432 tools/testes/_bordas.tscn -- [--arenas=brasil] [--out=/tmp/b]
## A resolução diz a proporção da tela (960x432 = 20:9, celular largo). Além das fotos, mede onde a beirada da tela
## cai na fileira de construções (z = -21) e confere se ainda há desenho ali (países em Arena.MID_ESPELHO vão até 3 larguras).
## Termina com BORDAS_RESULT cenarios=N com_borda=M (M = países em que a câmera vê além do desenho do meio).
var main: Node
var arenas: Array = []
var out := "/tmp/bordas"
var i := -1
var t := 0.0
var etapa := 0
var pior := {}   # arena -> maior |x| visto na fileira do meio
const POS := [["esq", -8.6, -7.4], ["meio", -0.6, 0.6], ["dir", 7.4, 8.6]]

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--arenas="): arenas = a.substr(9).split(",")
		elif a.begins_with("--out="): out = a.substr(6)
		elif a == "--leve": Game.settings["graphics"] = "leve"
	if arenas.is_empty(): arenas = Arena.WORLD.duplicate()
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	Game.progress["trailer_seen"] = true
	await get_tree().process_frame
	_proxima()

func _proxima() -> void:
	i += 1
	if i >= arenas.size():
		var com_borda := 0
		for a in arenas:
			var meia: float = 20.5 * (3.0 if a in Arena.MID_ESPELHO else 1.0)
			var tem_desenho: bool = not (a in ["japao", "eua", "australia", "vietna"])   # esses terminam com vão livre
			var borda: bool = tem_desenho and float(pior.get(a, 0.0)) > meia
			if borda: com_borda += 1
			print("BORDA %s visto=%.1f desenho=%.1f %s" % [a, float(pior.get(a, 0.0)), meia, "BORDA" if borda else "ok"])
		print("BORDAS_RESULT cenarios=%d com_borda=%d" % [arenas.size(), com_borda])
		get_tree().quit(); return
	Game.match_cfg = {"mode": "versus", "player": "leo", "opponent": "milly", "arena": arenas[i], "difficulty": 1, "autoplay": false, "weather": ""}
	main.show_screen("fight"); t = 0.0; etapa = 0

func _process(dt: float) -> void:
	var f = main.current
	if f == null or not ("phase" in f): return
	if f.phase == "present" and f.phase_t < 4.0:
		f.phase_t = 4.1
	if f.phase != "fight": return
	if f.p1: f.p1.hp = maxf(f.p1.hp, 200.0)
	if f.p2: f.p2.hp = maxf(f.p2.hp, 200.0)
	var p: Array = POS[etapa]
	f.p1.pos.x = p[1]; f.p2.pos.x = p[2]
	t += dt
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam and t > 1.0:
		var vs := get_viewport().get_visible_rect().size
		for px in [0.0, vs.x]:
			var o := cam.project_ray_origin(Vector2(px, vs.y * 0.5)); var d := cam.project_ray_normal(Vector2(px, vs.y * 0.5))
			if absf(d.z) > 0.001:
				var x := absf(o.x + d.x * (-21.0 - o.z) / d.z)
				pior[arenas[i]] = maxf(float(pior.get(arenas[i], 0.0)), x)
	if t > 2.2:
		get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [out, arenas[i], p[0]])
		etapa += 1; t = 0.0
		if etapa >= POS.size():
			_proxima()
