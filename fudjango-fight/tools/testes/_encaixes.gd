extends Node
## Encaixes (5.10.68): a peça com a junta completa entra quando o membro gira e sai quando ele volta.
## Confere em cada lutador: parado, andando e depois de cada golpe aparece o desenho original das pernas; no chute
## entra o encaixe; nenhum braço dobra no cotovelo (5.10.69); nunca aparecem as duas versões (nem nenhuma) da mesma peça; e todo lutador tem o mapa da luz.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_encaixes.tscn  ->  ENCAIXES_RESULT ok=N falhas=M
## Com tela e FOTOS="id:golpe,id:golpe" salva uma foto de cada em SAIDA (golpe = k2, hp, cp, lk, idle, jump, victory...).
var ok := 0
var falhas := 0
var tortos := 0

func check(c: bool, nome: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA ", nome)

func par_certo(f) -> bool:
	for nm in f.model.encaixes:
		if f.model.encaixes[nm].visible == f.model.layer_nodes[nm].visible: return false
	return true

func passo(f, st: String, n: int, congela := false) -> bool:
	var certo := true
	for q in n:
		f.state = st; f.state_t += 1.0 / 60.0; f.anim_t += 1.0 / 60.0; f.vel = Vector2.ZERO; f.pos.y = 0.0
		if congela: f.state_t = minf(f.state_t, float(f.cur_atk.startup) + float(f.cur_atk.active) * 0.5)
		f._animate(1.0 / 60.0)
		certo = certo and par_certo(f)
		if not f.model.bracos_certos(): tortos += 1
	return certo

func _ready() -> void:
	if OS.get_environment("FOTOS") != "":
		await fotos(); get_tree().quit(); return
	for id in Elenco.ROSTER:
		var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1
		check(float(f.model.smat.get_shader_parameter("tem_vol")) > 0.5, id + ": mapa da luz")
		var certo := passo(f, "idle", 30)
		for nm in f.model.encaixes:
			if not String(nm).ends_with("a"): check(not f.model.encaixes[nm].visible, "%s parado: %s do desenho" % [id, nm])
		for g in ["p1", "hp", "cp", "k1", "k2", "lk"]:
			f.state = "attack"; f.state_t = 0.0; f._start_attack(g)
			certo = passo(f, "attack", 30, true) and certo
			if g == "k2" and f.model.encaixes.has("fleg") and f.model.rp.kick > 0.5: check(f.model.encaixes.fleg.visible, id + " chute alto: encaixe da perna")
			f.state_t = 0.0
			certo = passo(f, "idle", 60) and certo
			if f.model.encaixes.has("fleg"): check(f.model.layer_nodes.fleg.visible, "%s depois de %s: perna do desenho" % [id, g])
		f.state_t = 0.0
		certo = passo(f, "jump", 20) and passo(f, "knockdown", 60) and passo(f, "victory", 60) and certo
		if f.kit.has("tr"):
			f.forma_de_chefe(); certo = passo(f, "idle", 30) and certo
		check(tortos == 0, "%s: braço dobrado em %d quadros" % [id, tortos]); tortos = 0
		check(certo, id + ": uma versão de cada peça por vez")
		f.free()
	print("ENCAIXES_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()

func fotos() -> void:
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.62, 0.7, 0.72)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color.WHITE
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.5; add_child(cam); cam.current = true
	cam.position = Vector3(0.12, 1.1, 10)
	for s in OS.get_environment("FOTOS").split(","):
		var id: String = s.split(":")[0]; var g: String = s.split(":")[1]
		var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1; f.pos = Vector2(-0.1, 0); f.position.x = -0.1
		passo(f, "idle", 20)
		f.state = "attack" if f.ATK.has(g) else g; f.state_t = 0.0
		if f.ATK.has(g): f._start_attack(g)
		passo(f, f.state, 40, f.ATK.has(g))
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [OS.get_environment("SAIDA"), id, g])
		f.free()
