extends Node
## Vídeo do parado firme (27/12/2026). Grave com --write-movie.
## MODO=parado: CHARS (até 5) lado a lado parados por SEG segundos (padrão 4).
## MODO=golpes: o primeiro de CHARS faz soco, soco forte, chute, chute alto e rasteira, um depois do outro.
## Nada muda no jogo.
const GOLPES := ["p1", "hp", "k1", "k2", "lk"]
var fs := []
var modo := "parado"
var t := 0.0
var seg := 4.0
var gi := 0
var lbl: Label

func _ready():
	modo = OS.get_environment("MODO") if OS.get_environment("MODO") != "" else "parado"
	seg = float(OS.get_environment("SEG")) if OS.get_environment("SEG") != "" else 4.0
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var line := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(40, 0.012, 0.01); line.mesh = bm
	var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.2, 0.9, 1.0); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.material_override = lm; line.position = Vector3(0, 0.0, 0.6); add_child(line)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 4.4; add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.9, 10)
	if OS.get_environment("CAM") != "":   # CAM=tamanho,x,y
		var c := OS.get_environment("CAM").split(",")
		cam.size = float(c[0]); cam.position = Vector3(float(c[1]), float(c[2]), 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label(OS.get_environment("TITULO"), 30, UI.ORANGE, true, 8); lbl.position = Vector2(16, 8); layer.add_child(lbl)
	var only := OS.get_environment("CHARS")
	var ids: Array = Array(only.split(",")) if only != "" else ["leo", "kelvin", "sanka", "fujango", "milly"]
	if modo == "golpes": ids = [ids[0]]
	var o := Fighter.new(); add_child(o); o.setup("ze"); o.reset_round(30.0); o.visible = false
	for i in ids.size():
		var f := Fighter.new(); add_child(f); f.setup(ids[i]); f.reset_round(0); f.facing = 1
		f.pos = Vector2((-3.0 + i * 1.5) if ids.size() > 1 else 0.0, 0); f.state = "idle"; f.opponent = o
		fs.append(f)
	if modo == "golpes": _golpe()

func _golpe():
	var f: Fighter = fs[0]
	f.reset_round(0); f.pos = Vector2(0, 0); f.facing = 1
	f._start_attack(GOLPES[gi % GOLPES.size()]); gi += 1

func _process(dt):
	t += dt
	for f in fs:
		if modo == "golpes":
			f.state_t += dt; f.anim_t += dt
			if f.state == "attack": f._attack_update(dt)
			f._update_transform(); f._animate(dt); f.pos = Vector2(0, 0)
			if f.state != "attack" and f.state_t > 0.35:
				if gi >= GOLPES.size(): get_tree().quit(); return
				_golpe()
			continue
		f.state_t += dt; f.anim_t += dt
		f._update_transform(); f._animate(dt)
	if modo == "parado" and t >= seg: get_tree().quit()
