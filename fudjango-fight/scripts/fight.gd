extends Node3D
## Tela de luta: rounds, tempo, câmera, efeitos, HUD, pausa e resultado.

const ROUND_TIME := 60.0
const WINS_NEEDED := 2

var cfg := {}
var arena: Arena
var p1: Fighter
var p2: Fighter
var ai: AIBrain
var cam: Camera3D
var touch: TouchControls
var touch2: TouchControls
var versus := false
var hud: Control
var layer: CanvasLayer
var announcer: Label
var sub_announcer: Label
var combo_label: Label
var special_label: Label
var fps_label: Label
var darken: ColorRect
var pause_panel: Control
var result_panel: Control
var train_panel: Control

var phase := "intro"
var phase_t := 0.0
var round_n := 1
var wins := [0, 0]
var timer := ROUND_TIME
var projectiles: Array = []
var effects: Array = []
var hitstop := 0.0
var slow := 1.0
var slow_t := 0.0
var shake := 0.0
var paused := false
var training := false
var stats := {"specials_hit": 0, "fight_time": 0.0, "rounds_lost": 0, "won": false}
var last_jump_stick := false
var hp_trail := [1000.0, 1000.0]
var cam_pos := Vector3(0, 2, 7)
var cam_look := Vector3(0, 1.1, 0)
var combo_show_t := 0.0
var sim_mode := false    # usado em testes automáticos (IA x IA)
var p1_ai: AIBrain
var flash_rect: ColorRect
var vignette: TextureRect
var show_boxes := false


func _ready() -> void:
	cfg = Game.match_cfg.duplicate()
	training = cfg.mode == "training"
	versus = cfg.mode == "versus"
	arena = Arena.new()
	add_child(arena)
	arena.build(Game.settings.shadows, cfg.get("arena", "sertao"))
	p1 = Fighter.new(); add_child(p1); p1.setup(cfg.player)
	p2 = Fighter.new(); add_child(p2); p2.setup(cfg.opponent)
	p1.opponent = p2; p2.opponent = p1
	p2.is_cpu = true
	p2.training_dummy = training
	for f in [p1, p2]:
		f.struck.connect(_on_struck)
		f.special_started.connect(_on_special)
		f.super_hit.connect(_on_super_hit)
		f.spawn_projectile.connect(_on_projectile)
	ai = AIBrain.new(p2, int(cfg.get("difficulty", 1)))
	if training:
		ai.mode = "idle"
	if cfg.get("sim", false):
		sim_mode = true
		p1_ai = AIBrain.new(p1, 2)
	cam = Camera3D.new()
	cam.fov = 44
	add_child(cam)
	cam.current = true
	_build_hud()
	if "--boxes" in OS.get_cmdline_user_args():
		show_boxes = true
	_start_round()
	Sfx.music("music_fight")


# ================================================================ HUD
func _build_hud() -> void:
	layer = CanvasLayer.new(); add_child(layer)
	hud = HudDraw.new(); hud.fight = self
	UI.full_rect(hud); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	vignette = TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.05, 1.05)
	var gr := Gradient.new()
	gr.set_color(0, Color(0, 0, 0, 0)); gr.set_color(1, Color(0.05, 0.01, 0.0, 0.55))
	gr.add_point(0.6, Color(0, 0, 0, 0.0))
	gt.gradient = gr; gt.width = 256; gt.height = 256
	vignette.texture = gt
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	UI.full_rect(vignette); vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(vignette)
	layer.move_child(vignette, 0)
	flash_rect = ColorRect.new(); flash_rect.color = Color(1, 0.97, 0.9, 0.0)
	UI.full_rect(flash_rect); flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	darken = ColorRect.new(); darken.color = Color(0.1, 0.02, 0.0, 0.0)
	UI.full_rect(darken); darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(darken)
	layer.add_child(flash_rect)
	touch = TouchControls.new()
	if versus:
		touch.side = 0
		touch2 = TouchControls.new(); touch2.side = 1
		layer.add_child(touch2)
	layer.add_child(touch)
	touch.pause_pressed.connect(_toggle_pause)
	if sim_mode:
		touch.visible = false
	announcer = UI.label("", 96, UI.ORANGE, true, 16)
	announcer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	announcer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.full_rect(announcer); announcer.offset_bottom = -120
	announcer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(announcer)
	sub_announcer = UI.label("", 34, UI.CREAM, false, 8)
	sub_announcer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.full_rect(sub_announcer); sub_announcer.offset_top = 330
	sub_announcer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(sub_announcer)
	combo_label = UI.label("", 44, Color(1, 0.85, 0.2), true, 10)
	combo_label.position = Vector2(40, 200)
	layer.add_child(combo_label)
	special_label = UI.label("", 52, Color(1, 0.5, 0.1), true, 12)
	special_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.full_rect(special_label); special_label.offset_top = 150; special_label.offset_bottom = -400
	special_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(special_label)
	fps_label = UI.label("", 18)
	fps_label.position = Vector2(10, 690)
	fps_label.visible = Game.settings.show_fps
	layer.add_child(fps_label)
	if training:
		_build_training_panel()


