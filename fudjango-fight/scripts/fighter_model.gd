class_name FighterModel
extends Node3D
## Modelo 3D dos personagens, montado no próprio aparelho a partir de formas
## (nada é baixado). Fudjango usa sempre esta mesma função em todas as telas,
## garantindo aparência idêntica no menu, na galeria e na luta.

const CHAR_SHADER := preload("res://shaders/char.gdshader")
const CHAR2_SHADER := preload("res://shaders/char2.gdshader")

# aparência v2 (modelos orgânicos com esqueleto)
const V2_STYLE := {
	"fujango": {"stripe": Color(0.13, 0.13, 0.16), "freq": 6.5, "fur": 230.0, "len": 0.015},
	"carcara": {"stripe": Color(0.2, 0.11, 0.05), "freq": 12.0, "fur": 220.0, "len": 0.012},
	"mathias": {"stripe": Color(0.13, 0.13, 0.16), "freq": 6.0, "fur": 260.0, "len": 0.01, "cloth": Color(0.1, 0.22, 0.65)},
	"curumim": {"stripe": Color(0.3, 0.25, 0.2), "freq": 6.0, "fur": 200.0, "len": 0.014, "nostripe": true},
	"leo": {"stripe": Color(0.28, 0.3, 0.36), "freq": 4.0, "fur": 150.0, "len": 0.024},
	"gastao": {"stripe": Color(0.6, 0.6, 0.62), "freq": 6.0, "fur": 200.0, "len": 0.012, "nostripe": true},
}
const V2_SCALE := {"curumim": 0.9, "gastao": 0.86, "leo": 1.07}
const ARM_CANON := 35.0

var v2 := false
var skel: Skeleton3D
var bone_idx := {}       # junta -> índice do osso
var g_rest := {}         # junta -> Basis global de repouso
var l_rest := {}         # junta -> Basis local de repouso
var cur_q := {}          # junta -> Quaternion atual (espaço do modelo)
var skel_to_rig := Basis()
var v2_mats: Array[ShaderMaterial] = []
var hd := false
var canon := {}          # junta -> Quaternion que leva o osso da pose de repouso para a pose "neutra" do jogo
var hd_meshes: Array = []
# ---- modo 2D (desenho do pôster)
const SPRITE_SHADER := preload("res://shaders/sprite.gdshader")
var is_sprite := false
var body: Node3D
var quad: MeshInstance3D
var smat: ShaderMaterial
var shadow: MeshInstance3D
var art_face := 1
var sprite_h := 1.85
var sprite_w := 1.0
var spv := {"sx": 1.0, "sy": 1.0, "shear": 0.0, "rot": 0.0, "ox": 0.0, "oy": 0.0, "alpha": 1.0, "tint": 1.0}
var ghost_t := 0.0
var swoosh_done := false
var was_air := false
var prev_st := ""
var step_t := 0.0
var kd_landed := false
static var _swoosh_tex: ImageTexture
static var _shadow_tex: Texture2D
var ik_mode := 0           # 0 desligado, 1 só impede pé atravessar o chão, 2 também prende o pé no chão
var eyes_closed := false
var blink_t := 2.5
var blink_phase := -1.0
var face_cur := {"fist": 1.0, "jaw": 0.0, "brow": 0.0, "ears": 0.0}
const FACE_BONES := ["jaw", "lid_l", "lid_r", "brow_l", "brow_r", "ear_l", "ear_r"]
var flash_overlay: ShaderMaterial
const FLASH_SHADER := preload("res://shaders/flash_overlay.gdshader")
const HD_HEIGHT := 1.9   # altura alvo (m) até o topo da cabeça

# nomes de ossos aceitos (Mixamo, Meshy, Tripo, Blender/Rigify, Unreal)
const ALIASES := {
	"hips": ["hips", "pelvis", "hip", "root_hips"],
	"spine": ["spine", "spine01", "spine_01", "spine1", "chest"],
	"head": ["head"],
	"sh_l": ["leftarm", "upperarm_l", "l_upperarm", "upperarml", "leftupperarm", "arm_l", "l_arm", "upper_arm_l", "upperarm.l", "upper_arm.l"],
	"el_l": ["leftforearm", "lowerarm_l", "l_forearm", "forearm_l", "forearml", "leftlowerarm", "forearm.l", "lower_arm_l", "l_lowerarm"],
	"hip_l": ["leftupleg", "thigh_l", "l_thigh", "upperleg_l", "leftupperleg", "thigh.l", "l_upperleg", "upper_leg_l"],
	"kn_l": ["leftleg", "calf_l", "l_calf", "lowerleg_l", "leftlowerleg", "shin_l", "shin.l", "l_shin", "lower_leg_l", "l_lowerleg"],
}

var char_id := ""
var joints := {}          # nome -> Node3D
var rest := {}            # nome -> Vector3 (graus) pose base da montagem
var mats: Array[ShaderMaterial] = []
var tail_segments: Array[Node3D] = []
var tail_time := 0.0
var tail_energy := 1.0
var tail_lift := 0.0
var flash_amount := 0.0
var fx_nodes := {}


func build(id: String) -> void:
	char_id = id
	for c in get_children():
		c.queue_free()
	joints.clear(); rest.clear(); mats.clear(); tail_segments.clear()
	var r := Node3D.new(); r.name = "rig"; add_child(r)
	joints["rig"] = r
	var spr := "res://assets/sprites/%s.png" % id
	if ResourceLoader.exists(spr):
		_build_sprite(r, spr, id)
		return
	var hd := "res://assets/chars_hd/%s.glb" % id
	if ResourceLoader.exists(hd):
		_build_v2(r, hd, id, true)
		return
	var glb := "res://assets/chars/%s.glb" % id
	if ResourceLoader.exists(glb):
		_build_v2(r, glb, id)
		return
	if id == "carcara":
		_build_carcara(r)
	elif id == "mathias":
		_build_mathias(r)
	elif id == "curumim":
		_build_curumim(r)
	elif id == "leo":
		_build_leo(r)
	elif id == "gastao":
		_build_gastao(r)
	else:
		_build_fujango(r)
	for k in joints.keys():
		rest[k] = joints[k].rotation_degrees


# ------------------------------------------------------------------ 2D: desenho do pôster
func _build_sprite(rig: Node3D, path: String, id: String) -> void:
	is_sprite = true
	var tex: Texture2D = load(path)
	var d := CharDB.get_char(id)
	sprite_h = float(d.get("height", 1.85))
	art_face = int(d.get("face", 1))
	sprite_w = sprite_h * float(tex.get_width()) / float(tex.get_height())
	body = Node3D.new(); body.name = "body"; rig.add_child(body)
	quad = MeshInstance3D.new()
	var qm := QuadMesh.new(); qm.size = Vector2(sprite_w, sprite_h); qm.center_offset = Vector3(0, sprite_h * 0.5, 0)
	quad.mesh = qm
	smat = ShaderMaterial.new(); smat.shader = SPRITE_SHADER
	smat.set_shader_parameter("tex", tex)
	quad.material_override = smat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(quad)
	# sombra no chão
	shadow = MeshInstance3D.new()
	var sm := QuadMesh.new(); sm.size = Vector2(1.1, 0.45)
	shadow.mesh = sm
	var shm := StandardMaterial3D.new()
	shm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shm.albedo_texture = _get_shadow_tex()
	shm.albedo_color = Color(0, 0, 0, 0.55)
	shadow.material_override = shm
	shadow.rotation_degrees = Vector3(-90, 0, 0)
	shadow.position = Vector3(0, 0.015, 0)
	rig.add_child(shadow)
	_make_fx(rig)
	joints["rig"] = rig


static func _get_shadow_tex() -> Texture2D:
	if _shadow_tex == null:
		var gt := GradientTexture2D.new()
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5)
		var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0))
		gt.gradient = g; gt.width = 64; gt.height = 64
		_shadow_tex = gt
	return _shadow_tex


static func _get_swoosh_tex() -> ImageTexture:
	if _swoosh_tex == null:
		var w := 256; var h := 160
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var u := (float(x) / w - 0.15) * 1.6
				var v := (float(y) / h - 0.5) * 2.0
				var r := sqrt(u * u + v * v)
				var ring := 1.0 - clampf(absf(r - 0.85) / 0.13, 0, 1)
				var fade := clampf(u * 1.4 + 0.3, 0, 1) * clampf(1.0 - absf(v) * 0.6, 0, 1)
				var a := ring * fade
				img.set_pixel(x, y, Color(1, 1, 1, a))
		_swoosh_tex = ImageTexture.create_from_image(img)
	return _swoosh_tex


func _spawn_ghost(col: Color, life := 0.22) -> void:
	var g := MeshInstance3D.new()
	g.mesh = quad.mesh
	var gm: ShaderMaterial = smat.duplicate()
	gm.set_shader_parameter("ghost", 0.75)
	gm.set_shader_parameter("ghost_color", Vector3(col.r, col.g, col.b))
	gm.set_shader_parameter("alpha_mul", 0.45)
	g.material_override = gm
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var root: Node = get_parent().get_parent() if get_parent() and get_parent().get_parent() else get_tree().root
	root.add_child(g)
	g.global_transform = quad.global_transform
	g.position.z -= 0.05
	var tw := g.create_tween()
	tw.tween_method(func(a): gm.set_shader_parameter("alpha_mul", a), 0.45, 0.0, life)
	tw.tween_callback(g.queue_free)


func _dust_puff(n := 12, spread := 0.6, col := Color(0.85, 0.75, 0.6)) -> void:
	# nuvem de poeira nos pés (aterrissar, correr, cair no chão)
	var p := CPUParticles3D.new()
	p.one_shot = true; p.emitting = true; p.amount = n; p.lifetime = 0.55; p.explosiveness = 0.9
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(spread * 0.5, 0.05, 0.1)
	p.direction = Vector3(0, 1, 0); p.spread = 75; p.initial_velocity_min = 0.6; p.initial_velocity_max = 1.6
	p.gravity = Vector3(0, -1.5, 0); p.scale_amount_min = 0.6; p.scale_amount_max = 1.3
	var q := SphereMesh.new(); q.radius = 0.09; q.height = 0.18; q.radial_segments = 6; q.rings = 3
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(col.r, col.g, col.b, 0.55)
	q.material = m; p.mesh = q
	var cr := Curve.new(); cr.add_point(Vector2(0, 0.6)); cr.add_point(Vector2(0.3, 1.0)); cr.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = cr
	var root: Node = get_parent().get_parent() if get_parent() and get_parent().get_parent() else get_tree().root
	root.add_child(p)
	p.global_position = Vector3(global_position.x, 0.08, global_position.z + 0.1)
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


