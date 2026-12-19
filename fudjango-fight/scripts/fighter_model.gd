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
var layer_mats: Array[ShaderMaterial] = []   # desenho em camadas (uma peça por membro)
# ---- transformação (ClanSuperPowerSystem)
var power_on := false
var power_col := Color.WHITE
var power_scale := 1.0
var power_k := 0.0            # 0..1, cresce/encolhe suave na entrada e na saída
var power_pose := ""
var glow: MeshInstance3D      # contorno brilhante (silhueta) atrás do desenho
var glow_mat: ShaderMaterial
var aura_root: Node3D
var aura_bits: Array = []     # peças da aura: {node, mode, ph}
var base_mset := {}
var stripes_target := 0.0
var stripes_now := 0.0
var trail_prev := {}          # rastro das garras: última posição de cada mão
var shadow: MeshInstance3D
var art_face := 1
var sprite_h := 1.85
var sprite_w := 1.0
var spv := {"sx": 1.0, "sy": 1.0, "shear": 0.0, "rot": 0.0, "ox": 0.0, "oy": 0.0, "alpha": 1.0, "tint": 1.0}
var ghost_t := 0.0
var swoosh_done := false
# esqueleto 2D do sprite (pivôs em metros, espaço da imagem, y para cima)
var rigged := false
var rpiv := {}
var rp := {}
var feet := {}        # pé -> {planted (x no mundo), from, to, t, stepping}
var pers := {}        # personalidade de movimento
var rig_air := false
var land_t := 0.0
var rig_style := ""
var sec_a := 0.0     # ângulo do rabo/acessórios (mola)
var sec_w := 0.0
var hypno_fx: Node3D
var sings := false
const LAND_T := 0.22
var was_air := false
var prev_st := ""
var step_t := 0.0
var kd_landed := false
var kd_bounce_t := -1.0   # tempo desde que bateu no chão na queda (quique)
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
	var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
	qm.size = Vector2(sprite_w, sprite_h); qm.center_offset = Vector3(0, sprite_h * 0.5, 0)
	qm.subdivide_width = 22; qm.subdivide_depth = 40
	quad.mesh = qm
	smat = ShaderMaterial.new(); smat.shader = SPRITE_SHADER
	smat.set_shader_parameter("tex", tex)
	smat.set_shader_parameter("size", Vector2(sprite_w, sprite_h))
	_load_rig(id)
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


## alcance extra da arma em cada mão (metros, para um lutador de 1,9 m)
const WEAPON_REACH := {"barolo": {"f": 0.3, "b": 0.5}, "mathias": {"f": 0.55, "b": 0.15}}
var pts := {}            # pontos do corpo desenhado, no espaço do desenho
var flip_now := false

const RIG_KEYS := ["hx", "hy", "hip", "lean", "nod", "fpunch", "fpang", "bpunch", "guard", "fhx", "fhy", "bhx", "bhy",
	"kick", "kang", "tuck", "lift", "knee", "chest", "flat"]


func _load_rig(id: String) -> void:
	var jp := "res://assets/rigs/%s.json" % id
	var w0 := "res://assets/rigs/%s_w0.png" % id
	if not (FileAccess.file_exists(jp) and ResourceLoader.exists(w0)):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(jp))
	if typeof(data) != TYPE_DICTIONARY or not data.has("fknee"):
		return
	if not data.has("sec"): data["sec"] = data["hip"]
	for k in ["hip", "neck", "fsh", "fel", "fhand", "bsh", "bel", "bhand", "fhip", "fknee", "fankle", "bhip", "bknee", "bankle", "sec"]:
		var uv: Array = data[k]
		rpiv[k] = Vector2((float(uv[0]) - 0.5) * sprite_w, (1.0 - float(uv[1])) * sprite_h)
	for i in 4:
		smat.set_shader_parameter("wtex%d" % i, load("res://assets/rigs/%s_w%d.png" % [id, i]))
	smat.set_shader_parameter("rigged", 1.0)
	rigged = true
	if data.has("layers"):
		_build_layers(data["layers"], id)
	rig_style = CombatData.style_id(id)
	sings = Powers.get_for(id).get("sing", false)
	mset = MOVESET.get(id, {"stance": 0.05, "lean": 4.0, "guard": 0.5, "bounce": 0.6, "swag": 0.4, "v": "flex", "d": "slump"}).duplicate()
	var kt := ClanSuperPowerSystem.kit(id)
	if not kt.is_empty():
		mset["v"] = String(kt.win.pose)   # vitória própria do lutador
	base_mset = mset.duplicate()
	for k in RIG_KEYS:
		rp[k] = 0.0
	# personalidade: peso (força) e agilidade (velocidade) de cada lutador
	var d := CharDB.get_char(id)
	var pw := clampf(float(d.get("power", 1.0)), 0.8, 1.35)
	var ag := clampf(float(d.get("speed", 3.2)) / 3.2, 0.75, 1.25)
	var hs := sprite_h / 1.9
	pers = {"weight": pw, "agility": ag, "stride": 0.3 * hs * ag, "step_t": 0.2 * pw / ag, "step_h": 0.09 * hs * ag / pw,
		"bob": 0.025 * hs * pw, "ease": 15.0 * ag / pw}
	for k in ["f", "b"]:
		feet[k] = {"planted": NAN, "from": 0.0, "to": 0.0, "t": 0.0, "stepping": false}
	_apply_rig()


## Troca o plano único por várias peças empilhadas: braço de trás, rabo, perna de trás,
## corpo, perna da frente, braço da frente. Cada peça gira inteira com o seu osso, então
## não estica nem rasga; o corpo tem o desenho preenchido por baixo dos membros.
func _build_layers(layers: Array, id: String) -> void:
	var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
	qm.size = Vector2(sprite_w, sprite_h); qm.center_offset = Vector3(0, sprite_h * 0.5, 0)
	qm.subdivide_width = 40; qm.subdivide_depth = 72
	quad.visible = false
	var i := 0
	for L in layers:
		var tp := "res://assets/rigs/%s" % String(L["tex"])
		if not ResourceLoader.exists(tp):
			continue
		var mat: ShaderMaterial = smat.duplicate()
		mat.set_shader_parameter("tex", load(tp))
		var on := []
		on.resize(14); on.fill(0.0)
		for b in L["bones"]:
			on[int(b)] = 1.0
		mat.set_shader_parameter("bmask0", Vector4(on[0], on[1], on[2], on[3]))
		mat.set_shader_parameter("bmask1", Vector4(on[4], on[5], on[6], on[7]))
		mat.set_shader_parameter("bmask2", Vector4(on[8], on[9], on[10], on[11]))
		mat.set_shader_parameter("bmask3", Vector2(on[12], on[13]))
		mat.set_shader_parameter("main_bone", int(L["main"]))
		mat.render_priority = i
		var mi := MeshInstance3D.new(); mi.name = "peca_" + String(L["name"])
		mi.mesh = qm; mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position.z = 0.004 * i
		body.add_child(mi)
		layer_mats.append(mat)
		i += 1
	if layer_mats.is_empty():
		quad.visible = true


## Deitado ou levantando, o desenho gira em volta dos pés e parte dele iria para baixo
## do chão. Calcula quanto subir para o ponto mais baixo do corpo ficar no chão.
func _ground_lift(st: String, ang: float) -> float:
	if not (st in ["knockdown", "getup", "defeat"]) or pts.is_empty():
		return 0.0
	var m := sprite_h * 0.07   # carne/roupa em volta das juntas
	var lo := INF
	for k in ["head", "neck", "hips", "sh_f", "sh_b", "el_f", "el_b", "hand_f", "hand_b", "kn_f", "kn_b", "foot_f", "foot_b"]:
		if not pts.has(k):
			continue
		var p: Vector2 = pts[k]
		var x: float = (-p.x if flip_now else p.x) * float(spv.sx)
		var y: float = p.y * float(spv.sy)
		lo = minf(lo, x * sin(ang) + y * cos(ang) - m)
	if lo == INF:
		return 0.0
	return maxf(0.0, -lo)


## Muda um parâmetro do desenho em todas as peças.
func _sp(nm: String, v) -> void:
	smat.set_shader_parameter(nm, v)
	for lm in layer_mats:
		lm.set_shader_parameter(nm, v)
	if glow_mat and nm in ["bone_m", "bone_t", "shear", "flip"]:
		glow_mat.set_shader_parameter(nm, v)


# ================================================================ transformação
const POSES := {
	"low": {"stance": 1.45, "lean": 6.0, "bounce": 1.2},
	"tall": {"lean": -3.0, "guard": 1.25, "bounce": 0.7, "swag": 0.3},
	"wild": {"bounce": 1.8, "lean": 5.0, "swag": 0.4},
	"heavy": {"stance": 1.35, "lean": 9.0, "bounce": 0.4},
	"float": {"bounce": 2.0, "lean": -2.0},
}


## Liga/desliga o visual da transformação: silhueta brilhante, aura, tamanho e postura.
func set_power_mode(on: bool, tr: Dictionary) -> void:
	if not is_sprite:
		return
	power_on = on
	stripes_target = float(tr.get("stripes", 0.0)) if on else 0.0
	if on:
		power_col = tr.get("col", Color(1, 0.6, 0.2))
		power_scale = float(tr.get("scale", 1.08))
		power_pose = String(tr.get("pose", ""))
		_build_glow()
		_build_aura(String(tr.get("aura", "")))
		# postura transformada
		mset = base_mset.duplicate()
		var pz: Dictionary = POSES.get(power_pose, {})
		for k in pz.keys():
			if k in ["lean", "swag"]:
				mset[k] = float(mset.get(k, 0.0)) + float(pz[k])
			else:
				mset[k] = float(mset.get(k, 0.5)) * float(pz[k])
		pers["ease"] = float(pers.get("ease", 15.0)) * 1.2
	else:
		mset = base_mset.duplicate()
		if pers.has("ease"): pers["ease"] = float(pers.ease) / 1.2
		for b in aura_bits:
			b.node.queue_free()
		aura_bits.clear()


func _build_glow() -> void:
	if glow == null:
		glow = MeshInstance3D.new(); glow.name = "silhueta"
		glow.mesh = quad.mesh
		glow_mat = smat.duplicate()
		glow_mat.render_priority = -1
		glow.material_override = glow_mat
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glow.position.z = -0.012
		body.add_child(glow)
	glow_mat.set_shader_parameter("flash", 1.0)
	glow_mat.set_shader_parameter("flash_color", Vector3(power_col.r, power_col.g, power_col.b))
	glow_mat.set_shader_parameter("tint", Vector3.ONE)
	glow.visible = false


static var _aura_meshes := {}