func _announce(text: String, sub := "", col := UI.ORANGE) -> void:
	announcer.text = text
	announcer.add_theme_color_override("font_color", col)
	sub_announcer.text = sub
	announcer.pivot_offset = get_viewport().get_visible_rect().size * 0.5
	announcer.scale = Vector2(1.6, 1.6)
	announcer.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(announcer, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _build_training_panel() -> void:
	train_panel = UI.panel(Color(0.1, 0.05, 0.02, 0.75))
	train_panel.position = Vector2(16, 175)
	var v := VBoxContainer.new()
	train_panel.add_child(v)
	v.add_child(UI.label("TREINAMENTO", 24, UI.ORANGE, true))
	var data := CharDB.get_char(cfg.player)
	v.add_child(UI.label("Combo 1: SOCO, SOCO, CHUTE", 17))
	v.add_child(UI.label("Combo 2: SOCO, CHUTE, CHUTE", 17))
	v.add_child(UI.label("Soco forte: Frente + SOCO  •  Chute alto: Frente + CHUTE", 17))
	v.add_child(UI.label("Agachar: Baixo  •  Chute baixo: Baixo + CHUTE", 17))
	v.add_child(UI.label("Correr: toque duas vezes para frente", 17))
	for k in CharDB.SPECIAL_ORDER:
		v.add_child(UI.label("%s: %s" % [data.specials[k], CharDB.SPECIAL_INFO[k].cmd], 17))
	v.add_child(UI.label("Contra-ataque: DEFESA no momento do golpe", 17))
	v.add_child(UI.label("Esquiva 3D: DEFESA + direção", 17))
	var b := UI.button("Boneco: PARADO", 20, 250)
	b.pressed.connect(func():
		var modes := ["idle", "block", "attack", "fight"]
		var names := ["PARADO", "DEFENDE", "ATACA", "LUTA"]
		var i := (modes.find(ai.mode) + 1) % modes.size()
		ai.mode = modes[i]
		b.text = "Boneco: " + names[i])
	v.add_child(b)
	layer.add_child(train_panel)
	var bx := UI.button("Caixas de golpe: OFF", 18, 250)
	bx.pressed.connect(func():
		show_boxes = not show_boxes
		bx.text = "Caixas de golpe: " + ("ON" if show_boxes else "OFF"))
	v.add_child(bx)
	var hide := UI.button("Ocultar golpes", 18, 200)
	hide.position = Vector2(16, 125)
	hide.pressed.connect(func(): train_panel.visible = not train_panel.visible)
	layer.add_child(hide)


# ================================================================ rounds
func _start_round() -> void:
	p1.reset_round(-2.6)
	p2.reset_round(2.6)
	if round_n == 1:
		p1.energy = 0; p2.energy = 0
	if training:
		p1.energy = 100
	for pr in projectiles:
		pr.node.queue_free()
	projectiles.clear()
	timer = ROUND_TIME
	hp_trail = [1000.0, 1000.0]
	phase = "intro"; phase_t = 0.0
	slow = 1.0
	if training:
		phase = "fight"
		p1.set_state("idle"); p2.set_state("idle")
		_announce("TREINO", "Teste seus golpes à vontade")
		get_tree().create_timer(1.5).timeout.connect(func(): if announcer.text == "TREINO": announcer.text = ""; sub_announcer.text = "")
		return
	Sfx.play("bell")


func _process(delta: float) -> void:
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	if paused:
		return
	var dt := minf(delta, 1.0 / 25.0)
	if sim_mode:
		dt = 1.0 / 30.0
	_tick(dt)


func _tick(dt: float) -> void:
	phase_t += dt
	_read_player()
	if phase == "fight" and not (p1.cinematic or p2.cinematic):
		if not versus:
			ai.update(dt, projectiles)
		if p1_ai:
			p1_ai.update(dt, projectiles)
	else:
		if not versus or phase != "fight":
			p2.inp.clear_presses(); p2.inp.x = 0; p2.inp.block = false
		if phase != "fight":
			p1.inp.clear_presses(); p1.inp.x = 0
	touch.begin_frame()
	if touch2: touch2.begin_frame()
	if slow_t > 0:
		slow_t -= dt
		if slow_t <= 0:
			slow = 1.0
	var sdt := dt * slow
	if hitstop > 0:
		hitstop -= dt
		sdt = 0.0
	if sdt > 0:
		p1.step(sdt); p2.step(sdt)
		_separate()
		_update_projectiles(sdt)
	_update_effects(dt)
	_phase_logic(dt)
	_update_camera(dt)
	_update_hud(dt)


func _read_player() -> void:
	if sim_mode:
		return
	_read_from(p1, touch)
	if versus and touch2:
		_read_from(p2, touch2)


func _read_from(f: Fighter, tc: TouchControls) -> void:
	var i := f.inp
	i.clear_presses()
	var d := tc.direction()
	i.x = 0
	if d.x > 0.35: i.x = 1
	elif d.x < -0.35: i.x = -1
	i.down = d.y > 0.5
	var up := d.y < -0.6
	i.jump = (up and not tc.last_jump_stick) or tc.was_pressed("pulo")
	tc.last_jump_stick = up
	i.punch = tc.was_pressed("soco")
	i.kick = tc.was_pressed("chute")
	i.block = tc.is_held("defesa")
	i.block_pressed = tc.was_pressed("defesa")
	i.special = tc.was_pressed("especial")
	i.super_ = tc.was_pressed("furia")
	tc.furia_ready = f.energy >= Fighter.MAX_EN


func _separate() -> void:
	if p1.state == "superhit" or p2.state == "superhit" or absf(p1.dodge_z) > 0.3 or absf(p2.dodge_z) > 0.3:
		return
	var dx := p2.pos.x - p1.pos.x
	var min_d := 0.75
	if absf(dx) < min_d and absf(p1.pos.y - p2.pos.y) < 1.4:
		var push := (min_d - absf(dx)) * 0.5
		var s := signf(dx) if dx != 0 else 1.0
		p1.pos.x -= push * s
		p2.pos.x += push * s
		p1.pos.x = clampf(p1.pos.x, -Fighter.ARENA_HALF, Fighter.ARENA_HALF)
		p2.pos.x = clampf(p2.pos.x, -Fighter.ARENA_HALF, Fighter.ARENA_HALF)
		if absf(p2.pos.x - p1.pos.x) < min_d * 0.9:
			if absf(p1.pos.x) >= Fighter.ARENA_HALF - 0.01: p2.pos.x = p1.pos.x + s * min_d
			else: p1.pos.x = p2.pos.x - s * min_d


func _phase_logic(dt: float) -> void:
	match phase:
		"intro":
			if phase_t > 0.3 and announcer.text == "":
				_announce("ROUND %d" % round_n if round_n < 3 else "ROUND FINAL")
			if phase_t > 1.6 and announcer.text.begins_with("ROUND"):
				_announce("LUTEM!", "", UI.RED)
				Sfx.play("crowd", 1.0, 0.5)
				arena.excite(0.6)
			if phase_t > 2.2:
				announcer.text = ""; sub_announcer.text = ""
				p1.set_state("idle"); p2.set_state("idle")
				phase = "fight"; phase_t = 0
		"fight":
			if not training:
				if not (p1.cinematic or p2.cinematic):
					timer -= dt
					stats.fight_time += dt
				if p1.ko or p2.ko:
					phase = "ko"; phase_t = 0
					slow = 0.3; slow_t = 1.1
					_announce("K.O.!", "", UI.RED)
					Sfx.play("ko"); Sfx.play("crowd", 1.1, 1.0)
					arena.excite(1.0)
					Game.vibrate(200)
				elif timer <= 0:
					timer = 0
					phase = "ko"; phase_t = 0
					_announce("TEMPO!")
					Sfx.play("bell")
			else:
				# treino: recupera vida e energia
				for f in [p1, p2]:
					if f.state in ["idle", "walk", "block"] and f.hp < Fighter.MAX_HP:
						f.hp = minf(Fighter.MAX_HP, f.hp + 400 * dt)
				p1.energy = minf(100, p1.energy + 30 * dt)
		"ko":
			if phase_t > 2.4:
				_end_round()
		"round_end":
			if phase_t > 2.8:
				round_n += 1
				_start_round()
		"match_end":
			if phase_t > 2.2 and result_panel == null:
				_show_result()


func _end_round() -> void:
	var w := 0
	if p1.hp > p2.hp: w = 0
	elif p2.hp > p1.hp: w = 1
	else: w = 1 if randf() < 0.5 else 0
	wins[w] += 1
	if w == 1:
		stats.rounds_lost += 1
	var winner: Fighter = p1 if w == 0 else p2
	var loser: Fighter = p2 if w == 0 else p1
	winner.set_state("victory")
	if not loser.ko:
		loser.set_state("defeat")
	Sfx.play(winner.data.get("voice", "meow"))
	phase_t = 0
	if wins[w] >= WINS_NEEDED:
		phase = "match_end"
		stats.won = w == 0
		_announce("VITÓRIA!" if w == 0 else "DERROTA", winner.data.name + " VENCE!", UI.ORANGE if w == 0 else Color(0.7, 0.7, 0.8))
		Sfx.music("")
		Sfx.play("jingle_win" if w == 0 else "jingle_lose")
	else:
		phase = "round_end"
		_announce(winner.data.name, "vence o round %d" % round_n)


# ================================================================ golpes e efeitos
func _on_struck(attacker: Fighter, defender: Fighter, result: String, atk: Dictionary, point: Vector3) -> void:
	match result:
		"hit":
			var heavy := float(atk.get("dmg", 40)) >= 70
			hitstop = 0.1 if heavy else 0.06
			shake = 0.25 if heavy else 0.12
			Sfx.play(String(atk.get("sound", "punch")))
			_spark(point, Color(1, 0.85, 0.3) if not heavy else Color(1, 0.5, 0.1), 1.4 if heavy else 1.0)
			if atk.has("kind") and attacker == p1:
				stats.specials_hit += 1
			if defender.combo_taken >= 2:
				combo_label.text = "%d GOLPES!" % defender.combo_taken
				combo_label.position.x = 40 if attacker == p1 else get_viewport().get_visible_rect().size.x - 340
				combo_show_t = 1.4
			arena.excite(0.15)
			if attacker == p2:
				Game.vibrate(40)
		"block":
			hitstop = 0.04
			Sfx.play("block")
			_spark(point, Color(0.5, 0.8, 1.0), 0.7)
		"parry":
			hitstop = 0.15
			shake = 0.15
			Sfx.play("block", 1.5)
			_spark(point, Color(0.4, 1.0, 0.6), 1.5)
			_popup("CONTRA-ATAQUE!", Color(0.4, 1.0, 0.5))
	# zera combo de quem bateu quando volta a agir
	if attacker.combo_taken > 0 and attacker.can_act():
		attacker.combo_taken = 0


func _on_special(f: Fighter, kind: String) -> void:
	var nm: String = f.data.specials[kind]
	_popup(nm.to_upper(), f.data.color.lightened(0.3))
	if kind == "super":
		Sfx.play(f.data.get("voice", "meow"))


func _on_super_hit(f: Fighter, n: int, point: Vector3) -> void:
	shake = 0.3 if n < 6 else 0.6
	hitstop = 0.05 if n < 6 else 0.2
	Sfx.play("kick" if n % 2 == 0 else "punch", 0.9 + n * 0.05)
	if n == 6:
		Sfx.play("thunder")
	_spark(point, Color(1, 0.55, 0.1), 1.6 if n < 6 else 2.6)
	if f == p1 and n == 0:
		stats.specials_hit += 1
	arena.excite(0.3)


func _screen_flash(a: float) -> void:
	if flash_rect == null:
		return
	flash_rect.color.a = a
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, 0.18)


