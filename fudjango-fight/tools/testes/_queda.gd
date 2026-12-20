extends Node
## Teste da queda: o lutador é derrubado, bate no chão, quica e levanta (uso em teste).
var f: Fighter
var t := 0.0

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(14, 3); fl.mesh = pm; fl.position.z = -1.5
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.75, 0.6, 0.42); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fl.material_override = fm; add_child(fl)
	var line := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(14, 0.01, 0.01); line.mesh = bm
	var lm := StandardMaterial3D.new(); lm.albedo_color = Color(0.2, 0.9, 1.0); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.material_override = lm; line.position = Vector3(0, 0.0, 0.32); add_child(line)
	# "parede" de chão na frente: o que afundar abaixo de y=0 some atrás dela
	var gw := MeshInstance3D.new(); var gb := BoxMesh.new(); gb.size = Vector3(14, 2, 0.02); gw.mesh = gb
	var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.55, 0.42, 0.3); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gw.material_override = gm; gw.position = Vector3(0, -1.0, 0.3); add_child(gw)
	f = Fighter.new(); add_child(f); f.setup(OS.get_environment("CHAR") if OS.get_environment("CHAR") != "" else "fujango")
	f.reset_round(0); f.facing = 1
	var cam := Camera3D.new(); cam.fov = 40; add_child(cam); cam.current = true
	cam.position = Vector3(-0.8, 0.5, 6.0); cam.look_at(Vector3(-0.8, 0.5, 0), Vector3.UP)
	_start()

func _start():
	t = 0.0
	f.pos = Vector2(1.6, 0.0); f.vel = Vector2(-5.0, 6.0)
	f.state = "knockdown"; f.state_t = 0.0

func _process(dt):
	t += dt
	if f.state == "knockdown":
		f.vel.y -= 22.0 * dt
		f.pos += f.vel * dt
		if f.pos.y <= 0.0:
			f.pos.y = 0.0; f.vel.y = 0.0
			if f.state_t > 0.25: f.vel.x = move_toward(f.vel.x, 0, 20 * dt)
		if f.state_t > 1.0:
			f.state = "getup"; f.state_t = 0.0
	elif f.state == "getup" and f.state_t > Fighter.GETUP_T:
		f.state = "idle"; f.state_t = 0.0
	elif f.state == "idle" and f.state_t > 0.6:
		_start()
	f.state_t += dt
	f.anim_t += dt
	f._update_transform()
	f._animate(dt)
	if OS.get_environment("DBG") != "": print("%s t=%.2f y=%.2f rot=%.1f bodyy=%.3f" % [f.state, f.state_t, f.pos.y, f.model.spv.rot, f.model.body.position.y])