static func _amesh(kind: String) -> Mesh:
	if _aura_meshes.has(kind):
		return _aura_meshes[kind]
	var m: Mesh
	match kind:
		"blade":
			var p := PrismMesh.new(); p.size = Vector3(0.07, 0.5, 0.03); m = p
		"spike":
			var p2 := PrismMesh.new(); p2.size = Vector3(0.1, 0.26, 0.03); m = p2
		"ring":
			var t := TorusMesh.new(); t.inner_radius = 0.42; t.outer_radius = 0.47; t.rings = 24; t.ring_segments = 6; m = t
		"small_ring":
			var t2 := TorusMesh.new(); t2.inner_radius = 0.1; t2.outer_radius = 0.14; t2.rings = 12; t2.ring_segments = 4; m = t2
		"cube":
			var b := BoxMesh.new(); b.size = Vector3(0.12, 0.12, 0.12); m = b
		"plate":
			var b2 := BoxMesh.new(); b2.size = Vector3(0.22, 0.16, 0.04); m = b2
		"flat":
			var b3 := BoxMesh.new(); b3.size = Vector3(0.16, 0.06, 0.01); m = b3
		"streak":
			var b4 := BoxMesh.new(); b4.size = Vector3(0.6, 0.025, 0.01); m = b4
		"coin":
			var c := CylinderMesh.new(); c.top_radius = 0.07; c.bottom_radius = 0.07; c.height = 0.02; c.radial_segments = 10; m = c
		"cone":
			var c2 := CylinderMesh.new(); c2.top_radius = 0.0; c2.bottom_radius = 0.08; c2.height = 0.3; c2.radial_segments = 6; m = c2
		_:
			var sp := SphereMesh.new(); sp.radius = 0.07; sp.height = 0.14; sp.radial_segments = 8; sp.rings = 4; m = sp
	_aura_meshes[kind] = m
	return m


## Monta a aura própria de cada transformação (poucas peças: leve para celular).
func _build_aura(kind: String) -> void:
	for b in aura_bits:
		b.node.queue_free()
	aura_bits.clear()
	if aura_root == null:
		aura_root = Node3D.new(); aura_root.name = "aura_poder"
		body.add_child(aura_root)
	var spec := []   # [malha, modo, quantidade, escala]
	match kind:
		"claws": spec = [["blade", "hand_f", 3, 1.0], ["blade", "hand_b", 3, 0.85]]
		"moon": spec = [["ring", "head_ring", 1, 0.55], ["spike", "mane", 7, 1.0]]
		"pasta": spec = [["ball", "strand", 12, 0.7]]
		"sound": spec = [["ring", "pulse", 3, 1.0]]
		"paint": spec = [["ball", "orbit_rainbow", 7, 1.1]]
		"wind": spec = [["streak", "trail", 6, 1.0]]
		"neon": spec = [["small_ring", "hand_f_ring", 1, 1.0], ["small_ring", "hand_b_ring", 1, 1.0], ["ball", "flicker", 5, 0.6]]
		"flame": spec = [["cone", "rise", 9, 1.0]]
		"water": spec = [["ball", "bubble", 9, 0.9]]
		"rock": spec = [["cube", "orbit_low", 6, 1.0]]
		"iron": spec = [["plate", "armor", 4, 1.0], ["cube", "orbit_low", 3, 0.7]]
		"venom": spec = [["ball", "drift", 8, 0.8]]
		"feather": spec = [["flat", "fan", 7, 1.6]]
		"coin": spec = [["coin", "orbit", 8, 1.0]]
		"star": spec = [["spike", "orbit_spin", 7, 0.8]]
		"leaf": spec = [["flat", "swirl", 8, 1.0]]
		"peace": spec = [["ring", "head_ring", 1, 0.5], ["ball", "orbit", 6, 0.7]]
		"heart": spec = [["ball", "orbit", 6, 0.9]]
		"foxfire": spec = [["ball", "tails", 9, 1.0]]
		_: spec = [["ball", "orbit", 6, 0.8]]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(power_col.r, power_col.g, power_col.b, 0.85)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rainbow := [Color(1, 0.2, 0.2), Color(1, 0.6, 0.1), Color(1, 0.95, 0.2), Color(0.3, 0.9, 0.3), Color(0.2, 0.6, 1), Color(0.6, 0.3, 1), Color(1, 0.4, 0.8)]
	for sp in spec:
		var n: int = sp[2]
		for i in n:
			var mi := MeshInstance3D.new()
			mi.mesh = _amesh(String(sp[0]))
			if String(sp[1]) == "pulse":
				mi.material_override = mat.duplicate()
			elif String(sp[1]) == "orbit_rainbow":
				var mm: StandardMaterial3D = mat.duplicate(); mm.albedo_color = rainbow[i % rainbow.size()]; mm.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
				mi.material_override = mm
			if mi.material_override == null:
				mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.scale = Vector3.ONE * float(sp[3]) * (sprite_h / 1.9)
			aura_root.add_child(mi)
			aura_bits.append({"node": mi, "mode": String(sp[1]), "i": i, "n": n, "s": float(sp[3]) * (sprite_h / 1.9)})


## Rastro das garras sincronizado com o movimento da mão (só enquanto o golpe está saindo).
func _claw_trail(f) -> void:
	var st: String = f.state
	var on := false
	var hands := ["f"]
	if st == "attack" and f.cur_name in ["p1", "p2", "hp", "jp"]:
		var ph: float = f._phase()
		on = ph >= 0.85 and ph <= 2.1
	elif st == "special" and String(f.cur_atk.get("kind", "")) in ["dash", "spin", "projectile"]:
		var t: float = f.state_t
		var s0 := float(f.cur_atk.get("startup", 0.1))
		on = t >= s0 - 0.06 and t <= s0 + float(f.cur_atk.get("active", 0.1)) + 0.05
		hands = ["f", "b"]
	elif st == "super" and f.super_step >= 1:
		on = true; hands = ["f", "b"]
	if not on:
		trail_prev.clear()
		return
	var col := Color(1.0, 0.62, 0.2)
	if f.supreme: col = Color(0.95, 0.97, 1.0)
	elif f.transformed: col = Color(1.0, 0.85, 0.3)
	var world: Node = f.get_parent()
	for k in hands:
		var p: Vector3 = sprite_point("hand_" + k)
		if p == Vector3.INF:
			continue
		p.z = 0.35
		if trail_prev.has(k):
			var q: Vector3 = trail_prev[k]
			var d := p - q
			if d.length() > 0.04:
				_trail_piece(world, q, p, col)
		trail_prev[k] = p


func _trail_piece(world: Node, a: Vector3, b: Vector3, col: Color) -> void:
	var root := Node3D.new()
	world.add_child(root)
	root.global_position = (a + b) * 0.5
	var d := b - a
	root.rotation.z = atan2(d.y, d.x)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(col.r, col.g, col.b, 0.9)
	var len := d.length() + 0.06
	for i in 3:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(len, 0.025, 0.01)
		mi.mesh = bm; mi.material_override = m
		mi.position = Vector3(0, (i - 1) * 0.06, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var tw := root.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.16)
	tw.tween_callback(root.queue_free)


func _pt(k: String) -> Vector3:
	## ponto do corpo (espaço do desenho) já espelhado, para a aura
	if not pts.has(k):
		return Vector3(0, sprite_h * 0.5, 0)
	var p: Vector2 = pts[k]
	return Vector3(-p.x if flip_now else p.x, p.y, 0.08)