func _popup(text: String, col: Color) -> void:
	special_label.text = text
	special_label.add_theme_color_override("font_color", col)
	special_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_property(special_label, "modulate:a", 0.0, 0.4)


func _spark(p: Vector3, col: Color, size: float) -> void:
	var root := Node3D.new(); root.position = p
	add_child(root)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = col
	var flash := MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 0.25 * size; sm.height = 0.5 * size; sm.radial_segments = 10; sm.rings = 5
	flash.mesh = sm; flash.material_override = m
	root.add_child(flash)
	for i in 6:
		var ray := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(0.06, 0.06, 0.7) * size
		ray.mesh = bm; ray.material_override = m
		ray.rotation = Vector3(randf() * TAU, randf() * TAU, 0)
		root.add_child(ray)
	effects.append({"node": root, "t": 0.0, "life": 0.22, "mat": m, "kind": "spark"})
	# anel de impacto
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 0.28; tm.outer_radius = 0.34; tm.rings = 24; tm.ring_segments = 4
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.albedo_color = Color(col.r, col.g, col.b, 0.9)
	rm.emission_enabled = true; rm.emission = col; rm.emission_energy_multiplier = 2.0
	ring.mesh = tm; ring.material_override = rm
	ring.rotation_degrees = Vector3(90, 0, 0)
	var rroot := Node3D.new(); rroot.position = p; add_child(rroot); rroot.add_child(ring)
	effects.append({"node": rroot, "t": 0.0, "life": 0.3, "mat": rm, "kind": "ring", "grow": 2.6 * size})
	# faíscas
	var parts := CPUParticles3D.new()
	parts.one_shot = true; parts.emitting = true
	parts.amount = int(18 * size * Game.fx_scale()) + 4
	parts.lifetime = 0.45; parts.explosiveness = 1.0
	parts.direction = Vector3(0, 0.4, 1); parts.spread = 180
	parts.initial_velocity_min = 3.0; parts.initial_velocity_max = 7.5
	parts.gravity = Vector3(0, -9, 0)
	parts.scale_amount_min = 0.5; parts.scale_amount_max = 1.2
	var qm := BoxMesh.new(); qm.size = Vector3(0.03, 0.03, 0.16)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = col.lightened(0.3)
	pm.emission_enabled = true; pm.emission = col; pm.emission_energy_multiplier = 3.0
	qm.material = pm
	parts.mesh = qm
	parts.particle_flag_align_y = true
	parts.position = p
	add_child(parts)
	get_tree().create_timer(0.8).timeout.connect(parts.queue_free)
	if size >= 1.4:
		_screen_flash(0.18 if size < 2.0 else 0.35)


