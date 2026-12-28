extends Node
## Apresentação 3D dos personagens: estúdio de luz próprio, giro 360° com o dedo,
## zoom (pinça ou botões), câmera de detalhes e demonstração animada dos golpes.

var args := {}
var idx := 0
var f: Fighter
var world: Node3D
var cam: Camera3D
var key: SpotLight3D
var fill: OmniLight3D
var rim: SpotLight3D
var ring_mat: StandardMaterial3D
var env: Environment
var info: VBoxContainer
var info_panel: PanelContainer
var demo_btn: Button

var yaw := 0.0
var pitch := 8.0
var dist := 4.3
var target_h := 1.05
var t_yaw := 0.0
var t_pitch := 8.0
var t_dist := 4.3
var t_target_h := 1.05
var idle_t := 0.0
var demo := true
var demo_t := 0.0
var demo_step := 0
var touches := {}
var pinch_d := 0.0
var dragging := false
var char_scale := 1.0

const DEMO := ["guard", "p1", "p2", "hp", "k1", "k2", "lk", "projectile", "sweep", "spin", "dash", "victory"]
const FOCUS := {
	"corpo": [1.05, 5.0, 8.0],
	"rosto": [1.88, 1.35, 4.0],
	"roupa": [1.3, 2.2, 6.0],
	"botas": [0.35, 1.9, 14.0],
}


func _ready() -> void:
	idx = int(args.get("index", 0))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="):   # para testes: abre direto num lutador
			idx = maxi(0, CharDB.ROSTER.find(a.split("=")[1]))
	_build_studio()
	_build_ui()
	_show(idx)
	Sfx.music("music_menu")


func _build_studio() -> void:
	world = Node3D.new(); add_child(world)
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.03, 0.02)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.45, 0.4)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = Game.settings.get("graphics", "normal") != "leve"
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.1
	env.fog_enabled = true
	env.fog_light_color = Color(0.08, 0.05, 0.03)
	env.fog_density = 0.02
	var we := WorldEnvironment.new(); we.environment = env; world.add_child(we)
	# chão e plataforma giratória com anel de luz
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(40, 40)
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.09, 0.06, 0.05); fm.roughness = 0.35; fm.metallic = 0.3
	floor.mesh = pm; floor.material_override = fm
	world.add_child(floor)
	var plat := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 1.25; cm.bottom_radius = 1.35; cm.height = 0.12; cm.radial_segments = 48
	var plm := StandardMaterial3D.new(); plm.albedo_color = Color(0.16, 0.1, 0.07); plm.roughness = 0.25; plm.metallic = 0.6
	plat.mesh = cm; plat.material_override = plm; plat.position.y = 0.06
	world.add_child(plat)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 1.28; tm.outer_radius = 1.33; tm.rings = 64
	ring_mat = StandardMaterial3D.new(); ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = UI.ORANGE
	ring.mesh = tm; ring.material_override = ring_mat; ring.position.y = 0.12
	world.add_child(ring)
	# luz de estúdio: principal (quente), preenchimento (fria) e recorte (cor do personagem)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 30, 0); sun.light_energy = 1.3; sun.light_color = Color(1.0, 0.92, 0.82)
	sun.shadow_enabled = Game.settings.get("graphics", "normal") != "leve"
	world.add_child(sun)
	key = SpotLight3D.new()
	key.position = Vector3(1.5, 4.2, 2.0); key.light_energy = 2.0; key.spot_range = 12; key.spot_angle = 30
	key.light_color = Color(1.0, 0.85, 0.65)
	world.add_child(key); key.look_at_from_position(key.position, Vector3(0, 0.5, 0), Vector3.UP)
	fill = OmniLight3D.new()
	fill.position = Vector3(-3.0, 1.6, 2.2); fill.light_energy = 1.4; fill.omni_range = 9; fill.light_color = Color(0.6, 0.75, 1.0)
	world.add_child(fill)
	rim = SpotLight3D.new()
	rim.position = Vector3(-1.2, 2.8, -2.8); rim.light_energy = 4.0; rim.spot_range = 10; rim.spot_angle = 35
	world.add_child(rim); rim.look_at_from_position(rim.position, Vector3(0, 1.2, 0), Vector3.UP)
	cam = Camera3D.new(); cam.fov = 38; world.add_child(cam); cam.current = true
	cam.h_offset = 0.8


