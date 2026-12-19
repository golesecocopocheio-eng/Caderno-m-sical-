extends Node
## Teste de caminhada/corrida de um lutador (CHAR=id): anda para frente, para, volta, corre.
var f: Fighter
var t := 0.0

func _ready():
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.16, 0.1, 0.07)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(20, 6); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.75, 0.6, 0.42); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fl.material_override = fm; add_child(fl)
	f = Fighter.new(); add_child(f); f.setup(OS.get_environment("CHAR") if OS.get_environment("CHAR") != "" else "fujango")
	f.reset_round(-2.0); f.facing = 1; f.set_state("idle")
	var cam := Camera3D.new(); cam.fov = 40; add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.3, 6.5); cam.look_at(Vector3(0, 0.95, 0), Vector3.UP)

func _process(dt):
	t += dt
	f.inp.clear_presses()
	f.inp.x = 1 if t < 2.0 else (0 if t < 2.6 else (-1 if t < 4.0 else 0))
	f.step(dt)