func _on_projectile(f: Fighter, atk: Dictionary) -> void:
	var node := Node3D.new()
	add_child(node)
	var col: Color = f.data.color.lightened(0.2)
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true; m.emission = col; m.emission_energy_multiplier = 1.5
	var main := MeshInstance3D.new()
	match f.char_id:
		"fujango":
			# patada: almofada da pata + 4 dedos, em laranja brilhante
			m.albedo_color = Color(1, 0.55, 0.1); m.emission = Color(1, 0.5, 0.05)
			var s := SphereMesh.new(); s.radius = 0.28; s.height = 0.5
			main.mesh = s
			for k in 4:
				var toe := MeshInstance3D.new(); var ts := SphereMesh.new(); ts.radius = 0.11; ts.height = 0.2
				toe.mesh = ts; toe.material_override = m
				toe.position = Vector3(0.22 * f.facing, 0.3 - k * 0.2 + (0.05 if k in [1, 2] else 0.0), 0) + Vector3(0.08 * f.facing if k in [1, 2] else 0.0, 0, 0)
				node.add_child(toe)
		"carcara":
			for k in 3:
				var fe := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.6, 0.12, 0.04)
				fe.mesh = b; fe.material_override = m
				fe.position = Vector3(0, (k - 1) * 0.25, 0)
				node.add_child(fe)
			main.mesh = BoxMesh.new(); (main.mesh as BoxMesh).size = Vector3(0.1, 0.1, 0.1)
		"leo":
			var t := TorusMesh.new(); t.inner_radius = 0.25; t.outer_radius = 0.4
			main.mesh = t; main.rotation_degrees = Vector3(0, 0, 90)
		_:
			var s := SphereMesh.new(); s.radius = 0.25; s.height = 0.5
			main.mesh = s
	main.material_override = m
	node.add_child(main)
	var light := OmniLight3D.new(); light.light_color = col; light.light_energy = 1.5; light.omni_range = 3.0
	node.add_child(light)
	var pr := {"node": node, "x": f.pos.x + f.facing * 0.9, "y": 1.2, "dir": float(f.facing), "owner": f, "atk": atk, "life": 2.2, "speed": 8.0}
	node.position = Vector3(pr.x, pr.y, 0.2)
	projectiles.append(pr)


