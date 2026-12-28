extends Node
## Fotos dentro da luta de verdade (treino, arena de verdade) para a tarefa "Acertar os corpos de três lutadores".
## CENA=caido (QUEM cai e levanta), CENA=golpe (QUEM faz GOLPE), CENA=parado. Fotos em SAIDA (padrão /tmp/tres).
## Uso: godot --path . --fixed-fps 30 --resolution 1600x900 tools/testes/_tres_ver.tscn  (QUEM=gaston ARENA=beco_neon)
var main: Node
var fight: Node
var t := 0.0
var t0 := -1.0
var fotos := []
var cena := "caido"
var quem := "gaston"
var dir := "/tmp/tres"
var backup := {}

func _ready() -> void:
	cena = OS.get_environment("CENA") if OS.get_environment("CENA") != "" else "caido"
	quem = OS.get_environment("QUEM") if OS.get_environment("QUEM") != "" else "gaston"
	dir = OS.get_environment("SAIDA") if OS.get_environment("SAIDA") != "" else "/tmp/tres"
	DirAccess.make_dir_recursive_absolute(dir)
	backup = Game.progress.duplicate(true)
	Game.progress["trailer_seen"] = true
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	await get_tree().process_frame
	var arena := OS.get_environment("ARENA") if OS.get_environment("ARENA") != "" else "beco_neon"
	Game.match_cfg = {"mode": "training", "player": quem, "opponent": "ze", "arena": arena, "difficulty": 1}
	main.show_screen("fight")
	match cena:
		"caido": fotos = [0.5, 0.9, 1.1, 1.25, 1.4, 1.55]
		"golpe": fotos = [0.2, 0.3, 0.4, 0.5]
		_: fotos = [0.5, 1.0, 1.5, 2.0, 2.5, 3.0]

func _process(dt: float) -> void:
	t += dt
	if fight == null:
		for n in get_tree().root.find_children("*", "", true, false):
			if n.get("phase") != null and n.get("p1") != null and n.get("cam") != null:
				fight = n; break
		return
	if t0 < 0.0:
		if fight.phase != "fight": return
		t0 = t
		if fight.get("touch"): fight.touch.visible = false
		for n in fight.find_children("*", "CanvasLayer", true, false): n.visible = false
		var p: Fighter = fight.p1
		p.pos.x = fight.p2.pos.x - 1.6
		match cena:
			"caido": p.set_state("knockdown"); p.vel = Vector2(-4.0, 6.0)
			"andando": p.vel.x = 0.0
			"golpe": p._start_attack(OS.get_environment("GOLPE") if OS.get_environment("GOLPE") != "" else "lk")
		return
	var dt0 := t - t0
	if not fotos.is_empty() and dt0 >= fotos[0]:
		var tf: float = fotos.pop_front()
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var p: Fighter = fight.p1
		var c: Vector2 = fight.cam.unproject_position(p.global_position + Vector3(0, float(OS.get_environment("CY")) if OS.get_environment("CY") != "" else 0.5, 0))
		var w := 560; var h := 560
		var r := Rect2i(clampi(int(c.x) - w / 2, 0, img.get_width() - w), clampi(int(c.y) - h / 2, 0, img.get_height() - h), w, h)
		img.get_region(r).save_png("%s/%s_%s_%.2f_%s.png" % [dir, quem, cena, tf, p.state])
	if fotos.is_empty():
		Game.progress = backup
		get_tree().quit()