func _spawn_swoosh(f, height: float, size: float, up: bool) -> void:
	var s := MeshInstance3D.new()
	var qm := QuadMesh.new(); qm.size = Vector2(1.0, 0.62) * size
	s.mesh = qm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _get_swoosh_tex()
	var c: Color = f.data.get("color", Color.WHITE)
	m.albedo_color = Color(1, 1, 1, 0.95).lerp(c.lightened(0.4), 0.35)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	s.material_override = m
	var root := get_parent().get_parent()
	root.add_child(s)
	s.global_position = global_position + Vector3(f.facing * (sprite_w * 0.38 + 0.2), height, 0.12)
	s.rotation_degrees = Vector3(0, 0 if f.facing > 0 else 180, 35.0 if up else -8.0)
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "scale", Vector3.ONE * 1.35, 0.16)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.18)
	tw.chain().tween_callback(s.queue_free)


const MOVE_POWER := {"p1": 0.6, "p2": 0.8, "hp": 1.25, "k1": 0.95, "k2": 1.1, "lk": 0.8, "cp": 0.55, "jp": 0.6, "jk": 0.8}
const MOVE_HEIGHT := {"p1": 0.66, "p2": 0.66, "hp": 0.62, "k1": 0.42, "k2": 0.62, "lk": 0.1, "cp": 0.35, "jp": 0.5, "jk": 0.35}


## Anima o desenho conforme o estado do lutador (respirar, avançar no golpe, cair...).
func sprite_update(f, dt: float) -> void:
	var t: float = f.anim_t
	var st: String = f.state
	var tg := {"sx": 1.0, "sy": 1.0, "shear": 0.0, "rot": 0.0, "ox": 0.0, "oy": 0.0, "alpha": 1.0, "tint": 1.0}
	var speed := 14.0
	match st:
		"idle", "intro":
			var b := sin(t * 3.2)
			tg.sy = 1.0 + 0.014 * b; tg.sx = 1.0 - 0.008 * b
			tg.shear = 0.02 * sin(t * 1.6)
		"walk":
			if f.running:
				var r := absf(sin(t * 16.0))
				tg.shear = 0.15; tg.oy = r * 0.07; tg.sy = 1.0 - 0.035 * r; tg.sx = 1.02
				ghost_t -= dt
				if ghost_t <= 0:
					ghost_t = 0.07; _spawn_ghost(f.data.get("color", Color.WHITE), 0.18)
			else:
				var w := sin(t * 10.0)
				tg.oy = absf(w) * 0.045; tg.rot = w * 2.5; tg.shear = 0.04
		"jump":
			var v: float = f.vel.y
			tg.sy = 1.0 + clampf(v * 0.008, -0.06, 0.08); tg.sx = 1.0 - clampf(v * 0.006, -0.05, 0.05)
			tg.rot = clampf(-v * 1.2, -12, 12)
		"crouch":
			tg.sy = 0.74; tg.sx = 1.07; tg.shear = 0.05
		"block", "blockstun":
			tg.shear = -0.08; tg.sx = 0.96; tg.tint = 0.9
			if st == "blockstun":
				tg.ox = -0.04 + sin(t * 70.0) * 0.015
		"attack":
			var ph: float = f._phase()
			var pw: float = MOVE_POWER.get(f.cur_name, 0.8)
			var low: bool = f.cur_name in ["lk", "cp"]
			var kick: bool = f.cur_name in ["k1", "k2", "lk", "jk"]
			if low:
				tg.sy = 0.74; tg.sx = 1.07
			if ph < 1.0:
				tg.shear = -0.08 * ph * pw; tg.sy *= 1.0 - 0.04 * ph; tg.sx *= 1.0 + 0.02 * ph; tg.ox = -0.07 * ph * pw
				swoosh_done = false
			elif ph < 2.0:
				tg.shear = (0.1 if kick else 0.17) * pw; tg.ox = 0.24 * pw; tg.sx *= 1.05; tg.sy *= 0.98
				tg.rot = (-7.0 * pw) if f.cur_name == "k2" else (4.0 * pw if kick else 0.0)
				if not swoosh_done:
					swoosh_done = true
					_spawn_swoosh(f, sprite_h * float(MOVE_HEIGHT.get(f.cur_name, 0.6)), 0.8 + pw * 0.5, f.cur_name == "k2")
					if pw > 1.0:
						_spawn_ghost(f.data.get("color", Color.WHITE))
			else:
				var r := clampf(ph - 2.0, 0, 1)
				tg.shear = 0.12 * pw * (1.0 - r); tg.ox = 0.2 * pw * (1.0 - r)
			speed = 26.0
		"special":
			var kind: String = f.cur_atk.get("kind", "")
			var ph2: float = f._phase()
			tg.tint = 1.0 + 0.25 * sin(t * 30.0)
			match kind:
				"projectile":
					if ph2 < 1.0:
						tg.shear = -0.1 * ph2; tg.sy = 0.95
					else:
						tg.shear = 0.18; tg.ox = 0.15; tg.sx = 1.06
				"dash":
					tg.shear = 0.24; tg.sx = 1.08; tg.sy = 0.95
					ghost_t -= dt
					if ghost_t <= 0:
						ghost_t = 0.04; _spawn_ghost(f.data.get("color", Color.WHITE), 0.25)
				"spin":
					tg.sx = cos(deg_to_rad(f.spin_angle)); tg.oy = 0.12
					speed = 60.0
				"sweep":
					tg.sy = 0.7; tg.sx = 1.1; tg.shear = 0.22
			speed = maxf(speed, 24.0)
		"super":
			tg.tint = 1.2 + 0.3 * sin(t * 40.0)
			tg.shear = 0.18 if (f.super_step % 2 == 0) else 0.05
			tg.ox = 0.1; tg.sx = 1.06
			speed = 30.0
			ghost_t -= dt
			if ghost_t <= 0:
				ghost_t = 0.05; _spawn_ghost(Color(1, 0.5, 0.1), 0.2)
		"hitstun", "stagger", "superhit":
			var k := 1.0 - clampf(f.state_t / maxf(f.stun_t, 0.1), 0, 1)
			tg.shear = -0.2 * k; tg.ox = -0.06 * k + sin(t * 60.0) * 0.02 * k
			tg.sy = 1.0 - 0.04 * k
			speed = 30.0
		"knockdown":
			var down: bool = f.on_ground() and f.state_t > 0.2
			tg.rot = -88.0 if down else -45.0
			tg.oy = 0.0
			tg.tint = 0.85
			speed = 10.0
		"getup":
			var g := clampf(f.state_t / 0.35, 0, 1)
			tg.rot = -88.0 * (1.0 - g); tg.sy = 0.8 + 0.2 * g
			speed = 18.0
		"dodge":
			tg.alpha = 0.55; tg.sx = 0.94; tg.sy = 0.94
		"victory":
			tg.oy = absf(sin(t * 5.0)) * 0.14; tg.sy = 1.0 + 0.03 * sin(t * 10.0); tg.sx = 1.0 - 0.02 * sin(t * 10.0)
		"defeat":
			tg.sy = 0.86; tg.rot = 10.0; tg.tint = 0.6
			speed = 4.0
	# ---- impulsos instantâneos (dão "peso" aos movimentos)
	var air: bool = not f.on_ground()
	if was_air and not air and st != "knockdown":
		spv.sy = 0.8; spv.sx = 1.14
		_dust_puff(14, 0.7)
	was_air = air
	if st != prev_st:
		match st:
			"hitstun", "stagger":
				spv.sx = 0.9; spv.sy = 1.04; spv.shear = -0.38; spv.ox = -0.12
			"superhit":
				spv.sx = 0.85; spv.shear = -0.5
			"blockstun":
				spv.sx = 0.94; spv.ox = -0.08
			"attack", "special":
				spv.sy = 1.03
			"victory":
				_dust_puff(10, 0.5)
		if st == "knockdown":
			kd_landed = false
		prev_st = st
	if st == "knockdown" and f.on_ground() and f.state_t > 0.15 and not kd_landed:
		kd_landed = true
		spv.oy = 0.12
		_dust_puff(22, 1.4)
	if st == "walk" and f.running and not air:
		step_t -= dt
		if step_t <= 0:
			step_t = 0.16
			_dust_puff(5, 0.3)
	# respiração mais viva no idle e olhar desafiador
	if st in ["idle", "intro"]:
		tg.rot += sin(t * 1.3) * 1.2
		tg.oy += absf(sin(t * 1.6)) * 0.012
	# chutes com pulinho, socos fortes com avanço maior
	if st == "attack":
		var ph3: float = f._phase()
		if f.cur_name in ["k2", "jk"] and ph3 >= 1.0 and ph3 < 2.0:
			tg.oy += 0.05
		if f.cur_name in ["p2", "hp"] and ph3 >= 1.0 and ph3 < 2.0:
			tg.ox += 0.06; tg.sx *= 1.03
	var k2 := clampf(1.0 - exp(-speed * dt), 0, 1)
	for key in tg.keys():
		spv[key] = lerpf(spv[key], tg[key], k2)
	if st == "special" and f.cur_atk.get("kind", "") == "spin":
		spv.sx = tg.sx
	var fac: float = float(f.facing)
	body.scale = Vector3(spv.sx, spv.sy, 1.0)
	body.position = Vector3(spv.ox * fac, spv.oy, 0)
	body.rotation_degrees = Vector3(0, 0, -spv.rot * fac)
	smat.set_shader_parameter("shear", spv.shear * fac)
	smat.set_shader_parameter("flip", 1.0 if f.facing != art_face else 0.0)
	smat.set_shader_parameter("alpha_mul", spv.alpha)
	var tn: float = spv.tint
	smat.set_shader_parameter("tint", Vector3(tn, tn, tn))
	if shadow:
		var hgt: float = f.pos.y
		shadow.scale = Vector3.ONE * clampf(1.0 - hgt * 0.35, 0.4, 1.0) * (1.6 if st == "knockdown" and f.on_ground() else 1.0)
		shadow.global_position = Vector3(global_position.x, 0.015, global_position.z)
	rotation_degrees.y = 0.0