func _build_ui() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(root)
	info_panel = UI.panel(Color(0.08, 0.04, 0.02, 0.8))
	info_panel.anchor_left = 0.6; info_panel.anchor_right = 1.0; info_panel.anchor_bottom = 1.0
	info_panel.offset_left = 0; info_panel.offset_top = 14; info_panel.offset_right = -14; info_panel.offset_bottom = -96
	root.add_child(info_panel)
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	info_panel.add_child(sc)
	info = VBoxContainer.new(); info.add_theme_constant_override("separation", 6); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(info)
	# barra inferior
	var bar := HBoxContainer.new()
	bar.anchor_top = 1.0; bar.anchor_bottom = 1.0; bar.anchor_right = 1.0
	bar.offset_left = 14; bar.offset_top = -84; bar.offset_bottom = -14; bar.offset_right = -14
	bar.add_theme_constant_override("separation", 8)
	root.add_child(bar)
	var mk := func(t: String, w: float, cb: Callable) -> Button:
		var b := UI.button(t, 20, w); b.custom_minimum_size.y = 64; b.pressed.connect(cb); bar.add_child(b); return b
	mk.call("◀", 70, func(): _show((idx - 1 + CharDB.ROSTER.size()) % CharDB.ROSTER.size()))
	mk.call("▶", 70, func(): _show((idx + 1) % CharDB.ROSTER.size()))
	mk.call("Corpo", 110, func(): _focus("corpo"))
	mk.call("Rosto", 110, func(): _focus("rosto"))
	mk.call("Roupa", 110, func(): _focus("roupa"))
	mk.call("Botas", 110, func(): _focus("botas"))
	mk.call("+", 64, func(): t_dist = clampf(t_dist * 0.8, 1.0, 6.0); idle_t = 0)
	mk.call("−", 64, func(): t_dist = clampf(t_dist * 1.25, 1.0, 6.0); idle_t = 0)
	demo_btn = mk.call("Golpes: ON", 150, func():
		demo = not demo; demo_btn.text = "Golpes: ON" if demo else "Golpes: OFF"
		if not demo: f.set_state("victory"))
	mk.call("Ver poderes", 160, func(): Game.goto("poderes", {"index": idx}))   # 28/12/2026: demonstração dos poderes
	mk.call("Voltar", 120, func(): Game.goto("menu"))
	var hint := UI.label("Pinça ou +/− para aproximar  •  Rosto, Roupa e Botas para ver detalhes", 16, Color(1, 0.9, 0.6))
	hint.position = Vector2(16, 12)
	root.add_child(hint)


func _show(i: int) -> void:
	idx = i
	var id: String = CharDB.ROSTER[i]
	if f:
		f.queue_free()
	f = Fighter.new(); world.add_child(f); f.setup(id)
	f.pos = Vector2(0, 0.12); f.facing = 1
	f.set_state("victory")
	char_scale = 1.0
	var d := CharDB.get_char(id)
	var col: Color = d.color
	rim.light_color = col.lightened(0.35)
	ring_mat.albedo_color = col.lightened(0.2)
	Sfx.play(d.get("voice", "meow"), 1.0, 0.5)
	demo_step = 0; demo_t = 0
	t_yaw = 0; yaw = -40.0
	_focus("corpo")
	for c in info.get_children():
		c.queue_free()
	info.add_child(UI.label("%d/%d" % [i + 1, CharDB.ROSTER.size()], 16, Color(1, 0.85, 0.5)))
	info.add_child(UI.label(d.name, 40, UI.ORANGE, true))
	info.add_child(UI.label(d.title, 22, col.lightened(0.45)))
	var bio := UI.label(d.bio, 18); bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bio.custom_minimum_size = Vector2(440, 0)
	info.add_child(bio)
	var st := UI.label("Estilo: " + d.style, 18, Color(1, 0.9, 0.6)); st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; st.custom_minimum_size = Vector2(440, 0)
	info.add_child(st)
	var cdt := CombatData.get_for(id)
	var ct := UI.label("Tipo de lutador: %s (%s)" % [cdt.label, cdt.desc], 16, Color(0.7, 0.95, 1.0))
	ct.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ct.custom_minimum_size = Vector2(440, 0)
	info.add_child(ct)
	# superpoderes do lutador (ClanSuperPowerSystem)
	info.add_child(UI.label("Golpes e poderes", 22, UI.ORANGE))
	for mv in ClanSuperPowerSystem.move_list(id):
		var ml := UI.label("%s  %s" % [mv[0], mv[1]], 16)
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ml.custom_minimum_size = Vector2(440, 0)
		info.add_child(ml)


