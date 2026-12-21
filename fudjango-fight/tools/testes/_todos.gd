extends Node
## Todos os lutadores lado a lado num estado (ESTADO=idle|block|walk|p1), 9 por quadro, 30 quadros cada.
var ids: Array = []
var fs := []
var pg := -1
var frame := 0
var lbl: Label
var est := "idle"
var por := 9

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.3, 0.45, 0.35)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.4 if OS.get_environment("SOLO") != "" else (5.2 if OS.get_environment("IDS").split(",").size() > 3 else 2.6); add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.0 if OS.get_environment("SOLO") != "" else (1.6 if OS.get_environment("IDS").split(",").size() > 3 else 1.05), 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 22, UI.ORANGE, true, 6); lbl.position = Vector2(10, 4); layer.add_child(lbl)
	if OS.get_environment("ESTADO") != "": est = OS.get_environment("ESTADO")
	for r in Elenco.ROSTER: ids.append(r.id if r is Dictionary else r)
	if OS.get_environment("IDS") != "": ids = Array(OS.get_environment("IDS").split(","))
	if OS.get_environment("SOLO") != "": por = 1
	_next()

func _next():
	pg += 1
	if pg * por >= ids.size():
		get_tree().quit(); return
	for f in fs: f.queue_free()
	fs.clear()
	var sub := ids.slice(pg * por, pg * por + por)
	lbl.text = est + ": " + ", ".join(sub)
	for i in sub.size():
		var f := Fighter.new(); add_child(f); f.setup(sub[i]); f.reset_round(0); f.facing = 1
		f.pos = Vector2(0, 0) if por == 1 else (Vector2(-7.2 + i * 1.8, 0) if ids.size() > 3 else Vector2(-2.6 + i * 2.6, 0))
		if OS.get_environment("TRANSF") != "" and f.kit.has("tr"):
			f.transformed = true; f.model.set_power_mode(true, f.kit.tr)
		fs.append(f)

func _process(dt):
	for f in fs:
		f.vel = Vector2.ZERO
		match est:
			"p1":
				f.state = "attack"; f.cur_name = "p1"; f.cur_atk = f.ATK["p1"]; f.state_t = f.cur_atk.startup + f.cur_atk.active * 0.6
			_:
				f.state = est; f.state_t = 0.3
		f.anim_t += dt
		f._update_transform(); f._animate(dt)
	frame += 1
	if frame % 30 == 0:
		_next()