func _update_projectiles(dt: float) -> void:
	var dead := []
	for pr in projectiles:
		pr.life -= dt
		pr.x += pr.dir * pr.speed * dt
		pr.node.position = Vector3(pr.x, pr.y + sin(pr.life * 15.0) * 0.05, 0.2)
		pr.node.rotation.x += dt * 8.0
		var target: Fighter = p2 if pr.owner == p1 else p1
		var hit_now := false
		if target.model and target.model.has_bones():
			hit_now = absf(target.dodge_z) < 0.4 and target.touches(Vector3(pr.x, pr.y, 0), 0.22, target)
		else:
			hit_now = absf(pr.x - target.pos.x) < 0.55 and target.pos.y < 1.6 and absf(target.dodge_z) < 0.4
		if hit_now:
			var res := target.receive_hit(pr.owner, pr.atk)
			if res != "whiff":
				_on_struck(pr.owner, target, res, pr.atk, Vector3(pr.x, pr.y, 0.3))
				pr.life = 0
		for other in projectiles:
			if other != pr and other.owner != pr.owner and absf(other.x - pr.x) < 0.5:
				pr.life = 0; other.life = 0
				_spark(Vector3(pr.x, pr.y, 0.3), Color.WHITE, 1.2)
		if pr.life <= 0 or absf(pr.x) > 12:
			dead.append(pr)
	for d in dead:
		d.node.queue_free()
		projectiles.erase(d)


func _update_effects(dt: float) -> void:
	var dead := []
	for e in effects:
		e.t += dt
		var k: float = e.t / e.life
		if e.kind == "ring":
			e.node.scale = Vector3.ONE * (0.3 + k * float(e.grow))
			e.node.look_at(cam.global_position, Vector3.UP)
		else:
			e.node.scale = Vector3.ONE * (0.4 + k * 1.6)
		e.mat.albedo_color.a = 1.0 - k
		if k >= 1.0:
			dead.append(e)
	for d in dead:
		d.node.queue_free()
		effects.erase(d)
	if combo_show_t > 0:
		combo_show_t -= dt
		if combo_show_t <= 0:
			combo_label.text = ""
	# escurece a tela na Fúria
	var cine := p1.cinematic or p2.cinematic or (p1.state == "super" and p1.super_step == 0) or (p2.state == "super" and p2.super_step == 0)
	darken.color.a = lerpf(darken.color.a, 0.55 if cine else 0.0, 1.0 - exp(-8.0 * dt))


# ================================================================ câmera
func _update_camera(dt: float) -> void:
	var mid := (p1.pos.x + p2.pos.x) * 0.5
	var sep := absf(p1.pos.x - p2.pos.x)
	var target_pos := Vector3(mid, 1.55, clampf(3.9 + sep * 0.6, 4.6, 8.6))
	var target_look := Vector3(mid, 1.08 + maxf(p1.pos.y, p2.pos.y) * 0.3, 0)
	var speed := 5.0
	var sf: Fighter = p1 if p1.cinematic else (p2 if p2.cinematic else null)
	if sf:
		var ph := float(sf.super_step)
		var ang := (0.4 + ph * 0.25) if not sf.model.is_sprite else (0.12 + ph * 0.03)
		var c := Vector3((sf.pos.x + sf.opponent.pos.x) * 0.5, 1.2, 0)
		target_pos = c + Vector3(sin(ang) * 3.2 * sf.facing, 0.6 + ph * 0.05, cos(ang) * 3.2)
		target_look = c
		speed = 4.0
	elif phase == "match_end" or (phase == "round_end"):
		var w: Fighter = p1 if p1.state == "victory" else p2
		target_pos = Vector3(w.pos.x + w.facing * 0.7, 1.55, 3.6)
		target_look = Vector3(w.pos.x, 1.25, 0)
		speed = 2.5
	elif phase == "ko":
		var l: Fighter = p1 if p1.ko or p1.hp < p2.hp else p2
		target_pos = Vector3(l.pos.x, 1.3, 4.5)
		target_look = Vector3(l.pos.x, 0.6, 0)
		speed = 3.0
	cam_pos = cam_pos.lerp(target_pos, 1.0 - exp(-speed * dt))
	cam_look = cam_look.lerp(target_look, 1.0 - exp(-speed * 1.3 * dt))
	var sh := Vector3.ZERO
	if shake > 0:
		shake = maxf(0, shake - dt)
		sh = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.35
	cam.position = cam_pos + sh
	cam.look_at(cam_look + sh * 0.5, Vector3.UP)


