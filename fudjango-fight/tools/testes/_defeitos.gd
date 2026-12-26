extends Node
## Folha para achar defeitos no corpo: cada lutador em 16 poses, 4 por imagem
## (parado/andando/agachado/defesa; soco forte/chute alto/chute baixo/apanhando;
## pulo/caído/levantando/vitória; transformado: parado/soco/chute/caído).
## Uso (com tela): godot --path . --fixed-fps 10 tools/testes/_defeitos.tscn; salva PNG em SAIDA (padrão /tmp/defeitos).
## CHARS=id1,id2 para escolher lutadores. Nada muda no jogo.
const QUADROS := 6
const FOLHAS := [
	[["parado", "idle", "", 0.0], ["andando", "walk", "", 0.0], ["agachado", "crouch", "", 0.0], ["defesa", "block", "", 0.0]],
	[["soco forte", "attack", "hp", 1.3], ["chute alto", "attack", "k2", 1.4], ["chute baixo", "attack", "lk", 1.4], ["apanhando", "hitstun", "", 0.15]],
	[["pulo", "jump", "", 0.3], ["caido", "knockdown", "", 1.2], ["levantando", "getup", "", 0.3], ["vitoria", "victory", "", 1.2]],
	[["forma: parado", "idle", "", 0.0, true], ["forma: soco", "attack", "hp", 1.3, true], ["forma: chute", "attack", "k2", 1.4, true], ["forma: caido", "knockdown", "", 1.2, true]],
]
var fs := []
var ids: Array = []
var ci := 0
var fi := -1
var frame := 0
var lbl: Label

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 10); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.75, 0.6, 0.42); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fl.material_override = fm; add_child(fl)
	var line := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(40, 0.012, 0.01); line.mesh = bm
	var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.2, 0.9, 1.0); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.material_override = lm; line.position = Vector3(0, 0.0, 0.6); add_child(line)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 4.4; add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.9, 10)
	if OS.get_environment("CAM") != "":   # perto: CAM=tamanho,x,y
		var c := OS.get_environment("CAM").split(",")
		cam.size = float(c[0]); cam.position = Vector3(float(c[1]), float(c[2]), 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 30, UI.ORANGE, true, 8); lbl.position = Vector2(16, 8); layer.add_child(lbl)
	var only := OS.get_environment("CHARS")
	ids = Array(only.split(",")) if only != "" else Elenco.ROSTER.duplicate()
	_next()

func _next():
	fi += 1
	if fi >= FOLHAS.size():
		fi = 0; ci += 1
	if ci >= ids.size():
		get_tree().quit(); return
	for f in fs: f.queue_free()
	fs.clear()
	var nomes := []
	for i in 4:
		var it: Array = FOLHAS[fi][i]
		var f := Fighter.new(); add_child(f); f.setup(ids[ci]); f.reset_round(0); f.facing = 1
		if it.size() > 4 and it[4] and f.kit.has("tr"):
			f.forma_de_chefe()
		f.pos = Vector2(-3.0 + i * 2.0, 0)
		fs.append(f); nomes.append(it[0])
	lbl.text = "%s   |   %s" % [ids[ci], "   ".join(nomes)]

func _process(dt):
	for i in fs.size():
		var f: Fighter = fs[i]; var it: Array = FOLHAS[fi][i]
		f.state = it[1]; f.vel = Vector2.ZERO
		f.pos.y = 0.0
		if it[1] == "walk": f.vel.x = 2.0
		if it[1] == "jump": f.pos.y = 0.9
		match it[1]:
			"attack":
				f.cur_name = it[2]; f.cur_atk = f.ATK[it[2]]
				f.state_t = f.cur_atk.startup + f.cur_atk.active * (float(it[3]) - 1.0)
			"idle", "walk", "crouch", "block":
				f.state_t = 0.5
			_: f.state_t = float(it[3])
		f.anim_t += dt
		f._update_transform()
		f._animate(dt)
		if OS.get_environment("OCULTAR") != "":   # esconde peças (nomes separados por vírgula)
			for nm in OS.get_environment("OCULTAR").split(","):
				if f.model.layer_nodes.has(nm): f.model.layer_nodes[nm].visible = false
		if OS.get_environment("TINGIR") != "":   # cada peça de uma cor (para ver qual peça é qual)
			var cores := [Color(1, 0.3, 0.3), Color(0.3, 1, 0.3), Color(0.4, 0.5, 1), Color(1, 1, 0.3), Color(1, 0.3, 1), Color(0.3, 1, 1), Color(1, 0.6, 0.2), Color(0.7, 0.7, 0.7), Color(0.5, 0.2, 1)]
			for k in f.model.layer_mats.size():
				(f.model.layer_mats[k] as ShaderMaterial).set_shader_parameter("tint", cores[k % cores.size()])
	frame += 1
	if frame % QUADROS == 0:
		await RenderingServer.frame_post_draw
		var dir := OS.get_environment("SAIDA") if OS.get_environment("SAIDA") != "" else "/tmp/defeitos"
		DirAccess.make_dir_recursive_absolute(dir)
		get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dir, ids[ci], fi])
		_next()