# ------------------------------------------------------------------ v2: modelo com esqueleto
func _build_v2(rig: Node3D, path: String, id: String, is_hd := false) -> void:
	v2 = true
	hd = is_hd
	var inst: Node3D = load(path).instantiate()
	rig.add_child(inst)
	rig.scale = Vector3.ONE * V2_SCALE.get(id, 1.0)
	skel = _find_skel(inst)
	var meshes := _find_meshes(inst)
	hd_meshes = meshes
	if hd:
		# modelo profissional: mantém materiais PBR e texturas do arquivo
		_fit_hd(inst, meshes)
		flash_overlay = ShaderMaterial.new()
		flash_overlay.shader = FLASH_SHADER
		for mi in meshes:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.layers = 1 | 2
	else:
		var st: Dictionary = V2_STYLE.get(id, V2_STYLE.fujango)
		var shells := 0
		if Game.settings.get("graphics", "normal") == "ultra":
			shells = 8
		elif Game.settings.get("graphics", "normal") == "normal":
			shells = 3
		var base := _v2_mat(st, 0.0)
		var prev := base
		for i in shells:
			var sm := _v2_mat(st, float(i + 1) / float(shells + 1))
			prev.next_pass = sm
			prev = sm
		for mi in meshes:
			mi.material_override = base
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.layers = 1 | 2
	if skel:
		var sk_basis := Basis()
		var n: Node = skel
		while n and n != rig:
			if n is Node3D:
				sk_basis = (n as Node3D).transform.basis * sk_basis
			n = n.get_parent()
		skel_to_rig = sk_basis.orthonormalized()
		var map := _map_bones(skel)
		for nm in map.keys():
			var b: int = map[nm]
			bone_idx[nm] = b
			g_rest[nm] = skel.get_bone_global_rest(b).basis.orthonormalized()
			l_rest[nm] = skel.get_bone_rest(b).basis.orthonormalized()
			cur_q[nm] = Quaternion.IDENTITY
			joints[nm] = skel
		_compute_canon()
	_make_fx(rig)
	joints["rig"] = rig


## Escala o modelo externo para a altura do jogo e apoia os pés no chão.
func _fit_hd(inst: Node3D, meshes: Array) -> void:
	var aabb := AABB()
	var first := true
	for mi in meshes:
		var m: MeshInstance3D = mi
		var t := _rel_xform(m, inst)
		var bb: AABB = t * m.get_aabb()
		aabb = bb if first else aabb.merge(bb)
		first = false
	if first or aabb.size.y < 0.001:
		return
	var k := HD_HEIGHT / aabb.size.y
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-aabb.get_center().x * k, -aabb.position.y * k, -aabb.get_center().z * k)


func _rel_xform(n: Node3D, top: Node3D) -> Transform3D:
	var t := Transform3D()
	var c: Node = n
	while c and c != top:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t


func _norm(nm: String) -> String:
	var s := nm.to_lower()
	for pre in ["mixamorig:", "mixamorig_", "mixamorig", "armature_", "bip01_", "bip001_", "def-", "def_"]:
		if s.begins_with(pre):
			s = s.substr(pre.length())
	return s.replace(" ", "").replace("-", "_")


## Encontra os ossos do esqueleto equivalentes às juntas do jogo.
func _map_bones(sk: Skeleton3D) -> Dictionary:
	var out := {}
	var names := {}
	for b in sk.get_bone_count():
		names[b] = _norm(sk.get_bone_name(b))
	# nomes próprios do jogo (modelos gerados aqui)
	var own := false
	for b in names:
		if sk.get_bone_name(b) == "sh_l":
			own = true
	if own:
		for b in names:
			out[sk.get_bone_name(b)] = b
		return out
	out.clear()
	for joint in ALIASES.keys():
		var cands: Array = ALIASES[joint]
		var b := _find_alias(names, cands)
		if b >= 0:
			out[joint] = b
		if joint.ends_with("_l"):
			var rj: String = joint.substr(0, joint.length() - 1) + "r"
			var rc := []
			for c in cands:
				rc.append(_to_right(String(c)))
			var rb := _find_alias(names, rc)
			if rb >= 0:
				out[rj] = rb
	# cauda (se existir)
	var tails := []
	for b in names:
		if String(names[b]).contains("tail"):
			tails.append(b)
	tails.sort()
	for i in tails.size():
		out["tail%d" % i] = tails[i]
	return out


func _to_right(c: String) -> String:
	if c.contains("left"):
		return c.replace("left", "right")
	if c.ends_with("_l"):
		return c.substr(0, c.length() - 2) + "_r"
	if c.ends_with(".l"):
		return c.substr(0, c.length() - 2) + ".r"
	if c.ends_with("l") and not c.ends_with("ll") and c.length() > 4 and (c.ends_with("arml") or c.ends_with("legl")):
		return c.substr(0, c.length() - 1) + "r"
	if c.begins_with("l_"):
		return "r_" + c.substr(2)
	return c


func _find_alias(names: Dictionary, cands: Array) -> int:
	for c in cands:
		for b in names:
			if names[b] == c:
				return b
	for c in cands:
		for b in names:
			var n: String = names[b]
			if n.ends_with(c) and not n.contains("twist") and not n.contains("end"):
				return b
	return -1


func _model_dir(from_bone: int, to_pos: Vector3) -> Vector3:
	var o := skel_to_rig * skel.get_bone_global_rest(from_bone).origin
	return (skel_to_rig * to_pos - o).normalized()


func _child_pos(b: int) -> Vector3:
	var ch := skel.get_bone_children(b)
	if ch.size() > 0:
		return skel.get_bone_global_rest(ch[0]).origin
	var g := skel.get_bone_global_rest(b)
	return g.origin + g.basis.y * 0.1


## Calcula a correção de pose: braços em T/A e pernas abertas viram "pendurados para baixo",
## que é a referência usada pelas poses de luta do jogo.
func _compute_canon() -> void:
	canon.clear()
	var down := Vector3(0, -1, 0)
	for side in ["l", "r"]:
		for pair in [["sh_", "el_"], ["hip_", "kn_"]]:
			var a: String = pair[0] + side
			var b: String = pair[1] + side
			if not bone_idx.has(a):
				continue
			var ta: Vector3 = skel.get_bone_global_rest(bone_idx[b]).origin if bone_idx.has(b) else _child_pos(bone_idx[a])
			var da := _model_dir(bone_idx[a], ta)
			canon[a] = Quaternion(da, down) if da.dot(down) < 0.9999 else Quaternion.IDENTITY
			if bone_idx.has(b):
				var db := _model_dir(bone_idx[b], _child_pos(bone_idx[b]))
				canon[b] = Quaternion(db, da) if db.dot(da) < 0.9999 else Quaternion.IDENTITY


func _v2_mat(st: Dictionary, shell: float) -> ShaderMaterial:
	var mt := ShaderMaterial.new()
	mt.shader = CHAR2_SHADER
	var c: Color = st.stripe
	mt.set_shader_parameter("stripe_color", Vector3(c.r, c.g, c.b))
	mt.set_shader_parameter("stripe_freq", st.freq)
	mt.set_shader_parameter("stripe_on", 0.0 if st.get("nostripe", false) else 1.0)
	if st.has("cloth"):
		var cc: Color = st.cloth
		mt.set_shader_parameter("cloth_stripe_color", Vector3(cc.r, cc.g, cc.b))
	mt.set_shader_parameter("fur_density", st.fur)
	mt.set_shader_parameter("shell_len", st.len)
	mt.set_shader_parameter("shell", shell)
	v2_mats.append(mt)
	return mt


func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r:
			return r
	return null


func _find_meshes(n: Node) -> Array:
	var out := []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out += _find_meshes(c)
	return out


func _set_bone(nm: String, q_model: Quaternion) -> void:
	# q_model: rotação no espaço do modelo (eixos alinhados ao corpo em repouso)
	var b: int = bone_idx[nm]
	var qs := Quaternion(skel_to_rig.inverse() * Basis(q_model) * skel_to_rig)
	var G: Basis = g_rest[nm]
	var L: Basis = l_rest[nm]
	var pose := L * G.inverse() * Basis(qs) * G
	skel.set_bone_pose_rotation(b, pose.get_rotation_quaternion())


func _apply_pose_v2(pose: Dictionary, k: float, dt: float) -> void:
	for nm in bone_idx.keys():
		if nm.begins_with("tail") or nm in FACE_BONES or (nm.length() == 5 and nm[0] == "f" and nm[3] == "_") or nm.begins_with("th"):
			continue
		var e: Vector3 = pose.get(nm, Vector3.ZERO)
		var q := Quaternion.from_euler(e * (PI / 180.0))
		if canon.has(nm):
			q = q * (canon[nm] as Quaternion)
		cur_q[nm] = (cur_q[nm] as Quaternion).slerp(q, k)
		_set_bone(nm, cur_q[nm])
	var rig: Node3D = joints["rig"]
	rig.position.y = lerpf(rig.position.y, pose.get("y", 0.0), k)
	rig.position.z = lerpf(rig.position.z, pose.get("z", 0.0), k)
	rig.rotation_degrees.x = lerpf(rig.rotation_degrees.x, pose.get("lay", 0.0), k)
	tail_time += dt * (2.0 + tail_energy * 4.0)
	tail_lift = lerpf(tail_lift, pose.get("tail", 0.0), k)
	var n := 0
	for i in 12:
		var tn := "tail%d" % i
		if not bone_idx.has(tn):
			break
		n += 1
	for i in n:
		var w := sin(tail_time - i * 0.6) * (5.0 + tail_energy * 8.0)
		var q := Quaternion.from_euler(Vector3(-tail_lift / maxf(1, n) * 0.8, 0, w) * (PI / 180.0))
		_set_bone("tail%d" % i, q)
	_apply_face(pose, k, dt)
	_foot_ik()


# ------------------------------------------------------------------ rosto, mãos e pés
func _q(x: float, y: float, z: float) -> Quaternion:
	return Quaternion.from_euler(Vector3(x, y, z) * (PI / 180.0))


