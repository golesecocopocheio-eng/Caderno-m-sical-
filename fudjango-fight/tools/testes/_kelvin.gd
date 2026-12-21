extends Node
## Folha técnica de um lutador (padrão: Kelvin): cada linha é um movimento em 6 momentos
## (preparação -> impacto -> retorno). Uma linha por quadro do --write-movie (troca a cada 30 quadros).
## Uso: CHAR=kelvin --write-movie /tmp/k/f.png --fixed-fps 30
const P6 := [0.35, 0.8, 1.15, 1.6, 2.3, 2.9]
# [rótulo, estado, golpe/tipo, lista de momentos]
const LINHAS := [
	["parado / andando", "mix", "", [0.0, 0.4, 0.8, 1.2, 1.6, 2.0]],
	["soco direto (p1)", "attack", "p1", P6],
	["cruzado (hp)", "attack", "hp", P6],
	["chute (k1)", "attack", "k1", P6],
	["chute alto (k2)", "attack", "k2", P6],
	["rasteira (lk)", "attack", "lk", P6],
	["joelhada (kn)", "attack", "kn", P6],
	["defesa / esquiva", "mixdef", "", [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]],
	["pulo", "jump", "", [1.0, 0.7, 0.2, 0.0, -0.3, -0.8]],
	["queda / recuperação", "fall", "", [0.05, 0.3, 0.6, 0.2, 0.5, 0.85]],
	["braço erguido", "arms", "", [0.0, 0.25, 0.5, 0.75, 1.0, 1.0]],
]
var fs := []
var li := -1
var frame := 0
var lbl: Label
var cid := "kelvin"

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 10); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.75, 0.6, 0.42); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fl.material_override = fm; add_child(fl)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 3.6; add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.15, 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 34, UI.ORANGE, true, 8); lbl.position = Vector2(16, 6); layer.add_child(lbl)
	if OS.get_environment("CHAR") != "": cid = OS.get_environment("CHAR")
	_next()

func _next():
	li += 1
	if li >= LINHAS.size():
		get_tree().quit(); return
	for f in fs: f.queue_free()
	fs.clear()
	lbl.text = "%s — %s" % [cid, LINHAS[li][0]]
	for i in 6:
		var f := Fighter.new(); add_child(f); f.setup(cid); f.reset_round(0); f.facing = 1
		f.pos = Vector2(-4.6 + i * 1.84, 0)
		fs.append(f)

func _process(dt):
	var L: Array = LINHAS[li]
	for i in fs.size():
		var f: Fighter = fs[i]
		var m: float = L[3][i]
		f.vel = Vector2.ZERO
		match String(L[1]):
			"mix":
				f.state = "idle" if i < 2 else "walk"; f.state_t = 0.5; f.anim_t = m + frame * dt
				if i >= 2: f.vel.x = 2.0
			"attack":
				f.state = "attack"; f.cur_name = L[2]; f.cur_atk = f.ATK[L[2]]
				var a: Dictionary = f.cur_atk
				var ph := m
				f.state_t = (ph * a.startup) if ph < 1.0 else (a.startup + (ph - 1.0) * a.active if ph < 2.0 else a.startup + a.active + (ph - 2.0) * a.recovery)
			"mixdef":
				f.state = ["block", "block", "blockstun", "dodge", "dodge", "crouch"][i]; f.state_t = 0.15 * (i % 2 + 1)
			"jump":
				f.state = "jump"; f.vel.y = m * Fighter.JUMP_V
			"fall":
				f.state = "knockdown" if i < 3 else "getup"
				f.state_t = m if i < 3 else m * Fighter.GETUP_T
			"arms":
				f.state = "transform"; f.state_t = 0.36 + m * 0.44
		f._update_transform()
		f._animate(dt)
		f.pos.y = 0.0 if String(L[1]) not in ["jump"] else 0.6
	frame += 1
	if frame % 30 == 0:
		_next()
