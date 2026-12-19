extends Node
## Folha de validação: mostra cada animação no momento-chave (uso em teste).
var f: Fighter
var cam: Camera3D
var lbl: Label
var items := [
	["Idle", "idle", "", 0.0], ["Caminhada", "walk", "", 0.0], ["Corrida", "run", "", 0.0], ["Salto", "jump", "", 0.0],
	["Agachamento", "crouch", "", 0.0], ["Esquiva", "dodge", "", 0.15], ["Defesa", "block", "", 0.0], ["Soco rápido", "attack", "p1", 1.4],
	["Soco forte", "attack", "hp", 1.3], ["Chute alto", "attack", "k2", 1.4], ["Chute baixo", "attack", "lk", 1.4], ["Combo (direto)", "attack", "p2", 1.4],
	["Especial: Patada", "special", "projectile", 1.3], ["Especial: Rabo", "special", "sweep", 1.4], ["Receber impacto", "hitstun", "", 0.2],
	["Cair", "knockdown", "", 0.6], ["Levantar", "getup", "", 0.15], ["Vitória", "victory", "", 0.0], ["Derrota", "defeat", "", 0.0]]
var idx := 0
var frame := 0

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(1, 0.95, 0.9); env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-35, 25, 0); sun.light_energy = 1.2; sun.shadow_enabled = true; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(10, 10); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.45, 0.35, 0.25); fl.material_override = fm; add_child(fl)
	f = Fighter.new(); add_child(f); f.setup(OS.get_environment("CHAR") if OS.get_environment("CHAR") != "" else "fujango")
	f.reset_round(0); f.facing = 1
	cam = Camera3D.new(); cam.fov = 40; add_child(cam); cam.current = true
	cam.position = Vector3(0.45, 1.15, 3.9); cam.look_at(Vector3(0.45, 0.95, 0), Vector3.UP)
	var layer := CanvasLayer.new(); add_child(layer)
	lbl = UI.label("", 64, UI.ORANGE, true, 14); lbl.position = Vector2(30, 20); layer.add_child(lbl)

func _process(dt):
	var it: Array = items[idx]
	lbl.text = it[0]
	var st: String = it[1]
	f.running = st == "run"
	f.state = "walk" if st == "run" else st
	f.pos = Vector2(0, 0.0); f.vel = Vector2(0, -3.0 if st == "jump" else 0.0)
	if st == "jump": f.pos.y = 0.6
	match st:
		"attack":
			f.cur_name = it[2]; f.cur_atk = f.ATK[it[2]]
			f.state_t = f.cur_atk.startup + f.cur_atk.active * (float(it[3]) - 1.0)
		"special":
			f.cur_atk = f.SPC[it[2]].duplicate(); f.cur_atk["kind"] = it[2]; f.cur_name = it[2]
			f.state_t = f.cur_atk.startup + f.cur_atk.active * (float(it[3]) - 1.0)
			f.model.show_fx("bolt", it[2] == "sweep")
		"hitstun": f.stun_t = 0.4; f.state_t = 0.08
		"knockdown": f.state_t = float(it[3]); f.pos.y = 0.0
		"getup", "dodge": f.state_t = float(it[3])
		_: f.state_t = 0.5
	if st != "special": f.model.show_fx("bolt", false)
	f.anim_t += dt
	f._update_transform()
	f.model.rotation_degrees.y = 70.0
	f._animate(dt)
	frame += 1
	if frame % 24 == 0:
		idx = (idx + 1) % items.size()