func _update_power(f, dt: float) -> void:
	power_k = move_toward(power_k, 1.0 if power_on else 0.0, dt * 3.0)
	if absf(stripes_now - stripes_target) > 0.001:
		stripes_now = move_toward(stripes_now, stripes_target, dt * 2.0)
		_sp("stripes", stripes_now)
	if f.kit.get("claw_trail", false):
		_claw_trail(f)
	if glow:
		glow.visible = power_k > 0.01
		if glow.visible:
			var t: float = f.anim_t
			var pulse := 0.45 + 0.15 * sin(t * 7.0)
			glow_mat.set_shader_parameter("alpha_mul", pulse * power_k)
			var gs := 1.0 + 0.06 * power_k
			glow.scale = Vector3(gs, 1.0 + 0.035 * power_k, 1.0)
	if aura_root:
		aura_root.visible = power_on
	if not power_on or aura_bits.is_empty():
		return
	var t2: float = f.anim_t
	var hs := sprite_h / 1.9
	var mid := (_pt("hips") + _pt("neck")) * 0.5
	for b in aura_bits:
		var nd: MeshInstance3D = b.node
		var i: int = b.i; var n: int = b.n
		var a := TAU * float(i) / float(n)
		match String(b.mode):
			"hand_f", "hand_b":
				# garras gigantes saindo da mão, na direção do antebraço
				var k := "f" if b.mode == "hand_f" else "b"
				var hd := _pt("hand_" + k); var el := _pt("el_" + k)
				var dirv := (hd - el); dirv.z = 0
				var ang := atan2(dirv.y, dirv.x) - PI * 0.5
				nd.position = hd + dirv.normalized() * 0.18 * hs + Vector3((i - 1) * 0.05 * hs, 0, 0.02)
				nd.rotation = Vector3(0, 0, ang + (i - 1) * 0.22)
			"head_ring":
				nd.position = _pt("head") + Vector3(0, 0.05 * hs, -0.05)
				nd.rotation = Vector3(PI * 0.5, 0, 0)
				nd.rotation.z = t2 * 0.5
			"mane":
				var ma := PI * 0.15 + PI * 0.7 * float(i) / float(n - 1)
				nd.position = _pt("head") + Vector3(cos(ma) * 0.24 * hs, sin(ma) * 0.24 * hs, -0.06)
				nd.rotation = Vector3(0, 0, ma - PI * 0.5 + sin(t2 * 6.0 + i) * 0.15)
			"strand":
				var sa := a * 3.0 + t2 * 2.5
				var r := 0.42 * hs + sin(t2 * 3.0 + i) * 0.08 * hs
				nd.position = mid + Vector3(cos(sa) * r, sin(sa * 0.5 + t2) * 0.5 * hs, sin(sa) * 0.15)
			"pulse":
				var pk := fmod(t2 * 0.8 + float(i) / float(n), 1.0)
				nd.position = mid
				nd.rotation = Vector3(PI * 0.5, 0, 0)
				nd.scale = Vector3.ONE * float(b.s) * (0.45 + pk * 0.8)
				(nd.material_override as StandardMaterial3D).albedo_color.a = 0.45 * (1.0 - pk)
			"orbit", "orbit_rainbow", "orbit_spin":
				var oa := a + t2 * 1.8
				nd.position = mid + Vector3(cos(oa) * 0.55 * hs, sin(oa * 2.0) * 0.35 * hs, sin(oa) * 0.25)
				if b.mode == "orbit_spin": nd.rotation.z = t2 * 6.0 + i
			"orbit_low":
				var ol := a + t2 * 1.2
				nd.position = Vector3(cos(ol) * 0.6 * hs, 0.15 * hs + absf(sin(t2 * 2.0 + i)) * 0.1 * hs, sin(ol) * 0.3)
				nd.rotation = Vector3(t2 + i, t2 * 0.7, 0)
			"trail":
				var tk := fmod(t2 * 2.2 + float(i) / float(n), 1.0)
				nd.position = Vector3(-float(f.facing) * (0.2 + tk * 0.9) * hs, (0.3 + 0.12 * i) * hs * 1.3, -0.05)
				nd.scale = Vector3(float(b.s) * (1.0 - tk), float(b.s), float(b.s))
			"hand_f_ring", "hand_b_ring":
				nd.position = _pt("hand_f" if b.mode == "hand_f_ring" else "hand_b")
				nd.rotation = Vector3(PI * 0.5, t2 * 4.0, 0)
			"flicker":
				nd.position = mid + Vector3(sin(t2 * 13.0 + i * 2.1) * 0.5 * hs, cos(t2 * 9.0 + i) * 0.6 * hs, 0.1)
				nd.visible = sin(t2 * 23.0 + i * 3.0) > -0.2
			"rise":
				var rk := fmod(t2 * 1.4 + float(i) / float(n), 1.0)
				nd.position = Vector3(cos(a) * 0.35 * hs, rk * sprite_h * 0.9, sin(a) * 0.2)
				nd.scale = Vector3.ONE * float(b.s) * (1.0 - rk * 0.7)
			"bubble":
				var bk := fmod(t2 * 0.7 + float(i) / float(n), 1.0)
				nd.position = Vector3(cos(a + bk * 3.0) * 0.45 * hs, bk * sprite_h, sin(a) * 0.25)
				nd.scale = Vector3.ONE * float(b.s) * (0.5 + bk)
			"armor":
				var ks := ["sh_f", "sh_b", "el_f", "el_b"]
				nd.position = _pt(ks[i % 4]) + Vector3(0, 0, 0.05)
			"drift":
				nd.position = mid + Vector3(sin(t2 * 1.3 + i * 1.7) * 0.6 * hs, sin(t2 * 0.9 + i * 2.3) * 0.7 * hs, cos(t2 + i) * 0.2)
			"fan":
				var fa := PI * 0.25 + PI * 0.5 * float(i) / float(n - 1)
				var base := _pt("neck") + Vector3(0, -0.1 * hs, -0.1)
				nd.position = base + Vector3(-float(f.facing) * cos(fa) * 0.45 * hs, sin(fa) * 0.45 * hs, 0)
				nd.rotation = Vector3(0, 0, fa + sin(t2 * 5.0) * 0.08)
			"swirl":
				var wa := a + t2 * 2.4
				var wr := 0.5 * hs + 0.1 * hs * sin(t2 * 2.0 + i)
				nd.position = Vector3(cos(wa) * wr, fmod(t2 * 0.5 + float(i) / float(n), 1.0) * sprite_h, sin(wa) * 0.25)
				nd.rotation = Vector3(t2 * 3.0 + i, t2 * 2.0, wa)
			"tails":
				var ta := PI * 0.6 + PI * 0.8 * float(i) / float(n - 1)
				var tb := _pt("hips") + Vector3(0, 0.1 * hs, -0.12)
				var tr := 0.55 * hs + sin(t2 * 4.0 + i) * 0.05 * hs
				nd.position = tb + Vector3(-float(f.facing) * absf(cos(ta)) * tr, sin(ta) * tr * 0.8, 0)
				nd.scale = Vector3.ONE * float(b.s) * (0.8 + 0.25 * sin(t2 * 8.0 + i))


static func _rot_about(p: Vector2, ang_rad: float) -> Transform2D:
	var r := Transform2D(ang_rad, Vector2.ZERO)
	return Transform2D(ang_rad, p - r * p)


static func _ik(s: Vector2, e: Vector2, h: Vector2, target: Vector2, bend_sign: float) -> Array:
	# IK de 2 ossos em 2D: devolve [ângulo do osso 1, nova junta do meio, ângulo do osso 2]
	var l1 := s.distance_to(e)
	var l2 := e.distance_to(h)
	var dv := target - s
	var d := clampf(dv.length(), absf(l1 - l2) + 0.001, (l1 + l2) * 0.999)
	var base := dv.angle()
	var c := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	var a1 := base + bend_sign * acos(c)
	var e2 := s + Vector2.from_angle(a1) * l1
	var t1 := wrapf(a1 - (e - s).angle(), -PI, PI)
	var t2 := wrapf((s + dv.normalized() * d - e2).angle() - (h - e).angle(), -PI, PI)
	return [t1, e2, t2]


static func _bend(s: Vector2, e: Vector2, h: Vector2, fallback: float) -> float:
	# lado para onde a junta já dobra no desenho; se estiver reta, usa o padrão
	var line := h - s
	var off := line.cross(e - s) / maxf(line.length(), 0.001)
	if absf(off) < line.length() * 0.035:
		return fallback
	return signf(off)


func _chain(parent: Transform2D, s: Vector2, e: Vector2, h: Vector2, target_parent: Vector2, bend: float) -> Array:
	var r := _ik(s, e, h, target_parent, bend)
	var upper := parent * _rot_about(s, r[0])
	var e2: Vector2 = r[1]
	var lower := parent * Transform2D(0.0, e2 - e) * _rot_about(e, r[2])
	# extremidade (pé): acompanha a posição do tornozelo, mas mantém a orientação do pai
	var tip := parent * Transform2D(0.0, (lower * h) - h)
	return [upper, lower, tip]


func _foot_world_to_img(f, wx: float) -> float:
	var img2w := -1.0 if f.facing != art_face else 1.0
	return (wx - f.pos.x) * img2w


func _step_time(f) -> float:
	return float(pers.step_t) * (0.55 if f.running else 1.0)


func _lead(f) -> float:
	# onde o corpo vai estar quando o pé pousar (+ um pouco à frente)
	if absf(f.vel.x) < 0.3:
		return 0.0
	return f.vel.x * _step_time(f) * 0.6 + signf(f.vel.x) * float(pers.stride) * 0.25


func _update_feet(f, st: String, dt: float) -> void:
	# passos: o pé fica preso no chão e só levanta quando precisa (sem deslizar)
	var img2w := -1.0 if f.facing != art_face else 1.0
	var ground_states := ["idle", "intro", "prejump", "walk", "block", "blockstun", "crouch", "hitstun", "stagger", "attack", "special", "getup", "victory", "defeat", "dodge", "super", "transform", "transform_out", "skill"]
	var on_ground: bool = f.on_ground() and st in ground_states
	var lead := _lead(f)
	for k in ["f", "b"]:
		var ft: Dictionary = feet[k]
		var rest_w: float = f.pos.x + _rest_x(k) * img2w
		if not on_ground or is_nan(float(ft.planted)):
			ft.planted = rest_w; ft.stepping = false
			continue
		if ft.stepping:
			ft.to = rest_w + lead  # o alvo acompanha o corpo durante o passo
			ft.t += dt / _step_time(f)
			if ft.t >= 1.0:
				ft.stepping = false; ft.planted = ft.to
				_dust_puff(3, 0.2)
	if not on_ground:
		return
	var moving := absf(f.vel.x) > 0.3
	var lim: float = float(pers.stride) * (0.22 if moving else 0.3)
	if st == "crouch": lim *= 0.5
	# escolhe o pé mais "atrasado" para dar o passo (um de cada vez)
	var worst := ""; var werr := 0.0
	for k in ["f", "b"]:
		var ft: Dictionary = feet[k]
		if ft.stepping: return
		var rest_w: float = f.pos.x + _rest_x(k) * img2w
		var err := absf(float(ft.planted) - (rest_w + lead * 0.3))
		if err > lim and err > werr:
			worst = k; werr = err
	if worst != "":
		var ft: Dictionary = feet[worst]
		var rest_w: float = f.pos.x + _rest_x(worst) * img2w
		ft.from = ft.planted; ft.to = rest_w + lead; ft.t = 0.0; ft.stepping = true


## base mais fechada que o pôster (pernas abertas do desenho ficam numa postura natural)
const STANCE := 0.85   # postura reta: pés quase na abertura do desenho (fechar demais entorta os joelhos)
func _rest_x(k: String) -> float:
	var c: float = (rpiv.fhip.x + rpiv.bhip.x) * 0.5
	return c + (float(rpiv[k + "ankle"].x) - c) * float(mset.get("base", STANCE))


func _foot_target(f, k: String) -> Vector2:
	var ft: Dictionary = feet[k]
	var ank: Vector2 = rpiv[k + "ankle"]
	if is_nan(float(ft.planted)):
		return Vector2(_rest_x(k), ank.y)
	var wx: float = ft.planted
	var lift := 0.0
	if ft.stepping:
		var u: float = clampf(ft.t, 0, 1)
		var e := u * u * (3.0 - 2.0 * u)
		wx = lerpf(ft.from, ft.to, e)
		lift = sin(u * PI) * float(pers.step_h)
	return Vector2(_foot_world_to_img(f, wx), ank.y + lift)


