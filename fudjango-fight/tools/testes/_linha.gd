extends Node
## Todos os lutadores lado a lado, parados e andando (uso em teste): -- --out=/tmp/x.png
var fs: Array = []
var t := 0.0
var out := "/tmp/linha.png"

func _ready():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.split("=")[1]
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.2, 0.17, 0.15)
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var ids: Array = CharDB.ROSTER
	for i in ids.size():
		var f := Fighter.new(); add_child(f); f.setup(ids[i])
		f.reset_round(0); f.set_state("idle")
		f.pos = Vector2((i % 10) * 1.25 - 5.6, 0)
		f.facing = 1
		fs.append([f, i / 10])
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 7.2; add_child(cam); cam.current = true
	cam.position = Vector3(0, 0.95, 10)

func _process(dt):
	t += dt
	for e in fs:
		var f: Fighter = e[0]
		f.anim_t += dt; f.state_t += dt
		f._update_transform()
		f.position.y += -e[1] * 2.35 + 2.35
		f._animate(dt)
	if t > 1.2 and t - dt <= 1.2:
		get_viewport().get_texture().get_image().save_png(out)
		get_tree().quit()
