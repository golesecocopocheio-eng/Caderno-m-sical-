extends Node
## Folha de imagens dos bonecos (revisão técnica, 5.9.16). Grave com --write-movie.
## MODO=parado: 5 lutadores por vez parados (troca a cada 45 quadros).
## MODO=queda: CHARS lutadores lado a lado sendo derrubados (física do jogo) e levantando.
## MODO=poses: o primeiro de CHARS em 4 poses (parado, andando, soco forte, chute alto).
const POSES := [["idle", ""], ["walk", ""], ["attack", "hp"], ["attack", "k2"]]
var fs := []
var ids: Array = []
var ci := 0
var frame := 0
var modo := "parado"
var lbl: Label
const POR_TELA := 4

func _ready():
	modo = OS.get_environment("MODO") if OS.get_environment("MODO") != "" else "parado"
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 10); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.62, 0.48, 0.33); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fl.material_override = fm; add_child(fl)
	# linha do chão
	var line := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(60, 0.012, 0.01); line.mesh = bm
	var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.2, 0.9, 1.0); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.material_override = lm; line.position = Vector3(0, 0.0, 0.4); add_child(line)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 5.2; add_child(cam); cam.current = true
	cam.position = Vector3(0, 2.15, 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 30, UI.ORANGE, true, 8); lbl.position = Vector2(20, 10); layer.add_child(lbl)
	var only := OS.get_environment("CHARS")
	ids = Array(only.split(",")) if only != "" else Elenco.ROSTER.duplicate()
	_lote()

func _lote():
	for f in fs: f.queue_free()
	fs.clear()
	if ci >= ids.size():
		get_tree().quit(); return
	var grupo := ids.slice(ci, ci + POR_TELA)
	ci += POR_TELA
	if modo == "poses":
		grupo = [ids[0], ids[0], ids[0], ids[0]]; ci = ids.size()
	lbl.text = "   ".join(grupo)
	for i in grupo.size():
		var f := Fighter.new(); add_child(f); f.setup(grupo[i]); f.reset_round(0); f.facing = 1
		f.pos = Vector2(-3.45 + i * 2.3, 0)
		f.state = "idle"
		fs.append(f)
	frame = 0

func _process(dt):
	for i in fs.size():
		var f: Fighter = fs[i]
		if modo == "poses":
			var it: Array = POSES[i]
			f.state = it[0]; f.vel = Vector2(2.0, 0) if it[0] == "walk" else Vector2.ZERO
			if it[0] == "attack":
				f.cur_name = it[1]; f.cur_atk = f.ATK[it[1]]
				f.state_t = f.cur_atk.startup + f.cur_atk.active * 0.4
			else:
				f.state_t += dt
			f.anim_t += dt; f._update_transform(); f._animate(dt); f.pos.y = 0.0
			continue
		if modo == "queda":
			if frame == 20:
				f.set_state("knockdown"); f.vel = Vector2(-1.2, 7.0)
			if frame >= 20:
				f.step(dt)
				continue
		f.state_t += dt; f.anim_t += dt
		f._update_transform(); f._animate(dt)
	frame += 1
	if frame >= (110 if modo == "queda" else 45):
		_lote()
