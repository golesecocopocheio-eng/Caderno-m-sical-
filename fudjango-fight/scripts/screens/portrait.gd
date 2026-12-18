extends Node
## Gera ícone e tela de abertura a partir do próprio modelo 3D (uso no desenvolvimento).

var args := {}


func _ready() -> void:
	var mode := "icon"
	var who := "fujango"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--portrait="):
			mode = a.split("=")[1]
		if a.begins_with("--who="):
			who = a.split("=")[1]
	var root := Node3D.new(); add_child(root)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.95, 0.5, 0.1) if mode == "icon" else Color(0.12, 0.05, 0.01)
	if mode == "head":
		env.background_color = CharDB.get_char(who).color.darkened(0.35)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 0.9, 0.8); env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new(); we.environment = env; root.add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-30, -30, 0); sun.light_energy = 1.1; root.add_child(sun)
	var rim := DirectionalLight3D.new(); rim.rotation_degrees = Vector3(-10, 150, 0); rim.light_energy = 0.8; rim.light_color = Color(1, 0.7, 0.4); root.add_child(rim)
	var f := Fighter.new(); root.add_child(f); f.setup(who)
	f.facing = 1; f.set_state("victory" if mode == "splash" else "intro")
	for i in 60:
		f.step(1.0 / 30.0)
	f.set_process(false)
	f.model.rotation_degrees.y = 18.0
	var cam := Camera3D.new(); root.add_child(cam); cam.current = true
	if mode == "head":
		var sc: float = FighterModel.V2_SCALE.get(who, 1.0)
		cam.fov = 30
		cam.position = Vector3(0.0, 1.9 * sc, 2.2)
		cam.look_at(Vector3(0.0, 1.88 * sc, 0), Vector3.UP)
		f.model.rotation_degrees.y = 12.0
	elif mode == "icon":
		cam.fov = 30
		cam.position = Vector3(0.12, 2.0, 2.55)
		cam.look_at(Vector3(0.05, 1.97, 0), Vector3.UP)
	else:
		cam.fov = 40
		cam.position = Vector3(1.5, 1.25, 4.0)
		cam.look_at(Vector3(1.5, 1.15, 0), Vector3.UP)
		var layer := CanvasLayer.new(); add_child(layer)
		var v := VBoxContainer.new()
		v.anchor_left = 0.42; v.anchor_right = 1.0; v.anchor_top = 0.15; v.anchor_bottom = 0.85
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		layer.add_child(v)
		for spec in [["FUDJANGO", 128, UI.ORANGE, true], ["FIGHT 3D", 90, UI.RED, true], ["O DESAFIO DOS GUERREIROS", 34, UI.CREAM, false]]:
			var l := UI.label(spec[0], spec[1], spec[2], spec[3], 20 if spec[3] else 10)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(l)
