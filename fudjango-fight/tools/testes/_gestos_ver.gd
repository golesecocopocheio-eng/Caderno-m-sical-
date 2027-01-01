extends Node
## Vídeo para comparar gestos (grave com --write-movie). CHARS=id; sequência fixa de ações.
var f: Fighter
var o: Fighter
var lbl: Label
var t := 0.0
var passo := -1
var pt := 0.0
const SEQ := [["parado", 7.6], ["andando", 2.4], ["soco", 0.0], ["soco forte", 0.0], ["chute", 0.0], ["chute alto", 0.0], ["rasteira", 0.0], ["apanhando", 0.7], ["pulo", 1.0], ["parado", 1.0]]
const ATK := {"soco": "p1", "soco forte": "hp", "chute": "k1", "chute alto": "k2", "rasteira": "lk"}
func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var line := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(40, 0.012, 0.01); line.mesh = bm
	var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.2, 0.9, 1.0); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.material_override = lm; line.position = Vector3(0, 0.0, 0.6); add_child(line)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 3.4; add_child(cam); cam.current = true
	cam.position = Vector3(0.3, 1.45, 10)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 34, UI.ORANGE, true, 8); lbl.position = Vector2(16, 8); layer.add_child(lbl)
	o = Fighter.new(); add_child(o); o.setup("ze"); o.reset_round(30.0); o.visible = false; o.pos = Vector2(4, 0)
	f = Fighter.new(); add_child(f); f.setup(OS.get_environment("CHARS")); f.reset_round(0); f.facing = 1
	f.pos = Vector2(-0.4, 0); f.state = "idle"; f.opponent = o
	_prox()

func _prox():
	passo += 1; pt = 0.0
	if passo >= SEQ.size():
		get_tree().quit(); return
	var nm: String = SEQ[passo][0]
	lbl.text = "%s   %s%s" % [OS.get_environment("TITULO"), nm, "" if nm in ["parado", "andando"] else " (lento)"]
	f.state_t = 0.0; f.vel = Vector2.ZERO
	match nm:
		"parado": f.state = "idle"
		"andando": f.state = "walk"
		"apanhando":
			f.state = "hitstun"; f.stun_t = 0.6; f.last_hit_kind = "heavy"; f.last_hit_y = 1.0
		"pulo": f.state = "jump"
		_:
			f.state = "attack"; f._start_attack(ATK[nm])

func _process(dt0):
	var nm: String = SEQ[passo][0]
	var dt: float = dt0 * (0.35 if not nm in ["parado", "andando"] else 1.0)   # golpes em câmera lenta
	pt += dt; t += dt
	f.state_t += dt; f.anim_t += dt
	match nm:
		"andando":
			f.vel.x = 2.0 if pt < 1.2 else -2.0
			f.pos.x += f.vel.x * dt
		"pulo":
			f.vel.y = 3.6 - 7.2 * pt
			f.pos.y = maxf(3.6 * pt - 3.6 * pt * pt, 0.0)
		_:
			f.vel = Vector2.ZERO
	if f.state == "attack" and f.cur_atk.is_empty() == false:
		var tot: float = float(f.cur_atk.startup) + float(f.cur_atk.active) + float(f.cur_atk.recovery)
		f._update_transform(); f._animate(dt)
		if f.state_t >= tot + 0.25: _prox()
		return
	f._update_transform(); f._animate(dt)
	if pt >= float(SEQ[passo][1]): 
		f.pos.y = 0.0
		_prox()