func _update_hud(dt: float) -> void:
	hp_trail[0] = maxf(p1.hp, hp_trail[0] - 300 * dt) if hp_trail[0] > p1.hp else p1.hp
	hp_trail[1] = maxf(p2.hp, hp_trail[1] - 300 * dt) if hp_trail[1] > p2.hp else p2.hp
	hud.queue_redraw()


# ================================================================ pausa e resultado
func _toggle_pause() -> void:
	if result_panel:
		return
	paused = not paused
	if paused:
		pause_panel = _make_pause()
		layer.add_child(pause_panel)
	elif pause_panel:
		pause_panel.queue_free(); pause_panel = null


func _make_pause() -> Control:
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.6); UI.full_rect(bg)
	var c := CenterContainer.new(); UI.full_rect(c); bg.add_child(c)
	var p := UI.panel(); c.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); p.add_child(v)
	var t := UI.label("PAUSA", 56, UI.ORANGE, true); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var data := CharDB.get_char(cfg.player)
	var moves := "Combos: SOCO-SOCO-CHUTE  |  SOCO-CHUTE-CHUTE\n"
	for k in CharDB.SPECIAL_ORDER:
		moves += "%s: %s\n" % [data.specials[k], CharDB.SPECIAL_INFO[k].cmd]
	moves += "Contra-ataque: DEFESA no momento do golpe\nEsquiva 3D: DEFESA + direção"
	var ml := UI.label(moves, 20)
	v.add_child(ml)
	var b1 := UI.button("Continuar"); b1.pressed.connect(_toggle_pause); v.add_child(b1)
	var b2 := UI.button("Recomeçar luta"); b2.pressed.connect(func(): Game.goto("fight")); v.add_child(b2)
	var b3 := UI.button("Sair para o menu"); b3.pressed.connect(func(): Game.goto("menu")); v.add_child(b3)
	return bg