func _apply_rig(f = null) -> void:
	var fs := float(art_face)
	var root := Transform2D(0.0, Vector2(rp.hx * fs, rp.hy)) * _rot_about(rpiv.hip, -deg_to_rad(rp.hip) * fs)
	# contrapposto: o tronco gira ao contrário da pelve (rp.chest)
	var torso := root * _rot_about(rpiv.hip, -deg_to_rad(rp.lean + rp.chest) * fs)
	var head := torso * _rot_about(rpiv.neck, -deg_to_rad(rp.nod) * fs)
	# braços (alvo da mão no espaço do tronco)
	var arms := []
	for k in ["f", "b"]:
		var S: Vector2 = rpiv[k + "sh"]; var E: Vector2 = rpiv[k + "el"]; var Hd: Vector2 = rpiv[k + "hand"]
		var full := (S.distance_to(E) + E.distance_to(Hd)) * 0.98
		var tgt := Hd + Vector2(rp[k + "hx"] * fs, rp[k + "hy"])
		var pw: float = rp.fpunch if k == "f" else rp.bpunch
		if pw > 0.001:
			var ang := deg_to_rad(rp.fpang if k == "f" else 0.0)
			var reach := S + Vector2(cos(ang) * fs, sin(ang)) * full
			tgt = tgt.lerp(reach, clampf(pw, 0, 1))
		if rp.guard > 0.001:
			var gd := S + Vector2(0.06 * fs, 0.1) * (sprite_h / 1.9) * (1.0 if k == "f" else 0.7)
			tgt = tgt.lerp(gd, clampf(rp.guard, 0, 1))
		if rp.flat > 0.001:
			# deitado: braço solto ao longo do corpo
			var side := S + Vector2((0.04 if k == "f" else -0.04) * fs, -0.36) * (sprite_h / 1.9)
			tgt = tgt.lerp(side, clampf(rp.flat, 0, 1))
		var ac := _chain(torso, S, E, Hd, tgt, _bend(S, E, Hd, -fs))
		arms.append_array([ac[0], ac[1]])
	# pernas (alvo do tornozelo no espaço da imagem -> espaço do quadril)
	var legs := []
	var inv := root.affine_inverse()
	for k in ["f", "b"]:
		var P: Vector2 = rpiv[k + "hip"]; var K: Vector2 = rpiv[k + "knee"]; var A: Vector2 = rpiv[k + "ankle"]
		var tgt_img: Vector2 = _foot_target(f, k) if f != null else A
		var tl := inv * tgt_img
		var full := (P.distance_to(K) + K.distance_to(A)) * 0.97
		if rp.tuck > 0.001:
			tl = tl.lerp(A + Vector2((0.12 if k == "f" else -0.02) * fs, 0.3) * (sprite_h / 1.9), clampf(rp.tuck, 0, 1))
		if k == "f" and rp.knee > 0.001:
			# joelhada: coxa sobe para a frente e a canela fica pendurada
			tl = tl.lerp(P + Vector2(0.5 * fs, -0.42) * full, clampf(rp.knee, 0, 1))
		if k == "f" and rp.kick > 0.001:
			var ka := deg_to_rad(rp.kang)
			var kt := P + Vector2(sin(ka) * fs, -cos(ka)) * full
			tl = tl.lerp(kt, clampf(rp.kick, 0, 1))
		if rp.flat > 0.001:
			# deitado: pernas juntas e esticadas embaixo do quadril
			var cxp: float = rpiv.hip.x + (0.05 if k == "f" else -0.05) * fs * (sprite_h / 1.9)
			tl = tl.lerp(Vector2(cxp, P.y - full * 0.97), clampf(rp.flat, 0, 1))
		var lc := _chain(root, P, K, A, tl, _bend(P, K, A, fs))  # joelho dobra como no desenho (reto: para a frente)
		# o pé fica reto em relação ao chão quando apoiado (desfaz a rotação do quadril)
		var foot_t: Transform2D = lc[2]
		var o2 := foot_t * A
		var flat := Transform2D(0.0, o2 - A)
		var kw := clampf(rp.kick, 0, 1) if k == "f" else 0.0
		var tuckw := clampf(rp.tuck, 0, 1)
		# apoiado: pé reto; chutando/no ar: pé acompanha a canela
		var lifted := 0.0
		if f != null and feet.has(k) and feet[k].stepping:
			lifted = sin(clampf(feet[k].t, 0, 1) * PI)
		lc[2] = flat.interpolate_with(lc[1], clampf(maxf(0.45 + 0.35 * lifted, maxf(kw, tuckw * 0.8)), 0, 1))
		legs.append_array(lc)
	var sec := root * _rot_about(rpiv.sec, -sec_a * fs) if rpiv.has("sec") else root
	var bones := [root, torso, head, arms[0], arms[1], arms[2], arms[3], legs[0], legs[1], legs[3], legs[4], legs[2], legs[5], sec]
	# pontos do corpo desenhado (caixas de dano e ponto de impacto dos golpes)
	var hu := Vector2(0, sprite_h * 0.07)
	pts = {"hips": root * rpiv.hip, "neck": torso * rpiv.neck, "head": head * (rpiv.neck + hu),
		"sh_f": torso * rpiv.fsh, "el_f": arms[0] * rpiv.fel, "hand_f": arms[1] * rpiv.fhand,
		"sh_b": torso * rpiv.bsh, "el_b": arms[2] * rpiv.bel, "hand_b": arms[3] * rpiv.bhand,
		"hip_f": root * rpiv.fhip, "kn_f": legs[0] * rpiv.fknee, "foot_f": legs[1] * rpiv.fankle,
		"hip_b": root * rpiv.bhip, "kn_b": legs[3] * rpiv.bknee, "foot_b": legs[4] * rpiv.bankle}
	# armas e instrumentos aumentam o alcance da mão que segura
	var wr: Dictionary = WEAPON_REACH.get(char_id, {})
	for k in ["f", "b"]:
		var hd: Vector2 = pts["hand_" + k]; var el: Vector2 = pts["el_" + k]
		pts["tip_" + k] = hd + (hd - el).normalized() * float(wr.get(k, 0.0)) * (sprite_h / 1.9)
	var ms := PackedVector4Array(); var ts := PackedVector2Array()
	for b in bones:
		var t2: Transform2D = b
		ms.append(Vector4(t2.x.x, t2.y.x, t2.x.y, t2.y.y))
		ts.append(t2.origin)
	_sp("bone_m", ms)
	_sp("bone_t", ts)


# ---- personalidade de movimento de cada lutador
# stance: altura da base (agachar), lean: inclinação, guard: altura das mãos, bounce: gingado,
# swag: balanço do quadril ao andar, v: animação de vitória, d: animação de derrota
const MOVESET := {
	"fujango":   {"stance": 0.09, "lean": 8.0, "guard": 0.6, "bounce": 1.1, "swag": 0.3, "v": "spin", "d": "kneel"},
	"curumim":   {"stance": 0.05, "lean": 4.0, "guard": 0.9, "bounce": 1.3, "swag": 0.2, "v": "point", "d": "head_shake", "dodgy": true},
	"ze":        {"stance": 0.03, "lean": 2.0, "guard": 0.4, "bounce": 0.3, "swag": 0.4, "v": "paint", "d": "sit"},
	"gastao":    {"stance": 0.06, "lean": 6.0, "guard": 0.8, "bounce": 1.2, "swag": 0.2, "v": "hop_punch", "d": "hands_knees", "dodgy": true},
	"leo":       {"stance": 0.07, "lean": 5.0, "guard": 0.7, "bounce": 0.5, "swag": 0.1, "v": "howl", "d": "kneel"},
	"barolo":    {"stance": 0.04, "lean": -2.0, "guard": 0.3, "bounce": 0.8, "swag": 1.0, "v": "rock", "d": "slump"},
	"ratoneon":  {"stance": 0.05, "lean": 6.0, "guard": 0.2, "bounce": 0.4, "swag": 0.6, "v": "flex", "d": "kneel"},
	"jaguar":    {"stance": 0.1, "lean": 9.0, "guard": 0.5, "bounce": 0.7, "swag": 0.2, "v": "kick_pose", "d": "hands_knees"},
	"pantera":   {"stance": 0.06, "lean": 3.0, "guard": 0.6, "bounce": 0.9, "swag": 0.9, "v": "dance", "d": "sit"},
	"gorila":    {"stance": 0.08, "lean": 10.0, "guard": 0.4, "bounce": 0.2, "swag": 0.5, "v": "chest_beat", "d": "slump"},
	"cobra":     {"stance": 0.04, "lean": 4.0, "guard": 0.5, "bounce": 0.3, "swag": 1.2, "v": "sway", "d": "kneel"},
	"boto":      {"stance": 0.03, "lean": -3.0, "guard": 0.3, "bounce": 0.6, "swag": 1.0, "v": "dance", "d": "sit"},
	"galoouro":  {"stance": 0.08, "lean": 5.0, "guard": 0.8, "bounce": 0.6, "swag": 0.2, "v": "flex", "d": "hands_knees"},
	"galoturbo": {"stance": 0.04, "lean": 2.0, "guard": 0.5, "bounce": 1.1, "swag": 0.7, "v": "point", "d": "head_shake"},
	"javali":    {"stance": 0.09, "lean": 12.0, "guard": 0.5, "bounce": 0.3, "swag": 0.3, "v": "chest_beat", "d": "slump"},
	"tatuferro": {"stance": 0.05, "lean": 2.0, "guard": 0.7, "bounce": 0.3, "swag": 0.5, "v": "hat_tip", "d": "sit"},
	"jacare":    {"stance": 0.06, "lean": 5.0, "guard": 0.6, "bounce": 0.1, "swag": 0.3, "v": "flex", "d": "slump"},
	"macaco":    {"stance": 0.07, "lean": 7.0, "guard": 0.6, "bounce": 1.4, "swag": 0.6, "v": "hop_punch", "d": "head_shake", "dodgy": true},
	"puma":      {"stance": 0.09, "lean": 9.0, "guard": 0.7, "bounce": 0.8, "swag": 0.4, "v": "kick_pose", "d": "kneel"},
	"raposa":    {"stance": 0.05, "lean": 3.0, "guard": 0.8, "bounce": 0.7, "swag": 0.5, "v": "bow", "d": "hands_knees", "dodgy": true},
	"carneiro":  {"stance": 0.04, "lean": 0.0, "guard": 0.4, "bounce": 0.5, "swag": 0.9, "v": "peace", "d": "sit"},
	"onca":      {"stance": 0.1, "lean": 10.0, "guard": 0.5, "bounce": 0.7, "swag": 0.3, "v": "howl", "d": "kneel"},
	"touro":     {"stance": 0.08, "lean": 11.0, "guard": 0.6, "bounce": 0.2, "swag": 0.3, "v": "chest_beat", "d": "slump"},
	"naja":      {"stance": 0.05, "lean": 5.0, "guard": 0.6, "bounce": 0.4, "swag": 1.2, "v": "sway", "d": "kneel"},
	"tatubala":  {"stance": 0.07, "lean": 8.0, "guard": 0.8, "bounce": 1.3, "swag": 0.2, "v": "spin", "d": "head_shake", "dodgy": true},
	"jurema":    {"stance": 0.05, "lean": 2.0, "guard": 0.6, "bounce": 0.9, "swag": 1.1, "v": "dance", "d": "sit"},
	"galobravo": {"stance": 0.09, "lean": 6.0, "guard": 0.9, "bounce": 0.4, "swag": 0.1, "v": "bow", "d": "kneel"},
	"roqueiro":  {"stance": 0.04, "lean": -4.0, "guard": 0.2, "bounce": 1.0, "swag": 1.0, "v": "rock", "d": "slump"},
	# descontraído e confiante: peito aberto, gingado largo, mexe no cabelo
	# base = abertura das pernas igual à do desenho (pernas retas e próximas: fechar mais cruza os pés)
	"alexandre": {"stance": 0.03, "lean": 0.0, "guard": 0.3, "bounce": 0.35, "swag": 0.35, "base": 0.95, "v": "hair", "d": "dizzy_hair", "hair": true, "proud_run": true},
}
var mset := {}