func _apply_face(pose: Dictionary, k: float, dt: float) -> void:
	var defaults := {"fist": 1.0, "jaw": 0.0, "brow": 0.3, "ears": 0.0}
	for key in defaults.keys():
		face_cur[key] = lerpf(face_cur[key], float(pose.get(key, defaults[key])), clampf(k * 1.3, 0, 1))
	# piscar de olhos natural (a cada 2 a 5 segundos)
	blink_t -= dt
	var blink := 0.0
	if blink_t <= 0:
		blink_phase = 0.0
		blink_t = randf_range(2.0, 5.0)
	if blink_phase >= 0:
		blink_phase += dt
		blink = sin(clampf(blink_phase / 0.16, 0, 1) * PI)
		if blink_phase > 0.16:
			blink_phase = -1.0
	if eyes_closed:
		blink = 1.0
	var brow_deg: float = face_cur.brow * 14.0
	var ear_tw := sin(tail_time * 0.7) * 4.0
	for side in ["l", "r"]:
		var sg := 1.0 if side == "l" else -1.0
		if bone_idx.has("lid_" + side):
			_set_bone("lid_" + side, _q(62.0 * blink + (8.0 if face_cur.brow > 0.6 else 0.0), 0, 0))
		if bone_idx.has("brow_" + side):
			_set_bone("brow_" + side, _q(0, 0, sg * brow_deg))
		if bone_idx.has("ear_" + side):
			_set_bone("ear_" + side, _q(-float(face_cur.ears) + ear_tw * sg, 0, -sg * float(face_cur.ears) * 0.3))
		# dedos: punho fechado (curl em torno do eixo da palma)
		var curl: float = face_cur.fist
		for fi in 3:
			if bone_idx.has("f%d0_%s" % [fi, side]):
				_set_bone("f%d0_%s" % [fi, side], _q(0, 0, -sg * 80.0 * curl))
				_set_bone("f%d1_%s" % [fi, side], _q(0, 0, -sg * 95.0 * curl))
		if bone_idx.has("th0_" + side):
			_set_bone("th0_" + side, _q(-30.0 * curl, 0, -sg * 35.0 * curl))
			_set_bone("th1_" + side, _q(0, 0, -sg * 50.0 * curl))
	if bone_idx.has("jaw"):
		_set_bone("jaw", _q(float(face_cur.jaw), 0, 0))


func has_bones() -> bool:
	return skel != null and bone_idx.has("hips")


func body_scale() -> float:
	var r: Node3D = joints.get("rig")
	return r.scale.x if r else 1.0


func bone_world(nm: String) -> Vector3:
	if skel == null or not bone_idx.has(nm):
		return Vector3.INF
	return skel.global_transform * skel.get_bone_global_pose(bone_idx[nm]).origin


## IK de duas articulações nas pernas: o pé não atravessa o chão e fica apoiado.
func _foot_ik() -> void:
	if ik_mode == 0 or skel == null or not bone_idx.has("foot_l"):
		return
	var rig: Node3D = joints["rig"]
	if absf(rig.rotation_degrees.x) > 4.0:
		return
	var par := get_parent()
	var ground := (par as Node3D).global_position.y if par is Node3D else 0.0
	var ank_h := 0.09 * body_scale()
	var gt := skel.global_transform
	var inv := gt.affine_inverse()
	for side in ["l", "r"]:
		var hb: int = bone_idx["hip_" + side]
		var kb: int = bone_idx["kn_" + side]
		var fb: int = bone_idx["foot_" + side]
		var gH := skel.get_bone_global_pose(hb)
		var gK := skel.get_bone_global_pose(kb)
		var gF := skel.get_bone_global_pose(fb)
		var fw := gt * gF.origin
		var target_y := fw.y
		if fw.y < ground + ank_h:
			target_y = ground + ank_h
		elif ik_mode == 2 and fw.y < ground + ank_h + 0.06 * body_scale():
			target_y = ground + ank_h
		if absf(target_y - fw.y) < 0.002:
			continue
		var T := inv * Vector3(fw.x, target_y, fw.z)
		var H := gH.origin; var K := gK.origin; var F := gF.origin
		var a := H.distance_to(K); var b := K.distance_to(F)
		var d := T - H
		var dl := clampf(d.length(), absf(a - b) + 0.001, a + b - 0.001)
		var dir := d.normalized()
		var bend := (K - H) - dir * (K - H).dot(dir)
		if bend.length() < 1e-4:
			bend = Vector3(0, 0, 1)
		bend = bend.normalized()
		var cos_a := clampf((a * a + dl * dl - b * b) / (2.0 * a * dl), -1.0, 1.0)
		var K2 := H + dir * a * cos_a + bend * a * sqrt(1.0 - cos_a * cos_a)
		var T2 := H + dir * dl
		var r1 := Quaternion((K - H).normalized(), (K2 - H).normalized())
		var hip_g := Basis(r1) * gH.basis
		var parent_g := skel.get_bone_global_pose(skel.get_bone_parent(hb)).basis
		skel.set_bone_pose_rotation(hb, (parent_g.inverse() * hip_g).orthonormalized().get_rotation_quaternion())
		var v1 := r1 * (F - K)
		var r2 := Quaternion(v1.normalized(), (T2 - K2).normalized())
		var kn_g := Basis(r2) * Basis(r1) * gK.basis
		skel.set_bone_pose_rotation(kb, (hip_g.inverse() * kn_g).orthonormalized().get_rotation_quaternion())
		skel.set_bone_pose_rotation(fb, (kn_g.inverse() * gF.basis).orthonormalized().get_rotation_quaternion())


# ------------------------------------------------------------------ helpers
func m(col: Color, opts := {}) -> ShaderMaterial:
	var mt := ShaderMaterial.new()
	mt.shader = CHAR_SHADER
	mt.set_shader_parameter("albedo", Vector3(col.r, col.g, col.b))
	if opts.has("stripe"):
		var s: Color = opts.stripe
		mt.set_shader_parameter("stripe_color", Vector3(s.r, s.g, s.b))
		mt.set_shader_parameter("stripe_amount", opts.get("stripes", 1.0))
		mt.set_shader_parameter("stripe_freq", opts.get("freq", 7.0))
	if opts.has("belly"):
		var b: Color = opts.belly
		mt.set_shader_parameter("belly_color", Vector3(b.r, b.g, b.b))
		mt.set_shader_parameter("belly_amount", opts.get("belly_amount", 1.0))
	mt.set_shader_parameter("rough", opts.get("rough", 0.78))
	mt.set_shader_parameter("metal", opts.get("metal", 0.0))
	if opts.has("emit"):
		var e: Color = opts.emit
		mt.set_shader_parameter("emit", Vector3(e.r, e.g, e.b))
	mats.append(mt)
	return mt


func joint(parent: Node3D, nm: String, pos: Vector3, rot := Vector3.ZERO) -> Node3D:
	var j := Node3D.new()
	j.name = nm
	j.position = pos
	j.rotation_degrees = rot
	parent.add_child(j)
	joints[nm] = j
	return j