func _show_result() -> void:
	var won: bool = stats.won
	if sim_mode:
		print("SIM_RESULT won=%s wins=%s rounds=%d time=%.1f specials=%d p1hp=%d p2hp=%d p1 normals %d/%d p2 normals %d/%d" % [won, wins, round_n, stats.fight_time, stats.specials_hit, p1.hp, p2.hp, p1.stat_hit, p1.stat_try, p2.stat_hit, p2.stat_try])
		get_tree().quit()
		return
	var mode: String = cfg.mode
	if mode != "versus":
		if won:
			Game.progress.total_wins += 1
		else:
			Game.progress.total_losses += 1
	var title := "VITÓRIA!" if won else "DERROTA"
	if mode == "versus":
		title = "JOGADOR 1 VENCEU!" if won else "JOGADOR 2 VENCEU!"
	var msg := ""
	var mission_ok := false
	var winner: Fighter = p1 if won else p2
	var quotes: Array = winner.data.win_quotes
	msg = "\"%s\"" % quotes[randi() % quotes.size()]
	var next_label := ""
	var next_action := Callable()
	if mode == "story":
		var wi: int = cfg.world
		var world: Dictionary = StoryDB.WORLDS[wi]
		mission_ok = StoryDB.check_mission(world, stats)
		if mission_ok:
			Game.progress.story_chapter_cleared = maxi(int(Game.progress.story_chapter_cleared), wi + 1)
			title = "MISSÃO CUMPRIDA!"
			msg += "\n\n" + world.after
			next_label = "Voltar ao mapa"
			next_action = func(): Game.goto("story_map", {"just_cleared": wi})
		else:
			if won:
				title = "MISSÃO FALHOU"
				msg += "\n\nVocê venceu, mas a missão era: %s." % world.mission_text
			next_label = "Tentar de novo"
			next_action = func(): Game.goto("fight")
	elif mode in ["arcade", "tournament"]:
		var ladder: Array = cfg.ladder
		if won:
			var st: int = cfg.arcade_stage + 1
			if mode == "arcade":
				Game.progress.arcade_best = maxi(int(Game.progress.arcade_best), st)
			if st < ladder.size():
				var stage_name := "Próxima luta (%d/%d)" % [st + 1, ladder.size()]
				if mode == "tournament":
					stage_name = ["Quartas de final", "Semifinal", "Final"][mini(st, 2)]
				next_label = stage_name
				next_action = func():
					Game.match_cfg.arcade_stage = st
					Game.match_cfg.opponent = ladder[st]
					Game.match_cfg.arena = ["sertao", "praia", "selva", "submarino", "noite", "nuvens", "deserto", "palco", "torre"][(st + int(cfg.get("arena_seed", 0))) % 9]
					Game.match_cfg.difficulty = mini(2, int(Game.settings.difficulty) + (1 if st >= ladder.size() - 2 else 0))
					Game.goto("fight")
			else:
				if mode == "tournament":
					Game.progress.tournaments_won = int(Game.progress.get("tournaments_won", 0)) + 1
					title = "CAMPEÃO DA COPA DO SERTÃO!"
					msg += "\n\nVocê venceu o torneio inteiro!"
				else:
					title = "CAMPEÃO DO ARCADE!"
					msg += "\n\nVocê venceu todos os adversários!"
		elif mode == "tournament":
			msg += "\n\nVocê foi eliminado da Copa do Sertão."
	Game.save_data()
	result_panel = Control.new(); UI.full_rect(result_panel)
	var bg := ColorRect.new(); bg.color = Color(0, 0, 0, 0.35); UI.full_rect(bg); result_panel.add_child(bg)
	var p := UI.panel(Color(0.12, 0.06, 0.02, 0.92), UI.ORANGE if (won or mission_ok) else Color(0.5, 0.5, 0.6))
	p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 0.5; p.anchor_bottom = 0.5
	p.offset_left = -60; p.offset_right = 600; p.offset_top = -260; p.offset_bottom = 260
	result_panel.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(UI.label(title, 50, UI.ORANGE if (won or mission_ok) else Color(0.75, 0.75, 0.85), true))
	var ml := UI.label(msg, 22)
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml.custom_minimum_size = Vector2(560, 0)
	v.add_child(ml)
	if next_label != "":
		var bn := UI.button(next_label); bn.pressed.connect(next_action); v.add_child(bn)
	if mode != "story" or not mission_ok:
		var br := UI.button("Revanche" if mode != "story" else "Revanche"); br.pressed.connect(func(): Game.goto("fight"))
		if mode != "story": v.add_child(br)
	var bm := UI.button("Menu principal"); bm.pressed.connect(func(): Game.goto("menu")); v.add_child(bm)
	layer.add_child(result_panel)
	announcer.text = ""; sub_announcer.text = ""