## garras felinas: a pata sobe aberta e corta em arco (de cima para baixo ou de baixo para cima)
func _claw_targets(g: Dictionary, n: String, ph: float, a: float, ap: float, wind: float, hs: float) -> void:
	var arc := clampf((ph - 0.85) / 0.7, 0.0, 1.0)
	match n:
		"p1":  # arranhão rápido: pata da frente desce na diagonal
			g.fpunch = maxf(ap, wind * 0.55); g.fpang = lerpf(70.0, -28.0, arc)
			g.fhy = 0.12 * hs * wind; g.lean = 8.0 * a; g.hx = 0.04 * a * hs
		"p2":  # arranhão de volta: pata de trás sobe cortando de baixo para cima
			g.bpunch = maxf(ap, 0.3 * wind); g.bhy = lerpf(-0.12, 0.24, arc) * hs
			g.hip = 16.0 * a; g.lean = 10.0 * a; g.hx = 0.06 * a * hs; g.hy = -0.05 * hs * wind
			g.fhx = -0.05 * hs * ap; g.fhy = 0.06 * hs * ap
		"hp":  # arranhão duplo: as duas patas sobem e descem juntas
			g.fpunch = maxf(ap, wind * 0.6); g.fpang = lerpf(80.0, -35.0, arc)
			g.bpunch = maxf(ap * 0.9, wind * 0.5); g.bhy = lerpf(0.26, -0.06, arc) * hs
			g.lean = 16.0 * a - 6.0 * wind; g.hip = 10.0 * a; g.hx = 0.08 * a * hs
			g.hy = (0.03 * wind - 0.07 * ap) * hs
		"jp":  # bote: mergulho com as duas patas para baixo
			g.fpunch = maxf(ap, wind * 0.6); g.fpang = lerpf(60.0, -45.0, arc)
			g.bpunch = ap * 0.8; g.bhy = lerpf(0.2, -0.1, arc) * hs
			g.tuck = 0.75; g.lean = 18.0 * ap


func _victory_pose(g: Dictionary, kind: String, t: float, hs: float) -> void:
	match kind:
		"chest_beat":   # bate no peito
			var bt := sin(t * 9.0)
			g.fhx = -0.12 * hs * maxf(bt, 0); g.bhx = -0.1 * hs * maxf(-bt, 0); g.fhy = 0.18 * hs; g.bhy = 0.18 * hs
			g.lean = -6.0; g.nod = -10.0; g.hy = -0.04 * hs
		"hop_punch":   # pulinhos e soquinhos no ar
			g.hy = absf(sin(t * 10.0)) * 0.06 * hs; g.fpunch = 0.5 + 0.5 * sin(t * 14.0); g.fpang = 50.0
			g.bpunch = 0.5 - 0.5 * sin(t * 14.0)
		"kick_pose":   # ergue a perna e o punho
			g.kick = 0.6 + 0.2 * sin(t * 5.0); g.kang = 70.0; g.hip = sin(t * 4.0) * 12.0
			g.fpunch = 0.8; g.fpang = 80.0; g.lean = -8.0
		"bow":   # reverência e volta à guarda
			var bow := clampf(sin(t * 1.6) * 1.4, 0, 1)
			g.lean = 22.0 * bow; g.nod = 18.0 * bow; g.guard = 1.0 - bow
		"dance":   # dancinha
			g.hip = sin(t * 7.0) * 18.0; g.lean = sin(t * 3.5) * 10.0
			g.fhy = 0.25 * hs + sin(t * 7.0) * 0.08; g.bhy = 0.25 * hs - sin(t * 7.0) * 0.08
			g.hy = -absf(sin(t * 7.0)) * 0.05 * hs
		"spin":   # gira o corpo e para em pose
			g.hip = sin(t * 12.0) * 25.0 * clampf(2.0 - t, 0, 1); g.fpunch = 1.0; g.fpang = 60.0; g.kick = 0.3; g.kang = 40.0
			g.hy = -0.05 * hs
		"point":   # aponta e ri do adversário
			g.fpunch = 1.0; g.fpang = 10.0; g.nod = -8.0 + sin(t * 12.0) * 5.0; g.lean = -6.0
			g.hy = -absf(sin(t * 12.0)) * 0.02 * hs
		"paint":   # pinta no ar
			g.fpunch = 0.8; g.fpang = 30.0 + sin(t * 5.0) * 30.0; g.hip = sin(t * 2.5) * 6.0
		"howl":   # cabeça para cima, uivo/rugido
			g.nod = -25.0; g.lean = -12.0; g.fhy = -0.05 * hs; g.bhy = -0.05 * hs; g.bhx = -0.08 * hs
		"rock":   # braços para cima, roqueiro
			g.fhy = 0.38 * hs; g.bhy = 0.38 * hs; g.hip = sin(t * 9.0) * 10.0; g.nod = sin(t * 9.0) * 12.0
		"flex":   # mostra os músculos
			g.fhy = 0.3 * hs; g.bhy = 0.3 * hs; g.fhx = -0.05 * hs; g.bhx = 0.05 * hs; g.lean = -4.0; g.hy = -0.03 * hs
		"sway":   # balanço sinuoso
			g.hip = sin(t * 3.0) * 20.0; g.lean = sin(t * 3.0 + 1.0) * 12.0; g.nod = sin(t * 3.0 + 2.0) * 10.0
		"hat_tip":   # tira o chapéu
			g.fhy = 0.32 * hs; g.fhx = -0.05 * hs; g.lean = 8.0 * clampf(sin(t * 2.0) * 2.0, 0, 1)
		"peace":   # sinal de paz
			g.fpunch = 0.9; g.fpang = 70.0; g.hip = sin(t * 4.0) * 8.0; g.nod = sin(t * 4.0) * 6.0
		"hair":   # passa a mão no cabelo, joga para trás e sorri (de novo a cada 2,5 s)
			var cyc := fmod(t, 2.5) / 2.5
			_hair(g, clampf(sin(cyc * PI) * 1.6, 0, 1), cyc)
			g.hip = sin(t * 2.0) * 6.0; g.lean = -6.0; g.hy = -0.02 * hs
			g.bhy = 0.06 * hs


func _defeat_pose(g: Dictionary, kind: String, t: float, hs: float) -> void:
	match kind:
		"dizzy_hair":   # desorientado: cambaleia e depois ajeita o cabelo
			var dz := clampf(1.6 - t * 0.4, 0, 1)
			g.lean = sin(t * 3.0) * 14.0 * dz + 6.0; g.nod = sin(t * 3.0 + 1.0) * 16.0 * dz + 8.0
			g.hx = sin(t * 3.0) * 0.05 * hs * dz; g.hy = -0.06 * hs
			if t > 2.0:
				_hair(g, clampf((t - 2.0) * 1.5, 0, 1) * (0.6 + 0.4 * sin(t * 2.0)), fmod(t, 2.0) / 2.0)
		"kneel":   # cai de joelhos
			g.hy = -0.28 * hs; g.lean = 24.0; g.nod = 22.0; g.fhy = -0.12 * hs; g.bhy = -0.12 * hs
		"head_shake":   # balança a cabeça, inconformado
			g.hy = -0.06 * hs; g.lean = 10.0; g.nod = 12.0 + sin(t * 9.0) * 8.0; g.hip = sin(t * 9.0) * 6.0
		"sit":   # senta para trás, atordoado
			g.hy = -0.32 * hs; g.lean = -14.0; g.nod = 10.0; g.fhy = -0.15 * hs; g.bhy = -0.15 * hs; g.tuck = 0.4
		"hands_knees":   # mãos nos joelhos, sem fôlego
			g.hy = -0.1 * hs; g.lean = 32.0; g.nod = -6.0; g.fhy = -0.22 * hs; g.bhy = -0.22 * hs
			g.hy += sin(t * 5.0) * 0.01 * hs
		_:   # slump: ombros caídos
			g.lean = 20.0; g.nod = 20.0; g.hy = -0.08 * hs; g.fhy = -0.1 * hs; g.bhy = -0.1 * hs


func body_radius() -> float:
	# meia largura real do corpo (pela distância entre os ombros), para não atravessar o adversário
	if not rigged:
		return 0.375
	var sh: float = absf(rpiv.fsh.x - rpiv.bsh.x)
	return clampf(0.22 + sh * 0.5, 0.36, 0.55) + (0.03 if rig_style == "pesado" else 0.0)


func _update_hypno(f, t: float) -> void:
	# espiral girando sobre a cabeça de quem foi hipnotizado
	if f.hypno_t > 0.0:
		if hypno_fx == null:
			hypno_fx = Node3D.new(); add_child(hypno_fx)
			for k in 2:
				var tm := TorusMesh.new(); tm.inner_radius = 0.12 + k * 0.08; tm.outer_radius = 0.15 + k * 0.08
				var mi := MeshInstance3D.new(); mi.mesh = tm
				var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.albedo_color = Color(0.85, 0.3, 1.0) if k == 0 else Color(1, 1, 1)
				mi.material_override = m; hypno_fx.add_child(mi)
			for k in 3:
				var st := SphereMesh.new(); st.radius = 0.04; st.height = 0.08
				var mi2 := MeshInstance3D.new(); mi2.mesh = st
				var m2 := StandardMaterial3D.new(); m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m2.albedo_color = Color(1, 0.9, 0.3)
				mi2.material_override = m2; mi2.position = Vector3(cos(k * 2.1) * 0.3, 0.02, sin(k * 2.1) * 0.3)
				hypno_fx.add_child(mi2)
		hypno_fx.visible = true
		hypno_fx.position = Vector3(0, (sprite_h if is_sprite else 1.9) * 1.02, 0.1)
		hypno_fx.rotation.y = t * 6.0
		hypno_fx.rotation.x = 0.35
	elif hypno_fx:
		hypno_fx.visible = false


func _update_secondary(f, st: String, t: float, dt: float) -> void:
	# mola amortecida: o rabo/acessórios atrasam em relação ao corpo
	var vrel: float = f.vel.x * float(f.facing)
	var target := clampf(vrel * 0.05, -0.45, 0.45) + clampf(-f.vel.y * 0.03, -0.35, 0.35)
	target += sin(t * 2.2) * 0.06 + sin(t * 5.3) * 0.02
	if st in ["hitstun", "superhit", "stagger"]:
		target += sin(t * 25.0) * 0.25
	if st == "victory":
		target += sin(t * 6.0) * 0.2
	var k := 70.0; var c := 9.0
	sec_w += (k * (target - sec_a) - c * sec_w) * dt
	sec_a = clampf(sec_a + sec_w * dt, -0.7, 0.7)