func part(parent: Node3D, mesh: Mesh, mat: Material, pos := Vector3.ZERO, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi


static func cap(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new(); c.radius = r; c.height = max(h, r * 2.0 + 0.001)
	c.radial_segments = 14; c.rings = 6
	return c


static func sph(r: float) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0
	s.radial_segments = 16; s.rings = 8
	return s


static func cyl(top: float, bot: float, h: float, seg := 16) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = top; c.bottom_radius = bot; c.height = h
	c.radial_segments = seg; c.rings = 1
	return c


static func box(sx: float, sy: float, sz: float) -> BoxMesh:
	var b := BoxMesh.new(); b.size = Vector3(sx, sy, sz)
	return b


static func torus(inner: float, outer: float) -> TorusMesh:
	var t := TorusMesh.new(); t.inner_radius = inner; t.outer_radius = outer
	t.rings = 18; t.ring_segments = 8
	return t


## Extrude um polígono 2D (no plano XY) com espessura em Z.
static func extrude(points: PackedVector2Array, depth: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(points)
	var hz := depth * 0.5
	for side in [1.0, -1.0]:
		st.set_normal(Vector3(0, 0, side))
		for i in range(0, tris.size(), 3):
			var idx := [tris[i], tris[i + 1], tris[i + 2]]
			if side < 0:
				idx = [tris[i], tris[i + 2], tris[i + 1]]
			for k in idx:
				var p: Vector2 = points[k]
				st.add_vertex(Vector3(p.x, p.y, hz * side))
	var n := points.size()
	for i in n:
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % n]
		var e := (b - a).normalized()
		var nor := Vector3(e.y, -e.x, 0)
		st.set_normal(nor)
		st.add_vertex(Vector3(a.x, a.y, hz)); st.add_vertex(Vector3(b.x, b.y, -hz)); st.add_vertex(Vector3(b.x, b.y, hz))
		st.add_vertex(Vector3(a.x, a.y, hz)); st.add_vertex(Vector3(a.x, a.y, -hz)); st.add_vertex(Vector3(b.x, b.y, -hz))
	return st.commit()


static func star_points(r_out: float, r_in: float, n := 5) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n * 2:
		var a := PI / 2.0 + i * PI / n
		var r := r_out if i % 2 == 0 else r_in
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


static func half_moon(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 17:
		var a := PI * i / 16.0
		pts.append(Vector2(cos(a) * r, sin(a) * r * 0.75))
	return pts


# ------------------------------------------------------------------ FUDJANGO
func _build_fujango(rig: Node3D) -> void:
	var gray := Color(0.46, 0.47, 0.5)
	var dark := Color(0.16, 0.16, 0.19)
	var fur := m(gray, {"stripe": dark, "stripes": 1.0, "freq": 6.5})
	var fur_body := m(gray, {"stripe": dark, "stripes": 1.0, "freq": 5.0, "belly": Color(0.72, 0.72, 0.74), "belly_amount": 0.7})
	var fur_head := m(gray, {"stripe": dark, "stripes": 0.9, "freq": 8.0})
	var fur_light := m(Color(0.86, 0.86, 0.88))
	var leather := m(Color(0.48, 0.27, 0.11), {"rough": 0.55})
	var leather_dark := m(Color(0.27, 0.14, 0.06), {"rough": 0.5})
	var tan := m(Color(0.78, 0.57, 0.3))
	var red := m(Color(0.82, 0.07, 0.05), {"rough": 0.6})
	var gold := m(Color(0.98, 0.76, 0.2), {"metal": 0.6, "rough": 0.3, "emit": Color(0.15, 0.1, 0.0)})
	var eye := m(Color(0.25, 0.85, 0.3), {"emit": Color(0.06, 0.35, 0.08), "rough": 0.2})
	var black := m(Color(0.02, 0.02, 0.02), {"rough": 0.3})
	var white := m(Color(1, 1, 1), {"emit": Color(0.6, 0.6, 0.6)})
	var pink := m(Color(0.95, 0.55, 0.62))
	var cactus := m(Color(0.18, 0.62, 0.26), {"emit": Color(0.02, 0.1, 0.02)})

	var hips := joint(rig, "hips", Vector3(0, 0.95, 0))
	part(hips, cap(0.2, 0.52), fur, Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.85))
	# cinturão com símbolo de cacto
	part(hips, cyl(0.235, 0.235, 0.1, 20), leather_dark, Vector3(0, 0.07, 0), Vector3.ZERO, Vector3(1, 1, 0.88))
	part(hips, box(0.15, 0.12, 0.03), gold, Vector3(0, 0.07, 0.205))
	part(hips, box(0.028, 0.085, 0.012), cactus, Vector3(0, 0.066, 0.224))
	part(hips, box(0.06, 0.014, 0.012), cactus, Vector3(0, 0.065, 0.224))
	part(hips, box(0.014, 0.035, 0.012), cactus, Vector3(-0.03, 0.078, 0.224))
	part(hips, box(0.014, 0.03, 0.012), cactus, Vector3(0.03, 0.082, 0.224))

	var spine := joint(hips, "spine", Vector3(0, 0.1, 0))
	part(spine, cap(0.25, 0.68), fur_body, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.05, 1, 0.82))
	# lenço vermelho
	part(spine, torus(0.12, 0.21), red, Vector3(0, 0.6, 0.0), Vector3(8, 0, 0), Vector3(1, 0.7, 0.9))
	var tri := PackedVector2Array([Vector2(-0.13, 0.0), Vector2(0.13, 0.0), Vector2(0.0, -0.2)])
	part(spine, extrude(tri, 0.03), red, Vector3(0, 0.57, 0.19), Vector3(-12, 0, 0))
	part(spine, sph(0.035), red, Vector3(0, 0.58, 0.2))

	var head := joint(spine, "head", Vector3(0, 0.66, 0))
	part(head, sph(0.27), fur_head, Vector3(0, 0.18, 0), Vector3.ZERO, Vector3(1.12, 0.95, 1.0))
	part(head, sph(0.11), fur_light, Vector3(0, 0.1, 0.2), Vector3.ZERO, Vector3(1.35, 0.8, 0.85))
	part(head, sph(0.036), pink, Vector3(0, 0.155, 0.29), Vector3.ZERO, Vector3(1.2, 0.8, 1))
	part(head, box(0.05, 0.012, 0.01), black, Vector3(0, 0.075, 0.29))
	for s in [-1.0, 1.0]:
		part(head, sph(0.072), eye, Vector3(s * 0.105, 0.23, 0.2), Vector3.ZERO, Vector3(1.0, 1.15, 0.6))
		part(head, sph(0.03), black, Vector3(s * 0.105, 0.23, 0.238), Vector3.ZERO, Vector3(0.45, 1.6, 0.4))
		part(head, sph(0.014), white, Vector3(s * 0.105 + 0.022, 0.265, 0.243))
		part(head, box(0.1, 0.022, 0.02), black, Vector3(s * 0.11, 0.315, 0.22), Vector3(0, 0, -s * 16.0))
		# orelhas atravessando o chapéu
		part(head, cyl(0.0, 0.085, 0.2, 10), fur, Vector3(s * 0.2, 0.42, -0.02), Vector3(0, 0, -s * 28.0))
		part(head, cyl(0.0, 0.05, 0.13, 8), pink, Vector3(s * 0.195, 0.41, 0.025), Vector3(0, 0, -s * 28.0))
		# bigodes
		for k in [-1.0, 1.0]:
			part(head, cyl(0.005, 0.005, 0.24, 4), white, Vector3(s * 0.2, 0.11 + k * 0.018, 0.23), Vector3(0, k * 8.0, 90 + s * k * 8.0))
	# chapéu de couro nordestino (meia-lua com estrela)
	var hat := joint(head, "hat", Vector3(0, 0.4, 0.0), Vector3(-6, 0, 0))
	part(hat, cyl(0.42, 0.42, 0.025, 24), leather, Vector3.ZERO)
	part(hat, cyl(0.19, 0.24, 0.18, 20), leather, Vector3(0, 0.1, 0))
	part(hat, cyl(0.245, 0.245, 0.045, 20), leather_dark, Vector3(0, 0.035, 0))
	part(hat, extrude(half_moon(0.36), 0.025), leather, Vector3(0, 0.0, 0.215), Vector3(-6, 0, 0))
	part(hat, extrude(half_moon(0.31), 0.03), tan, Vector3(0, 0.0, 0.21), Vector3(-6, 0, 0), Vector3(1, 0.98, 1))
	part(hat, extrude(half_moon(0.31), 0.025), leather, Vector3(0, 0.0, -0.17), Vector3(14, 0, 0))
	part(hat, extrude(star_points(0.08, 0.035), 0.02), gold, Vector3(0, 0.12, 0.235), Vector3(-6, 0, 0))
	for i in 6:
		var a := TAU * i / 6.0
		part(hat, sph(0.018), gold, Vector3(sin(a) * 0.36, 0.015, cos(a) * 0.36))

	for s in [-1.0, 1.0]:
		var side := "l" if s > 0 else "r"
		var sh := joint(spine, "sh_" + side, Vector3(s * 0.3, 0.5, 0))
		part(sh, sph(0.1), fur, Vector3.ZERO)
		part(sh, cap(0.085, 0.38), fur, Vector3(0, -0.16, 0))
		var el := joint(sh, "el_" + side, Vector3(0, -0.32, 0))
		part(el, cap(0.078, 0.34), fur, Vector3(0, -0.14, 0))
		part(el, cyl(0.09, 0.09, 0.07), leather, Vector3(0, -0.22, 0))
		part(el, sph(0.095), fur_light, Vector3(0, -0.31, 0), Vector3.ZERO, Vector3(1, 0.9, 1.1))
		var hip := joint(hips, "hip_" + side, Vector3(s * 0.13, -0.04, 0))
		part(hip, cap(0.105, 0.44), fur, Vector3(0, -0.2, 0))
		var kn := joint(hip, "kn_" + side, Vector3(0, -0.42, 0))
		part(kn, cyl(0.1, 0.11, 0.38), leather, Vector3(0, -0.2, 0))
		part(kn, cyl(0.13, 0.125, 0.09), tan, Vector3(0, -0.02, 0))
		part(kn, cap(0.095, 0.32), leather, Vector3(0, -0.41, 0.07), Vector3(90, 0, 0))
		part(kn, box(0.18, 0.035, 0.32), leather_dark, Vector3(0, -0.485, 0.07))
		part(kn, sph(0.02), gold, Vector3(s * 0.105, -0.12, 0.0))

	# cauda listrada (anéis alternados)
	var t := joint(hips, "tail", Vector3(0, 0.02, -0.2), Vector3(-55, 0, 0))
	var parent: Node3D = t
	for i in 8:
		var seg := joint(parent, "tail%d" % i, Vector3(0, 0.0 if i == 0 else 0.1, 0))
		var rr := 0.055 - i * 0.003
		var mat := fur_light if i == 7 else (m(dark) if i % 2 == 1 else fur)
		if i == 7:
			mat = m(dark)
		part(seg, cap(rr, 0.13), mat, Vector3(0, 0.05, 0))
		tail_segments.append(seg)
		parent = seg

	# efeitos (escondidos) usados pelos golpes
	_make_fx(rig)


# ------------------------------------------------------------------ CARCARÁ
func _build_carcara(rig: Node3D) -> void:
	var brown := Color(0.42, 0.26, 0.13)
	var feather := m(brown, {"stripe": Color(0.22, 0.13, 0.06), "stripes": 0.8, "freq": 9.0})
	var cream := m(Color(0.93, 0.86, 0.72), {"stripe": Color(0.5, 0.35, 0.2), "stripes": 0.55, "freq": 12.0})
	var cream_plain := m(Color(0.95, 0.9, 0.8))
	var cap_black := m(Color(0.07, 0.06, 0.05), {"rough": 0.4})
	var beak := m(Color(0.75, 0.72, 0.6), {"rough": 0.3})
	var beak_base := m(Color(0.95, 0.6, 0.12))
	var face_red := m(Color(0.95, 0.35, 0.12))
	var eye := m(Color(0.9, 0.62, 0.1), {"emit": Color(0.25, 0.12, 0.0), "rough": 0.2})
	var black := m(Color(0.02, 0.02, 0.02))
	var white := m(Color(1, 1, 1), {"emit": Color(0.6, 0.6, 0.6)})
	var gibao := m(Color(0.36, 0.19, 0.08), {"rough": 0.5})
	var gibao_trim := m(Color(0.8, 0.6, 0.32))
	var jeans := m(Color(0.17, 0.24, 0.42), {"rough": 0.9})
	var leg_yellow := m(Color(0.95, 0.78, 0.25), {"stripe": Color(0.7, 0.5, 0.12), "stripes": 0.5, "freq": 22.0})
	var claw := m(Color(0.12, 0.1, 0.08), {"rough": 0.3})
	var silver := m(Color(0.85, 0.85, 0.9), {"metal": 0.8, "rough": 0.25})

	var hips := joint(rig, "hips", Vector3(0, 0.95, 0))
	part(hips, cap(0.21, 0.5), jeans, Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.85))
	part(hips, cyl(0.235, 0.235, 0.09, 20), black, Vector3(0, 0.08, 0), Vector3.ZERO, Vector3(1, 1, 0.88))
	part(hips, extrude(star_points(0.06, 0.03, 4), 0.02), silver, Vector3(0, 0.08, 0.21))

	var spine := joint(hips, "spine", Vector3(0, 0.1, 0))
	part(spine, cap(0.26, 0.7), gibao, Vector3(0, 0.3, -0.01), Vector3.ZERO, Vector3(1.08, 1, 0.86))
	part(spine, sph(0.2), cream, Vector3(0, 0.33, 0.12), Vector3.ZERO, Vector3(0.9, 1.35, 0.6))
	for s in [-1.0, 1.0]:
		part(spine, box(0.03, 0.52, 0.03), gibao_trim, Vector3(s * 0.15, 0.32, 0.2), Vector3(0, 0, s * 8.0))
	part(spine, torus(0.14, 0.2), gibao_trim, Vector3(0, 0.6, 0), Vector3(8, 0, 0), Vector3(1, 0.6, 0.9))

	var head := joint(spine, "head", Vector3(0, 0.66, 0))
	part(head, sph(0.25), cream_plain, Vector3(0, 0.18, 0), Vector3.ZERO, Vector3(1.0, 1.0, 1.05))
	part(head, sph(0.255), cap_black, Vector3(0, 0.27, -0.02), Vector3.ZERO, Vector3(1.02, 0.6, 1.04))
	for i in 4:
		var c := part(head, cyl(0.0, 0.06, 0.24, 6), cap_black, Vector3(0, 0.38 - i * 0.04, -0.12 - i * 0.05), Vector3(-120 + i * 12, 0, 0))
		c.scale = Vector3(0.6, 1, 1.4)
	part(head, cyl(0.0, 0.075, 0.24, 10), beak, Vector3(0, 0.13, 0.33), Vector3(80, 0, 0))
	part(head, sph(0.06), beak_base, Vector3(0, 0.15, 0.22), Vector3.ZERO, Vector3(1.4, 1, 1))
	part(head, sph(0.03), black, Vector3(0, 0.08, 0.43))
	for s in [-1.0, 1.0]:
		part(head, sph(0.07), face_red, Vector3(s * 0.1, 0.16, 0.18), Vector3.ZERO, Vector3(1, 0.8, 0.6))
		part(head, sph(0.058), eye, Vector3(s * 0.11, 0.23, 0.19), Vector3.ZERO, Vector3(1, 1, 0.6))
		part(head, sph(0.028), black, Vector3(s * 0.11, 0.23, 0.225))
		part(head, sph(0.011), white, Vector3(s * 0.11 + 0.015, 0.25, 0.233))
		part(head, box(0.12, 0.03, 0.03), cap_black, Vector3(s * 0.11, 0.3, 0.19), Vector3(0, 0, -s * 22.0))

	for s in [-1.0, 1.0]:
		var side := "l" if s > 0 else "r"
		var sh := joint(spine, "sh_" + side, Vector3(s * 0.31, 0.5, 0))
		part(sh, sph(0.11), gibao, Vector3.ZERO)
		part(sh, cap(0.09, 0.38), gibao, Vector3(0, -0.16, 0))
		var el := joint(sh, "el_" + side, Vector3(0, -0.32, 0))
		part(el, cap(0.075, 0.32), feather, Vector3(0, -0.14, 0))
		for k in 4:
			var f := part(el, box(0.03, 0.34 - k * 0.04, 0.09), feather, Vector3(s * 0.04, -0.12 - k * 0.02, -0.06 - k * 0.04), Vector3(20 + k * 8, 0, 0))
			f.scale = Vector3(1, 1, 1)
		part(el, sph(0.07), leg_yellow, Vector3(0, -0.3, 0))
		for k in 3:
			part(el, cyl(0.0, 0.018, 0.09, 6), claw, Vector3((k - 1) * 0.035, -0.38, 0.03), Vector3(10, 0, 0))
		var hip := joint(hips, "hip_" + side, Vector3(s * 0.13, -0.04, 0))
		part(hip, cap(0.11, 0.44), jeans, Vector3(0, -0.2, 0))
		var kn := joint(hip, "kn_" + side, Vector3(0, -0.42, 0))
		part(kn, cyl(0.12, 0.11, 0.12), jeans, Vector3(0, -0.04, 0))
		part(kn, cyl(0.055, 0.06, 0.4), leg_yellow, Vector3(0, -0.24, 0))
		for k in 3:
			part(kn, cyl(0.025, 0.03, 0.2, 6), leg_yellow, Vector3((k - 1) * 0.06, -0.46, 0.09), Vector3(80, (k - 1) * 18.0, 0))
			part(kn, cyl(0.0, 0.024, 0.07, 6), claw, Vector3((k - 1) * 0.085, -0.47, 0.2), Vector3(110, 0, 0))
		part(kn, cyl(0.02, 0.025, 0.14, 6), leg_yellow, Vector3(0, -0.46, -0.07), Vector3(-80, 0, 0))

	var t := joint(hips, "tail", Vector3(0, 0.05, -0.2), Vector3(-60, 0, 0))
	var parent: Node3D = t
	for i in 3:
		var seg := joint(parent, "tail%d" % i, Vector3(0, 0.0 if i == 0 else 0.12, 0))
		tail_segments.append(seg)
		parent = seg
	for k in 5:
		var a := (k - 2) * 14.0
		part(tail_segments[0], box(0.1, 0.5, 0.025), feather, Vector3(sin(deg_to_rad(a)) * 0.1, 0.22, 0), Vector3(0, 0, -a))
	_make_fx(rig)


