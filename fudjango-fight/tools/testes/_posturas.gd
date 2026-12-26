extends Node3D
## Folha com todos os lutadores numa pose só, sobre fundo liso (FOTOS=pasta, com tela). IDS filtra.
var pasta := OS.get_environment("FOTOS")
class Alvo extends RefCounted: pass
func _ready() -> void:
	var ids: Array = Array(OS.get_environment("IDS").split(",")) if OS.get_environment("IDS") != "" else Elenco.ROSTER
	var por := int(OS.get_environment("POR")) if OS.get_environment("POR") != "" else 7
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.62, 0.7, 0.72)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color.WHITE
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.5; add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.08, 10)
	var larg := 2.5 * 16.0 / 9.0
	for est in OS.get_environment("ESTADOS").split(","):
		for pg in ceili(ids.size() / float(por)):
			var fs := []
			for i in por:
				if pg * por + i >= ids.size(): break
				var f := Fighter.new(); add_child(f); f.setup(ids[pg * por + i]); f.reset_round(0); f.facing = 1
				var frames0 := 40 + (17 if est == "walk2" else 0)
				f.pos = Vector2(-larg * 0.5 + larg * (i + 0.5) / por - (1.6 * frames0 / 60.0 if est.begins_with("walk") else 0.0), 0); fs.append(f)
			var frames := 40 + (17 if est == "walk2" else 0)
			for q in frames:
				for f in fs:
					f.anim_t += 1.0 / 60.0; f.vel = Vector2.ZERO
					var st: String = "walk" if est.begins_with("walk") else ("attack" if est in ["p1", "hp", "k1", "k2"] else ("special" if est == "special" else est))
					if q == 0:
						f.state = st; f.state_t = 0.0
						if st == "attack": f._start_attack(est)
						if st == "special": f._start_special("projectile")
					f.state_t += 1.0 / 60.0
					if st == "walk": f.vel.x = 1.6
					if st == "attack": f.state_t = minf(f.state_t, float(f.cur_atk.startup) + float(f.cur_atk.active) * 0.5)
					if st == "special": f.state_t = minf(f.state_t, 0.3)
					if st == "walk": f.pos.x += f.vel.x / 60.0
					var px: float = f.pos.x
					f.position = Vector3(px, 0, 0); f._animate(1.0 / 60.0)
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/%s_%d.jpg" % [pasta, est, pg], 0.9)
			for f in fs: f.free()
	print("FOTOS_RESULT ok"); get_tree().quit()