func _strike(ph: float) -> float:
	# curva de golpe: preparação (negativo) -> execução/impacto (1) -> recuperação
	if ph < 1.0: return -0.45 * sin(ph * PI * 0.5)
	if ph < 2.0:
		# execução: sai rápido e desacelera (ease-out), passa um pouco do ponto e assenta (overshoot)
		var x := ph - 1.0
		var e := 1.0 - pow(1.0 - minf(x / 0.35, 1.0), 3.0)
		return e + 0.08 * sin(minf(x / 0.7, 1.0) * PI)
	var r := clampf(ph - 2.0, 0, 1)
	return 1.0 - r * r * (3.0 - 2.0 * r)


## Fudjango Claw Power: cortes diagonais, garras cruzadas e investida com três cortes.
func _claw_special(f, g: Dictionary, kind: String, ph: float, a: float, hs: float, t: float) -> void:
	var ap := maxf(a, 0.0); var wind := maxf(-a, 0.0) / 0.45
	match kind:
		"projectile":
			# cortes de energia: pata sobe alto atrás e desce cortando na diagonal, o corpo gira junto
			var arc := clampf((ph - 0.9) / 0.6, 0, 1)
			g.fpunch = maxf(ap, wind * 0.7); g.fpang = lerpf(80.0, -35.0, arc)
			g.bpunch = 0.6 * clampf((ph - 1.3) / 0.5, 0, 1); g.bhy = 0.1 * hs * wind
			g.lean = -8.0 * wind + 16.0 * ap; g.hip = -10.0 * wind + 18.0 * ap; g.chest = 6.0 * ap
			g.hy = -0.06 * hs * (wind + ap); g.hx = 0.06 * hs * ap
		"spin":
			# garras cruzadas: fecha os braços em X no peito e abre cortando para os lados
			if ph < 1.0:
				var c := clampf(ph, 0, 1)
				g.fhx = 0.12 * hs * c; g.bhx = -0.04 * hs * c; g.fhy = 0.2 * hs * c; g.bhy = 0.22 * hs * c
				g.lean = 10.0 * c; g.hy = -0.1 * hs * c; g.nod = 10.0 * c; g.guard = 0.6 * c
			else:
				var o := clampf((ph - 1.0) / 0.5, 0, 1)
				g.fpunch = 1.0; g.fpang = lerpf(60.0, -25.0, o); g.bpunch = 1.0 - 0.3 * o
				g.bhy = lerpf(0.25, -0.05, o) * hs
				g.lean = 18.0 - 8.0 * o; g.hip = 16.0; g.chest = 8.0; g.hy = -0.04 * hs; g.nod = -6.0
		"dash":
			# investida felina: corpo baixo e lançado; três cortes alternando as patas
			var s0 := float(f.cur_atk.get("startup", 0.12)); var ac := float(f.cur_atk.get("active", 0.3))
			var u := clampf((f.state_t - s0) / maxf(ac, 0.01), 0, 1)
			var cut := int(u * 3.0); var cu := fmod(u * 3.0, 1.0)
			g.lean = 22.0; g.hy = -0.1 * hs; g.hip = 14.0 if cut % 2 == 0 else -10.0
			if f.state_t < s0:
				g.fhy = 0.15 * hs; g.bhy = 0.15 * hs; g.lean = 12.0
			elif cut % 2 == 0:
				g.fpunch = 1.0; g.fpang = lerpf(70.0, -30.0, cu); g.bpunch = 0.2
			else:
				g.bpunch = 1.0; g.fpunch = 0.3; g.fpang = 20.0; g.bhy = lerpf(0.2, -0.05, cu) * hs


## Mão da frente no cabelo (passa os dedos e joga para trás). w = quanto, sweep = 0..1 do gesto.
func _hair(g: Dictionary, w: float, sweep: float) -> void:
	if w <= 0.001 or not rpiv.has("fhand"):
		return
	var fs := float(art_face)
	var hd: Vector2 = rpiv.fhand
	var top: Vector2 = rpiv.neck + Vector2(0.0, sprite_h * 0.085)
	top.x += -fs * sprite_h * (0.02 + 0.07 * sweep)   # desliza para trás da cabeça
	top.y += sprite_h * 0.015 * sin(sweep * PI)
	g.fhx = lerpf(g.fhx, (top.x - hd.x) / fs, w)
	g.fhy = lerpf(g.fhy, top.y - hd.y, w)
	g.guard = g.guard * (1.0 - w)
	g.fpunch = g.fpunch * (1.0 - w)
	g.nod = lerpf(g.nod, -10.0 - 6.0 * sweep, w)
	g.lean = lerpf(g.lean, -6.0, w * 0.7)


