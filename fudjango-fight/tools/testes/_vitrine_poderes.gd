extends Node
## Fotos da transformação de cada lutador (uso em teste): tools/testes/_vitrine_poderes.tscn -- --so=a,b --out=/tmp/x
var out := "/tmp/vitrine"

func _ready() -> void:
	var ids: Array = CharDB.ROSTER
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--so="): ids = Array(a.split("=")[1].split(","))
		if a.begins_with("--out="): out = a.split("=")[1]
	DirAccess.make_dir_recursive_absolute(out)
	for id in ids:
		Game.match_cfg = {"mode": "training", "player": id, "opponent": "gorila" if id != "gorila" else "leo", "arena": "japao", "difficulty": 1}
		var fight: Node = load("res://scripts/fight.gd").new()
		add_child(fight)
		for i in 3: await get_tree().process_frame
		fight.sim_mode = true; fight.p1_ai = null; fight.ai.mode = "idle"
		fight.touch.visible = false
		if fight.train_panel: fight.train_panel.visible = false
		var p1: Fighter = fight.p1
		p1.pos.x = -0.6; fight.p2.pos.x = 2.4
		p1.energy = 100
		p1.inp.transform = true
		await get_tree().process_frame
		p1.inp.clear_presses()
		for i in 25: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/%s_a.png" % [out, id])
		for i in 70: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/%s_b.png" % [out, id])
		fight.queue_free()
		for i in 2: await get_tree().process_frame
	get_tree().quit()