# ================================================================ desenho do HUD
class HudDraw extends Control:
	var fight
	var font: Font = UI.BODY_FONT
	var tfont: Font = UI.TITLE_FONT
	var portraits := {}

	func _portrait(id: String) -> Texture2D:
		if not portraits.has(id):
			var path := "res://assets/img/portrait_%s.png" % id
			portraits[id] = load(path) if ResourceLoader.exists(path) else null
		return portraits[id]

	func _draw() -> void:
		if fight == null:
			return
		var w := size.x
		var bw := minf(w * 0.33, 470.0)
		_side(fight.p1, fight.hp_trail[0], false, fight.wins[0], bw)
		_side(fight.p2, fight.hp_trail[1], true, fight.wins[1], bw)
		# relógio hexagonal
		var tc := Vector2(w * 0.5, 54)
		var hexa := PackedVector2Array()
		for i in 6:
			var a := PI / 6.0 + i * PI / 3.0
			hexa.append(tc + Vector2(cos(a), sin(a)) * 46)
		draw_colored_polygon(hexa, Color(0.08, 0.04, 0.02, 0.92))
		hexa.append(hexa[0])
		draw_polyline(hexa, UI.ORANGE, 4, true)
		var tt := "∞" if fight.training else str(int(ceil(fight.timer)))
		var fs := 44
		var tw := tfont.get_string_size(tt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tcol := UI.CREAM if fight.timer > 10 or fight.training else Color(1, 0.3, 0.2)
		draw_string(tfont, tc + Vector2(-tw * 0.5, 15), tt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tcol)
		if fight.show_boxes:
			_boxes()

	func _boxes() -> void:
		var cam: Camera3D = fight.cam
		for f in [fight.p1, fight.p2]:
			for c in f.hurt_capsules():
				var a: Vector3 = Vector3(c[0].x, c[0].y, 0); var b: Vector3 = Vector3(c[1].x, c[1].y, 0)
				var pa := cam.unproject_position(a); var pb := cam.unproject_position(b)
				var rr: float = (cam.unproject_position(a + Vector3(float(c[2]), 0, 0)) - pa).length()
				draw_line(pa, pb, Color(0.3, 1, 0.4, 0.5), rr * 2.0, true)
			if f.hitbox_active and f.last_hit_pos != Vector3.INF:
				var hp: Vector3 = Vector3(f.last_hit_pos.x, f.last_hit_pos.y, 0)
				var ph := cam.unproject_position(hp)
				var hr: float = (cam.unproject_position(hp + Vector3(f.last_hit_r, 0, 0)) - ph).length()
				draw_circle(ph, hr, Color(1, 0.2, 0.1, 0.6))

	func _slant(x: float, y: float, wdt: float, h: float, sk: float, right: bool) -> PackedVector2Array:
		# paralelogramo inclinado (estilo jogo de luta moderno)
		if right:
			return PackedVector2Array([Vector2(x + sk, y), Vector2(x + wdt, y), Vector2(x + wdt - sk, y + h), Vector2(x, y + h)])
		return PackedVector2Array([Vector2(x, y), Vector2(x + wdt - sk, y), Vector2(x + wdt, y + h), Vector2(x + sk, y + h)])

	func _fill(x: float, y: float, full_w: float, h: float, sk: float, frac: float, right: bool, col: Color) -> void:
		frac = clampf(frac, 0, 1)
		if frac <= 0.001:
			return
		var fw := full_w * frac
		var fx := x + full_w - fw if right else x
		var poly := _slant(fx, y, fw, h, minf(sk, fw), right)
		draw_colored_polygon(poly, col)

	func _side(f, trail: float, right: bool, wins: int, bw: float) -> void:
		var w := size.x
		var ps := 92.0
		var px := 16.0 if not right else w - 16.0 - ps
		var py := 12.0
		var col: Color = f.data.color
		# retrato
		draw_rect(Rect2(px - 3, py - 3, ps + 6, ps + 6), Color(0.06, 0.03, 0.01, 0.95))
		var tex := _portrait(f.char_id)
		if tex:
			draw_texture_rect(tex, Rect2(px, py, ps, ps), false)
		if f.flash_t > 0:
			draw_rect(Rect2(px, py, ps, ps), Color(1, 0.2, 0.1, 0.45))
		draw_rect(Rect2(px - 3, py - 3, ps + 6, ps + 6), col.lightened(0.2), false, 3)
		# barra de vida
		var h := 26.0
		var sk := 14.0
		var bx := px + ps + 10 if not right else px - 10 - bw
		var by := py + 8
		draw_colored_polygon(_slant(bx - 4, by - 4, bw + 8, h + 8, sk + 2, right), Color(0.06, 0.03, 0.01, 0.92))
		draw_colored_polygon(_slant(bx, by, bw, h, sk, right), Color(0.25, 0.04, 0.04))
		_fill(bx, by, bw, h, sk, trail / Fighter.MAX_HP, right, Color(1.0, 0.92, 0.85))
		var hp: float = f.hp / Fighter.MAX_HP
		var c1 := Color(0.25, 0.9, 0.35) if hp > 0.5 else (Color(1.0, 0.8, 0.15) if hp > 0.25 else Color(1.0, 0.25, 0.1))
		_fill(bx, by, bw, h, sk, hp, right, c1)
		_fill(bx, by, bw, h * 0.4, sk * 0.4, hp, right, Color(1, 1, 1, 0.22))
		# nome e título
		var nm: String = f.data.name
		var fs := 24
		var nw := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var nx := bx + 6 if not right else bx + bw - nw - 6
		draw_string_outline(font, Vector2(nx, by + h + 28), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.08, 0.03, 0.0))
		draw_string(font, Vector2(nx, by + h + 28), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.CREAM)
		# vitórias (estrelas)
		for i in fight.WINS_NEEDED:
			var sx: float = (bx + bw - 18 - i * 28) if not right else (bx + 18 + i * 28)
			var c := Vector2(sx, by + h + 20)
			var st := PackedVector2Array()
			for k in 10:
				var a := -PI / 2 + k * PI / 5
				st.append(c + Vector2(cos(a), sin(a)) * (11.0 if k % 2 == 0 else 5.0))
			draw_colored_polygon(st, UI.ORANGE if i < wins else Color(0.25, 0.2, 0.17, 0.9))
		# energia (segmentada)
		var ew := bw * 0.62
		var eh := 12.0
		var ex := bx + sk if not right else bx + bw - sk - ew
		var ey := by + h + 40
		draw_colored_polygon(_slant(ex - 3, ey - 3, ew + 6, eh + 6, 8, right), Color(0.06, 0.03, 0.01, 0.92))
		var en: float = f.energy / Fighter.MAX_EN
		var full := en >= 1.0
		var pulse := 0.5 + sin(Time.get_ticks_msec() * 0.012) * 0.5
		var ec := Color(0.25, 0.6, 1.0) if not full else Color(1.0, 0.45 + pulse * 0.35, 0.05)
		_fill(ex, ey, ew, eh, 6, en, right, ec)
		for i in 4:
			var xx := ex + ew * (i + 1) / 5.0
			draw_line(Vector2(xx, ey), Vector2(xx, ey + eh), Color(0, 0, 0, 0.55), 2)
		if full:
			var txt := "FÚRIA!"
			var tx := ex + ew + 10 if not right else ex - 10 - font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			draw_string_outline(font, Vector2(tx, ey + 12), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color(0.08, 0.03, 0.0))
			draw_string(font, Vector2(tx, ey + 12), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.65 + pulse * 0.3, 0.2))
