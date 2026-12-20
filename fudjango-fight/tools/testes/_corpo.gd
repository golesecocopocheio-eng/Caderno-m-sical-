extends Node
## Folha de conferência do corpo: cada lutador em 7 poses lado a lado (parado, andando,
## soco forte, chute alto, chute baixo, defesa, levantando). Uma imagem por lutador.
## Uso: --write-movie com --fixed-fps; troca de lutador a cada 10 quadros.
const POSES := [["parado", "idle", "", 0.0], ["andando", "walk", "", 0.0], ["soco forte", "attack", "hp", 1.3],
	["chute alto", "attack", "k2", 1.4], ["chute baixo", "attack", "lk", 1.4], ["combo", "attack", "p2", 1.4], ["defesa", "block", "", 0.0]]
var fs := []
var ids: Array = []
var ci := -1
var frame := 0
var lbl: Label

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 10); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.75, 0.6, 0.42); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fl.material_override = fm; add_child(fl)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.9; add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.1, 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 40, UI.ORANGE, true, 10); lbl.position = Vector2(20, 10); layer.add_child(lbl)
	var only := OS.get_environment("CHARS")
	ids = only.split(",") if only != "" else Elenco.ROSTER.duplicate()
	_next()

func _next():
	ci += 1
	if ci >= ids.size():
		get_tree().quit(); return
	for f in fs: f.queue_free()
	fs.clear()
	lbl.text = ids[ci]
	for i in POSES.size():
		var f := Fighter.new(); add_child(f); f.setup(ids[ci]); f.reset_round(0); f.facing = 1
		f.pos = Vector2(-6.0 + i * 2.0, 0)
		fs.append(f)

func _process(dt):
	for i in fs.size():
		var f: Fighter = fs[i]; var it: Array = POSES[i]
		f.state = it[1]; f.vel = Vector2.ZERO
		if it[1] == "walk": f.vel.x = 2.0
		match it[1]:
			"attack":
				f.cur_name = it[2]; f.cur_atk = f.ATK[it[2]]
				f.state_t = f.cur_atk.startup + f.cur_atk.active * (float(it[3]) - 1.0)
			_: f.state_t = 0.5
		f.anim_t += dt
		f._update_transform()
		f._animate(dt)
		f.pos.y = 0.0
	frame += 1
	if frame % 10 == 0:
		_next()