func _rig_targets(f, st: String, t: float) -> Dictionary:
	var g := {}
	for k in RIG_KEYS:
		g[k] = 0.0
	var hs := sprite_h / 1.9
	var bob: float = pers.bob
	var w: float = pers.weight
	var ag: float = pers.agility
	# olhar: cabeça acompanha a altura do adversário
	if f.opponent:
		g.nod = clampf(-(f.opponent.pos.y - f.pos.y) * 8.0, -10.0, 10.0)
	match st:
		"idle", "intro":
			# postura de combate própria de cada lutador
			var bf: float = float(mset.get("bounce", 0.6))
			var b := sin(t * (2.6 + bf * 2.4) / w)
			g.hy = -bob * (0.6 + 0.4 * b) - float(mset.get("stance", 0.05)) * hs
			g.hy -= absf(sin(t * (4.0 + bf * 2.0))) * 0.03 * hs * bf
			g.lean = float(mset.get("lean", 3.0)) + 1.5 * b; g.guard = float(mset.get("guard", 0.4))
			g.hip = sin(t * 1.7) * 4.0 * float(mset.get("swag", 0.4))
			if mset.get("dodgy", false):
				# esquivas curtas e imprevisíveis no lugar
				var dz := sin(t * 1.9) * sin(t * 3.1)
				if dz > 0.55: g.lean -= 12.0 * (dz - 0.55) / 0.45; g.hx -= 0.06 * hs * (dz - 0.55) / 0.45
			g.fhy = 0.012 * b * hs; g.bhy = -0.01 * b * hs; g.fhx = 0.008 * b
			if mset.get("hair", false):
				# de vez em quando passa a mão no cabelo (a cada ~6 s, dura ~1,3 s)
				var cyc := fmod(t, 6.0)
				if cyc > 4.5 and cyc < 5.8:
					var u := (cyc - 4.5) / 1.3
					_hair(g, sin(u * PI), u)
		"walk":
			var mv: float = signf(f.vel.x) * float(f.facing)
			var stepping := 0.0
			for k in ["f", "b"]:
				if feet.has(k) and feet[k].stepping: stepping = sin(clampf(feet[k].t, 0, 1) * PI)
			g.hy = -bob * (1.4 - stepping * 0.9) - (0.04 * hs if f.running else 0.0)
			# inclinação proporcional à velocidade (arranque e freada com peso)
			var spdk := clampf(absf(f.vel.x) / (6.4 if f.running else 3.0), 0.0, 1.0)
			g.lean = (12.0 if f.running else 5.0) * mv * spdk
			var ph := t * (16.0 if f.running else 10.0)
			g.chest = -(3.0 + 6.0 * float(mset.get("swag", 0.4))) * sin(ph - 0.6) * spdk
			g.hx += 0.02 * hs * sin(ph * 0.5 * 2.0 + 1.2) * spdk * mv   # peso passa de um pé para o outro   # tronco contra a pelve, um pouco atrasado
			g.hip = (4.0 + 10.0 * float(mset.get("swag", 0.4))) * sin(t * (16.0 if f.running else 10.0))   # quadril gira com o passo (gingado próprio)
			g.hy -= float(mset.get("stance", 0.05)) * hs * 0.6
			var sw := sin(t * (16.0 if f.running else 10.0))
			g.fhx = 0.05 * sw * hs; g.bhx = -0.05 * sw * hs
			g.guard = 0.15 if f.running else float(mset.get("guard", 0.4)) * 0.7
			if f.running and mset.get("proud_run", false):
				# corrida exageradamente confiante: peito estufado, inclinado para trás, braços balançando largo
				g.lean = -7.0 * spdk; g.chest = 6.0 * spdk; g.nod = -8.0 * spdk
				g.fhx = 0.12 * sw * hs; g.bhx = -0.12 * sw * hs; g.fhy = 0.06 * hs * absf(sw); g.bhy = 0.06 * hs * absf(sw)
		"prejump":
			# 1. preparação: joelhos dobram, braços descem para trás
			g.hy = -0.12 * hs; g.lean = 10.0 + 6.0 * float(f.jump_dir * f.facing)
			g.fhx = -0.08 * hs; g.bhx = -0.1 * hs; g.fhy = -0.05 * hs; g.bhy = -0.05 * hs
		"jump":
			var vy: float = f.vel.y
			var vmax: float = Fighter.JUMP_V * f.jump_mul
			var dirj: float = signf(f.vel.x) * float(f.facing)  # +1 pulo para frente, -1 para trás
			var up := clampf(vy / vmax, -1.0, 1.0)
			if up > 0.55:
				# 2. impulso: pernas estendidas, braços sobem
				g.tuck = 0.0; g.fhy = 0.22 * hs; g.bhy = 0.2 * hs; g.lean = -2.0 + 6.0 * dirj
			elif up > -0.35:
				# 3/4. no ar: joelhos recolhidos, braços abertos para equilibrar, quadril gira conforme a direção
				var apex := 1.0 - absf(up) / 0.55
				g.tuck = 0.55 + 0.4 * apex
				g.fhy = 0.1 * hs; g.bhy = 0.14 * hs; g.fhx = 0.06 * hs; g.bhx = -0.08 * hs
				g.lean = 8.0 * dirj + 4.0; g.hip = 14.0 * dirj * apex
			else:
				# preparando a aterrissagem: pernas esticam para o chão, braços equilibram
				g.tuck = 0.2; g.fhy = 0.16 * hs; g.bhy = 0.18 * hs; g.lean = 6.0 * dirj
		"crouch":
			g.hy = -0.13 * hs; g.lean = 8.0; g.guard = 0.5
			if absf(f.vel.x) > 0.1:
				# andando agachado: quadril balança e o corpo sobe e desce a cada passo
				g.hip = sin(t * 9.0) * 7.0; g.hy -= absf(sin(t * 9.0)) * 0.018 * hs
				g.lean = 8.0 + 5.0 * signf(f.vel.x) * float(f.facing)
			if f.inp.block:
				g.guard = 1.0; g.lean = 4.0   # defesa baixa
		"block", "blockstun":
			if f.low_guard and st == "blockstun":
				g.hy = -0.13 * hs; g.guard = 1.0; g.lean = 4.0
			else:
				g.guard = 1.0; g.lean = -5.0; g.hx = -0.03; g.hy = -0.04 * hs; g.nod = 6.0
			if st == "blockstun":
				g.hx -= 0.04 * hs; g.lean -= 4.0
		"attack":
			var ph: float = f._phase()
			var n: String = f.cur_name
			var a := _strike(ph)
			var ap := maxf(a, 0.0)
			var wind := maxf(-a, 0.0) / 0.45
			if f.char_id in Fighter.CLAW_USERS and n in ["p1", "p2", "hp", "jp"]:
				_claw_targets(g, n, ph, a, ap, wind, hs)
				return g
			match String(f.cur_atk.get("anim", "")):
				"grab":
					# agarrão: abre os dois braços, avança o tronco, fecha e puxa
					var pull := clampf(ph - 2.0, 0, 1)
					g.fpunch = ap * (1.0 - pull); g.bpunch = ap * 0.85 * (1.0 - pull); g.fpang = 8.0
					g.fhy = 0.08 * hs * wind; g.bhy = 0.08 * hs * wind
					g.lean = 16.0 * a - 12.0 * pull; g.hx = 0.08 * a * hs - 0.05 * pull * hs; g.hip = 10.0 * a - 14.0 * pull
					g.hy = -0.05 * hs * (ap + wind)
					g.fhx -= 0.12 * hs * pull; g.bhx -= 0.1 * hs * pull
					return g
				"bottle":
					# garrafada: ergue a garrafa por trás da cabeça e desce em arco
					var sw2 := clampf((ph - 0.9) / 0.6, 0, 1)
					g.bhy = lerpf(0.42, -0.05, sw2) * hs * maxf(wind, ap)
					g.bhx = lerpf(-0.06, 0.32, sw2) * hs * maxf(wind, ap)
					g.lean = -8.0 * wind + 18.0 * ap; g.nod = 10.0 * ap; g.hip = 14.0 * a
					g.hx = 0.06 * a * hs; g.hy = -0.04 * hs * ap; g.guard = 0.4
					return g
			match n:
				"p1":  # jab: braço da frente, rápido, pouco corpo
					g.fpunch = ap; g.fpang = 5.0; g.lean = 6.0 * a; g.hx = 0.03 * a * hs; g.guard = 0.5
				"p2":  # gancho com a mão da frente: arco de fora para dentro, quadril e ombro giram
					var arc2 := clampf((ph - 0.85) / 0.7, 0.0, 1.0)
					g.fpunch = maxf(ap, wind * 0.4); g.fpang = lerpf(38.0, -4.0, arc2)
					g.hip = 16.0 * a; g.lean = 14.0 * a; g.hx = 0.07 * a * hs; g.hy = -0.03 * hs
					g.bhy = 0.06 * hs * ap
				"hp":  # gancho/soco pesado: arco do braço com giro do tronco
					var arc := clampf(ph - 1.0, 0, 1)
					g.fpunch = 0.85 * ap; g.fpang = lerpf(55.0, 0.0, arc) if ph >= 1.0 else 30.0
					g.hip = 20.0 * a; g.lean = 14.0 * a; g.hx = 0.07 * a * hs; g.hy = -0.05 * hs * (ap + wind)
					g.bhy = 0.08 * hs * ap
				"cp":  # uppercut: pernas empurram de baixo para cima
					g.fpunch = ap; g.fpang = 75.0
					g.hy = lerpf(-0.16, 0.02, ap) * hs if ph >= 1.0 else -0.16 * hs
					g.lean = -4.0 * ap + 10.0 * wind; g.hip = 10.0 * a
				"el":  # cotovelada: braço dobrado, ombro e quadril giram para dentro
					g.fpunch = 0.5 * ap; g.fpang = 28.0; g.lean = 18.0 * a; g.hx = 0.08 * a * hs; g.hip = 16.0 * a
					g.bhy = 0.06 * hs * ap; g.guard = 0.2
				"kn":  # joelhada: sobe o joelho e puxa o adversário com o corpo
					g.knee = ap; g.lean = -8.0 * ap + 6.0 * wind; g.hy = 0.03 * hs * ap; g.hx = 0.05 * a * hs
					g.fhy = 0.1 * hs * ap; g.bhy = 0.1 * hs * ap; g.guard = 0.5
				"jp":  # soco aéreo para baixo
					g.fpunch = ap; g.fpang = -35.0; g.tuck = 0.7; g.lean = 10.0
				"k1":  # chute frontal: perna sobe reta, tronco vai para trás
					g.kick = ap; g.kang = 85.0; g.lean = -12.0 * ap + 6.0 * wind; g.hip = -8.0 * ap
					g.bhx = 0.06 * hs * ap; g.guard = 0.6; g.tuck = 0.0
				"k2":  # chute alto: giro do quadril, braços equilibram
					g.kick = ap; g.kang = 118.0; g.lean = -20.0 * ap + 8.0 * wind; g.hip = -14.0 * ap
					g.fhx = -0.1 * hs * ap; g.bhx = 0.12 * hs * ap; g.bhy = 0.12 * hs * ap; g.hy = -0.03 * hs * ap
				"lk":  # chute baixo: abaixa e varre
					g.kick = ap * 0.75; g.kang = 55.0; g.lean = 14.0 * ap; g.hy = -0.1 * hs; g.guard = 0.7
				"jk":  # chute lateral aéreo
					g.kick = ap; g.kang = 95.0; g.lean = -25.0 * ap; g.tuck = 0.6; g.guard = 0.5
				_:
					g.fpunch = ap
		"special":
			var kind: String = f.cur_atk.get("kind", "")
			var ph2: float = f._phase()
			var a2 := _strike(ph2)
			if f.kit.get("claw_trail", false) and kind in ["projectile", "spin", "dash"]:
				_claw_special(f, g, kind, ph2, a2, hs, t)
				return g
			match kind:
				"burst":
					# CHATGPT!: levanta a mão, passa no cabelo, fecha os olhos e sorri, energia, grito e explosão
					var tt: float = f.state_t
					var su: float = float(f.cur_atk.get("startup", 1.15))
					if tt < su:
						var u := clampf(tt / su, 0, 1)
						if u < 0.22:   # 1. levanta a mão
							var r := u / 0.22
							g.fhy = 0.2 * hs * r; g.fhx = -0.02 * hs * r; g.guard = 0.0; g.lean = -2.0 * r
						else:          # 2-3. passa os dedos no cabelo e joga para trás
							var sweep := clampf((u - 0.22) / 0.4, 0, 1)
							_hair(g, 1.0, sweep)
							# 4-5. olhos fechados e sorriso: cabeça inclina para trás, peito se abre, energia sobe
							var glow := clampf((u - 0.6) / 0.4, 0, 1)
							g.nod = lerpf(g.nod, -20.0, glow); g.lean = -6.0 - 6.0 * glow; g.chest = 6.0 * glow
							g.hy = -0.05 * hs * glow + sin(t * 40.0) * 0.006 * hs * glow
							g.bhy = 0.1 * hs * glow; g.bhx = 0.08 * hs * glow
					else:
						# 6-8. grito e explosão: braços se abrem, corpo projetado para frente, depois recupera
						var r2 := clampf((tt - su) / 0.6, 0, 1)
						var open := 1.0 - r2 * r2
						g.fhy = 0.22 * hs * open; g.bhy = 0.26 * hs * open
						g.fhx = 0.12 * hs * open; g.bhx = -0.12 * hs * open
						g.lean = -10.0 * open; g.nod = -16.0 * open; g.chest = 8.0 * open
						g.hy = 0.03 * hs * open
				"projectile":
					if sings:
						# cantando: cabeça para cima, peito aberto, braços abertos
						var sg := maxf(a2, 0)
						g.nod = -22.0 * sg; g.lean = -10.0 * sg; g.fhy = 0.22 * hs * sg; g.bhy = 0.2 * hs * sg
						g.fhx = 0.08 * hs * sg; g.bhx = -0.1 * hs * sg; g.hip = sin(t * 8.0) * 6.0 * sg
					else:
						g.fpunch = maxf(a2, 0); g.bpunch = maxf(a2, 0) * 0.8; g.lean = 10.0 * a2; g.hy = -0.06 * hs; g.hip = 8.0 * a2
				"dash":
					g.lean = 18.0; g.fpunch = 1.0; g.hy = -0.08 * hs; g.hip = 12.0
				"spin":
					g.fpunch = 1.0; g.fpang = 30.0; g.bpunch = 1.0; g.kick = 0.5; g.kang = 60.0; g.hip = sin(t * 20.0) * 20.0
				"sweep":
					g.kick = 1.0; g.kang = 75.0; g.hy = -0.12 * hs; g.lean = 18.0
		"super":
			var even: bool = f.super_step % 2 == 0
			g.fpunch = 1.0 if even else 0.0; g.bpunch = 0.0 if even else 0.6; g.kick = 0.0 if even else 1.0; g.kang = 95.0
			g.lean = 12.0 if even else -10.0; g.hy = -0.05 * hs; g.hip = 15.0 if even else -12.0
		"stagger":
			# perde o equilíbrio e balança antes de se recuperar
			var kk2 := 1.0 - clampf(f.state_t / maxf(f.stun_t, 0.1), 0, 1)
			g.lean = sin(t * 11.0) * 12.0 * kk2 - 6.0 * kk2; g.nod = sin(t * 11.0 + 0.6) * 10.0 * kk2
			g.hy = -0.08 * hs * kk2; g.fhx = sin(t * 11.0) * 0.08 * hs; g.bhx = -sin(t * 11.0) * 0.08 * hs
			g.fhy = 0.12 * hs * kk2; g.bhy = 0.14 * hs * kk2
		"hitstun", "superhit":
			# reação conforme o tipo e a intensidade do golpe, depois recupera a postura
			var kk := 1.0 - clampf(f.state_t / maxf(f.stun_t, 0.1), 0, 1)
			var hi: bool = f.last_hit_y > 0.7
			var e := kk * kk * (3.0 - 2.0 * kk)
			match f.last_hit_kind:
				"light":
					g.lean = -6.0 * e; g.nod = -10.0 * e; g.hx = -0.03 * e * hs
					g.fhy = 0.04 * e * hs; g.guard = 0.5 * (1.0 - e)
				"heavy":
					g.lean = -17.0 * e; g.nod = -16.0 * e; g.hx = -0.11 * e * hs; g.hy = -0.06 * e * hs
					g.fhx = -0.1 * e * hs; g.fhy = 0.14 * e * hs; g.bhy = 0.16 * e * hs
				"kick":
					if hi:
						g.lean = -14.0 * e; g.hip = -14.0 * e; g.nod = -12.0 * e
					else:
						g.lean = 14.0 * e; g.hip = 10.0 * e; g.nod = 10.0 * e   # dobra com o chute na barriga/perna
					g.hx = -0.08 * e * hs; g.hy = -0.07 * e * hs; g.fhy = 0.1 * e * hs; g.bhy = -0.04 * e * hs
				"special":
					g.lean = -20.0 * e; g.nod = -18.0 * e; g.hip = sin(t * 18.0) * 16.0 * e
					g.hx = -0.13 * e * hs; g.hy = -0.08 * e * hs; g.fhy = 0.22 * e * hs; g.bhy = 0.24 * e * hs; g.fhx = -0.1 * e * hs
				"air":
					g.lean = 10.0 * e; g.nod = 16.0 * e; g.hy = -0.13 * e * hs   # esmagado de cima para baixo
					g.fhy = 0.12 * e * hs; g.bhy = 0.12 * e * hs
			if not hi and f.last_hit_kind in ["light", "heavy"]:
				g.lean = -g.lean * 0.8; g.nod = -g.nod * 0.6
		"knockdown":
			# queda: no começo os membros "voam", depois o corpo assenta no chão
			var early := 1.0 - clampf(f.state_t / 0.45, 0, 1)
			g.tuck = 0.15 + 0.35 * early; g.fhy = (0.2 + 0.1 * early) * hs + sin(t * 9.0) * 0.03 * early
			g.bhy = 0.25 * hs; g.nod = -12.0 * early; g.kick = 0.4 * early; g.kang = 60.0
			# no chão: deita esticado (pernas juntas, braços ao lado do corpo), sem pernas para o alto
			if f.on_ground() and f.state_t > 0.2:
				g.flat = 1.0; g.tuck = 0.0; g.kick = 0.0; g.fhy = 0.0; g.bhy = 0.0
		"getup":
			# levantar: apoia, empurra com as pernas e volta à guarda
			var u := clampf(f.state_t / 0.35, 0, 1)
			g.hy = lerpf(-0.18, -0.03, u) * hs; g.lean = lerpf(22.0, 3.0, u); g.fhy = lerpf(-0.12, 0.0, u) * hs
			g.guard = u; g.flat = clampf(1.0 - u * 2.0, 0, 1)
		"dodge":
			g.lean = -15.0; g.hy = -0.1 * hs; g.guard = 0.7; g.hip = -10.0
		"transform":
			# concentra (encolhe, braços fechados) e explode em energia (braços abertos para cima)
			var u := clampf(f.state_t / 0.8, 0, 1)
			if u < 0.45:
				var c := u / 0.45
				g.hy = -0.12 * hs * c; g.lean = 14.0 * c; g.guard = c; g.nod = 12.0 * c
			else:
				var e := (u - 0.45) / 0.55
				g.hy = lerpf(-0.12, 0.02, e) * hs; g.lean = lerpf(14.0, -8.0, e); g.nod = lerpf(12.0, -14.0, e)
				g.fhy = 0.32 * hs * e; g.bhy = 0.36 * hs * e; g.fhx = -0.08 * hs * e; g.bhx = 0.06 * hs * e
				g.chest = -6.0 * e
		"transform_out":
			g.hy = -0.08 * hs; g.lean = 10.0; g.guard = 0.6; g.nod = 8.0
		"skill":
			# postura da defesa especial: guarda fechada, firme
			g.guard = 1.0; g.lean = -4.0; g.hy = -0.06 * hs; g.fhy = 0.05 * hs
		"victory":
			_victory_pose(g, String(mset.get("v", "flex")), f.state_t, hs)
		"defeat":
			_defeat_pose(g, String(mset.get("d", "slump")), f.state_t, hs)
	# postura reta: parado e andando o corpo fica de pé, sem curvar nem entortar
	if st in ["idle", "intro", "walk"]:
		var run: bool = st == "walk" and f.running
		g.lean = clampf(g.lean * (0.5 if run else 0.3), -6.0 if run else -3.0, 6.0 if run else 3.0)
		g.hip *= 0.45; g.chest *= 0.5; g.nod *= 0.6
		g.hy = maxf(g.hy, -0.045 * hs)   # não fica agachado à toa
		g.hx *= 0.6
	# 5/6. aterrissagem: joelhos absorvem o impacto e o corpo volta à guarda
	if land_t > 0.0 and st in ["idle", "walk", "crouch", "block", "attack"]:
		var lk := land_t / LAND_T
		g.hy += -0.12 * hs * lk * w; g.lean += 8.0 * lk; g.fhy -= 0.06 * hs * lk; g.bhy -= 0.06 * hs * lk
	return g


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
		"transform":
			# carga da transformação: abaixa, treme de energia e cresce
			var u := clampf(f.state_t / 0.8, 0, 1)
			tg.sy = 0.86 + 0.24 * u; tg.sx = 1.06 - 0.06 * u
			tg.ox = sin(t * 60.0) * 0.02 * (1.0 - u)
			tg.tint = 1.0 + 0.6 * u
			speed = 20.0
		"transform_out":
			tg.sy = 0.92; tg.tint = 0.85
		"skill":
			tg.tint = 1.35 + 0.25 * sin(t * 30.0); tg.shear = -0.06
		"victory":
			tg.oy = absf(sin(t * 5.0)) * 0.14; tg.sy = 1.0 + 0.03 * sin(t * 10.0); tg.sx = 1.0 - 0.02 * sin(t * 10.0)
		"defeat":
			tg.sy = 0.86; tg.rot = 10.0; tg.tint = 0.6
			speed = 4.0
	if rigged:
		# com esqueleto, o corpo dobra de verdade: menos achatamento/inclinação artificial
		var keep := 0.6 if st == "crouch" or (st == "attack" and f.cur_name in ["lk", "cp"]) else 0.35
		tg.sy = lerpf(1.0, tg.sy, keep); tg.sx = lerpf(1.0, tg.sx, keep)
		tg.shear *= 0.35
		if st in ["idle", "intro", "walk"]:
			tg.shear = 0.0; tg.rot = 0.0   # postura reta: o desenho não inclina inteiro
		if st in ["walk", "attack", "special", "super", "hitstun", "stagger", "jump"]:
			tg.rot *= 0.3
			tg.ox *= 0.4
	# ---- impulsos instantâneos (dão "peso" aos movimentos)
	var air: bool = not f.on_ground()
	if was_air and not air and st != "knockdown":
		spv.sy = 0.92 if rigged else 0.8; spv.sx = 1.05 if rigged else 1.14
		_dust_puff(14, 0.7)
		if rigged:
			land_t = LAND_T  # inicia a aterrissagem (absorção + recuperação)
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
		kd_bounce_t = 0.0
		spv.sy = 0.86; spv.sx = 1.1
		_dust_puff(22, 1.4)
	if st != "knockdown":
		kd_bounce_t = -1.0
	if st == "walk" and f.running and not air:
		step_t -= dt
		if step_t <= 0:
			step_t = 0.16
			_dust_puff(5, 0.3)
	# respiração mais viva no idle e olhar desafiador
	if st in ["idle", "intro"]:
		if not rigged:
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
	_update_hypno(f, t)
	if rigged:
		var rg := _rig_targets(f, st, t)
		var ez: float = float(pers.ease) * (1.8 if st in ["attack", "special", "super", "hitstun", "superhit"] else 1.0)
		var rk := clampf(1.0 - exp(-ez * dt), 0, 1)
		for key in rg.keys():
			rp[key] = lerpf(rp[key], rg[key], rk)
		land_t = maxf(land_t - dt, 0.0)
		_update_secondary(f, st, t, dt)
		_update_feet(f, st, dt)
		_apply_rig(f)
	var fac: float = float(f.facing)
	# quique: bate no chão, sobe um pouco, bate de novo menor e assenta
	var bounce := 0.0; var brot := 0.0
	if kd_bounce_t >= 0.0:
		kd_bounce_t += dt
		var bt := kd_bounce_t; var hs2 := sprite_h / 1.9
		if bt < 0.3:
			bounce = 0.24 * hs2 * sin(PI * bt / 0.3); brot = 16.0 * sin(PI * bt / 0.3)
		elif bt < 0.48:
			bounce = 0.07 * hs2 * sin(PI * (bt - 0.3) / 0.18); brot = 5.0 * sin(PI * (bt - 0.3) / 0.18)
		elif bt < 0.5 + dt:
			_dust_puff(10, 0.9)
	var psc := lerpf(1.0, power_scale, power_k)
	body.scale = Vector3(spv.sx * psc, spv.sy * psc, 1.0)
	var rot_deg: float = -(float(spv.rot) + brot) * fac
	body.rotation_degrees = Vector3(0, 0, rot_deg)
	body.position = Vector3(spv.ox * fac, spv.oy + bounce + _ground_lift(st, deg_to_rad(rot_deg)), 0)
	_sp("shear", spv.shear * fac)
	flip_now = f.facing != art_face
	_sp("flip", 1.0 if flip_now else 0.0)
	var al: float = spv.alpha
	if f.def_t > 0.0 and f.def_type == "phase":
		al *= 0.45   # intocável: fica meio transparente
	_sp("alpha_mul", al)
	var tn: float = spv.tint
	var tcol := Vector3(tn, tn, tn)
	if power_k > 0.0:
		# transformado: um pouco mais claro e puxado para a cor do poder
		var pc := Vector3(power_col.r, power_col.g, power_col.b)
		tcol = tcol.lerp(tcol * (Vector3(0.75, 0.75, 0.75) + pc * 0.4), power_k * 0.6) * (1.0 + 0.08 * power_k)
	if f.def_t > 0.0 and f.def_type in ["armor", "shell", "thorns", "heal"]:
		var dc := ClanSuperPowerSystem.color(f.char_id)
		var pk := 0.25 + 0.15 * sin(f.anim_t * 12.0)
		tcol = tcol.lerp(Vector3(dc.r, dc.g, dc.b) * 1.4, pk)
	_sp("tint", tcol)
	_update_power(f, dt)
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
	return (skel != null and bone_idx.has("hips")) or (rigged and not pts.is_empty())


## posição no mundo de um ponto do corpo desenhado (hand_f, foot_b, tip_f...)
func sprite_point(nm: String) -> Vector3:
	if not pts.has(nm) or quad == null:
		return Vector3.INF
	var p: Vector2 = pts[nm]
	return quad.global_transform * Vector3(-p.x if flip_now else p.x, p.y, 0.0)


func body_scale() -> float:
	var r: Node3D = joints.get("rig")
	return r.scale.x if r else 1.0


func bone_world(nm: String) -> Vector3:
	if rigged and skel == null:
		if nm.begins_with("f10_") or nm.begins_with("toe_"):
			return Vector3.INF
		return sprite_point(nm.replace("_l", "_f").replace("_r", "_b"))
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
		_sp("flash", v)
		_sp("flash_color", Vector3(col.r, col.g, col.b))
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