# ------------------------------------------------------------------ MATHIAS
func _build_mathias(rig: Node3D) -> void:
	var skin := m(Color(0.86, 0.64, 0.48))
	var beard := m(Color(0.25, 0.15, 0.08), {"rough": 0.9})
	var shirt := m(Color(0.95, 0.95, 0.95), {"stripe": Color(0.12, 0.25, 0.7), "stripes": 1.0, "freq": 9.0})
	var apron := m(Color(0.9, 0.84, 0.7))
	var pants := m(Color(0.32, 0.24, 0.18), {"rough": 0.9})
	var shoe := m(Color(0.12, 0.08, 0.06), {"rough": 0.4})
	var beret := m(Color(0.75, 0.08, 0.12))
	var wood := m(Color(0.6, 0.38, 0.18), {"rough": 0.5})
	var silver := m(Color(0.85, 0.85, 0.9), {"metal": 0.8, "rough": 0.25})
	var black := m(Color(0.03, 0.03, 0.03))
	var white := m(Color(1, 1, 1), {"emit": Color(0.6, 0.6, 0.6)})
	var eye := m(Color(0.35, 0.22, 0.1))
	var paints := [Color(0.95, 0.15, 0.15), Color(0.15, 0.45, 0.95), Color(1.0, 0.85, 0.1), Color(0.15, 0.75, 0.3), Color(0.7, 0.2, 0.8)]
	var paint_m := []
	for c in paints:
		paint_m.append(m(c, {"emit": c * 0.15, "rough": 0.3}))

	var hips := joint(rig, "hips", Vector3(0, 0.97, 0))
	part(hips, cap(0.21, 0.52), pants, Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.85))
	var spine := joint(hips, "spine", Vector3(0, 0.1, 0))
	part(spine, cap(0.25, 0.68), shirt, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.05, 1, 0.8))
	# avental manchado de tinta
	part(spine, box(0.4, 0.62, 0.03), apron, Vector3(0, 0.15, 0.2))
	part(hips, box(0.42, 0.4, 0.03), apron, Vector3(0, -0.12, 0.21))
	var splats := [Vector3(-0.1, 0.25, 0.22), Vector3(0.12, 0.05, 0.22), Vector3(0.05, 0.35, 0.22), Vector3(-0.08, -0.05, 0.22)]
	for i in splats.size():
		part(spine, sph(0.04 + 0.01 * i), paint_m[i % paint_m.size()], splats[i], Vector3.ZERO, Vector3(1.2, 1, 0.2))
	part(hips, sph(0.05), paint_m[4], Vector3(0.08, -0.15, 0.23), Vector3.ZERO, Vector3(1.3, 1, 0.2))
	part(spine, cyl(0.12, 0.13, 0.12), skin, Vector3(0, 0.66, 0))

	var head := joint(spine, "head", Vector3(0, 0.68, 0))
	part(head, sph(0.23), skin, Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(0.95, 1.1, 1.0))
	part(head, sph(0.2), beard, Vector3(0, 0.08, 0.06), Vector3.ZERO, Vector3(1.05, 0.9, 0.95))
	part(head, sph(0.05), skin, Vector3(0, 0.2, 0.23), Vector3.ZERO, Vector3(0.8, 1.1, 1))
	part(head, box(0.16, 0.035, 0.03), beard, Vector3(0, 0.15, 0.22))
	for s in [-1.0, 1.0]:
		part(head, sph(0.042), white, Vector3(s * 0.085, 0.27, 0.19), Vector3.ZERO, Vector3(1, 0.85, 0.6))
		part(head, sph(0.022), eye, Vector3(s * 0.085, 0.27, 0.215))
		part(head, box(0.09, 0.022, 0.02), beard, Vector3(s * 0.09, 0.33, 0.21), Vector3(0, 0, s * 10.0))
		part(head, sph(0.045), skin, Vector3(s * 0.22, 0.22, 0), Vector3.ZERO, Vector3(0.5, 1, 0.8))
	var hat := joint(head, "hat", Vector3(0, 0.38, 0), Vector3(0, 0, -12))
	part(hat, sph(0.26), beret, Vector3(0.03, 0.02, 0), Vector3.ZERO, Vector3(1.1, 0.35, 1.05))
	part(hat, cyl(0.01, 0.015, 0.06, 6), beret, Vector3(0.03, 0.11, 0))

	for s in [-1.0, 1.0]:
		var side := "l" if s > 0 else "r"
		var sh := joint(spine, "sh_" + side, Vector3(s * 0.31, 0.5, 0))
		part(sh, sph(0.1), shirt, Vector3.ZERO)
		part(sh, cap(0.085, 0.38), shirt, Vector3(0, -0.16, 0))
		var el := joint(sh, "el_" + side, Vector3(0, -0.32, 0))
		part(el, cap(0.072, 0.32), skin, Vector3(0, -0.14, 0))
		part(el, sph(0.08), skin, Vector3(0, -0.3, 0))
		if side == "r":
			# pincel gigante
			var brush := Node3D.new(); brush.name = "brush"
			el.add_child(brush)
			brush.position = Vector3(0, -0.3, 0.05)
			brush.rotation_degrees = Vector3(90, 0, 0)
			part(brush, cyl(0.025, 0.03, 0.9, 8), wood, Vector3(0, 0.15, 0))
			part(brush, cyl(0.045, 0.035, 0.1, 10), silver, Vector3(0, 0.62, 0))
			part(brush, cyl(0.05, 0.065, 0.16, 10), m(Color(0.9, 0.85, 0.7)), Vector3(0, 0.74, 0))
			part(brush, cyl(0.0, 0.05, 0.1, 10), paint_m[1], Vector3(0, 0.87, 0))
		var hip := joint(hips, "hip_" + side, Vector3(s * 0.13, -0.04, 0))
		part(hip, cap(0.11, 0.44), pants, Vector3(0, -0.2, 0))
		var kn := joint(hip, "kn_" + side, Vector3(0, -0.42, 0))
		part(kn, cap(0.095, 0.42), pants, Vector3(0, -0.2, 0))
		part(kn, cap(0.09, 0.3), shoe, Vector3(0, -0.44, 0.07), Vector3(90, 0, 0))
		part(kn, sph(0.03), paint_m[(2 if s > 0 else 3)], Vector3(s * 0.05, -0.15, 0.09), Vector3.ZERO, Vector3(1.2, 1, 0.3))
	var t := joint(hips, "tail", Vector3(0, 0, -0.2))
	tail_segments.append(joint(t, "tail0", Vector3.ZERO))
	_make_fx(rig)