func _focus(nm: String) -> void:
	var p: Array = FOCUS[nm]
	t_target_h = float(p[0]) * (char_scale if nm != "botas" else 1.0)
	t_dist = p[1]; t_pitch = p[2]
	idle_t = 0
	if nm == "rosto":
		t_yaw = 0


func _demo(delta: float) -> void:
	demo_t += delta
	if demo_t < 1.5:
		return
	demo_t = 0
	demo_step = (demo_step + 1) % DEMO.size()
	var mv: String = DEMO[demo_step]
	f.pos = Vector2(0, 0.12); f.vel = Vector2.ZERO
	f.energy = 100
	match mv:
		"guard": f.set_state("idle")
		"victory": f.set_state("victory")
		"p1", "p2", "hp", "k1", "k2", "lk": f._start_attack(mv)
		_: f._start_special(mv)


func _process(delta: float) -> void:
	if f:
		f.inp.clear_presses()
		if demo:
			_demo(delta)
		f.step(delta)
		f.pos.x = 0; f.pos.y = maxf(f.pos.y, 0.12)
		f.position = Vector3(0, f.pos.y, 0)
		if not f.model.is_sprite:
			f.model.rotation_degrees.y = f.spin_angle
	idle_t += delta
	var flat: bool = f != null and f.model.is_sprite
	if flat:
		t_yaw = 0.0
	elif idle_t > 3.0 and not dragging:
		t_yaw += delta * 14.0
	yaw = lerpf(yaw, t_yaw, 1.0 - exp(-6.0 * delta))
	pitch = lerpf(pitch, t_pitch, 1.0 - exp(-6.0 * delta))
	dist = lerpf(dist, t_dist, 1.0 - exp(-5.0 * delta))
	target_h = lerpf(target_h, t_target_h, 1.0 - exp(-5.0 * delta))
	var y := deg_to_rad(yaw); var p := deg_to_rad(pitch)
	var tgt := Vector3(0, target_h, 0)
	cam.position = tgt + Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p)) * dist
	cam.look_at(tgt, Vector3.UP)
	cam.h_offset = 0.85 * clampf(dist / 5.0, 0.2, 1.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			touches[e.index] = e.position
		else:
			touches.erase(e.index)
		dragging = touches.size() > 0
		pinch_d = _pinch()
		idle_t = 0
	elif e is InputEventScreenDrag:
		touches[e.index] = e.position
		if touches.size() >= 2:
			var d := _pinch()
			if pinch_d > 0 and d > 0:
				t_dist = clampf(t_dist * pinch_d / d, 1.0, 6.0)
			pinch_d = d
		else:
			t_yaw -= e.relative.x * 0.35
			t_pitch = clampf(t_pitch + e.relative.y * 0.15, -5.0, 40.0)
		idle_t = 0
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: t_dist = clampf(t_dist * 0.9, 1.0, 6.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: t_dist = clampf(t_dist * 1.1, 1.0, 6.0)


func _pinch() -> float:
	if touches.size() < 2:
		return 0.0
	var k := touches.keys()
	return (touches[k[0]] as Vector2).distance_to(touches[k[1]])