# ------------------------------------------------------------------ CURUMIM (cara de rato)
func _build_curumim(rig: Node3D) -> void:
	rig.scale = Vector3.ONE * 0.88
	var fur := m(Color(0.55, 0.47, 0.42), {"stripe": Color(0.45, 0.38, 0.34), "stripes": 0.3, "freq": 10.0})
	var fur_body := m(Color(0.55, 0.47, 0.42), {"belly": Color(0.85, 0.8, 0.75), "belly_amount": 0.9})
	var pink := m(Color(0.95, 0.6, 0.65))
	var vest := m(Color(0.15, 0.6, 0.3))
	var shorts := m(Color(0.95, 0.5, 0.12), {"rough": 0.9})
	var black := m(Color(0.02, 0.02, 0.02), {"rough": 0.2})
	var white := m(Color(1, 1, 1), {"emit": Color(0.6, 0.6, 0.6)})
	var tooth := m(Color(1.0, 0.98, 0.85))
	var wood := m(Color(0.55, 0.35, 0.16))
	var cap_m := m(Color(0.95, 0.85, 0.15))

	var hips := joint(rig, "hips", Vector3(0, 0.95, 0))
	part(hips, cap(0.21, 0.5), shorts, Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.85))
	# estilingue no bolso de trás
	var sl := Node3D.new(); hips.add_child(sl); sl.position = Vector3(0.1, 0.1, -0.2); sl.rotation_degrees = Vector3(-20, 0, 15)
	part(sl, cyl(0.015, 0.015, 0.16, 6), wood, Vector3(0, 0.0, 0))
	part(sl, cyl(0.012, 0.012, 0.12, 6), wood, Vector3(0.04, 0.12, 0), Vector3(0, 0, -25))
	part(sl, cyl(0.012, 0.012, 0.12, 6), wood, Vector3(-0.04, 0.12, 0), Vector3(0, 0, 25))
	var spine := joint(hips, "spine", Vector3(0, 0.1, 0))
	part(spine, cap(0.24, 0.66), fur_body, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.0, 1, 0.82))
	for s in [-1.0, 1.0]:
		part(spine, box(0.14, 0.55, 0.36), vest, Vector3(s * 0.15, 0.3, 0), Vector3(0, 0, s * -6.0))

	var head := joint(spine, "head", Vector3(0, 0.64, 0))
	part(head, sph(0.24), fur, Vector3(0, 0.17, 0), Vector3.ZERO, Vector3(1.0, 0.95, 1.05))
	part(head, cyl(0.06, 0.17, 0.32, 14), fur, Vector3(0, 0.12, 0.28), Vector3(90, 0, 0))
	part(head, sph(0.05), pink, Vector3(0, 0.13, 0.45))
	for s in [-1.0, 1.0]:
		part(head, box(0.035, 0.06, 0.02), tooth, Vector3(s * 0.02, 0.04, 0.38))
		part(head, sph(0.045), black, Vector3(s * 0.11, 0.25, 0.18), Vector3.ZERO, Vector3(1, 1.2, 0.7))
		part(head, sph(0.014), white, Vector3(s * 0.11 + 0.015, 0.27, 0.21))
		# orelhas grandes e redondas
		part(head, cyl(0.17, 0.17, 0.03, 18), fur, Vector3(s * 0.2, 0.4, -0.05), Vector3(90, s * -25.0, 0))
		part(head, cyl(0.12, 0.12, 0.032, 18), pink, Vector3(s * 0.205, 0.4, -0.04), Vector3(90, s * -25.0, 0))
		for k in [-1.0, 1.0]:
			part(head, cyl(0.004, 0.004, 0.26, 4), white, Vector3(s * 0.14, 0.14 + k * 0.02, 0.38), Vector3(0, k * 8.0, 90 + s * k * 10.0))
	var hat := joint(head, "hat", Vector3(0, 0.36, -0.02), Vector3(0, 180, 0))
	part(hat, sph(0.2), cap_m, Vector3(0, 0, 0), Vector3.ZERO, Vector3(1.05, 0.5, 1.05))
	part(hat, cyl(0.15, 0.15, 0.02, 14), cap_m, Vector3(0, -0.04, 0.17), Vector3(-5, 0, 0), Vector3(1, 1, 0.8))

	for s in [-1.0, 1.0]:
		var side := "l" if s > 0 else "r"
		var sh := joint(spine, "sh_" + side, Vector3(s * 0.29, 0.5, 0))
		part(sh, sph(0.09), fur, Vector3.ZERO)
		part(sh, cap(0.075, 0.36), fur, Vector3(0, -0.16, 0))
		var el := joint(sh, "el_" + side, Vector3(0, -0.32, 0))
		part(el, cap(0.068, 0.32), fur, Vector3(0, -0.14, 0))
		part(el, sph(0.075), pink, Vector3(0, -0.3, 0))
		var hip := joint(hips, "hip_" + side, Vector3(s * 0.13, -0.04, 0))
		part(hip, cap(0.1, 0.44), fur, Vector3(0, -0.2, 0))
		var kn := joint(hip, "kn_" + side, Vector3(0, -0.42, 0))
		part(kn, cap(0.085, 0.42), fur, Vector3(0, -0.2, 0))
		part(kn, cap(0.08, 0.34), pink, Vector3(0, -0.45, 0.09), Vector3(90, 0, 0), Vector3(1.1, 1, 0.6))

	var t := joint(hips, "tail", Vector3(0, 0.0, -0.2), Vector3(-70, 0, 0))
	var parent: Node3D = t
	for i in 10:
		var seg := joint(parent, "tail%d" % i, Vector3(0, 0.0 if i == 0 else 0.1, 0))
		part(seg, cap(0.03 - i * 0.002, 0.12), pink, Vector3(0, 0.05, 0))
		tail_segments.append(seg)
		parent = seg
	_make_fx(rig)


# ------------------------------------------------------------------ LÉO (cara de lobo)
func _build_leo(rig: Node3D) -> void:
	rig.scale = Vector3.ONE * 1.08
	var fur := m(Color(0.42, 0.45, 0.52), {"stripe": Color(0.3, 0.32, 0.38), "stripes": 0.4, "freq": 6.0})
	var fur_light := m(Color(0.88, 0.88, 0.9))
	var jacket := m(Color(0.08, 0.08, 0.09), {"rough": 0.35})
	var shirt := m(Color(0.6, 0.1, 0.1))
	var jeans := m(Color(0.2, 0.27, 0.45), {"rough": 0.9})
	var boot := m(Color(0.15, 0.1, 0.07), {"rough": 0.4})
	var silver := m(Color(0.85, 0.85, 0.9), {"metal": 0.85, "rough": 0.25})
	var eye := m(Color(1.0, 0.82, 0.1), {"emit": Color(0.4, 0.28, 0.0), "rough": 0.2})
	var black := m(Color(0.02, 0.02, 0.02), {"rough": 0.2})
	var white := m(Color(1, 1, 1), {"emit": Color(0.6, 0.6, 0.6)})

	var hips := joint(rig, "hips", Vector3(0, 0.95, 0))
	part(hips, cap(0.22, 0.54), jeans, Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.85))
	part(hips, cyl(0.24, 0.24, 0.08, 20), black, Vector3(0, 0.08, 0), Vector3.ZERO, Vector3(1, 1, 0.88))
	part(hips, box(0.12, 0.09, 0.03), silver, Vector3(0, 0.08, 0.21))
	var spine := joint(hips, "spine", Vector3(0, 0.1, 0))
	part(spine, cap(0.28, 0.7), shirt, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.1, 1, 0.85))
	part(spine, sph(0.2), fur_light, Vector3(0, 0.38, 0.12), Vector3.ZERO, Vector3(0.8, 1.2, 0.6))
	for s in [-1.0, 1.0]:
		part(spine, box(0.2, 0.62, 0.48), jacket, Vector3(s * 0.17, 0.3, -0.01), Vector3(0, 0, s * -4.0))
		part(spine, box(0.08, 0.2, 0.03), jacket, Vector3(s * 0.13, 0.58, 0.22), Vector3(-20, 0, s * 20.0))
	part(spine, torus(0.13, 0.15), silver, Vector3(0, 0.55, 0.05), Vector3(70, 0, 0), Vector3(1, 1, 1.2))

	var head := joint(spine, "head", Vector3(0, 0.68, 0))
	part(head, sph(0.26), fur, Vector3(0, 0.18, 0), Vector3.ZERO, Vector3(1.05, 0.95, 1.0))
	part(head, cyl(0.09, 0.15, 0.3, 14), fur_light, Vector3(0, 0.1, 0.28), Vector3(90, 0, 0), Vector3(1, 1, 0.8))
	part(head, sph(0.05), black, Vector3(0, 0.15, 0.43), Vector3.ZERO, Vector3(1.2, 0.9, 1))
	part(head, box(0.12, 0.015, 0.2), black, Vector3(0, 0.04, 0.3))
	for s in [-1.0, 1.0]:
		part(head, cyl(0.0, 0.012, 0.05, 4), white, Vector3(s * 0.04, 0.02, 0.38), Vector3(180, 0, 0))
		part(head, sph(0.055), eye, Vector3(s * 0.11, 0.24, 0.2), Vector3.ZERO, Vector3(1.1, 0.8, 0.6))
		part(head, sph(0.022), black, Vector3(s * 0.11, 0.24, 0.232))
		part(head, box(0.13, 0.03, 0.03), black, Vector3(s * 0.11, 0.3, 0.21), Vector3(0, 0, -s * 22.0))
		part(head, sph(0.1), fur_light, Vector3(s * 0.17, 0.06, 0.12), Vector3.ZERO, Vector3(0.8, 0.9, 0.8))
		part(head, cyl(0.0, 0.1, 0.26, 4), fur, Vector3(s * 0.15, 0.44, -0.04), Vector3(-8, 45, -s * 12.0))
		part(head, cyl(0.0, 0.06, 0.18, 4), black, Vector3(s * 0.15, 0.43, 0.0), Vector3(-8, 45, -s * 12.0))
	var hat := joint(head, "hat", Vector3(0, 0.4, 0))
	for i in 3:
		part(hat, cyl(0.0, 0.07, 0.16, 5), fur, Vector3(0, 0.0 - i * 0.05, -0.12 - i * 0.07), Vector3(-130 + i * 10, 0, 0))

	for s in [-1.0, 1.0]:
		var side := "l" if s > 0 else "r"
		var sh := joint(spine, "sh_" + side, Vector3(s * 0.33, 0.5, 0))
		part(sh, sph(0.12), jacket, Vector3.ZERO)
		part(sh, cap(0.1, 0.4), fur, Vector3(0, -0.17, 0))
		var el := joint(sh, "el_" + side, Vector3(0, -0.33, 0))
		part(el, cap(0.09, 0.34), fur, Vector3(0, -0.14, 0))
		part(el, cyl(0.1, 0.1, 0.06), silver, Vector3(0, -0.2, 0))
		part(el, sph(0.1), fur_light, Vector3(0, -0.31, 0))
		for k in 3:
			part(el, cyl(0.0, 0.015, 0.07, 5), black, Vector3((k - 1) * 0.04, -0.4, 0.04), Vector3(20, 0, 0))
		var hip := joint(hips, "hip_" + side, Vector3(s * 0.14, -0.04, 0))
		part(hip, cap(0.115, 0.44), jeans, Vector3(0, -0.2, 0))
		var kn := joint(hip, "kn_" + side, Vector3(0, -0.42, 0))
		part(kn, cap(0.1, 0.3), jeans, Vector3(0, -0.12, 0))
		part(kn, cyl(0.11, 0.12, 0.22), boot, Vector3(0, -0.33, 0))
		part(kn, cap(0.1, 0.32), boot, Vector3(0, -0.43, 0.07), Vector3(90, 0, 0))

	var t := joint(hips, "tail", Vector3(0, 0.0, -0.22), Vector3(-40, 0, 0))
	var parent: Node3D = t
	for i in 5:
		var seg := joint(parent, "tail%d" % i, Vector3(0, 0.0 if i == 0 else 0.11, 0))
		var r := 0.07 + sin(i / 4.0 * PI) * 0.04
		part(seg, cap(r, 0.18), fur_light if i == 4 else fur, Vector3(0, 0.06, 0))
		tail_segments.append(seg)
		parent = seg
	_make_fx(rig)


# ------------------------------------------------------------------ GASTÃO LIGEIRINHO (rato)
func _build_gastao(rig: Node3D) -> void:
	rig.scale = Vector3.ONE * 0.85
	var fur := m(Color(0.78, 0.78, 0.8))
	var fur_body := m(Color(0.78, 0.78, 0.8), {"belly": Color(0.96, 0.96, 0.96), "belly_amount": 0.9})
	var pink := m(Color(0.96, 0.62, 0.68))
	var red := m(Color(0.88, 0.1, 0.1))
	var shirt := m(Color(1.0, 0.8, 0.1))
	var shorts := m(Color(0.1, 0.25, 0.75))
	var shoe := m(Color(0.97, 0.97, 0.97), {"rough": 0.5})
	var sole := m(Color(0.9, 0.15, 0.1))
	var black := m(Color(0.02, 0.02, 0.02), {"rough": 0.2})
	var white := m(Color(1, 1, 1), {"emit": Color(0.6, 0.6, 0.6)})
	var tooth := m(Color(1.0, 0.98, 0.85))

	var hips := joint(rig, "hips", Vector3(0, 0.95, 0))
	part(hips, cap(0.2, 0.48), shorts, Vector3(0, 0.03, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.85))
	var spine := joint(hips, "spine", Vector3(0, 0.1, 0))
	part(spine, cap(0.23, 0.64), shirt, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.0, 1, 0.8))
	# número da camisa (7) em vermelho
	var seven := PackedVector2Array([Vector2(-0.07, 0.08), Vector2(0.07, 0.08), Vector2(0.07, 0.05), Vector2(-0.01, -0.09), Vector2(-0.045, -0.09), Vector2(0.03, 0.05), Vector2(-0.07, 0.05)])
	part(spine, extrude(seven, 0.02), red, Vector3(0, 0.33, 0.19))
	var head := joint(spine, "head", Vector3(0, 0.63, 0))
	part(head, sph(0.23), fur, Vector3(0, 0.17, 0))
	part(head, cyl(0.05, 0.16, 0.33, 14), fur, Vector3(0, 0.12, 0.28), Vector3(90, 0, 0))
	part(head, sph(0.045), pink, Vector3(0, 0.13, 0.45))
	part(head, cyl(0.24, 0.24, 0.07, 20), red, Vector3(0, 0.3, 0), Vector3(-8, 0, 0))
	for k in 2:
		part(head, box(0.04, 0.2, 0.02), red, Vector3(0.04 * k, 0.24, -0.25), Vector3(30, 0, 20 - 40 * k))
	for s in [-1.0, 1.0]:
		part(head, box(0.035, 0.06, 0.02), tooth, Vector3(s * 0.02, 0.04, 0.38))
		part(head, sph(0.05), black, Vector3(s * 0.1, 0.24, 0.18), Vector3.ZERO, Vector3(0.9, 1.2, 0.7))
		part(head, sph(0.015), white, Vector3(s * 0.1 + 0.015, 0.27, 0.215))
		part(head, cyl(0.15, 0.15, 0.03, 18), fur, Vector3(s * 0.22, 0.38, -0.05), Vector3(90, s * -30.0, 0))
		part(head, cyl(0.1, 0.1, 0.032, 18), pink, Vector3(s * 0.225, 0.38, -0.04), Vector3(90, s * -30.0, 0))
		for k in [-1.0, 1.0]:
			part(head, cyl(0.004, 0.004, 0.28, 4), black, Vector3(s * 0.14, 0.14 + k * 0.02, 0.38), Vector3(0, k * 8.0, 90 + s * k * 10.0))
	joint(head, "hat", Vector3(0, 0.4, 0))

	for s in [-1.0, 1.0]:
		var side := "l" if s > 0 else "r"
		var sh := joint(spine, "sh_" + side, Vector3(s * 0.28, 0.5, 0))
		part(sh, sph(0.09), shirt, Vector3.ZERO)
		part(sh, cap(0.07, 0.36), fur, Vector3(0, -0.16, 0))
		var el := joint(sh, "el_" + side, Vector3(0, -0.32, 0))
		part(el, cap(0.065, 0.32), fur, Vector3(0, -0.14, 0))
		part(el, cyl(0.075, 0.075, 0.06), red, Vector3(0, -0.2, 0))
		part(el, sph(0.07), pink, Vector3(0, -0.3, 0))
		var hip := joint(hips, "hip_" + side, Vector3(s * 0.12, -0.04, 0))
		part(hip, cap(0.095, 0.44), fur, Vector3(0, -0.2, 0))
		var kn := joint(hip, "kn_" + side, Vector3(0, -0.42, 0))
		part(kn, cap(0.08, 0.4), fur, Vector3(0, -0.18, 0))
		part(kn, cyl(0.09, 0.1, 0.1), shoe, Vector3(0, -0.38, 0))
		part(kn, cap(0.1, 0.34), shoe, Vector3(0, -0.43, 0.08), Vector3(90, 0, 0))
		part(kn, box(0.18, 0.04, 0.34), sole, Vector3(0, -0.5, 0.08))

	var t := joint(hips, "tail", Vector3(0, 0.0, -0.2), Vector3(-75, 0, 0))
	var parent: Node3D = t
	for i in 10:
		var seg := joint(parent, "tail%d" % i, Vector3(0, 0.0 if i == 0 else 0.1, 0))
		part(seg, cap(0.028 - i * 0.002, 0.12), pink, Vector3(0, 0.05, 0))
		tail_segments.append(seg)
		parent = seg
	_make_fx(rig)


# ------------------------------------------------------------------ efeitos
func _make_fx(rig: Node3D) -> void:
	# raio do Rabo Relâmpago / Garra (zigue-zague amarelo)
	var bolt := Node3D.new(); bolt.name = "bolt"; bolt.visible = false
	rig.add_child(bolt)
	var ym := StandardMaterial3D.new()
	ym.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ym.albedo_color = Color(1.0, 0.95, 0.35)
	var pts := [Vector3(0, 0.3, 0.2), Vector3(0.12, 0.55, 0.6), Vector3(-0.1, 0.4, 1.0), Vector3(0.15, 0.7, 1.4), Vector3(-0.05, 0.45, 1.85), Vector3(0.1, 0.6, 2.2)]
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]; var b: Vector3 = pts[i + 1]
		var mi := MeshInstance3D.new()
		mi.mesh = box(0.07, 0.07, a.distance_to(b))
		mi.material_override = ym
		bolt.add_child(mi)
		mi.position = (a + b) * 0.5
		mi.look_at_from_position(mi.position, b, Vector3.UP)
	fx_nodes["bolt"] = bolt
	# aura da Fúria
	var aura := MeshInstance3D.new(); aura.name = "aura"; aura.visible = false
	var am := StandardMaterial3D.new()
	am.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	am.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	am.albedo_color = Color(1.0, 0.45, 0.05, 0.28)
	am.cull_mode = BaseMaterial3D.CULL_DISABLED
	aura.mesh = sph(0.9)
	aura.material_override = am
	aura.position = Vector3(0, 0.95, 0)
	aura.scale = Vector3(0.8, 1.3, 0.8)
	rig.add_child(aura)
	fx_nodes["aura"] = aura


func show_fx(nm: String, on: bool) -> void:
	if fx_nodes.has(nm):
		fx_nodes[nm].visible = on


func set_flash(v: float, col := Color.WHITE) -> void:
	if absf(v - flash_amount) < 0.01:
		return
	flash_amount = v
	if smat:
		smat.set_shader_parameter("flash", v)
		smat.set_shader_parameter("flash_color", Vector3(col.r, col.g, col.b))
	if hd and flash_overlay:
		flash_overlay.set_shader_parameter("flash", v)
		flash_overlay.set_shader_parameter("flash_color", Vector3(col.r, col.g, col.b))
		for mi in hd_meshes:
			(mi as MeshInstance3D).material_overlay = flash_overlay if v > 0.01 else null
	for mt in v2_mats:
		mt.set_shader_parameter("flash", v)
		mt.set_shader_parameter("flash_color", Vector3(col.r, col.g, col.b))
	for mt in mats:
		mt.set_shader_parameter("flash", v)
		mt.set_shader_parameter("flash_color", Vector3(col.r, col.g, col.b))


## Aproxima as articulações da pose alvo (graus). k = 0..1 por quadro.
func apply_pose(pose: Dictionary, k: float, dt: float) -> void:
	if is_sprite:
		return
	if v2:
		_apply_pose_v2(pose, k, dt)
		return
	for nm in joints.keys():
		if nm == "rig" or nm.begins_with("tail"):
			continue
		var target: Vector3 = rest[nm] + pose.get(nm, Vector3.ZERO)
		var j: Node3D = joints[nm]
		j.rotation_degrees = j.rotation_degrees.lerp(target, k)
	var rig: Node3D = joints["rig"]
	var ty: float = pose.get("y", 0.0)
	rig.position.y = lerpf(rig.position.y, ty, k)
	var tz: float = pose.get("z", 0.0)
	rig.position.z = lerpf(rig.position.z, tz, k)
	var lay: float = pose.get("lay", 0.0)
	rig.rotation_degrees.x = lerpf(rig.rotation_degrees.x, lay, k)
	# cauda viva
	tail_time += dt * (2.0 + tail_energy * 4.0)
	var lift: float = pose.get("tail", 0.0)
	tail_lift = lerpf(tail_lift, lift, k)
	for i in tail_segments.size():
		var seg := tail_segments[i]
		var w := sin(tail_time - i * 0.6) * (6.0 + tail_energy * 10.0)
		seg.rotation_degrees = Vector3(-tail_lift / max(1, tail_segments.size()) + (8.0 if i > 0 else 0.0), 0, w)
