class_name FighterModel
extends Node3D
## Lutador desenhado: a arte do pôster num plano, deformada por um esqueleto 2D
## (ou montada em peças), com aura, efeitos e animação calculada no código.

const SPRITE_SHADER := preload("res://shaders/sprite.gdshader")
var is_sprite := false
var body: Node3D
var quad: MeshInstance3D
var smat: ShaderMaterial
var mao_mat: ShaderMaterial = null   # mão que troca de figura (Lucas com e sem o microfone)
var mao_com: Texture2D = null
var mao_sem: Texture2D = null
var mao_canta := false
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
var negro_target := 0.0
var negro_now := 0.0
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
var cauda_off := 0.0     # deitado: quanto o rabo gira a mais para não entrar no chão (só peça "tail")
var cauda_lado := 0.0    # para que lado ele girou da última vez (não fica trocando de lado)
var tem_cauda := false
var mixa_t := 0.0       # Milly mixando o adversário dentro do vinil (a luta renova a cada quadro)
var mixa_f := 0.0
var sombra := false     # Festa da Banda: a sombra do jogador (o mesmo lutador, todo escuro e roxo)
## parceiro de APOIO fazendo de DJ (Milly miniatura no Super Disco do Sanka). A luta preenche a cada quadro:
## {"fase": "remix" ou "final", "beat": 0..1 (onde está na batida), "vel": 0..1 (aceleração), "f": tempo do scratch, "t": tempo da fase}
var dj := {}
var hypno_fx: Node3D
var sings := false
const LAND_T := 0.22
var was_air := false
var prev_st := ""
var step_t := 0.0
var kd_landed := false
var kd_bounce_t := -1.0   # tempo desde que bateu no chão na queda (quique)
var kd_rot := -88.0       # giro do corpo deitado (o levantar parte daqui)
static var _swoosh_tex: ImageTexture
static var _shadow_tex: Texture2D

# nomes de ossos aceitos (Mixamo, Meshy, Tripo, Blender/Rigify, Unreal)

var char_id := ""
var joints := {}          # nome -> Node3D
var flash_amount := 0.0
var fx_nodes := {}


var art_id := ""        # arte em uso (a do lutador, ou a da forma de poder: kit.tr.arte)
var forma := {}          # ajustes da forma de poder (altura, face, postura)
var visual_id := ""      # figura trocada só durante um golpe (kit.visuais: arte com o mesmo corpo e enquadramento)
var visual_t := 0.0


func build(id: String, art := "", ajuste := {}) -> void:
	char_id = id
	art_id = art if art != "" else id
	forma = ajuste
	for c in get_children():
		c.free()
	joints.clear()
	# referências a nós que acabaram de ser apagados (troca de arte no meio da luta)
	visual_id = ""; visual_t = 0.0
	glow = null; glow_mat = null; aura_root = null; aura_bits.clear(); hypno_fx = null; cape = null; chao_prop = null
	mao_mat = null; layer_mats.clear(); layer_nodes.clear(); fx_nodes.clear(); hull.clear(); feet.clear(); trail_prev.clear()
	var r := Node3D.new(); r.name = "rig"; add_child(r)
	joints["rig"] = r
	_build_sprite(r, "res://assets/sprites/%s.png" % art_id, id)
	if REALISTA and not char_id in SEM_REALISTA and smat != null:
		_sp("volume", VOLUME)   # etapa 3: luz e sombra no corpo (o glow e os fantasmas não usam)


func _build_sprite(rig: Node3D, path: String, id: String) -> void:
	is_sprite = true
	var tex: Texture2D = load(path)
	var d := CharDB.get_char(id)
	sprite_h = float(forma.get("altura", d.get("height", 1.85)))
	art_face = int(forma.get("face", d.get("face", 1)))
	sprite_w = sprite_h * float(tex.get_width()) / float(tex.get_height())
	body = Node3D.new(); body.name = "body"; rig.add_child(body)
	quad = MeshInstance3D.new()
	var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
	qm.size = Vector2(sprite_w, sprite_h); qm.center_offset = Vector3(0, sprite_h * 0.5, 0)
	qm.subdivide_width = 34; qm.subdivide_depth = 64   # malha mais fina: dobras de joelho/cotovelo lisas
	quad.mesh = qm
	smat = ShaderMaterial.new(); smat.shader = SPRITE_SHADER
	smat.set_shader_parameter("tex", tex)
	smat.set_shader_parameter("size", Vector2(sprite_w, sprite_h))
	_poe_vol(art_id, [smat])
	_load_rig(art_id)
	quad.material_override = smat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(quad)
	_load_boca(art_id)
	# "capa_so_forma": a capa pintada na arte normal (Gaston, 24/12/2026) já está no desenho;
	# a capa que balança fica só na forma de poder (arte sem capa)
	if d.has("capa") and not (bool(d.get("capa_so_forma", false)) and art_id == id):
		_build_cape(String(d.capa))
	# objeto no chão ao lado do lutador (a caixa de som do Evilásio): fica no chão, acompanha o lutador
	# de lado, não pula nem gira com o corpo; só na arte normal
	chao_prop = null
	if d.has("no_chao") and art_id == id:
		var nc: Dictionary = d.no_chao
		chao_prop = Powers.sprite(String(nc.img), sprite_h * float(nc.get("altura", 0.25)))
		chao_prop.centered = true
		chao_prop.offset = Vector2(0, chao_prop.texture.get_height() * 0.5)   # apoiado pela base
		chao_dx = sprite_w * float(nc.get("dx", -0.3))
		rig.add_child(chao_prop)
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
	"kick", "kang", "tuck", "lift", "knee", "chest", "flat", "canta",
	"abr", "abx", "aby", "abw", "abh"]   # abr: as duas mãos num objeto na frente do peito (centro abx/aby a partir do pescoço, meia distância abw/abh)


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
	if not ResourceLoader.exists("res://assets/rigs/%s_w4.png" % id):
		return
	for i in 5:
		smat.set_shader_parameter("wtex%d" % i, load("res://assets/rigs/%s_w%d.png" % [id, i]))
	smat.set_shader_parameter("rigged", 1.0)
	rigged = true
	hull.clear()
	for hp in data.get("hull", []):
		hull.append([Vector2((float(hp[0]) - 0.5) * sprite_w, (1.0 - float(hp[1])) * sprite_h), int(hp[2])])
	# ponta da cauda: o ponto do rabo mais longe de onde ele nasce (impacto das rabadas)
	rpiv.erase("cauda")
	for hq in hull:
		if int(hq[1]) == 13 and (not rpiv.has("cauda") or rpiv.sec.distance_to(hq[0]) > rpiv.sec.distance_to(rpiv.cauda)):
			rpiv["cauda"] = hq[0]
	tem_cauda = false
	for ly in data.get("layers", []):
		if typeof(ly) == TYPE_DICTIONARY and String(ly.get("name", "")) == "tail":
			tem_cauda = true
	cauda_off = 0.0; cauda_lado = 0.0
	if data.has("layers"):
		if data.get("corpo", {}) is Dictionary and not data.get("corpo", {}).is_empty():
			for ly in data["layers"]:   # corpo sem os restos dos braços dobrados (tools/make_bracos.py)
				if String(ly.get("name", "")) == "body": ly["tex"] = data.corpo.tex; ly["crop"] = data.corpo.crop
		_build_layers(data["layers"], id)
		_build_encaixes(data.get("encaixes", []), data["layers"])
		_build_bracos(data.get("bracos", []))
	rig_style = CombatData.style_id(char_id)
	sings = Powers.get_for(char_id).get("sing", false)
	mset = Elenco.postura(char_id).duplicate()
	# forma de poder com arte própria: a postura dela por cima da do lutador
	var fp: Dictionary = forma.get("postura", {})
	for k in fp:
		mset[k] = fp[k]
	for k in forma.get("sem", []):
		mset.erase(k)
	var kt := ClanSuperPowerSystem.kit(char_id)
	if not kt.is_empty():
		mset["v"] = String(kt.win.pose)   # vitória própria do lutador
	_descanso_auto()
	if mset.get("braco_tras_atras", false):
		_braco_tras_atras()
	base_mset = mset.duplicate()
	natural = not (char_id in SEM_NATURAL)
	reto = 0.0
	if QUIETO and rpiv.has("neck") and rpiv.has("hip") and rpiv.has("fhip") and rpiv.has("bhip"):
		var quad_c := Vector2((rpiv.fhip.x + rpiv.bhip.x) * 0.5, rpiv.hip.y)
		var incl := rad_to_deg(atan2((float(rpiv.neck.x) - quad_c.x) * float(art_face), float(rpiv.neck.y) - quad_c.y))
		reto = clampf(-incl * RETO_PARTE, -RETO_MAX, RETO_MAX)
	reto = float(mset.get("reto", reto))
	for k in RIG_KEYS:
		rp[k] = 0.0; rv[k] = 0.0
	# personalidade: peso (força) e agilidade (velocidade) de cada lutador
	var d := CharDB.get_char(char_id)
	var pw := clampf(float(d.get("power", 1.0)), 0.8, 1.35)
	var ag := clampf(float(d.get("speed", 3.2)) / 3.2, 0.75, 1.25)
	var hs := sprite_h / 1.9
	pers = {"weight": pw, "agility": ag, "stride": 0.3 * hs * ag, "step_t": 0.2 * pw / ag, "step_h": 0.09 * hs * ag / pw,
		"bob": 0.025 * hs * pw, "ease": 15.0 * ag / pw}
	for k in ["f", "b"]:
		feet[k] = {"planted": NAN, "from": 0.0, "to": 0.0, "t": 0.0, "stepping": false}
	_apply_rig()


## Parado natural (5.9.16): quem foi desenhado com a mão na cintura (cotovelo para fora) ou de
## braços cruzados fica com os braços soltos ao lado do corpo quando está parado; a pose do
## desenho só volta quando o jogador manda (defender, golpear). Só vale para quem o desenho
## permite: em quem foi pintado com o punho na frente do peito/rosto (Pantera, Onça, Touro...)
## ou com o hang loose/joinha (Milly, Niko, Fábio), abaixar o braço abre um buraco no peito e
## vira a mão de cabeça para baixo, porque o desenho não tem o que fica atrás do braço.
const DESCANSO_AUTO := ["kelvin", "leo", "jacare", "carneiro", "raposa"]
## Movimento natural (25/12/2026; amostra no Kelvin e no Sanka aprovada, agora em todos):
## passo de lutador do tamanho certo para a velocidade, braços e quadril no ritmo dos passos de
## verdade, corpo que acelera e freia com peso (molas) fora dos golpes, e deitado com as costas
## no chão (sem se apoiar na mão, no braço ou no objeto que segura).
## SEM_NATURAL: quem deve continuar com o movimento antigo (vazio = todos com o novo).
const SEM_NATURAL := []
## Parado e andando sem sacolejo (26/12/2026, pedido do Sanka: "tira essa movimentação de ficar sacolejando"):
## parado o boneco fica quieto; andando só as pernas e um balanço leve dos braços. Postura reta: parte da
## inclinação que o desenho tem é desfeita no tronco e a cabeça compensa (o rosto fica como na arte).
const QUIETO := true
const RETO_PARTE := 0.5       # quanto da inclinação do desenho é desfeita
const RETO_MAX := 9.0         # graus, no máximo
## Parado firme (27/12/2026, ficha do Sanka, etapa 1): parado o boneco não pulsa, não estica nem encolhe
## e não respira; fica numa pose firme e marcada, como o Léo. false volta o parado de antes.
const PARADO_FIRME := true
## POSTURA "pescoco_reto" (5.10.35, só o Léo): limites da coluna e da cabeça de pé, em graus
const RETO_TRONCO := 9.0
const RETO_CABECA := 2.0
const PESCOCO_ESTADOS := ["idle", "intro", "prejump", "walk", "jump", "crouch", "block", "blockstun", "attack", "special",
	"super", "transform", "transform_out", "victory", "dodge", "recuo"]
var pescoco_k := 0.0
var reto := 0.0
var natural := false
var rv := {}              # velocidade de cada parâmetro do esqueleto (molas do movimento natural)
var layer_nodes := {}      # nome da peça -> MeshInstance3D (5.10.30)
var desc_auto := {}       # braço -> true quando o descanso foi calculado aqui


func _descanso_auto() -> void:
	desc_auto.clear()
	if not (char_id in DESCANSO_AUTO) or mset.get("sem_descanso", false):
		return
	var desc: Dictionary = mset.get("descanso", {}).duplicate()
	var fs := float(art_face)
	for k in ["f", "b"]:
		if desc.has(k):
			continue
		var S: Vector2 = rpiv[k + "sh"]; var E: Vector2 = rpiv[k + "el"]; var H: Vector2 = rpiv[k + "hand"]
		var full := S.distance_to(E) + E.distance_to(H)
		if full < 0.01:
			continue
		var alt := (H.y - S.y) / full                 # -1 = mão bem embaixo do ombro
		var cot := absf(E.x - S.x) / full             # cotovelo aberto para o lado
		if alt < -0.8 and cot < 0.42:
			continue   # já desenhado com o braço para baixo
		# lado do corpo em que o ombro está (frente/trás), para o braço cair do lado certo
		var lado := signf((S.x - float(rpiv.neck.x)) * fs)
		if absf(S.x - float(rpiv.neck.x)) < sprite_w * 0.02:
			lado = 1.0 if k == "f" else -1.0
		desc[k] = [float(mset.get("descanso_lado", 0.1)) * lado, float(mset.get("descanso_altura", -0.86))]
		desc_auto[k] = true
	mset["descanso"] = desc


## Troca o plano único por várias peças empilhadas: braço de trás, rabo, perna de trás,
## corpo, perna da frente, braço da frente. Cada peça gira inteira com o seu osso, então
## não estica nem rasga; o corpo tem o desenho preenchido por baixo dos membros.
## 5.10.30: braço de trás desenhado na frente do corpo no recorte, mas que deve passar POR TRÁS do
## tronco quando cruza o peito (Gaston: no soco de trás e na vitória a pele do braço aparecia
## no meio da camiseta, como um buraco). Fica logo atrás do corpo e na frente da capa e da perna
## de trás. POSTURA "braco_tras_atras": true. A arte e as peças não mudam.
func _braco_tras_atras() -> void:
	if not (layer_nodes.has("body") and layer_nodes.has("bua") and layer_nodes.has("bfa")):
		return
	var corpo: MeshInstance3D = layer_nodes["body"]
	var pc := (corpo.material_override as ShaderMaterial).render_priority
	for nm in layer_nodes:
		var mi: MeshInstance3D = layer_nodes[nm]
		var m := mi.material_override as ShaderMaterial
		m.render_priority = m.render_priority * 3
	for j in 2:
		var mi: MeshInstance3D = layer_nodes[["bua", "bfa"][j]]
		(mi.material_override as ShaderMaterial).render_priority = pc * 3 - 2 + j
		mi.position.z = corpo.position.z - 0.003 + 0.001 * j


func _build_layers(layers: Array, id: String) -> void:
	quad.visible = false
	layer_nodes.clear()
	var i := 0
	for L in layers:
		var tp := "res://assets/rigs/%s" % String(L["tex"])
		if not ResourceLoader.exists(tp):
			continue
		var mat: ShaderMaterial = smat.duplicate()
		mat.set_shader_parameter("tex", load(tp))
		var cr: Array = L.get("crop", [0, 0, 1, 1])
		mat.set_shader_parameter("crop", Vector4(float(cr[0]), float(cr[1]), float(cr[2]), float(cr[3])))
		var on := []
		on.resize(14); on.fill(0.0)
		for b in L["bones"]:
			on[int(b)] = 1.0
		mat.set_shader_parameter("bmask0", Vector4(on[0], on[1], on[2], on[3]))
		mat.set_shader_parameter("bmask1", Vector4(on[4], on[5], on[6], on[7]))
		mat.set_shader_parameter("bmask2", Vector4(on[8], on[9], on[10], on[11]))
		mat.set_shader_parameter("bmask3", Vector2(on[12], on[13]))
		mat.set_shader_parameter("main_bone", int(L["main"]))
		if L.has("wtex") and ResourceLoader.exists("res://assets/rigs/%s" % String(L["wtex"])):
			var bl: Array = L["bones"]
			mat.set_shader_parameter("lwtex", load("res://assets/rigs/%s" % String(L["wtex"])))
			mat.set_shader_parameter("lw_bones", Vector3i(int(bl[0]), int(bl[min(1, bl.size() - 1)]), int(bl[min(2, bl.size() - 1)])))
			mat.set_shader_parameter("use_lw", 1.0)
		mat.render_priority = i
		# peça com uma segunda figura (mão sem o microfone): a do objeto só aparece quando ele canta
		var livre := "res://assets/rigs/%s" % String(L["tex"]).replace(".png", "_livre.png")
		if ResourceLoader.exists(livre):
			mao_mat = mat; mao_com = load("res://assets/rigs/%s" % String(L["tex"])); mao_sem = load(livre); mao_canta = false
			mat.set_shader_parameter("tex", mao_sem)
		# malha só do tamanho da peça (antes cada peça era um retângulo do lutador inteiro:
		# o celular pintava 8 telas transparentes por lutador e ficava lento)
		var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
		qm.size = Vector2(sprite_w * float(cr[2]), sprite_h * float(cr[3]))
		qm.center_offset = Vector3(0, sprite_h * float(cr[3]) * 0.5, 0)
		qm.subdivide_width = maxi(3, int(round(40.0 * float(cr[2]))))
		qm.subdivide_depth = maxi(4, int(round(72.0 * float(cr[3]))))
		var mi := MeshInstance3D.new(); mi.name = "peca_" + String(L["name"])
		mi.mesh = qm; mi.material_override = mat
		# o desenho final é calculado no shader (pode ir longe num chute): caixa larga para não sumir
		mi.custom_aabb = AABB(Vector3(-sprite_h * 1.5, -sprite_h, -1.0), Vector3(sprite_h * 3.0, sprite_h * 3.0, 2.0))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position.z = 0.004 * i
		body.add_child(mi)
		layer_nodes[String(L["name"])] = mi
		layer_mats.append(mat)
		i += 1
	if layer_mats.is_empty():
		quad.visible = true


## Contorno borrado do desenho inteiro, para a luz e sombra (5.10.68). Sem o arquivo, a luz fica desligada.
func _poe_vol(arte: String, mats: Array) -> void:
	var vp := "res://assets/rigs/%s_vol.png" % arte
	var tem := ResourceLoader.exists(vp)
	for m in mats:
		if tem: m.set_shader_parameter("vol_tex", load(vp))
		m.set_shader_parameter("tem_vol", 1.0 if tem else 0.0)


## Encaixes (5.10.68): peça com a junta redonda e completa (tools/make_encaixes.py), que entra no lugar da peça
## do desenho quando o membro gira bastante (chute, soco, pulo). Parado, o desenho original não muda.
const ENCAIXE_PERNA := 26.0   # graus de giro da coxa para trocar
const ENCAIXE_BRACO := 24.0
var encaixes := {}            # nome da peça -> MeshInstance3D
func _build_encaixes(lista: Array, layers: Array) -> void:
	encaixes.clear()
	for E in lista:
		var nm := String(E["name"])
		var tp := "res://assets/rigs/%s" % String(E["tex"])
		if not layer_nodes.has(nm) or not ResourceLoader.exists(tp): continue
		var orig: MeshInstance3D = layer_nodes[nm]
		var mat: ShaderMaterial = orig.material_override.duplicate()
		var cr: Array = E["crop"]
		mat.set_shader_parameter("tex", load(tp))
		mat.set_shader_parameter("crop", Vector4(float(cr[0]), float(cr[1]), float(cr[2]), float(cr[3])))
		var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
		qm.size = Vector2(sprite_w * float(cr[2]), sprite_h * float(cr[3]))
		qm.center_offset = Vector3(0, sprite_h * float(cr[3]) * 0.5, 0)
		qm.subdivide_width = maxi(3, int(round(40.0 * float(cr[2]))))
		qm.subdivide_depth = maxi(4, int(round(72.0 * float(cr[3]))))
		var mi := MeshInstance3D.new(); mi.name = "encaixe_" + nm
		mi.mesh = qm; mi.material_override = mat; mi.custom_aabb = orig.custom_aabb
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position.z = orig.position.z; mi.visible = false
		body.add_child(mi)
		if layer_nodes.has(String(E.get("cima_de", ""))):   # esta peça passa para cima de outra (logo atrás dela)
			mi.position.z = layer_nodes[String(E["cima_de"])].position.z - 0.001; mi.set_meta("cima_de", String(E["cima_de"]))
		if E.has("lim"): mi.set_meta("lim", float(E["lim"]))
		encaixes[nm] = mi; layer_mats.append(mat)


## Braços inteiros (5.10.69, pedido do Sanka: nenhum braço torto em nenhum momento). Cada braço é UMA peça reta que só
## gira no ombro; não existe cotovelo para entortar. Peças em tools/make_bracos.py; quem já foi desenhado com o braço
## reto usa o próprio desenho. Parado, os dois braços ficam ao lado do corpo; no soco, o da frente sobe esticado.
const BRACOS_RETOS := true
var bracos := {}              # "f"/"b" -> {"mi": peça, "S": ombro, "so_soco": só aparece com o braço levantado}
var braco_mao := {}           # "f"/"b" -> [cotovelo, mão] no espaço do tronco (ponto de impacto)
var braco_desenho := {}       # "f"/"b" -> true: neste quadro o braço é o do desenho (Lucas cantando)
func _build_bracos(lista: Array) -> void:
	bracos.clear()
	for B in lista:
		var k := String(B["name"]); var tp := "res://assets/rigs/%s" % String(B["tex"])
		if not ResourceLoader.exists(tp) or not layer_nodes.has(k + "fa"): continue
		var orig: MeshInstance3D = layer_nodes["body" if B.get("atras", false) else k + "fa"]
		var mat: ShaderMaterial = layer_nodes[k + "fa"].material_override.duplicate()
		var cr: Array = B["crop"]
		mat.set_shader_parameter("tex", load(tp)); mat.set_shader_parameter("use_lw", 0.0)
		mat.set_shader_parameter("crop", Vector4(float(cr[0]), float(cr[1]), float(cr[2]), float(cr[3])))
		for q in ["bmask0", "bmask1", "bmask2"]: mat.set_shader_parameter(q, Vector4.ZERO)
		mat.set_shader_parameter("bmask3", Vector2.ZERO); mat.set_shader_parameter("main_bone", 3 if k == "f" else 5)
		mat.set_shader_parameter("tem_vol", 0.0)   # a peça já tem a sombra do desenho
		mat.render_priority = orig.material_override.render_priority
		var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
		qm.size = Vector2(sprite_w * float(cr[2]), sprite_h * float(cr[3])); qm.center_offset = Vector3(0, qm.size.y * 0.5, 0)
		var mi := MeshInstance3D.new(); mi.name = "braco_" + k
		mi.mesh = qm; mi.material_override = mat; mi.custom_aabb = orig.custom_aabb
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position.z = orig.position.z + (-0.002 if B.get("atras", false) else 0.0)
		body.add_child(mi); layer_mats.append(mat)
		bracos[k] = {"mi": mi, "S": Vector2((float(B.S[0]) - 0.5) * sprite_w, (1.0 - float(B.S[1])) * sprite_h), "abre": deg_to_rad(float(B.get("abre", 6.0))), "so_soco": bool(B.get("so_soco", false)), "ordem": orig}
		_mostra_braco(k, not bracos[k].so_soco)


func _mostra_braco(k: String, on: bool) -> void:
	bracos[k].mi.visible = on
	for n in [k + "ua", k + "fa"]:
		if layer_nodes.has(n): layer_nodes[n].visible = not on
	bracos[k].mi.material_override.render_priority = bracos[k].ordem.material_override.render_priority


func _usa_reto() -> bool:
	return BRACOS_RETOS and not mset.has("violao") and art_id in [char_id, "gaston_rato"] and not (rp.abr > 0.001 and bracos.is_empty())


## teste: o braço de cima e o antebraço giram sempre juntos (sem cotovelo), ou é o desenho/violão
func bracos_certos() -> bool:
	if last_bones.is_empty() or mset.has("violao"): return true
	for i in [3, 5]:
		if absf(wrapf((last_bones[i] as Transform2D).get_rotation() - (last_bones[i + 1] as Transform2D).get_rotation(), -PI, PI)) > 0.01: return false
	return true


const BRACO_LIVRE := ["victory", "defeat", "special", "super", "transform", "transform_out", "captured"]
func _braco_reto(k: String, torso: Transform2D, f) -> Array:
	var fs := float(art_face); var fora := fs if k == "f" else -fs
	var S: Vector2 = rpiv[k + "sh"]; var E: Vector2 = rpiv[k + "el"]; var Hd: Vector2 = rpiv[k + "hand"]
	var full := S.distance_to(E) + E.distance_to(Hd)
	var tem: bool = bracos.has(k)
	var des := (Hd - S).angle()                      # direção do braço no desenho
	var desc := -PI / 2.0 + float(bracos[k].abre) * fora if tem else des
	if tem and bracos[k].so_soco: desc = -PI / 2.0 + 0.5 * fora
	var fixa := String(mset.get("mao_fixa", ""))
	var pw: float = rp.fpunch if k == "f" else rp.bpunch
	if fixa != "": pw = 0.0 if k == fixa else maxf(rp.fpunch, rp.bpunch)
	elif k == "b" and layer_nodes.has("bfa") and layer_nodes.has("body") and layer_nodes["bfa"].position.z > layer_nodes["body"].position.z: pw = 0.0   # este braço passaria por cima do peito
	else: pw = maxf(rp.fpunch, rp.bpunch) if k == "f" else minf(rp.fpunch, rp.bpunch)   # soco sempre com o braço da frente (o de trás cruzava o peito)
	pw = clampf(pw, 0.0, 1.0) * (1.0 - clampf(rp.flat, 0.0, 1.0))
	var st: String = f.state if f != null else "idle"
	# levantar o braço pela pose (vitória, poder): o quanto a mão sobe e abre vira giro no ombro
	var sobe: float = (float(rp[k + "hy"]) * 1.3 + float(rp[k + "hx"]) * (1.0 if k == "f" else -1.0)) / maxf(full, 0.01)
	if st in BRACO_LIVRE or (emo_k > 0.05 and st in ["idle", "super", "superhit"]): sobe = clampf(sobe, -0.2, 2.6)
	elif st == "walk": sobe = clampf(float(rp[k + "hx"]) * (1.0 if k == "f" else -1.0) / maxf(full, 0.01), -0.1, 0.14)
	elif st in ["hitstun", "superhit", "stagger"]: sobe = clampf(sobe, 0.0, 0.3)
	elif st == "jump": sobe = clampf(sobe, 0.0, 0.2)
	else: sobe = 0.0
	if k == fixa: sobe = clampf(sobe, -0.05, 0.1)
	sobe *= 1.0 - clampf(rp.flat, 0.0, 1.0)
	var ang := lerp_angle(desc + sobe * fora, -PI / 2.0, 0.9 * clampf(rp.flat, 0.0, 1.0))   # caído: braços junto do corpo
	if pw > 0.001:
		var a := deg_to_rad(rp.fpang if k == "f" or fixa == "f" else 0.0)
		if fixa == "f" and tem: ang = lerpf(ang, desc + 2.5 * fora, pw)   # Evilásio (copo na outra mão): levanta o braço de trás, sem cruzar o peito
		else: ang = lerp_angle(ang, Vector2(cos(a) * fs, sin(a)).angle(), pw)
	if rp.abr > 0.001:
		var sg := 1.0 if k == "f" else -1.0
		ang = lerp_angle(ang, ((rpiv.neck as Vector2) + Vector2((rp.abx + sg * rp.abw) * fs, rp.aby + sg * rp.abh) - S).angle(), clampf(rp.abr, 0.0, 1.0))
	var canta: bool = k == "f" and rp.canta > 0.12
	var giro := wrapf(ang - desc, -PI, PI)
	var peca: bool = tem and not canta and not (bracos[k].so_soco and absf(giro) < 0.4 and pw < 0.35)
	if tem and bracos[k].mi.visible != peca: _mostra_braco(k, peca)
	var d := Vector2.from_angle(ang)
	braco_mao[k] = [S + d * S.distance_to(E), S + d * full * (float(mset.get("alcance", 1.0)) if pw > 0.5 else 1.0) * 0.98, pw,
		Hd.lerp(S + Vector2(cos(deg_to_rad(rp.fpang)) * fs, sin(deg_to_rad(rp.fpang))) * full * float(mset.get("alcance", 1.0)) * 0.98, pw)]
	# silhueta (aura e rastro), que usa o desenho inteiro: braço de cima e antebraço levados para a mesma linha
	var g1 := torso * _rot_about(S, ang - (E - S).angle())
	var g2 := g1 * _rot_about(E, wrapf((E - S).angle() - (Hd - E).angle(), -PI, PI))
	if tem and peca:
		var p := torso * _rot_about(bracos[k].S, ang + PI / 2.0)
		return [p, p, g1, g2]
	if canta or (tem and bracos[k].so_soco): return [torso, torso, torso, torso]   # como no desenho
	var q := torso * _rot_about(S, ang - des)
	return [q, q, q, q]


func _troca_encaixes(bones: Array) -> void:
	if encaixes.is_empty(): return
	var giro := func(a: int, b: int) -> float: return absf(rad_to_deg(wrapf((bones[a] as Transform2D).get_rotation() - (bones[b] as Transform2D).get_rotation(), -PI, PI)))
	var qt := {"f": [7, 3, 4], "b": [9, 5, 6]}
	# as duas pernas trocam juntas (chutando, a perna de apoio também mostrava o corte reto na virilha)
	var gp := maxf(giro.call(7, 0), giro.call(9, 0))
	for nm in encaixes:
		var braco: bool = String(nm).ends_with("a")
		var g: float = gp
		if braco:
			var q: Array = qt[String(nm).left(1)]
			g = giro.call(q[1], 1) if String(nm).ends_with("ua") else maxf(giro.call(q[1], 1), giro.call(q[2], q[1]))
		var mi: MeshInstance3D = encaixes[nm]; var orig: MeshInstance3D = layer_nodes[nm]
		var lim: float = mi.get_meta("lim", ENCAIXE_BRACO if braco else ENCAIXE_PERNA)
		var on: bool = g > (lim - 5.0 if mi.visible else lim)
		if on != mi.visible:
			mi.visible = on; orig.visible = not on
		if on:
			var de: MeshInstance3D = layer_nodes[mi.get_meta("cima_de")] if mi.has_meta("cima_de") else orig
			mi.material_override.render_priority = de.material_override.render_priority


## Deitado ou levantando, o desenho gira em volta dos pés e parte dele iria para baixo
## do chão. Calcula quanto subir para o ponto mais baixo do corpo ficar no chão.
func _ground_lift(st: String, ang: float) -> float:
	if not (st in ["knockdown", "getup", "defeat"]) or pts.is_empty():
		return 0.0
	var m := sprite_h * 0.07   # carne/roupa em volta das juntas
	var lo := INF
	# com o contorno do desenho medido, ele manda: a folga de 7% em volta das juntas deixava
	# o corpo deitado até 12 cm acima do chão ("flutuando")
	var juntas: Array = [] if (not hull.is_empty() and not last_bones.is_empty()) else ["head", "neck", "hips", "sh_f", "sh_b", "el_f", "el_b", "hand_f", "hand_b", "kn_f", "kn_b", "foot_f", "foot_b"]
	for k in juntas:
		if not pts.has(k):
			continue
		var p: Vector2 = pts[k]
		var x: float = (-p.x if flip_now else p.x) * float(spv.sx)
		var y: float = p.y * float(spv.sy)
		lo = minf(lo, x * sin(ang) + y * cos(ang) - m)
	# contorno de verdade do desenho (cabeça, costas, ombros...), não só as juntas
	if not last_bones.is_empty():
		for hp in hull:
			var b: int = hp[1]
			if b < 0 or b >= last_bones.size():
				continue
			var p2: Vector2 = (last_bones[b] as Transform2D) * (hp[0] as Vector2)
			var x2: float = (-p2.x if flip_now else p2.x) * float(spv.sx)
			var y2: float = p2.y * float(spv.sy)
			lo = minf(lo, x2 * sin(ang) + y2 * cos(ang) + (_folga_chao() + _folga_extra(hp)) * sprite_h / 1.9)   # pontas de pano, cabelo e rabo encostam e afundam um pouco no chão (não seguram o corpo no ar)
	if lo == INF:
		return 0.0
	if natural and ((st == "knockdown" and kd_landed) or st == "getup"):
		# movimento natural: já no chão, o corpo também DESCE até encostar (não fica parado no ar
		# porque o giro deixou as costas acima do chão)
		return maxf(-0.3 * sprite_h / 1.9, -lo)
	return maxf(0.0, -lo)


## Muda um parâmetro do desenho em todas as peças.
func _sp(nm: String, v) -> void:
	smat.set_shader_parameter(nm, v)
	for lm in layer_mats:
		lm.set_shader_parameter(nm, v)
	if glow_mat and nm in ["bone_q", "shear", "flip"]:
		glow_mat.set_shader_parameter(nm, v)


# ================================================================ boca que acompanha a voz
var boca := {}             # dados de assets/rigs/<id>_boca.json ({} = este lutador não tem boca móvel)
var boca_mat: ShaderMaterial = null
var boca_pos := -1


## Só para quem tem o arquivo <id>_boca.json (tools/make_boca.py); nos outros nada muda.
func _load_boca(id: String) -> void:
	boca = {}; boca_mat = null; boca_pos = -1
	var pj := "res://assets/rigs/%s_boca.json" % id
	var pt := "res://assets/rigs/%s_boca.png" % id
	var mi := body.get_node_or_null("peca_body") as MeshInstance3D
	if mi == null or not FileAccess.file_exists(pj) or not ResourceLoader.exists(pt):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(pj))
	if typeof(d) != TYPE_DICTIONARY:
		return
	boca = d
	boca_mat = mi.material_override
	var cx: Array = d["caixa"]; var mg: Array = d["margem"]
	boca_mat.set_shader_parameter("boca_tex", load(pt))
	boca_mat.set_shader_parameter("boca_caixa", Vector4(cx[0], cx[1], cx[2], cx[3]))
	boca_mat.set_shader_parameter("boca_margem", Vector2(mg[0], mg[1]))
	boca_mat.set_shader_parameter("boca_n", float(d["n"]))
	_boca_por(0)


func _boca_por(q: int) -> void:
	if q != boca_pos:
		boca_pos = q
		boca_mat.set_shader_parameter("boca_q", float(q))


## 0 = fechada; a última posição é a arte original (boca toda aberta).
func _update_boca() -> void:
	if boca_mat == null:
		return
	var q := 0
	var ag: Array = Sfx.fala_agora(char_id)
	if not ag.is_empty():
		var s: String = boca["falas"].get(ag[0], "")
		var i := int(float(ag[1]) * float(boca["fps"]))
		if i >= 0 and i < s.length():
			q = int(s[i])
	_boca_por(q)


# ================================================================ transformação
const POSES := {
	"low": {"stance": 1.45, "lean": 6.0, "bounce": 1.2},
	"tall": {"lean": -3.0, "guard": 1.25, "bounce": 0.7, "swag": 0.3},
	"wild": {"bounce": 1.8, "lean": 5.0, "swag": 0.4},
	"heavy": {"stance": 1.35, "lean": 9.0, "bounce": 0.4},
	"float": {"bounce": 2.0, "lean": -2.0},
}


## Começo de round: volta o desenho para a pose de pé na hora (sem "levantar do chão"
## devagar vindo da pose de nocaute do round anterior).
func reset_visual() -> void:
	# o fatality pode ter escondido, achatado ou girado o boneco: volta ao normal
	visible = true; scale = Vector3.ONE; rotation = Vector3.ZERO
	chao_x = NAN
	spv = {"sx": 1.0, "sy": 1.0, "shear": 0.0, "rot": 0.0, "ox": 0.0, "oy": 0.0, "alpha": 1.0, "tint": 1.0}
	kd_landed = false; kd_bounce_t = -1.0; land_t = 0.0; kd_rot = -88.0
	for k in rp.keys():
		rp[k] = 0.0; rv[k] = 0.0
	trail_prev.clear(); emo = ""; emo_resta = 0.0; emo_k = 0.0
	hy_pe = 0.0; hy_pe_v = 0.0; pe_k = 0.0; aberta_k = 0.0
	peso = {"nod": 0.0, "nod_v": 0.0, "arm": 0.0, "arm_v": 0.0, "tr_prev": 0.0, "vx_prev": 0.0, "x_prev": NAN}
	for k in feet.keys():
		feet[k] = {"planted": NAN, "from": 0.0, "to": 0.0, "t": 0.0, "stepping": false}


## Liga/desliga o visual da transformação: silhueta brilhante, aura, tamanho e postura.
func set_power_mode(on: bool, tr: Dictionary) -> void:
	if not is_sprite:
		return
	# forma de poder com outra arte (ex.: o Fábio monta na prancha com o kite; o Evilásio vira
	# o Rei da Resenha): troca o desenho e o esqueleto inteiro na hora da transformação
	var kt := ClanSuperPowerSystem.kit(char_id)
	var arte_tr := String(kt.get("tr", {}).get("arte", ""))
	if arte_tr != "":
		var quer := arte_tr if on else char_id
		if quer != art_id:
			var ajuste: Dictionary = kt.tr.get("forma", {}) if on else {}
			build(char_id, quer if on else "", ajuste)
	power_on = on
	stripes_target = float(tr.get("stripes", 0.0)) if on else 0.0
	negro_target = 1.0 if on and String(tr.get("pele", "")) == "negro" else 0.0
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


## Outra arte só durante o supremo (kit.arte_super: o Sanka solta o cabelo). Volta depois que ele fica livre de novo.
var arte_super_t := 0.0
func _update_arte_super(f, st: String, dt: float) -> void:
	var asu: Dictionary = ClanSuperPowerSystem.kit(char_id).get("arte_super", {})
	if asu.is_empty() or not is_sprite or power_on: return
	arte_super_t = 0.7 if st == "super" else maxf(arte_super_t - dt, 0.0)
	var quer := String(asu.arte) if arte_super_t > 0.0 else char_id
	if quer == art_id: return
	build(char_id, quer, asu.get("forma", {}) if quer != char_id else {})
	mset = base_mset.duplicate()
	if st == "super": show_fx("aura", f.super_step != Fighter.SUPER_APOIO)
	set_flash(0.9, Color(1.0, 0.95, 0.7)); f.flash_t = maxf(f.flash_t, 0.08)


## Troca só a figura (textura e pesos do esqueleto) durante golpes especiais e super, para lutadores
## com várias artes do mesmo corpo (kit.visuais, ex.: o Sanka). A figura fica pelo menos 1,4 s.
func _update_visual(st: String, dt: float) -> void:
	if not is_sprite or smat == null or art_id != char_id:
		return
	var vis: Dictionary = ClanSuperPowerSystem.kit(char_id).get("visuais", {})
	if vis.is_empty():
		return
	var quer := String(vis.get(st, ""))
	if quer != "":
		visual_t = 1.4
	else:
		visual_t -= dt
		quer = visual_id if visual_t > 0.0 else ""
	var alvo := quer if quer != "" else char_id
	if alvo == (visual_id if visual_id != "" else char_id):
		return
	var tp := "res://assets/sprites/%s.png" % alvo
	if not ResourceLoader.exists(tp) or not ResourceLoader.exists("res://assets/rigs/%s_w4.png" % alvo):
		return
	var tx: Texture2D = load(tp)
	smat.set_shader_parameter("tex", tx)
	_poe_vol(alvo, [smat] + layer_mats)
	for i in 5:
		smat.set_shader_parameter("wtex%d" % i, load("res://assets/rigs/%s_w%d.png" % [alvo, i]))
	# lutador montado em peças (braços, pernas, corpo): cada peça troca a textura dela
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/rigs/%s.json" % alvo))
	var lys: Array = data.get("layers", []) if typeof(data) == TYPE_DICTIONARY else []
	if lys.size() == layer_mats.size():
		for i in lys.size():
			var L: Dictionary = lys[i]
			var lm: ShaderMaterial = layer_mats[i]
			lm.set_shader_parameter("tex", load("res://assets/rigs/%s" % String(L["tex"])))
			var cr: Array = L.get("crop", [0, 0, 1, 1])
			lm.set_shader_parameter("crop", Vector4(float(cr[0]), float(cr[1]), float(cr[2]), float(cr[3])))
			var mi := body.get_node_or_null("peca_" + String(L["name"])) as MeshInstance3D
			if mi:
				var qm := PlaneMesh.new(); qm.orientation = PlaneMesh.FACE_Z
				qm.size = Vector2(sprite_w * float(cr[2]), sprite_h * float(cr[3]))
				qm.center_offset = Vector3(0, sprite_h * float(cr[3]) * 0.5, 0)
				qm.subdivide_width = maxi(3, int(round(40.0 * float(cr[2]))))
				qm.subdivide_depth = maxi(4, int(round(72.0 * float(cr[3]))))
				mi.mesh = qm
			if L.has("wtex"):
				lm.set_shader_parameter("lwtex", load("res://assets/rigs/%s" % String(L["wtex"])))
	if glow_mat:
		glow_mat.set_shader_parameter("tex", tx)
		for i in 5:
			glow_mat.set_shader_parameter("wtex%d" % i, load("res://assets/rigs/%s_w%d.png" % [alvo, i]))
	visual_id = "" if alvo == char_id else alvo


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
	if absf(negro_now - negro_target) > 0.001:
		negro_now = move_toward(negro_now, negro_target, dt * 2.5)
		_sp("negro", negro_now)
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
	var st: float = float(pers.step_t) * (0.55 if f.running else 1.0)
	if natural and absf(f.vel.x) > 0.3:
		# passo natural: quanto mais rápido, mais curto o tempo de cada passo (cadência sobe),
		# assim o passo não vira um espacate (cada passo leva no mínimo 0,13 s).
		st = clampf(0.26 * sprite_h / absf(f.vel.x), 0.13, st)
	return st


func _lead(f) -> float:
	# onde o corpo vai estar quando o pé pousar (+ um pouco à frente)
	if absf(f.vel.x) < 0.3:
		return 0.0
	if natural:
		# o pé apoiado escorrega junto (ESCORREGA): o passo só precisa cobrir o resto
		return f.vel.x * (1.0 - ESCORREGA) * _step_time(f) * 0.6 + signf(f.vel.x) * float(pers.stride) * 0.15
	return f.vel.x * _step_time(f) * 0.6 + signf(f.vel.x) * float(pers.stride) * 0.25


var gfase := 0.0   # fase do passo (0..2π): 0..π pé da frente no ar, π..2π pé de trás
func _fase_passo() -> float:
	for k in ["f", "b"]:
		if feet.has(k) and feet[k].stepping:
			gfase = clampf(float(feet[k].t), 0.0, 1.0) * PI + (0.0 if k == "f" else PI)
	return gfase


func _update_feet(f, st: String, dt: float) -> void:
	# passos: o pé fica preso no chão e só levanta quando precisa (sem deslizar)
	var img2w := -1.0 if f.facing != art_face else 1.0
	var ground_states := ["idle", "intro", "prejump", "walk", "block", "blockstun", "crouch", "hitstun", "stagger", "attack", "special", "getup", "victory", "defeat", "dodge", "super", "transform", "transform_out", "skill", "charge"]
	var on_ground: bool = f.on_ground() and st in ground_states
	var lead := _lead(f)
	if mset.get("frontal", false): lead *= 0.6   # passo mais curto: o joelho não abre para fora
	# 5.10.25: levantando, os pés ficam na abertura do desenho (vinham da queda mais fechados e o
	# joelho dobrava de lado para alcançar)
	var levanta := natural and LEVANTA_RETO and st == "getup"
	for k in ["f", "b"]:
		var ft: Dictionary = feet[k]
		var rest_w: float = f.pos.x + _rest_x(k) * img2w
		if on_ground and not levanta and not is_nan(float(ft.planted)):
			# 5.10.70: o corpo mudou de lugar de repente (arranque, puxão, começo do supremo, fatality): o pé vem
			# junto. Antes ele ficava preso no lugar antigo e a perna saía esticada para o lado
			var solta: float = (PE_LONGE_ANDA if absf(f.vel.x) > 0.3 else PE_LONGE) * sprite_h
			ft.planted = clampf(float(ft.planted), rest_w - solta, rest_w + solta)
			if ft.stepping:
				ft.from = clampf(float(ft.from), rest_w - solta, rest_w + solta); ft.to = clampf(float(ft.to), rest_w - solta, rest_w + solta)
		if not on_ground or levanta or is_nan(float(ft.planted)):
			ft.planted = rest_w; ft.stepping = false
			continue
		if ft.stepping:
			ft.to = rest_w + lead  # o alvo acompanha o corpo durante o passo
			if natural:
				ft.to = _alvo_pe(f, k, lead)
			ft.t += dt / _step_time(f)
			if ft.t >= 1.0:
				ft.stepping = false; ft.planted = ft.to
				_dust_puff(3, 0.2)
	if not on_ground or levanta:
		return
	var moving := absf(f.vel.x) > 0.3
	if natural and moving and st == "walk":
		# o jogo anda rápido (3 a 4 m/s): para o passo não virar espacate, o pé apoiado escorrega
		# um pouco junto com o corpo (como nos desenhos animados e nos jogos de luta de fliperama)
		for k in ["f", "b"]:
			if not feet[k].stepping:
				feet[k].planted = float(feet[k].planted) + f.vel.x * dt * ESCORREGA
		# passo de lutador: o pé do lado para onde ele anda vai primeiro e o outro vem atrás,
		# um de cada vez, sem nunca cruzar as pernas e sem abrir num espacate
		var mvdir := signf(f.vel.x)
		var wf: float = f.pos.x + _rest_x("f") * img2w; var wb: float = f.pos.x + _rest_x("b") * img2w
		var lk := "f" if (wf - wb) * mvdir >= 0.0 else "b"
		var ok2 := "b" if lk == "f" else "f"
		var nxt := lk if pe_ultimo != lk else ok2
		var ftn: Dictionary = feet[nxt]
		if feet.f.stepping or feet.b.stepping:
			return
		var alvo := _alvo_pe(f, nxt, lead)
		if absf(alvo - float(ftn.planted)) > 0.02 * sprite_h:
			ftn.from = ftn.planted; ftn.to = alvo; ftn.t = 0.0; ftn.stepping = true
			pe_ultimo = nxt
		elif nxt == ok2:
			pe_ultimo = nxt   # o de trás já está no lugar: o próximo é de novo o da frente
		return
	pe_ultimo = ""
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


const ESCORREGA := 0.45
const PE_LONGE := 0.13        # o mais longe que o pé fica do lugar dele, em alturas do lutador
const PE_LONGE_ANDA := 0.26
var pe_ultimo := ""   # movimento natural: qual pé deu o último passo andando
## Onde o pé pousa no passo de lutador: na base dele, adiantado o quanto o corpo anda durante o
## passo; o pé que vem atrás para antes do pé da frente (as pernas não se cruzam).
func _alvo_pe(f, k: String, lead: float) -> float:
	var img2w := -1.0 if f.facing != art_face else 1.0
	var to: float = f.pos.x + _rest_x(k) * img2w + lead
	if absf(f.vel.x) > 0.3:
		var mvdir := signf(f.vel.x)
		var o := "b" if k == "f" else "f"
		var wk: float = f.pos.x + _rest_x(k) * img2w; var wo: float = f.pos.x + _rest_x(o) * img2w
		if (wo - wk) * mvdir > 0.0 and not is_nan(float(feet[o].planted)):
			# este é o pé de trás: fica pelo menos 10% da altura atrás do pé da frente
			var lim: float = float(feet[o].planted) - mvdir * 0.1 * sprite_h
			if (to - lim) * mvdir > 0.0:
				to = lim
	return to


## base mais fechada que o pôster (pernas abertas do desenho ficam numa postura natural)
const STANCE := 0.85   # postura reta: pés quase na abertura do desenho (fechar demais entorta os joelhos)
func _rest_x(k: String) -> float:
	var c: float = (rpiv.fhip.x + rpiv.bhip.x) * 0.5
	if natural and pe_reto:
		return c + (float(rpiv[k + "ankle"].x) - c) * maxf(float(mset.get("base", STANCE)), PERNA_BASE)
	return c + (float(rpiv[k + "ankle"].x) - c) * float(mset.get("base", STANCE))

## Pernas retas de pé (5.10.24): parado e andando, o quadril fica na altura em que as pernas alcançam o chão
## quase retas, porque o pôster é de frente e o joelho só dobra de lado (abaixar o corpo entortava as pernas).
const PERNA_BASE := 1.0      # pés na abertura do desenho
const PERNA_PASSO_H := 0.55  # o pé do passo sobe 55% do que subia
const PERNA_DEITA := 1.02    # caído: perna quase esticada
const PERNA_HYMIN := 0.06    # o quadril desce no máximo 6% da altura para o pé alcançar
const PERNA_MOLA := 7.0     # mola do quadril (sem tranco a cada passo)
const PERNA_RETA := 0.995    # perna até 99,5% do comprimento (joelho até ~11 graus)
const GOLPE_RETO := true      # 5.10.64: perna de apoio quase reta nos socos e chutes de pé (false = volta a dobrar)
const GOLPES_RETOS := ["p1", "p2", "hp", "k1", "k2", "el"]
const PASSO_GOLPE := {"f": 1.0, "b": 0.6}   # quanto cada pé acompanha o corpo que avança no golpe (o pé da frente entra junto)
const BASE_ABERTA := true    # 5.10.64: agachado/rasteira: pés abrem em vez do joelho dobrar de lado (false = como antes)
const ABERTA_MIN := 0.95
var aberta_k := 0.0
func _agachado(f) -> bool:
	return BASE_ABERTA and natural and f.on_ground() and not mset.get("frontal", false) and not mset.has("flutua") \
		and (f.state == "crouch" or (f.state == "blockstun" and f.low_guard) or (f.state == "attack" and f.cur_name in ["lk", "cp"]))
const CHUTE_ARCO := true      # 5.10.64: a perna que chuta sobe esticada, em arco (em linha reta o joelho dobrava no meio)
const LEVANTA_RETO := true   # 5.10.25: levantando, pernas quase retas como de pé (false = volta a ajoelhar)
var hy_pe := 0.0
var hy_pe_v := 0.0
var pe_reto := false
var pe_k := 0.0
var giro_pelve := 0.0   # giro da pelve que passou para o tronco neste quadro (golpe de pé)
func _golpe_reto(f) -> bool:
	return GOLPE_RETO and natural and f.state == "attack" and f.cur_name in GOLPES_RETOS and f.on_ground() \
		and not mset.get("frontal", false) and not mset.has("flutua")
## Altura mais alta do quadril (deslocamento hy, <= 0) em que os dois pés alcançam o alvo com a
## perna quase reta: no máximo PERNA_RETA do comprimento (0,995 = joelho dobra até ~11 graus), e
## nunca mais reta que no desenho.
func _hy_pernas(f) -> float:
	var fs := float(art_face)
	var r0 := Transform2D(0.0, Vector2(rp.hx * fs, 0.0)) * _rot_about(rpiv.hip, -deg_to_rad(rp.hip - giro_pelve) * fs)
	var fr: bool = mset.get("frontal", false)
	var hs2 := []
	var hy := 0.03 * sprite_h if fr else 0.0   # de frente: com os pés juntos no passo o corpo sobe, em vez de o joelho entortar
	for k in ["f", "b"]:
		if (fr or GOLPE_RETO) and k == "f" and rp.kick > 0.05: continue   # a perna que chuta não conta
		var P: Vector2 = rpiv[k + "hip"]; var K: Vector2 = rpiv[k + "knee"]; var A: Vector2 = rpiv[k + "ankle"]
		var lref := minf((P.distance_to(K) + K.distance_to(A)) * (1.0 if fr else PERNA_RETA), P.distance_to(A))
		var T := _foot_target(f, k)
		var Pw := r0 * P
		var dx := T.x - Pw.x
		var vy := sqrt(maxf(lref * lref - dx * dx, 0.0))
		hs2.append(T.y + vy - Pw.y)
		hy = minf(hy, T.y + vy - Pw.y)
	if fr and hs2.size() == 2: hy = minf(0.03 * sprite_h, lerpf(hy, maxf(float(hs2[0]), float(hs2[1])), 0.4))   # o passo aberto não afunda o corpo
	# pé longe demais (empurrão, passo grande): o quadril desce no máximo PERNA_HYMIN da altura
	return maxf(hy, -PERNA_HYMIN * sprite_h / 1.9)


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
		lift = sin(u * PI) * float(pers.step_h) * (PERNA_PASSO_H if (natural and pe_reto) else 1.0) * (0.45 if mset.get("frontal", false) else 1.0)
	var avanco := 0.0
	if _golpe_reto(f) and not (k == "f" and rp.kick > 0.05):
		avanco = float(rp.hx) * float(art_face) * float(PASSO_GOLPE[k]) * pe_k   # o pé acompanha o corpo que avança
	var T := Vector2(_foot_world_to_img(f, wx) + avanco, ank.y + lift)
	if aberta_k > 0.001:
		# agachado, rasteira e gancho de baixo (BASE_ABERTA): o pé abre para o seu lado até a perna ficar com
		# pelo menos ABERTA_MIN do comprimento (com o pé embaixo do quadril baixo, o joelho dobrava de lado)
		var fs := float(art_face)
		var r0 := Transform2D(0.0, Vector2(rp.hx * fs, rp.hy)) * _rot_about(rpiv.hip, -deg_to_rad(rp.hip) * fs)
		var P: Vector2 = r0 * (rpiv[k + "hip"] as Vector2)
		var L := (float((rpiv[k + "hip"] as Vector2).distance_to(rpiv[k + "knee"])) + float((rpiv[k + "knee"] as Vector2).distance_to(ank))) * ABERTA_MIN
		var dy := P.y - T.y
		if dy < L:
			var lado := fs if k == "f" else -fs
			var precisa := sqrt(L * L - dy * dy)
			var agora := (T.x - P.x) * lado
			if agora < precisa:
				T.x += lado * (precisa - agora) * aberta_k
	return T


const FOOT_MAX := deg_to_rad(38.0)
var hull := []          # contorno do desenho: [ponto, osso]
var last_bones := []    # ossos da última pose (para o contorno)


## Braço desenhado (ou descansando) para baixo, ao lado do corpo.
func _solto(k: String) -> bool:
	if desc_auto.has(k):
		return true
	var S: Vector2 = rpiv[k + "sh"]; var E: Vector2 = rpiv[k + "el"]; var H: Vector2 = rpiv[k + "hand"]
	return H.y - S.y < -0.72 * (S.distance_to(E) + E.distance_to(H))


## segurando algo com as duas mãos, os braços passam para a frente do objeto (as mãos aparecem)
var maos_na_frente := false
func _maos_frente(on: bool) -> void:
	if on == maos_na_frente: return
	maos_na_frente = on
	for n in ["bua", "fua", "bfa", "ffa"]:
		if layer_nodes.has(n):
			(layer_nodes[n].material_override as ShaderMaterial).render_priority += 50 if on else -50


func _apply_rig(f = null) -> void:
	var fs := float(art_face)
	_maos_frente(rp.abr > 0.4)
	var hy_ef: float = rp.hy
	if f != null:
		var alvo_k := 1.0 if (natural and (f.state in ["idle", "intro", "walk"] or (LEVANTA_RETO and f.state == "getup") or _golpe_reto(f)) and f.on_ground() and not mset.has("flutua")) else 0.0
		if mset.get("frontal", false) and natural and f.on_ground() and (f.state in ["special", "super", "victory", "transform", "block", "blockstun", "hitstun", "stagger"] or (f.state == "attack" and f.cur_name != "lk")):
			alvo_k = 1.0   # pernas retas como no desenho também batendo, dançando e defendendo
		pe_k = move_toward(pe_k, alvo_k, 0.12)
		aberta_k = move_toward(aberta_k, 1.0 if _agachado(f) else 0.0, 0.25)
		if pe_k > 0.0:
			if mset.get("frontal", false):
				hy_ef = lerpf(rp.hy, _hy_pernas(f), pe_k)
			elif f.state == "attack":
				# 5.10.64: socando e chutando, o quadril fica na altura em que a perna de apoio alcança o chão
				# quase reta (antes ele descia e o joelho dobrava de lado: perna em "K" ou em "O")
				hy_ef = lerpf(rp.hy, hy_pe if PERNA_MOLA > 0.0 else _hy_pernas(f), pe_k)
			else:
				hy_ef = lerpf(rp.hy, minf(rp.hy, hy_pe if PERNA_MOLA > 0.0 else _hy_pernas(f)), pe_k)
	# golpe de pé (GOLPE_RETO): o giro da pelve passa para o tronco, em volta do mesmo ponto (a mão e o
	# ombro ficam no mesmo lugar), e as pernas não giram junto (girando, uma perna subia e o joelho dobrava)
	giro_pelve = float(rp.hip) * pe_k if (f != null and _golpe_reto(f)) else 0.0
	var root := Transform2D(0.0, Vector2(rp.hx * fs, hy_ef)) * _rot_about(rpiv.hip, -deg_to_rad(rp.hip - giro_pelve) * fs)
	# contrapposto: o tronco gira ao contrário da pelve (rp.chest)
	var tronco: float = rp.lean + rp.chest + giro_pelve
	var cabeca: float = rp.nod
	if (mset.get("pescoco_reto", false) or (BRACOS_RETOS and art_id == char_id)) and f != null:
		# 5.10.35: coluna e pescoço retos (Léo, pedido do Sanka em 27/12): de pé, o tronco inclina no máximo
		# RETO_TRONCO e a cabeça fica em pé, como no desenho. Caído, levantando ou apanhando não muda.
		pescoco_k = move_toward(pescoco_k, 1.0 if f.state in PESCOCO_ESTADOS else 0.0, 0.12)
		var tot: float = rp.hip - giro_pelve + tronco
		var lim := clampf(tot, -RETO_TRONCO, RETO_TRONCO)
		cabeca = lerpf(cabeca, clampf(tot + rp.nod, -RETO_CABECA, RETO_CABECA) - lim, pescoco_k)
		tronco = lerpf(tronco, tronco + lim - tot, pescoco_k)
	var torso := root * _rot_about(rpiv.hip, -deg_to_rad(tronco) * fs)
	# o desenho fica reto, mas o alcance do soco continua o de sempre (força e distância não mudam)
	var torso_soco := torso if mset.get("pescoco_reto", false) else root * _rot_about(rpiv.hip, -deg_to_rad(rp.lean + rp.chest + giro_pelve) * fs)
	var head := torso * _rot_about(rpiv.neck, -deg_to_rad(cabeca) * fs)
	# braços (alvo da mão no espaço do tronco)
	var arms := []
	var cot0: Dictionary = mset.get("cotovelo", {})
	var arms_g := []   # braços da silhueta
	var retos := _usa_reto()
	braco_mao.clear()
	for k in ["f", "b"]:
		if retos:
			var br := _braco_reto(k, torso, f)
			arms.append_array([br[0], br[1]]); arms_g.append_array([br[2], br[3]])
			continue
		if bracos.has(k) and bracos[k].mi.visible: _mostra_braco(k, false)
		var S: Vector2 = rpiv[k + "sh"]; var E: Vector2 = rpiv[k + "el"]; var Hd: Vector2 = rpiv[k + "hand"]
		var full := (S.distance_to(E) + E.distance_to(Hd)) * 0.98
		# mão de descanso: quem foi desenhado com um braço num gesto (hang loose, pincel esticado)
		# não fica com ele levantado o tempo todo. POSTURA "descanso": {"f"/"b": [frente, altura]}
		# em comprimentos de braço a partir do ombro (frente > 0, altura < 0 = abaixo do ombro)
		var base := Hd
		var desc: Dictionary = mset.get("descanso", {})
		if desc.has(k):
			var r: Array = desc[k]
			base = S + Vector2(float(r[0]) * fs, float(r[1])) * full
		var tgt := base + Vector2(rp[k + "hx"] * fs, rp[k + "hy"])
		if String(mset.get("mao_fixa", "")) == k:
			# a mão que segura o objeto só balança um pouco junto com o corpo
			tgt = base + Vector2(rp[k + "hx"] * fs, rp[k + "hy"]) * 0.2
		elif String(mset.get("mao_leve", "")) == k and f != null and f.state != "victory":
			# mão já perto do rosto na arte (microfone do Lucas): acompanha o corpo de leve, senão o
			# braço dobrado vira por cima do rosto nos chutes e pulos. O soco e a vitória não mudam
			tgt = base + Vector2(rp[k + "hx"] * fs, rp[k + "hy"]) * 0.25
		elif k in mset.get("bracos_desenho", []):
			# 5.10.30: braço que fica como no desenho (Mama Cadela: braços soltos ao lado do corpo). No pulo e
			# na vitória ele só balança um pouco, em vez de dobrar inteiro (ficava duro, de cotovelo para o alto);
			# soco, chute e defesa continuam saindo daqui normalmente
			tgt = base + Vector2(rp[k + "hx"] * fs, rp[k + "hy"]) * 0.08
		# guarda de luta própria (POSTURA "guarda": {"f"/"b": [frente, altura]}, em comprimentos de braço
		# a partir do ombro): para quem foi desenhado sem guarda (mão na cintura). Vem ANTES do soco,
		# então o soco sai da guarda e estica o braço inteiro (sem ser puxado de volta para a cintura).
		var gl: Dictionary = mset.get("guarda", {})
		if gl.has(k) and rp.guard > 0.001:
			var rg: Array = gl[k]
			tgt = tgt.lerp(S + Vector2(float(rg[0]) * fs, float(rg[1])) * full + Vector2(rp[k + "hx"] * fs, rp[k + "hy"]), clampf(rp.guard, 0, 1))
		var pw: float = rp.fpunch if k == "f" else rp.bpunch
		# "mao_fixa": a mão que segura algo (a paleta do Mathias) não sai para golpear; todos os
		# golpes saem da outra mão (senão o braço atravessa o corpo esticado e torcido)
		var mfix := String(mset.get("mao_fixa", ""))
		if mfix != "":
			pw = 0.0 if k == mfix else maxf(rp.fpunch, rp.bpunch)
		if pw > 0.001:
			var ang := deg_to_rad(rp.fpang if k == "f" else 0.0)
			# "alcance" < 1: o soco não estica o braço até travar (cotovelo continua levemente dobrado)
			var reach := S + Vector2(cos(ang) * fs, sin(ang)) * full * float(mset.get("alcance", 1.0))
			if k == "b" and mset.has("soco_tras"):
				# a mão de trás passa por baixo do queixo, não na frente do rosto
				var at := deg_to_rad(float(mset.soco_tras))
				reach = S + Vector2(cos(at) * fs, sin(at)) * full * 0.9
			if _solto(k) or (cot0.get(k) is String):
				# braço que desce ao lado do corpo: sobe em arco, esticado (em linha reta o cotovelo entortava)
				var d0 := tgt - S; var d1 := reach - S; var kp := clampf(pw, 0, 1)
				tgt = S + Vector2.from_angle(lerp_angle(d0.angle(), d1.angle(), kp)) * lerpf(d0.length(), d1.length(), kp)
			else:
				tgt = tgt.lerp(reach, clampf(pw, 0, 1))
		if rp.guard > 0.001 and not gl.has(k):
			# guarda = a mão como está no desenho (o desenho já é a guarda do lutador), só um
			# pouco mais alta e fechada; assim o punho não sai do lugar e não abre "buraco" no peito
			var gd0 := S + Vector2(0.06 * fs, 0.1) * (sprite_h / 1.9) * (1.0 if k == "f" else 0.7)
			# braço solto parado: na defesa ele volta para a guarda do próprio desenho
			var gd := (Hd if desc_auto.has(k) else base).lerp(gd0, 0.3)
			var pg := clampf(rp.guard, 0, 1)
			if String(mset.get("mao_leve", "")) == k or String(mset.get("mao_fixa", "")) == k:
				pg = 0.0   # a mão fica no instrumento ou no objeto
			elif _solto(k):
				# mão solta ao lado do corpo: só sobe na defesa de verdade (antes o cotovelo abria para o
				# lado em todo golpe e agachado, com cara de braço torto)
				pg = clampf((pg - 0.7) / 0.3, 0.0, 1.0)
				if not desc_auto.has(k):
					gd = S + Vector2(0.45 * fs, -0.12) * full if k == "f" else base
			tgt = tgt.lerp(gd, pg)
		if k == "f" and rp.canta > 0.001:
			# cantando: o microfone vai para a boca, como no desenho (Lucas Curumim)
			tgt = tgt.lerp(Hd, clampf(rp.canta, 0, 1))
		if rp.flat > 0.001:
			# deitado: braço solto ao longo do corpo (na linha do tronco do desenho, não na vertical)
			var td := _tronco_dir()
			var side := S + (-td * 0.36 + Vector2(td.y, -td.x) * (0.04 if k == "f" else -0.04) * fs) * (sprite_h / 1.9)
			if natural:
				# movimento natural: a mão descansa em cima da barriga/coxa, na linha do meio do corpo
				# (deitado de costas o braço fica do lado do corpo, não embaixo dele segurando o peso);
				# a mão que segura o objeto (coqueteleira, violão) fica com ele em cima do peito
				var hp0: Vector2 = rpiv.hip; var nk0: Vector2 = rpiv.neck
				side = hp0 + (nk0 - hp0) * (0.3 if k == "f" else 0.18)
				if String(mset.get("mao_fixa", "")) == k:
					side = hp0 + (nk0 - hp0) * 0.55 + Vector2(0.05 * fs * sprite_h, 0.0)
			if k in mset.get("deitado_desenho", []):
				# 5.10.30: deitado, este braço fica dobrado como no desenho (Touro: esticado, aparecia o
				# preenchimento liso por baixo da manga, como uma mancha rosa embaixo do peito)
				side = Hd
			tgt = tgt.lerp(side, clampf(rp.flat, 0, 1))
		if gl.has(k) and pw < 0.5 and rp.flat < 0.5:
			# quem tem guarda própria nunca tapa o rosto com o punho: perto da cabeça, a mão
			# fica no máximo na altura do queixo
			var nk: Vector2 = rpiv.neck
			if absf(tgt.x - nk.x) < sprite_h * 0.13:
				tgt.y = minf(tgt.y, nk.y - sprite_h * 0.07)
		if mset.has("violao"):
			# Sanka: as duas mãos nunca largam o violão (o braço da frente não passa mais torto por cima
			# dele); a mão de trás só bate nas cordas. Quem golpeia é o violão, junto com o tronco
			tgt = Hd + (Vector2(rp.bhx * fs, rp.bhy) if k == "b" else Vector2.ZERO)
		elif mset.get("frontal", false):
			# desenhada de frente: a mão nunca cruza o peito (o braço de cima passa por trás do corpo e o antebraço
			# pela frente, e os dois saíam separados do meio da barriga). Caída, os braços ficam ao longo do corpo.
			tgt = tgt.lerp(Hd, clampf(rp.flat, 0, 1))
			var fora := fs if k == "f" else -fs
			var alt := clampf((tgt.y - S.y) / full + 0.75, 0.0, 1.0)   # quanto mais alta a mão, mais para fora
			tgt.x = S.x + fora * maxf((tgt.x - S.x) * fora, (0.1 + 0.22 * alt) * full)
			if tgt.distance_to(S) < 0.76 * full: tgt = S + (tgt - S).normalized() * 0.76 * full
		if rp.abr > 0.001:
			var sg := 1.0 if k == "f" else -1.0
			tgt = tgt.lerp(rpiv.neck + Vector2((rp.abx + sg * rp.abw) * fs, rp.aby + sg * rp.abh), clampf(rp.abr, 0, 1))
		var bs := _bend(S, E, Hd, -fs)
		if rp.abr > 0.4:
			# segurando com as duas mãos: cotovelos para fora e para baixo
			var lf := fs if k == "f" else -fs
			var c1: Vector2 = _ik(S, E, Hd, tgt, 1.0)[1]; var c2: Vector2 = _ik(S, E, Hd, tgt, -1.0)[1]
			bs = 1.0 if lf * c1.x - 0.6 * c1.y > lf * c2.x - 0.6 * c2.y else -1.0
		if mset.get("frontal", false): 
			# cotovelo para fora do corpo e, no soco reto, para baixo
			var lado_f := fs if k == "f" else -fs
			var e1: Vector2 = _ik(S, E, Hd, tgt, 1.0)[1]; var e2: Vector2 = _ik(S, E, Hd, tgt, -1.0)[1]
			bs = 1.0 if lado_f * e1.x - 0.4 * e1.y > lado_f * e2.x - 0.4 * e2.y else -1.0
			if tgt.y < S.y - 0.5 * full and tgt.distance_to(S) > 0.88 * full:
				bs = _bend(S, E, Hd, -fs)   # braço solto ao lado do corpo: igual ao desenho
		var cot: Dictionary = mset.get("cotovelo", {})
		if cot.has(k) and cot[k] is String:
			# "baixo": o cotovelo fica sempre do lado de baixo (braço natural, sem asa)
			bs = 1.0 if (_ik(S, E, Hd, tgt, 1.0)[1] as Vector2).y < (_ik(S, E, Hd, tgt, -1.0)[1] as Vector2).y else -1.0
		elif cot.has(k) and rp.flat < 0.5:   # 5.10.30: deitado o braço descansa na barriga (sem lado fixo do cotovelo)
			bs = float(cot[k]) * fs   # lado em que o cotovelo dobra (fixo: cotovelo para baixo na guarda)
		var ac := _chain(torso, S, E, Hd, tgt, bs)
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
			var ka := deg_to_rad(rp.kang - giro_pelve)   # sem o giro da pelve, a perna gira o mesmo tanto a mais (o pé chega no mesmo lugar)
			var kt := P + Vector2(sin(ka) * fs, -cos(ka)) * full
			if mset.get("frontal", false) or CHUTE_ARCO:
				# a perna sobe esticada, em arco (em linha reta o joelho dobrava e a coxa subia demais)
				var v0 := tl - P; var v1 := kt - P; var kk := clampf(rp.kick, 0, 1)
				tl = P + Vector2.from_angle(lerp_angle(v0.angle(), v1.angle(), kk)) * lerpf(v0.length(), full * (1.025 if mset.get("frontal", false) else 1.0), kk)
			else:
				tl = tl.lerp(kt, clampf(rp.kick, 0, 1))
		if rp.flat > 0.001:
			# deitado: pernas juntas e esticadas embaixo do quadril
			# (continuando a linha do tronco: o corpo inteiro fica reto no chão)
			var td2 := _tronco_dir()
			var lado := Vector2(td2.y, -td2.x) * (0.05 if k == "f" else -0.05) * fs * (sprite_h / 1.9)
			var px: Vector2 = Vector2(float(rpiv.hip.x), P.y) + lado
			var deit := px - td2 * full * (PERNA_DEITA if natural else 0.97)
			if natural and LEVANTA_RETO and f != null and f.state == "getup":
				# 5.10.25: levantando, a perna vai do deitado para o pé no chão girando no quadril e com o
				# mesmo comprimento (a mistura em linha reta encurtava a perna e o joelho dobrava de lado)
				var va := tl - P; var vb := deit - P; var kf := clampf(rp.flat, 0, 1)
				tl = P + Vector2.from_angle(lerp_angle(va.angle(), vb.angle(), kf)) * lerpf(va.length(), vb.length(), kf)
			else:
				tl = tl.lerp(deit, clampf(rp.flat, 0, 1))
		var dob := _bend(P, K, A, fs)
		if mset.get("frontal", false):
			dob = fs if k == "f" else -fs   # de frente: cada joelho dobra para o seu lado de fora, não os dois para o mesmo lado
			if k == "b" and rp.tuck > 0.3: dob = fs
		var lc := _chain(root, P, K, A, tl, dob)  # joelho dobra como no desenho (reto: para a frente)
		# o pé fica reto em relação ao chão quando apoiado (desfaz a rotação do quadril)
		var shin: Transform2D = lc[1]
		var ank_w := shin * A             # o tornozelo de verdade (ponta da canela)
		var kw := clampf(rp.kick, 0, 1) if k == "f" else 0.0
		var tuckw := clampf(rp.tuck, 0, 1)
		# apoiado: pé reto no chão; chutando/no ar: pé acompanha a canela
		var lifted := 0.0
		if f != null and feet.has(k) and feet[k].stepping:
			lifted = sin(clampf(feet[k].t, 0, 1) * PI)
		var shin_a := shin.get_rotation()
		var foot_a := lerp_angle(0.0, shin_a, clampf(maxf(0.45 + 0.35 * lifted, maxf(kw, tuckw * 0.8)), 0, 1))
		# o tornozelo dobra no máximo FOOT_MAX em relação à canela (senão o pé estica e rasga)
		foot_a = shin_a + clampf(wrapf(foot_a - shin_a, -PI, PI), -FOOT_MAX, FOOT_MAX)
		# gira em volta do tornozelo: o pé nunca se separa da canela
		lc[2] = Transform2D(foot_a, ank_w - Transform2D(foot_a, Vector2.ZERO) * A)
		legs.append_array(lc)
	var sec := root * _rot_about(rpiv.sec, -(sec_a + cauda_off) * fs) if rpiv.has("sec") else root
	var bones := [root, torso, head, arms[0], arms[1], arms[2], arms[3], legs[0], legs[1], legs[3], legs[4], legs[2], legs[5], sec]
	last_bones = bones
	_troca_encaixes(bones)
	# pontos do corpo desenhado (caixas de dano e ponto de impacto dos golpes)
	var hu := Vector2(0, sprite_h * 0.07)
	pts = {"hips": root * rpiv.hip, "neck": torso * rpiv.neck, "head": head * (rpiv.neck + hu),
		"sh_f": torso * rpiv.fsh, "el_f": arms[0] * rpiv.fel, "hand_f": arms[1] * rpiv.fhand,
		"sh_b": torso * rpiv.bsh, "el_b": arms[2] * rpiv.bel, "hand_b": arms[3] * rpiv.bhand,
		"hip_f": root * rpiv.fhip, "kn_f": legs[0] * rpiv.fknee, "foot_f": legs[1] * rpiv.fankle,
		"hip_b": root * rpiv.bhip, "kn_b": legs[3] * rpiv.bknee, "foot_b": legs[4] * rpiv.bankle}
	for k in braco_mao:   # braço inteiro: cotovelo e mão na linha reta do ombro
		pts["el_" + k] = torso * (braco_mao[k][0] as Vector2); pts["hand_" + k] = torso * (braco_mao[k][1] as Vector2)
	if rpiv.has("cauda"):
		pts["cauda"] = sec * (rpiv.cauda as Vector2)
	if mset.has("violao"):
		var pv: Array = mset.violao   # ponta do violão no desenho [x, y], de 0 a 1
		pts["violao"] = torso * Vector2((float(pv[0]) - 0.5) * sprite_w, (1.0 - float(pv[1])) * sprite_h)
	# armas e instrumentos aumentam o alcance da mão que segura
	var wr: Dictionary = WEAPON_REACH.get(char_id, {})
	for k in ["f", "b"]:
		var hd: Vector2 = pts["hand_" + k]; var el: Vector2 = pts["el_" + k]
		pts["tip_" + k] = hd + (hd - el).normalized() * float(wr.get(k, 0.0)) * (sprite_h / 1.9)
		if braco_mao.has(k) and braco_mao[k][2] > 0.05:   # ponto de impacto do soco: o mesmo de antes do braço inteiro
			var tp: Vector2 = torso_soco * (braco_mao[k][3] as Vector2)
			pts["tip_" + k] = tp + Vector2(art_face, 0.0) * float(wr.get(k, 0.0)) * (sprite_h / 1.9)
	_sp("bone_q", _dual_quats(bones))
	if arms_g.size() == 4 and not bracos.is_empty():
		var bg := bones.duplicate()
		for i in 4: bg[3 + i] = arms_g[i]
		var qg := _dual_quats(bg)
		smat.set_shader_parameter("bone_q", qg)
		if glow_mat: glow_mat.set_shader_parameter("bone_q", qg)


## Cada osso (giro + deslocamento) vira um "quatérnio duplo" 2D para o shader:
## (cos(a/2), sin(a/2), parte dupla x, parte dupla y). Misturados assim, os pontos
## perto das juntas giram em volta delas em vez de encurtar em linha reta.
static func _dual_quats(bones: Array) -> PackedVector4Array:
	var out := PackedVector4Array()
	for b in bones:
		var t2: Transform2D = b
		var a := atan2(t2.x.y, t2.x.x)
		var c := cos(a * 0.5); var s := sin(a * 0.5)
		var tx := t2.origin.x; var ty := t2.origin.y
		out.append(Vector4(c, s, 0.5 * (c * tx + s * ty), 0.5 * (c * ty - s * tx)))
	return out


# ---- personalidade de movimento de cada lutador
# stance: altura da base (agachar), lean: inclinação, guard: altura das mãos, bounce: gingado,
# swag: balanço do quadril ao andar, v: animação de vitória, d: animação de derrota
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
	if not QUIETO:
		target += sin(t * 2.2) * 0.06 + sin(t * 5.3) * 0.02
	if st in ["hitstun", "superhit", "stagger"]:
		target += sin(t * 25.0) * 0.25
	if st == "victory":
		target += sin(t * 6.0) * 0.2
	var k := 70.0; var c := 9.0
	var arma := _cauda_alvo(f, st)
	if arma != 0.0 or absf(sec_a) > 0.75:
		# chicotada: a cauda vai direto para o golpe e volta, sem o limite do balanço
		sec_a = lerpf(sec_a, arma, clampf(1.0 - exp(-34.0 * dt), 0, 1)); sec_w = 0.0
	else:
		sec_w += (k * (target - sec_a) - c * sec_w) * dt
		sec_a = clampf(sec_a + sec_w * dt, -0.7, 0.7)
	_cauda_no_chao(f, st, dt)


## Deitado, o rabo (peça "tail") não entra no chão: o chão escondia quase todo o rabo e só a ponta
## enrolada ficava de fora, como um pedacinho solto no chão (Puma caída). Gira o rabo o mínimo
## para ele ficar deitado em cima do chão.
const CAUDA_EST := ["knockdown", "getup", "defeat"]
func _cauda_low(fl: float, a: float) -> float:
	# ponto mais baixo do rabo (no mundo) com o ângulo a, acima (+) ou abaixo (-) do chão fl
	var fs := float(art_face)
	var T: Transform2D = (last_bones[0] as Transform2D) * _rot_about(rpiv.sec, -a * fs)
	var gt: Transform3D = quad.global_transform
	var lo := INF
	for hp in hull:
		if int(hp[1]) != 13:
			continue
		var p2: Vector2 = T * (hp[0] as Vector2)
		lo = minf(lo, (gt * Vector3(-p2.x if flip_now else p2.x, p2.y, 0.0)).y)
	return lo - fl


func _cauda_no_chao(f, st: String, dt: float, so_sobe := false) -> void:
	var alvo := 0.0
	var fl := INF
	if tem_cauda and f != null and st in CAUDA_EST and quad != null and last_bones.size() > 13 and rpiv.has("sec"):
		# o chão (no ar também), com 2 cm de sobra: o giro usa o quadro anterior e a queda é rápida
		fl = f.global_position.y - float(f.pos.y) + 0.02
		if _cauda_low(fl, sec_a + cauda_off) < 0.0 or absf(cauda_off) > 0.001:
			# o menor giro (a partir do balanço normal) que deixa o rabo todo em cima do chão; procura
			# primeiro do lado para onde ele já girou (trocar de lado faria o rabo atravessar o chão)
			var melhor := INF
			var lados: Array = [cauda_lado, -cauda_lado] if cauda_lado != 0.0 else [0.0]
			for lado in lados:
				for i in range(0, 32):
					var d := float(i) * 0.1
					for sg in ([lado] if lado != 0.0 else [1.0, -1.0]):
						if (i == 0 and sg < 0.0) or melhor != INF:
							continue
						if _cauda_low(fl, sec_a + d * sg) >= 0.0:
							melhor = d * sg
					if melhor != INF:
						break
				if melhor != INF:
					break
			if melhor != INF:
				alvo = melhor
				if absf(melhor) > 0.05:
					cauda_lado = signf(melhor)
	else:
		cauda_lado = 0.0
	if alvo != 0.0 and signf(alvo) == signf(cauda_off + alvo * 0.001) and absf(alvo) > absf(cauda_off):
		cauda_off = alvo   # entrando no chão: sai na hora (a queda é rápida; devagar a ponta ficava solta)
	elif not so_sobe:
		# voltando: devagar, e só por onde o rabo não entra no chão
		var nv := lerpf(cauda_off, alvo, clampf(1.0 - exp(-25.0 * dt), 0, 1))
		if fl == INF or _cauda_low(fl, sec_a + nv) >= 0.0 or _cauda_low(fl, sec_a + cauda_off) < 0.0:
			cauda_off = nv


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


## Animação própria do golpe durante a transformação (KIT.tr.anim: golpe -> nome). "" = a de sempre.
static func forma_anim(f, n: String) -> String:
	if f == null or not f.transformed or f.kit.is_empty():
		return ""
	return String(f.kit.tr.get("anim", {}).get("p1" if n == "p2" else n, ""))


## Golpes de corpo inteiro das formas (Rato Poderoso e Gato Negro).
func _forma_golpe(g: Dictionary, nome: String, ph: float, a: float, ap: float, wind: float, hs: float) -> void:
	match nome:
		"mordida":      # recua a cabeça, abocanha para a frente com o tronco inteiro e sacode
			var sac := sin(ph * 26.0) * clampf(ph - 1.2, 0.0, 1.0) * ap
			g.lean = -12.0 * wind + 34.0 * ap + 4.0 * sac; g.nod = -20.0 * wind + 16.0 * ap + 9.0 * sac
			g.hx = (-0.05 * wind + 0.2 * ap) * hs; g.hy = (-0.05 * wind - 0.1 * ap) * hs; g.hip = 8.0 * a
		"investida":    # ombro na frente, corpo baixo, como um touro
			g.lean = 12.0 * wind + 30.0 * ap; g.nod = 12.0 * maxf(wind, ap); g.chest = -14.0 * ap + 8.0 * wind
			g.hip = 14.0 * a; g.hx = (-0.08 * wind + 0.24 * ap) * hs; g.hy = (-0.12 * wind - 0.1 * ap) * hs
		"rabada_baixa": # agacha e a cauda varre os pés do adversário
			g.hy = -0.17 * hs * maxf(wind, ap); g.lean = 6.0 * wind - 12.0 * ap; g.hip = -12.0 * wind + 16.0 * ap
			g.hx = 0.12 * ap * hs; g.nod = 8.0 * ap
		"rabada_alta":  # gira o quadril e a cauda desce por cima como um chicote
			g.hy = (-0.1 * wind + 0.02 * ap) * hs; g.lean = -8.0 * wind + 16.0 * ap; g.hip = -16.0 * wind + 20.0 * ap
			g.hx = 0.14 * ap * hs; g.chest = 8.0 * wind - 10.0 * ap
		"rasteira_felina":  # quase de quatro, desliza rente ao chão com a pata esticada
			g.hy = (-0.16 * wind - 0.24 * ap) * hs; g.lean = 18.0 * wind + 30.0 * ap; g.nod = -16.0 * maxf(wind, ap)
			g.fpunch = ap; g.fpang = -34.0; g.hx = 0.16 * ap * hs; g.bhy = -0.1 * hs * ap; g.hip = 10.0 * a
		"bote":         # encolhe e salta com as duas garras
			g.hy = (-0.2 * wind + 0.04 * ap) * hs; g.lean = 16.0 * wind + 20.0 * ap; g.nod = -10.0 * ap
			g.fpunch = ap; g.bpunch = ap; g.fpang = lerpf(48.0, -12.0, clampf(ph - 1.0, 0.0, 1.0))
			g.tuck = 0.55 * ap; g.hx = 0.18 * ap * hs


## Cauda usada como arma: ângulo que ela deve ter agora (0 = solta, no balanço normal).
func _cauda_alvo(f, st: String) -> float:
	if not (st in ["attack", "special"]):
		return 0.0
	var nome := forma_anim(f, String(f.cur_name) if st == "attack" else String(f.cur_atk.get("kind", "")))
	if not nome.begins_with("rabada"):
		return 0.0
	var ph: float = f._phase()
	var cheio := deg_to_rad(205.0 if nome == "rabada_baixa" else 165.0)
	if ph < 1.0: return -0.5 * sin(ph * PI * 0.5)
	if ph < 2.0: return cheio * minf(1.0, 0.35 + (ph - 1.0) * 1.6)
	return cheio * clampf(3.0 - ph, 0.0, 1.0)


## Mão da frente no cabelo (passa os dedos e joga para trás). w = quanto, sweep = 0..1 do gesto.
func _hair(g: Dictionary, w: float, sweep: float) -> void:
	if w <= 0.001 or not rpiv.has("fhand"):
		return
	var fs := float(art_face)
	var hd: Vector2 = rpiv.fhand
	var top: Vector2 = rpiv.neck + Vector2(0.0, sprite_h * 0.13)
	top.x += -fs * sprite_h * (0.02 + 0.07 * sweep)   # desliza para trás da cabeça
	top.y += sprite_h * 0.015 * sin(sweep * PI)
	g.fhx = lerpf(g.fhx, (top.x - hd.x) / fs, w)
	g.fhy = lerpf(g.fhy, top.y - hd.y, w)
	g.guard = g.guard * (1.0 - w)
	g.fpunch = g.fpunch * (1.0 - w)
	g.nod = lerpf(g.nod, -10.0 - 6.0 * sweep, w)
	g.lean = lerpf(g.lean, -6.0, w * 0.7)


## Sanka: soco vira golpe de violão. As mãos ficam nas cordas e no braço do violão; o tronco leva o
## instrumento: estocada com a ponta (A), pancada de cima para baixo (B), virada de baixo para cima (agachado).
func _violao_golpe(g: Dictionary, f, st: String, t: float) -> void:
	var hs := sprite_h / 1.9
	for k in ["fpunch", "bpunch", "fhx", "fhy", "bhx", "bhy", "guard", "canta"]:
		g[k] = 0.0
	if st == "attack" and String(f.cur_atk.get("limb", "")).begins_with("hand"):
		var ph: float = f._phase()
		var rec := clampf(ph - 1.0, 0.0, 1.0)            # preparação -> golpe
		var volta := 1.0 - smoothstep(2.0, 3.0, ph)      # volta à pose
		var arma := sin(clampf(ph, 0.0, 1.0) * PI * 0.5) * volta
		var bate := smoothstep(0.0, 0.45, rec) * volta
		var de := 0.0; var ate := 0.0; var avanco := 0.0
		match String(f.cur_name):
			"p1": de = -3.0; ate = 2.0; avanco = 0.2
			"p2": de = 6.0; ate = -9.0; avanco = 0.2
			"hp": de = -18.0; ate = 24.0; avanco = 0.3
			"cp": de = 12.0; ate = -10.0; avanco = 0.16
			"el": de = -12.0; ate = 16.0; avanco = 0.24
			"jp": de = -8.0; ate = 16.0; avanco = 0.1
			_: de = -8.0; ate = 10.0; avanco = 0.18
		g.lean = lerpf(de * arma, ate * volta, bate)
		g.hx = lerpf(-0.04 * hs * arma, avanco * hs, bate)
		g.hip = 0.0; g.chest = 0.0
		g.nod = -0.6 * float(g.lean)                     # o olhar fica no adversário
	elif st in ["special", "super", "victory"]:
		# tocando: a mão de trás vai e volta nas cordas
		g.bhy = 0.022 * hs * sin(t * 20.0); g.bhx = 0.008 * hs * sin(t * 20.0)


func _rig_targets(f, st: String, t: float) -> Dictionary:
	var g := _rig_targets_base(f, st, t)
	if mset.get("frontal", false):
		# desenhada de frente (Mama Condessa). Padrão aprovado pelo Sanka em 26/12/2026: corpo de pé e braços soltos em
		# todo movimento; só o braço que soca estica para a frente. Nada de cotovelo levantado nem corpo deitado.
		if g.bpunch > g.fpunch: g.fpunch = g.bpunch
		g.bpunch = 0.0; g.fpang = 4.0; g.guard = 0.0; g.canta = 0.0
		g.fhx = 0.0; g.fhy = 0.0; g.bhx = 0.0; g.bhy = 0.0
		if st not in ["idle", "intro", "walk"]:
			var apanha := st in ["hitstun", "superhit", "stagger", "blockstun"]
			var kc := 0.4 if apanha else 0.12
			g.lean *= kc; g.hip *= kc; g.chest *= kc; g.hx *= 0.4; g.nod *= 0.5; g.tuck *= 0.22
			if g.kick > 0.05: g.kang = minf(g.kang, 58.0) if st != "attack" or f.cur_name != "lk" else g.kang
			if st == "crouch" or (st == "attack" and f.cur_name == "lk"): g.hy *= 0.6
			elif f.on_ground(): g.hy *= 0.3
			if st in ["block", "blockstun"]: g.lean = -4.0
			if st == "victory":
				# comemora no balanço, com os pés no chão
				g.hip = 5.0 * sin(t * 4.0); g.lean = -4.0 * sin(t * 4.0); g.kick = 0.0; g.fpunch = 0.0; g.tuck = 0.0
	return g


func _rig_targets_base(f, st: String, t: float) -> Dictionary:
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
			# parado natural (5.9.16): de pé, braços soltos, só a respiração (peito sobe e desce
			# devagar). Sem guarda levantada, sem pulinho e sem gingado: o boneco só se mexe
			# quando o jogador manda.
			var bf: float = clampf(float(mset.get("bounce", 0.6)), 0.0, 1.0)
			var b := sin(t * 2.2 / w)
			g.hy = -bob * 0.35 * (1.0 + b) - float(mset.get("stance", 0.05)) * hs * 0.5
			g.lean = float(mset.get("lean", 3.0)) * 0.5 + 0.6 * b * bf; g.guard = 0.0
			g.chest = -0.8 * b
			g.fhy = 0.006 * b * hs; g.bhy = 0.006 * b * hs
			if QUIETO:
				g.hy = -bob * 0.35; g.lean = 0.0; g.chest = 0.0; g.fhy = 0.0; g.bhy = 0.0
			elif mset.get("hair", false):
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
			g.guard = 0.0   # andando para a frente: braços soltos, balançando com o passo
			if natural:
				# braços, quadril e tronco no ritmo dos passos de verdade (não de um relógio):
				# a perna da frente vai, o braço da frente volta; o quadril acompanha a perna
				# que avança e o peito gira um pouco ao contrário; o peso passa para o pé de apoio
				var gp := _fase_passo()
				var amp := clampf(absf(f.vel.x) / 3.0, 0.35, 1.0) * spdk
				var cs := cos(gp); var sn := sin(gp)
				g.fhx = 0.06 * cs * hs * amp; g.bhx = -0.06 * cs * hs * amp
				g.fhy = 0.012 * absf(sn) * hs * amp; g.bhy = 0.012 * absf(sn) * hs * amp
				g.hip = -(3.0 + 8.0 * float(mset.get("swag", 0.4))) * cs * amp
				g.chest = (2.0 + 4.0 * float(mset.get("swag", 0.4))) * cos(gp - 0.5) * amp
				g.hx = 0.012 * hs * sn * amp
				if QUIETO and not f.running:
					# anda firme: tronco reto e quieto, braços balançando de leve
					g.fhx = 0.03 * cs * hs * amp; g.bhx = -0.03 * cs * hs * amp; g.fhy = 0.0; g.bhy = 0.0
					g.hip = 0.0; g.chest = 0.0; g.hx = 0.0; g.hy = -bob * 0.6; g.lean = 5.0 * mv * spdk
			if mv < 0.0 and not f.running:
				# recuando: guarda alta, braços quietos, passo mais curto e corpo um pouco para trás
				g.guard = maxf(g.guard, 0.85); g.fhx *= 0.4; g.bhx *= 0.4; g.hip *= 0.5; g.lean = -2.0 * spdk
				if natural and not mset.has("guarda"):
					# 5.10.25: no pôster de frente a guarda puxava a mão para o ombro e o cotovelo
					# dobrava para o lado (parecia quebrado). Recuando, o braço fica como no desenho
					# (ou no descanso), quieto. Quem tem guarda própria (POSTURA "guarda") continua com ela.
					g.guard = 0.0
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
				g.tuck = 0.28 + 0.2 * apex   # 5.10.69: no ar o corpo fica quase como no desenho (encolhendo muito, a perna entortava)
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
			# o kit pode trocar a animação do golpe (ex.: o Evilásio capoeirista chuta nos botões de soco)
			var pz := _pose_override(f, n)
			if pz != "":
				n = pz
			var a := _strike(ph)
			var ap := maxf(a, 0.0)
			var wind := maxf(-a, 0.0) / 0.45
			var fa := forma_anim(f, n)
			if fa != "":
				_forma_golpe(g, fa, ph, a, ap, wind, hs)
				return g
			if f.char_id in Fighter.CLAW_USERS and n in ["p1", "p2", "hp", "jp"]:
				_claw_targets(g, n, ph, a, ap, wind, hs)
				return g
			if mset.get("soco_reto", false) and n in ["p1", "p2", "hp"]:
				# soco reto (POSTURA "soco_reto"): o braço da frente estica na horizontal e volta; o tronco
				# quase não inclina. O soco forte avança mais o corpo.
				var fv := 1.0 if n == "hp" else 0.6
				g.fpunch = ap; g.lean = 6.0 * fv * a; g.hip = 6.0 * fv * a; g.hx = 0.08 * fv * a * hs
				g.fpang = g.lean   # desfaz a inclinação do tronco: o braço fica paralelo ao chão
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
				"rajada":
					# sequência de socos (Mama Cadela): os braços se alternam, um soco para cada acerto do golpe
					var nr := maxi(int(f.cur_atk.get("hits", 3)), 1)
					var ur := clampf(ph - 1.0, 0.0, 0.999) * nr
					var par := int(ur) % 2 == 0
					var est := sin(clampf(fmod(ur, 1.0) * 1.15, 0.0, 1.0) * PI)
					if ph >= 2.0: est = ap; par = nr % 2 == 1
					g.fpunch = (est if par else 0.0) if ph >= 1.0 else 0.0
					g.bpunch = (0.0 if par else est) if ph >= 1.0 else 0.25 * wind
					g.fpang = 5.0; g.guard = 0.5
					g.hip = (12.0 if par else -12.0) * est; g.chest = (-9.0 if par else 9.0) * est
					g.lean = 9.0 * a; g.hx = 0.07 * a * hs; g.hy = -0.03 * hs * a
					return g
				"bottle":
					# garrafada: ergue a garrafa por trás da cabeça e desce em arco
					var sw2 := clampf((ph - 0.9) / 0.6, 0, 1)
					g.bhy = lerpf(0.42, -0.05, sw2) * hs * maxf(wind, ap)
					g.bhx = lerpf(-0.06, 0.32, sw2) * hs * maxf(wind, ap)
					g.lean = -8.0 * wind + 18.0 * ap; g.nod = 10.0 * ap; g.hip = 14.0 * a
					g.hx = 0.06 * a * hs; g.hy = -0.04 * hs * ap; g.guard = 0.4
					if String(mset.get("mao_fixa", "")) == "b":
						# a garrafa está na mão da frente: é ela que sobe e desce em arco
						g.bhy = 0.0; g.bhx = 0.0; g.fpunch = maxf(ap, wind * 0.5); g.fpang = lerpf(75.0, 0.0, sw2)
						g.lean = -4.0 * wind + 11.0 * ap; g.hip = 8.0 * a; g.nod = 4.0 * ap
					return g
			match n:
				"p1":  # jab: braço da frente, rápido, pouco corpo
					g.fpunch = ap; g.fpang = 5.0; g.lean = 6.0 * a; g.hx = 0.03 * a * hs; g.guard = 0.5
				"p2":  # gancho com a mão da frente: arco de fora para dentro, quadril e ombro giram
					var arc2 := clampf((ph - 0.85) / 0.7, 0.0, 1.0)
					g.fpunch = maxf(ap, wind * 0.4); g.fpang = lerpf(38.0, -4.0, arc2)
					g.hip = 8.0 * a; g.lean = 10.0 * a; g.hx = 0.07 * a * hs; g.hy = -0.03 * hs
					g.bhy = 0.06 * hs * ap
				"hp":  # gancho/soco pesado: arco do braço com giro do tronco
					var arc := clampf(ph - 1.0, 0, 1)
					g.fpunch = 0.85 * ap; g.fpang = lerpf(55.0, 0.0, arc) if ph >= 1.0 else 30.0
					g.hip = 8.0 * a; g.lean = 11.0 * a; g.hx = 0.09 * a * hs; g.hy = -0.04 * hs * (ap + wind)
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
					g.kick = ap; g.kang = 85.0; g.lean = -9.0 * ap + 4.0 * wind; g.hip = -6.0 * ap
					g.bhx = 0.06 * hs * ap; g.guard = 0.6; g.tuck = 0.0
				"k2":  # chute alto: giro do quadril, braços equilibram
					g.kick = ap; g.kang = 118.0; g.lean = -15.0 * ap + 6.0 * wind; g.hip = -11.0 * ap
					g.fhx = -0.04 * hs * ap; g.bhx = 0.02 * hs * ap; g.bhy = 0.02 * hs * ap; g.hy = -0.03 * hs * ap   # os braços não tapam o rosto
					if mset.get("soco_reto", false):
						g.fhx = 0.0; g.bhx = 0.0; g.bhy = 0.0   # chute sem erguer as mãos
				"lk":  # rasteira de frente (estilo Street Fighter): agacha fundo, perna esticada rente ao chão
					g.kick = ap; g.kang = 84.0; g.lean = 26.0 * ap; g.hy = -0.24 * hs; g.guard = 0.35
					g.bhy = -0.16 * hs * ap; g.bhx = -0.04 * hs * ap; g.tuck = 0.0
				"jk":  # chute lateral aéreo
					g.kick = ap; g.kang = 95.0; g.lean = -25.0 * ap; g.tuck = 0.6; g.guard = 0.5
				_:
					g.fpunch = ap
		"special":
			var kind: String = f.cur_atk.get("kind", "")
			var ph2: float = f._phase()
			var a2 := _strike(ph2)
			if f.cur_atk.get("toca", false):
				# Lucas tocando e cantando: o microfone vai à boca, cabeça para trás e corpo no balanço do reggae
				var en := clampf(f.state_t / 0.15, 0.0, 1.0)
				var bal := sin(f.state_t * TAU / 0.5)
				g.canta = en; g.guard = 0.0; g.nod = (-16.0 + 7.0 * bal) * en; g.lean = (-7.0 + 4.0 * bal) * en
				g.hip = 9.0 * bal * en; g.chest = -5.0 * bal * en; g.hy = -0.05 * hs * absf(bal) * en
				if f.cur_atk.get("ruge", false):
					# Vaca Preta: enche o peito para trás e solta o rugido para a frente
					var so := clampf((f.state_t - float(f.cur_atk.startup)) / 0.07, 0.0, 1.0) * clampf(1.0 - (f.state_t - float(f.cur_atk.startup) - 0.3) / 0.25, 0.0, 1.0)
					g.lean = lerpf(-16.0 * en, 16.0, so); g.nod = lerpf(-14.0 * en, 8.0, so) + sin(f.state_t * 80.0) * 2.0 * so
					g.hip = 0.0; g.chest = lerpf(-8.0 * en, 6.0, so); g.hy = -0.06 * hs * so
				return g
			if kind.begins_with("kv_"):
				_pose_kv(g, f, kind, hs)
				return g
			if PoderesFX.poder(kind) != null:
				PoderesFX.poder(kind).pose(g, f, kind, hs)
				return g
			var fe := forma_anim(f, kind)
			if fe != "":
				_forma_golpe(g, fe, ph2, a2, maxf(a2, 0.0), maxf(-a2, 0.0) / 0.45, hs)
				return g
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
				"sweep":   # rasteira giratória: agachado, perna varre o chão numa volta inteira
					g.kick = 1.0; g.kang = 86.0; g.hy = -0.26 * hs; g.lean = 28.0
					g.bhy = -0.18 * hs; g.guard = 0.2
		"super":
			var es := _ult_estilo(f)
			var cena_sk := String(Apoio.de(f.char_id, "super", f.super_var).get("cena", ""))
			if f.super_step == Fighter.SUPER_APOIO and String(Apoio.de(f.char_id, "super", f.super_var).get("cena", "")) == "farol":
				# O Farol: canta com o microfone na boca, no balanço do reggae; no fim joga a cabeça para trás
				var bl := sin(f.state_t * TAU / 1.0)
				var fim := clampf((f.state_t - 4.5) / 0.3, 0.0, 1.0)
				g.canta = clampf(f.state_t / 0.3, 0.0, 1.0); g.guard = 0.0
				g.nod = -8.0 + 6.0 * bl - 12.0 * fim; g.lean = -4.0 + 3.0 * bl - 5.0 * fim
				g.hip = 8.0 * bl; g.chest = -5.0 * bl; g.hy = -0.035 * hs * absf(bl)
			elif f.super_step == Fighter.SUPER_APOIO and String(Apoio.de(f.char_id, "super", f.super_var).get("cena", "")) == "drinque_gigante":
				_pose_barman(g, f.state_t, hs)
			elif f.super_step == Fighter.SUPER_APOIO and PoderesFX.cena(cena_sk) != null:
				PoderesFX.cena(cena_sk).pose_super(g, cena_sk, f.state_t, hs)
			elif f.super_step == Fighter.SUPER_APOIO and cena_sk in ["ultimo_drink", "coqueteleira_humana"]:
				if f.super_var == "frente": _pose_humana(g, f.state_t, hs)
				else: _pose_ultimo(g, f.state_t, hs)
			elif es == "capoeira":
				_capoeira(g, f, t, hs)
			elif es != "tecnico":
				_super_estilo(g, f, es, t, hs)
			else:
				var even: bool = f.super_step % 2 == 0
				g.fpunch = 1.0 if even else 0.0; g.bpunch = 0.0 if even else 0.6; g.kick = 0.0 if even else 1.0; g.kang = 95.0
				g.lean = 12.0 if even else -10.0; g.hy = -0.05 * hs; g.hip = 15.0 if even else -12.0
		"captured" when f.cap_kind in ["udrink", "chumana"]:
			# assustado; no Último Drink leva o tranco de cada drink e treme com a coqueteleira em cima
			var tu: float = f.state_t
			g.guard = 0.0; g.lean = -5.0; g.nod = -6.0 + 2.0 * sin(t * 9.0); g.fhy = 0.06 * hs
			if f.cap_kind == "udrink" and tu >= BarmanFX.UD_LANCA + 0.28:
				var ul := fmod(tu - BarmanFX.UD_LANCA - 0.28, BarmanFX.UD_PASSO) / BarmanFX.UD_PASSO
				var tranco := exp(-ul * 4.0) if tu < BarmanFX.UD_FINAL else 0.0
				var tonto := clampf((tu - BarmanFX.UD_FINAL) / 0.3, 0.0, 1.0)
				g.lean = -20.0 * tranco + 6.0 * sin(t * 26.0) * tonto; g.nod = -16.0 * tranco - 14.0 * tonto; g.hx = -0.07 * hs * tranco; g.hy = -0.05 * hs * tonto
		"captured" when PoderesFX.captura(f.cap_kind) != null:
			PoderesFX.captura(f.cap_kind).pose_preso(g, f.cap_kind, f.state_t, hs)
		"captured" when f.cap_kind == "drinque":
			var tp: float = f.state_t
			g.guard = 0.0
			if tp < 1.8:
				g.lean = -5.0; g.nod = -6.0; g.fhy = 0.08 * hs   # assustado, vendo ele beber
			elif tp < 6.4:
				g.lean = sin(t * 9.0) * 9.0; g.nod = sin(t * 9.0 + 0.7) * 12.0; g.hy = -0.05 * hs
			else:
				# pose de praia: uma mão atrás da cabeça, a outra leva a azeitona à boca, pernas cruzadas
				g.bhy = 0.4 * hs; g.bhx = -0.12 * hs
				var mord := 0.5 - 0.5 * cos((tp - 6.4) * TAU / 0.62)
				g.fpunch = lerpf(0.55, 0.4, mord); g.fpang = lerpf(50.0, 88.0, mord)
				g.kick = 0.22; g.kang = 38.0; g.nod = 7.0 + 3.0 * sin(t * 10.0); g.lean = -4.0
		"captured":
			# preso: encolhido, braços para cima batendo no vidro / tentando sair
			g.fpunch = 0.5 + 0.5 * sin(t * 9.0); g.bpunch = 0.5 + 0.5 * sin(t * 9.0 + 1.6)
			g.lean = sin(t * 7.0) * 6.0; g.hy = -0.12 * hs; g.guard = 0.0
		"stagger" when f.hypno_t > 0.0 and is_instance_valid(f.opponent) and f.opponent.kit.get("hipnose_danca", false):
			# hipnose da Mama Cadela: não resiste e dança; no fim fica tonto
			_victory_pose(g, "dance", t, hs)
			g.nod = sin(t * 7.0) * 9.0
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
			# levantar em 3 tempos: senta apoiando a mão, ajoelha empurrando o chão, fica de pé em guarda
			var u := clampf(f.state_t / Fighter.GETUP_T, 0, 1)
			if u < 0.4:
				var a1 := u / 0.4
				g.flat = 1.0 - a1; g.hy = -0.2 * hs; g.lean = 26.0 * a1; g.fhy = -0.16 * hs * a1; g.fhx = 0.08 * hs * a1
				g.nod = 14.0 * a1
			elif u < 0.75:
				var a2 := (u - 0.4) / 0.35
				g.hy = lerpf(-0.2, -0.1, a2) * hs; g.lean = lerpf(26.0, 12.0, a2); g.fhy = lerpf(-0.16, -0.04, a2) * hs
				g.fhx = 0.08 * hs * (1.0 - a2); g.nod = lerpf(14.0, 4.0, a2); g.guard = a2 * 0.5
			else:
				var a3 := (u - 0.75) / 0.25
				g.hy = lerpf(-0.1, -0.02, a3) * hs; g.lean = lerpf(12.0, 3.0, a3); g.guard = lerpf(0.5, 1.0, a3)
			if natural and LEVANTA_RETO:
				# 5.10.25: levantar sem ajoelhar. O pôster é de frente e o joelho só dobra de lado
				# (parecia quebrado). O corpo sobe girando em volta dos pés (giro do desenho, igual a
				# antes) com o tronco à frente e a mão empurrando o chão; a altura do quadril vem das
				# pernas quase retas (LEVANTA_RETO em _apply_rig) e o "agachado" fica no achatamento do
				# desenho (sy). Os braços voltam para o desenho, sem guarda que entorta o cotovelo.
				g.hy = 0.0
				if not mset.has("guarda"):
					g.guard = 0.0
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
				if mset.get("soco_reto", false):
					g.fhy = 0.0; g.bhy = 0.0; g.fhx = 0.05 * hs * e; g.bhx = -0.05 * hs * e   # Gaston: peito abre, braços baixos
		"transform_out":
			g.hy = -0.08 * hs; g.lean = 10.0; g.guard = 0.6; g.nod = 8.0
		"charge":
			# carregando o turbo: abaixa um pouco, punhos fechados junto ao corpo, respira forte
			var c := clampf(f.state_t / 0.3, 0, 1)
			var resp := sin(f.state_t * 9.0) * 0.5 + 0.5
			g.hy = (-0.1 - 0.03 * resp) * hs * c; g.lean = 10.0 * c; g.guard = c; g.nod = (8.0 + 4.0 * resp) * c
			g.chest = -4.0 * resp * c
			if f.kit.get("carga_bebe", false):
				# Kelvin: de pé, cabeça para trás, virando a garrafa
				g.hy = -0.02 * hs * resp * c; g.lean = -7.0 * c; g.guard = 0.0; g.nod = (-12.0 - 2.0 * resp) * c; g.fpunch = 0.75 * c; g.fpang = 35.0
		"skill":
			# postura da defesa especial: guarda fechada, firme
			g.guard = 1.0; g.lean = -4.0; g.hy = -0.06 * hs; g.fhy = 0.05 * hs
		"victory":
			_victory_pose(g, String(mset.get("v", "flex")), f.state_t, hs)
			if mset.has("toca"):
				# músico comemora tocando: as mãos ficam no violão (o Lucas leva o microfone à boca)
				g.fpunch = 0.0; g.bpunch = 0.0; g.fhx = 0.0; g.fhy = 0.0; g.bhx = 0.0; g.bhy = 0.0; g.guard = 0.0
				if mao_mat != null: g.canta = 1.0
		"defeat":
			_defeat_pose(g, String(mset.get("d", "slump")), f.state_t, hs)
	if mixa_t > 0.0 and st == "idle":
		# Milly mixando o disco: uma mão no scratch (vai e volta), corpo pulsando na batida
		var bt := sin(mixa_f * TAU / 0.64)
		g.guard = 0.0; g.fpunch = 0.72 + 0.2 * bt; g.fpang = 4.0 + 10.0 * bt
		g.hy = -0.05 * hs * absf(bt); g.nod = 14.0 * absf(bt); g.hip = 20.0 * bt; g.chest = -10.0 * bt
	# postura reta: parado e andando o corpo fica de pé, sem curvar nem entortar
	if st in ["idle", "intro", "walk"]:
		var run: bool = st == "walk" and f.running
		g.lean = clampf(g.lean * (0.5 if run else 0.3), -6.0 if run else -3.0, 6.0 if run else 3.0)
		g.hip *= 0.45; g.chest *= 0.5; g.nod *= 0.6
		g.hy = maxf(g.hy, -0.045 * hs)   # não fica agachado à toa
		if QUIETO and not (mixa_t > 0.0 and st == "idle"):
			g.lean += reto; g.nod -= reto   # desfaz parte da inclinação do desenho; a cabeça continua como na arte
		if natural and not (mixa_t > 0.0 and st == "idle"):
			g.hy = 0.0   # a altura do quadril vem das pernas (_hy_pernas); a Milly mixando continua pulsando
		g.hx *= 0.6
	if mset.get("postura_reta", false) and st in ["idle", "intro", "walk", "victory", "jump", "prejump"]:
		# 5.10.30: corpo reto como no desenho (Mama Cadela, pedido do Sanka): sem gingado do quadril e sem
		# inclinar o tronco ou a cabeça; golpes, defesa, queda e levantar continuam como antes
		g.hip = 0.0; g.chest = 0.0; g.lean = reto; g.nod = -reto; g.hx = 0.0
		if st == "victory":
			g.hy = 0.0
	if not dj.is_empty() and st == "idle":
		_dj_pose(g, hs)
	# 5/6. aterrissagem: joelhos absorvem o impacto e o corpo volta à guarda
	if land_t > 0.0 and st in ["idle", "walk", "crouch", "block", "attack"]:
		var lk := land_t / LAND_T
		g.hy += -0.12 * hs * lk * w; g.lean += 8.0 * lk; g.fhy -= 0.06 * hs * lk; g.bhy -= 0.06 * hs * lk
	return g


## Movimento natural: cada parte do corpo vai para a pose como uma mola amortecida, não de uma vez.
## Sai devagar, acelera e freia (sem arranque seco); a cabeça e os braços chegam um pouco depois
## do tronco (atraso natural) e os braços passam um pouquinho do ponto e voltam.
## [frequência, amortecimento] por grupo; quem é mais pesado se move um pouco mais devagar.
## Gestos do corpo todo (etapa 2): o corpo inteiro acompanha o que o lutador faz, sem mudar a mão ou o pé que
## bate (o acerto depende deles) e sem tirar o parado firme. A mão que segura algo (cerveja, rolo, paleta, violão)
## fica com o objeto; só a mão livre gesticula. SEM_GESTOS desliga para quem estiver na lista.
const GESTOS := true
const SEM_GESTOS := []
func _livre(k: String) -> bool:
	return String(mset.get("mao_fixa", "")) != k and not mset.has("violao") and not mset.get("frontal", false)

func _gesto_mao(g: Dictionary, k: String, dx: float, dy: float) -> void:
	if _livre(k):
		g[k + "hx"] = float(g[k + "hx"]) + dx; g[k + "hy"] = float(g[k + "hy"]) + dy

func _gestos(g: Dictionary, f, st: String, t: float) -> void:
	var hs := sprite_h / 1.9
	match st:
		"idle", "intro":
			# parado continua firme (sem pulo e com a cabeça parada); de vez em quando um gesto só dos braços.
			# Cada lutador tem o seu momento (não fazem todos juntos)
			var cyc := fmod(t + 2.0 + float(absi(char_id.hash()) % 50) * 0.1, 7.0)
			if cyc > 5.4:
				var u := sin(clampf((cyc - 5.4) / 1.6, 0.0, 1.0) * PI)
				if mset.get("toca", false) or mset.has("violao"):
					# com o instrumento: dedilha as cordas
					g.bhy = float(g.bhy) + 0.02 * hs * sin(t * 18.0) * u
				else:
					# fecha os punhos e sobe um pouco as mãos
					# (sobe a mão sem ir para a frente: o corpo não chega mais perto do adversário)
					_gesto_mao(g, "f", 0.0, 0.05 * hs * u); _gesto_mao(g, "b", 0.0, 0.05 * hs * u)
		"walk":
			if not f.running:
				var gp := _fase_passo()
				var amp := clampf(absf(f.vel.x) / 3.0, 0.35, 1.0)
				var cs := cos(gp); var sn := sin(gp)
				# braços balançam com o passo (cotovelo dobra um pouco na ida), ombros e cabeça acompanham
				_gesto_mao(g, "f", 0.04 * cs * hs * amp, 0.025 * maxf(cs, 0.0) * hs * amp)
				_gesto_mao(g, "b", -0.04 * cs * hs * amp, 0.025 * maxf(-cs, 0.0) * hs * amp)
				if not mset.get("frontal", false):
					g.chest = float(g.chest) + 3.0 * cos(gp - 0.5) * amp
				g.nod = float(g.nod) + 1.5 * absf(sn) * amp
		"attack":
			var ph: float = f._phase()
			var a := _strike(ph); var ap := maxf(a, 0.0); var wind := maxf(-a, 0.0) / 0.45
			match String(f.cur_name):
				"p1", "p2", "hp":
					# a cabeça vai junto com o soco (queixo protegido) e a mão de trás puxa para o peito
					g.nod = float(g.nod) + 5.0 * ap - 3.0 * wind
					_gesto_mao(g, "b", -0.05 * hs * ap, 0.07 * hs * ap)
				"k1", "k2":
					# braços equilibram o chute: o da frente vai para trás e para cima, o de trás para a frente;
					# a cabeça olha o alvo
					g.nod = float(g.nod) + 6.0 * ap
					_gesto_mao(g, "f", -0.1 * hs * ap, 0.09 * hs * ap)
					_gesto_mao(g, "b", 0.07 * hs * ap, 0.12 * hs * ap)
				"lk":
					g.nod = float(g.nod) + 4.0 * ap
					_gesto_mao(g, "f", 0.06 * hs * ap, 0.05 * hs * ap)
		"hitstun", "superhit", "stagger":
			# apanhando: os braços abrem com o impacto e o peito encolhe
			var kk := 1.0 - clampf(f.state_t / maxf(f.stun_t, 0.1), 0, 1)
			var e := kk * kk * (3.0 - 2.0 * kk)
			if not mset.get("frontal", false):
				g.chest = float(g.chest) - 6.0 * e
			_gesto_mao(g, "f", -0.05 * hs * e, 0.07 * hs * e)
			_gesto_mao(g, "b", -0.07 * hs * e, 0.05 * hs * e)
		"jump":
			# subindo os braços vão para cima, descendo abrem para equilibrar
			var sobe := clampf(f.vel.y / 6.0, -1.0, 1.0)
			_gesto_mao(g, "f", 0.05 * hs * maxf(-sobe, 0.0), 0.08 * hs * maxf(sobe, 0.0))
			_gesto_mao(g, "b", -0.05 * hs * maxf(-sobe, 0.0), 0.08 * hs * maxf(sobe, 0.0))
			g.nod = float(g.nod) - 4.0 * sobe

## Corpo mais realista (etapa 3): peso no movimento e volume (luz e sombra no shader), em todos os lutadores.
## SEM_REALISTA desliga para quem estiver na lista.
const REALISTA := true
const SEM_REALISTA := []
const VOLUME := 0.9
var peso := {"nod": 0.0, "nod_v": 0.0, "arm": 0.0, "arm_v": 0.0, "tr_prev": 0.0, "vx_prev": 0.0, "x_prev": NAN}
## A cabeça e os braços livres acompanham o corpo com um pouco de atraso (inércia), em molas que passam
## um pouco do ponto e assentam. Só cabeça e mão que não bate: o acerto dos golpes não muda. Parado não mexe.
func _peso(f, st: String, dt: float) -> Dictionary:
	if dt <= 0.0: return {}
	var hs := sprite_h / 1.9
	var tr: float = float(rp.lean) + float(rp.chest)
	var wtr := clampf((tr - float(peso.tr_prev)) / dt, -400.0, 400.0)
	peso.tr_prev = tr
	var x: float = f.pos.x
	if is_nan(float(peso.x_prev)): peso.x_prev = x
	var vx := (x - float(peso.x_prev)) / dt; peso.x_prev = x
	var ax := clampf((vx - float(peso.vx_prev)) / dt, -60.0, 60.0); peso.vx_prev = vx
	var img2w := -1.0 if f.facing != art_face else 1.0
	# molas (frequência e amortecimento): cabeça mais rápida, braços mais soltos
	var h := minf(dt, 0.05)
	var alvo_n := clampf(-wtr * 0.045, -8.0, 8.0)
	peso.nod_v = float(peso.nod_v) + (120.0 * (alvo_n - float(peso.nod)) - 9.0 * float(peso.nod_v)) * h
	peso.nod = clampf(float(peso.nod) + float(peso.nod_v) * h, -9.0, 9.0)
	var alvo_a := clampf(-ax * img2w * 0.0016 * hs, -0.06 * hs, 0.06 * hs)
	peso.arm_v = float(peso.arm_v) + (70.0 * (alvo_a - float(peso.arm)) - 6.0 * float(peso.arm_v)) * h
	peso.arm = clampf(float(peso.arm) + float(peso.arm_v) * h, -0.07 * hs, 0.07 * hs)
	if st in ["idle", "intro"] and absf(float(peso.nod)) < 0.05 and absf(float(peso.arm)) < 0.001:
		return {}
	var out := {"nod": float(peso.nod)}
	if _livre("b"): out["bhx"] = float(peso.arm)
	if st != "attack" and _livre("f"): out["fhx"] = float(peso.arm) * 0.8
	return out

const MOLAS_ESTADOS := ["idle", "intro", "walk", "victory", "defeat", "knockdown", "getup"]
const MOLAS := {
	"hx": [13.0, 0.9], "hy": [13.0, 0.9], "hip": [12.0, 0.85], "lean": [12.0, 0.9], "chest": [10.0, 0.8],
	"nod": [9.0, 0.85],
	"fhx": [11.0, 0.75], "fhy": [11.0, 0.75], "bhx": [11.0, 0.75], "bhy": [11.0, 0.75],
	"guard": [12.0, 0.85], "fpunch": [14.0, 0.85], "bpunch": [14.0, 0.85], "fpang": [14.0, 0.9],
}
func _molas(rg: Dictionary, dt: float) -> void:
	var h := minf(dt, 0.05)
	var pk := sqrt(clampf(float(pers.get("ease", 15.0)) / 15.0, 0.6, 1.6))
	for key in rg.keys():
		var m: Array = MOLAS.get(key, [16.0, 1.0])   # pernas e o resto: rápido e sem passar do ponto
		var w: float = float(m[0]) * pk; var z: float = float(m[1])
		var x: float = rp[key]; var v: float = rv.get(key, 0.0)
		v += (w * w * (float(rg[key]) - x) - 2.0 * z * w * v) * h
		x += v * h
		rp[key] = x; rv[key] = v


## Pose de DJ do parceiro de apoio (só quando a luta preenche `dj`).
func _dj_pose(g: Dictionary, hs: float) -> void:
	var kick := exp(-float(dj.get("beat", 0.0)) * 6.0)   # pancada no começo de cada tempo
	var vel := clampf(float(dj.get("vel", 0.0)), 0.0, 1.0)
	g.guard = 0.0
	if String(dj.get("fase", "")) == "violao":
		# parceiro tocando violão (O Farol): as mãos ficam no violão do desenho, o corpo vai no balanço
		var b := sin(float(dj.get("f", 0.0)) * TAU / 1.0 + 0.5)
		g.nod = 5.0 * b + 7.0 * kick; g.lean = -2.0 + 3.5 * b; g.hip = 8.0 * b; g.chest = -5.0 * b
		g.hy = -0.03 * hs * kick
		return
	if String(dj.get("fase", "remix")) == "final":
		# golpe final de DJ: a mão da frente sobe apontando para o alto, a outra segura o fone,
		# o corpo joga para trás e o quadril trava na pose
		var u := clampf(float(dj.get("t", 0.0)) / 0.22, 0.0, 1.0)
		g.fpunch = u; g.fpang = lerpf(10.0, 88.0, u)
		g.bhy = 0.36 * hs * u; g.bhx = -0.07 * hs * u
		g.lean = -14.0 * u; g.nod = -18.0 * u; g.hip = 20.0 * u; g.chest = -10.0 * u
		g.hy = -0.03 * hs * u
		return
	# remix: as duas mãos no disco num vai e volta cada vez mais rápido (scratch), a cabeça e o
	# corpo batem junto com a batida
	var ph := float(dj.get("f", 0.0)) * lerpf(9.0, 21.0, vel)
	var s := sin(ph)
	g.fpunch = 0.72 + 0.25 * s; g.fpang = 6.0 + 16.0 * s
	g.bpunch = 0.55 - 0.3 * s
	g.bhy = (0.08 + 0.05 * sin(ph * 0.5)) * hs
	g.nod = 6.0 + 16.0 * kick
	g.hip = 16.0 * sin(ph * 0.5)
	g.chest = -9.0 * kick
	g.hy = -0.065 * hs * kick
	g.lean = 3.0 + 4.0 * kick


## Biomecânica de luta (só para quem tem POSTURA "bio": true — hoje o Kelvin, personagem-piloto).
## O corpo inteiro participa do golpe: preparação (carrega o peso na perna de trás e gira o
## ombro para trás), impacto (quadril e ombro giram para a frente, o peso passa para a perna
## da frente, joelhos dobram) e retorno à guarda. A mão que não bate fica protegendo o rosto.
func _bio(g: Dictionary, f, st: String, t: float) -> void:
	var hs := sprite_h / 1.9
	match st:
		"idle", "intro":
			# guarda de luta viva: peso balança de uma perna para a outra, joelhos levemente dobrados
			# parado natural (5.9.16): sem guarda e sem balançar o corpo de um lado para o outro
			g.guard = 0.0
		"walk":
			g.hy = minf(g.hy, -0.02 * hs)
		"attack":
			var ph: float = f._phase()
			var a := _strike(ph)
			var ap := maxf(a, 0.0)
			var wind := maxf(-a, 0.0) / 0.45
			match String(f.cur_name):
				"p1":   # soco direto (jab): ombro entra, peso para a frente, a outra mão no rosto
					g.guard = 1.0; g.fpunch = ap; g.fpang = 4.0
					g.chest = -7.0 * ap + 4.0 * wind; g.hip = 5.0 * a
					g.lean = 5.0 * ap - 2.0 * wind; g.hx = (0.05 * ap - 0.02 * wind) * hs
					g.hy = -0.04 * hs - 0.02 * hs * ap
				"p2":   # gancho rápido: o tronco gira junto com o braço
					var arc2 := clampf((ph - 0.85) / 0.7, 0.0, 1.0)
					g.guard = 1.0; g.fpunch = maxf(ap, wind * 0.3); g.fpang = lerpf(32.0, 6.0, arc2)
					g.chest = -12.0 * ap + 6.0 * wind; g.hip = 12.0 * a
					g.lean = 7.0 * ap; g.hx = 0.06 * a * hs; g.hy = -0.05 * hs
				"hp":   # cruzado: carrega atrás, gira quadril e ombro e transfere o peso; não "cai" para a frente
					var arc := clampf(ph - 1.0, 0, 1)
					g.guard = 1.0; g.fpunch = maxf(0.95 * ap, 0.0); g.fpang = lerpf(38.0, 6.0, arc) if ph >= 1.0 else 30.0
					g.chest = -16.0 * ap + 10.0 * wind; g.hip = 16.0 * a
					g.lean = 8.0 * ap - 4.0 * wind; g.nod = -3.0 * ap
					g.hx = (0.08 * ap - 0.04 * wind) * hs; g.hy = -0.05 * hs - 0.03 * hs * ap
					g.bhy = 0.0
				"el":
					g.guard = 1.0; g.chest = -12.0 * ap; g.lean = minf(g.lean, 10.0); g.hy = -0.05 * hs
				"k1", "k2":   # chute: tronco equilibra para trás, as duas mãos ficam na guarda
					g.guard = 1.0; g.fhx = 0.0; g.bhx = 0.0; g.bhy = 0.0
					g.lean = clampf(g.lean, -14.0, 8.0); g.chest = 5.0 * ap
					g.hy = -0.03 * hs * (1.0 - ap)   # perna de apoio dobra antes e estica no impacto
				"lk":   # rasteira: agacha fundo, mãos protegendo
					g.guard = 0.85; g.lean = minf(g.lean, 20.0)
				"kn":   # joelhada: puxa o adversário com as mãos para baixo, tronco por cima do joelho
					g.guard = 1.0; g.chest = -6.0 * ap; g.fhy = 0.0; g.bhy = 0.0
					g.lean = clampf(g.lean, -4.0, 10.0)
			if not mset.has("guarda"):
				# sem guarda própria a "guarda" puxa a mão de volta para o desenho: no golpe ela
				# solta, senão o soco não estica
				g.guard = minf(float(g.guard), 1.0 - clampf(maxf(float(g.fpunch), float(g.bpunch)), 0.0, 1.0))
		"block", "blockstun":
			# defesa: punhos colados no rosto, queixo baixo, joelhos dobrados, peso atrás
			g.guard = 1.0
			g.chest = -4.0; g.hy = minf(g.hy, -0.06 * hs); g.nod = maxf(g.nod, 8.0)
			g.lean = clampf(g.lean, -6.0, 4.0)
		"dodge":
			# esquiva: abaixa e tira a cabeça da linha, sem jogar o corpo todo para trás
			g.guard = 1.0; g.lean = -9.0; g.hy = -0.12 * hs; g.hip = -6.0; g.chest = 6.0; g.nod = 6.0
		"jump", "prejump":
			g.guard = maxf(g.guard, 0.6)
		"crouch":
			g.guard = 1.0
		"getup":
			var u := clampf(f.state_t / Fighter.GETUP_T, 0, 1)
			if u > 0.75:
				g.guard = 1.0


## Direção do tronco no desenho (do quadril para o pescoço), no máximo 30 graus da vertical.
func _tronco_dir() -> Vector2:
	var d: Vector2 = (rpiv.neck as Vector2) - (rpiv.hip as Vector2)
	if d.length() < 0.01:
		return Vector2.UP
	var a := clampf(atan2(d.x, d.y), -deg_to_rad(30.0), deg_to_rad(30.0))
	return Vector2(sin(a), cos(a))


## Giro (graus, sentido da animação) que deixa o corpo deitado reto no chão: a linha do
## quadril ao pescoço fica na horizontal, com a cabeça para trás.
func _deitado_rot() -> float:
	if not rigged or not pts.has("head") or not pts.has("hips"):
		kd_rot = -88.0
		return kd_rot
	# linha do corpo inteiro: dos pés (já esticados na linha do tronco) até a cabeça
	var pe: Vector2 = ((pts.foot_f as Vector2) + (pts.foot_b as Vector2)) * 0.5 if pts.has("foot_f") else (pts.hips as Vector2)
	var d: Vector2 = (pts.head as Vector2) - pe
	if natural and pts.has("neck"):
		# movimento natural: a coluna (quadril -> pescoço) fica rente ao chão, assim as costas
		# encostam inteiras (quem foi desenhado curvado não fica com a cabeça no ar)
		d = (pts.neck as Vector2) - (pts.hips as Vector2)
	var th := rad_to_deg(atan2(d.x * float(art_face), maxf(d.y, 0.01)))   # >0: tronco inclinado para a frente
	kd_rot = -clampf(90.0 + th, 70.0, 115.0)
	return kd_rot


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
## giro do corpo: o desenho é plano, então de lado ele virava uma tira fina. Agora passa direto de um lado para o
## outro, estreitando só um pouco (5.10.70)
static func _gira(graus: float) -> float:
	var c := cos(deg_to_rad(graus))
	return (1.0 if c >= 0.0 else -1.0) * lerpf(0.72, 1.0, absf(c))


# ---------------------------------------------------------------- emoção (5.10.70)
## Emoção pelo corpo, sem mexer no rosto aprovado: respiração, tremor, ombros, cabeça e braços (retos).
## medo, raiva (juntando força), dor, folego (cansado depois do esforço) e grito (vitória).
var emo := ""
var emo_resta := 0.0
var emo_k := 0.0
var emo_t := 0.0
func sente(nome: String, dur := 0.15) -> void:
	if nome != emo and emo_k < 0.05 or nome != emo and emo_resta > 0.0: emo_t = 0.0
	emo = nome; emo_resta = dur


func _emocao(g: Dictionary, f, st: String, dt: float) -> void:
	emo_resta = maxf(emo_resta - dt, 0.0); emo_t += dt
	emo_k = move_toward(emo_k, 1.0 if emo_resta > 0.0 else 0.0, dt * 5.0)
	var hs := sprite_h / 1.9; var t := emo_t
	if st == "defeat":
		# exausto, mas inteiro: de pé, cabeça baixa, ombros pesados e a respiração aparecendo
		var ar := sin(f.state_t * 5.2)
		g.lean = clampf(float(g.lean), -6.0, 7.0) + 1.6 * ar; g.nod = clampf(float(g.nod), -4.0, 13.0) - 2.0 * ar; g.hip = clampf(float(g.hip), -3.0, 3.0)
		g.chest = 0.0; g.hx = 0.0; g.tuck = 0.0; g.kick = 0.0; g.hy = -0.035 * hs + 0.01 * hs * ar
	elif st == "captured" and f.on_ground():
		# preso no supremo do outro: treme e prende a respiração
		g.hx = float(g.hx) + 0.008 * hs * sin(f.state_t * 47.0); g.nod = float(g.nod) + 1.2 * sin(f.state_t * 39.0)
	if emo_k <= 0.001: return
	var e := {}
	match emo:
		"medo":
			var fol := sin(t * 9.5)
			e = {"lean": -6.0 + 1.0 * fol, "nod": -7.0 + 1.5 * fol + 1.3 * sin(t * 41.0), "hx": -0.03 * hs + 0.009 * hs * sin(t * 53.0), "hy": -0.02 * hs + 0.008 * hs * fol,
				"fhy": 0.05 * hs, "bhy": 0.05 * hs}
		"raiva":
			# enche o peito, abaixa e prende a força: o tremor cresce até soltar
			var u := clampf(t / 0.9, 0.0, 1.0); var tr := sin(t * 60.0) * u
			e = {"lean": lerpf(-7.0, 6.0, smoothstep(0.35, 1.0, u)) + 0.8 * tr, "nod": lerpf(-9.0, 9.0, smoothstep(0.35, 1.0, u)), "hx": 0.008 * hs * tr,
				"hy": -0.055 * hs * u, "chest": -3.0 * u, "fhy": (0.06 + 0.16 * u) * hs + 0.01 * hs * tr, "bhy": (0.06 + 0.16 * u) * hs - 0.01 * hs * tr}
		"dor":
			var d := exp(-t * 2.2); var tr2 := sin(t * 55.0) * d
			e = {"lean": -13.0 * d - 2.0, "nod": -17.0 * d + 3.0 * tr2, "hx": -0.05 * hs * d + 0.012 * hs * tr2, "hy": -0.03 * hs, "fhy": 0.34 * hs * d, "bhy": 0.4 * hs * d}
		"folego":
			var ar2 := sin(t * 6.0)
			e = {"lean": 3.0 + 1.5 * ar2, "nod": 7.0 - 2.5 * ar2, "hy": -0.015 * hs + 0.009 * hs * ar2, "fhy": 0.02 * hs * (1.0 + ar2), "bhy": 0.02 * hs * (1.0 + ar2)}
		"grito":
			# pega ar, e solta: braços para o alto, peito aberto e a cabeça para trás
			var p := clampf(t / 0.28, 0.0, 1.0); var s := smoothstep(0.28, 0.55, t); var tr3 := sin(t * 58.0) * s * exp(-maxf(t - 0.55, 0.0) * 1.3)
			e = {"lean": lerpf(5.0 * p, -7.0, s) + 0.7 * tr3, "nod": lerpf(9.0 * p, -13.0, s) + 1.2 * tr3, "hy": lerpf(-0.05 * p, 0.0, s) * hs, "chest": -3.0 * s,
				"fhy": lerpf(0.04, 1.75, s) * hs, "bhy": lerpf(0.04, 1.75, s) * hs}
			if mset.get("frontal", false) or mset.has("violao"): e.lean *= 0.5
	for c in ["lean", "nod", "hip", "chest", "hx", "hy", "fhx", "fhy", "bhx", "bhy", "tuck", "guard"]:
		g[c] = lerpf(float(g[c]), float(e.get(c, 0.0)), emo_k)


func sprite_update(f, dt: float) -> void:
	_update_boca()
	var t: float = f.anim_t
	var st: String = f.state
	if st == "recuo":
		st = "dodge"   # recuo rápido (trás, trás) usa a pose da esquiva, que já existe
	_update_arte_super(f, st, dt)
	_update_visual(st, dt)
	var tg := {"sx": 1.0, "sy": 1.0, "shear": 0.0, "rot": 0.0, "ox": 0.0, "oy": 0.0, "alpha": 1.0, "tint": 1.0}
	var speed := 14.0
	match st:
		"idle", "intro":
			if not PARADO_FIRME:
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
			if kind.begins_with("pd_") and kind_sk_corre(f):   # avanço dos poderes novos (TodosFX): rastro só enquanto corre
				ghost_t -= dt
				if ghost_t <= 0: ghost_t = 0.05; _spawn_ghost(f.data.get("color", Color.WHITE), 0.2)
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
				"sk_joelhos", "sk_rebobina", "ml_patins":
					if kind_sk_corre(f):
						ghost_t -= dt
						if ghost_t <= 0: ghost_t = 0.05; _spawn_ghost(f.data.get("color", Color.WHITE), 0.2)
				_ when ComandoFX.tem(String(f.cur_name)):
					if absf(f.vel.x) > 3.0:
						ghost_t -= dt
						if ghost_t <= 0: ghost_t = 0.05; _spawn_ghost(f.data.get("color", Color.WHITE), 0.2)
				"sk_cordas", "sk_loop", "sk_fora", "ml_agulha", "ml_scratch", "ml_grave", "ml_faixa": pass
				"kv_tornado":
					tg.sx = _gira(f.spin_angle); speed = 60.0
				"kv_escorrega":
					if f.spin_angle <= 0.0:
						ghost_t -= dt
						if ghost_t <= 0: ghost_t = 0.05; _spawn_ghost(f.data.get("color", Color.WHITE), 0.2)
				"spin":
					tg.sx = _gira(f.spin_angle); tg.oy = 0.12
					speed = 60.0
				"sweep":
					# uma volta completa rente ao chão durante o golpe (o desenho gira como um pião)
					var ph_s: float = clampf(f.state_t / maxf(float(f.cur_atk.get("startup", 0.16)) + float(f.cur_atk.get("active", 0.16)), 0.05), 0, 1)
					tg.sx = _gira(ph_s * 360.0); tg.sy = 0.86; tg.shear = 0.0
					speed = 80.0
					ghost_t -= dt
					if ghost_t <= 0:
						ghost_t = 0.05; _spawn_ghost(f.data.get("color", Color.WHITE), 0.2)
			speed = maxf(speed, 24.0)
		"super":
			tg.tint = 1.2 + 0.3 * sin(t * 40.0)
			tg.shear = 0.18 if (f.super_step % 2 == 0) else 0.05
			tg.ox = 0.1; tg.sx = 1.06
			if f.super_step == Fighter.SUPER_APOIO and String(Apoio.de(f.char_id, "super", f.super_var).get("cena", "")) in ["ultimo_drink", "coqueteleira_humana"] or PoderesFX.cena(String(Apoio.de(f.char_id, "super", f.super_var).get("cena", ""))) != null:
				tg.shear = 0.0; tg.ox = 0.0; tg.sx = 1.0; tg.tint = 1.0; ghost_t = 1.0   # as cenas novas do Kelvin já têm pose própria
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
			# deitado de verdade: gira até a linha quadril -> pescoço ficar rente ao chão (o desenho
			# de quem foi feito inclinado ou agachado não fica "em pé torto" flutuando)
			tg.rot = _deitado_rot() if down else -45.0
			tg.oy = 0.0
			tg.tint = 0.85
			speed = 22.0 if down else 12.0
		"getup":
			# gira do deitado para sentado rápido e termina de pé mais devagar (peso do corpo)
			var g := clampf(f.state_t / Fighter.GETUP_T, 0, 1)
			var e := 1.0 - pow(1.0 - g, 2.2)
			tg.rot = kd_rot * (1.0 - e); tg.sy = 0.82 + 0.18 * g
			speed = 16.0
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
		"charge":
			# treme de energia e brilha no ritmo da carga
			tg.ox = sin(t * 55.0) * 0.012
			tg.tint = 1.15 + 0.3 * (sin(t * 12.0) * 0.5 + 0.5)
			tg.sy = 0.96 + 0.02 * sin(t * 9.0)
			speed = 18.0
		"skill":
			tg.tint = 1.35 + 0.25 * sin(t * 30.0); tg.shear = -0.06
		"victory":
			tg.oy = absf(sin(t * 5.0)) * 0.14; tg.sy = 1.0 + 0.03 * sin(t * 10.0); tg.sx = 1.0 - 0.02 * sin(t * 10.0)
		"defeat":
			tg.sy = 0.96; tg.tint = 0.72   # 5.10.70: derrotado de pé, sem o corpo tombado para o lado
			speed = 4.0
	if rigged:
		# com esqueleto, o corpo dobra de verdade: menos achatamento/inclinação artificial
		var keep := 0.6 if st == "crouch" or (st == "attack" and f.cur_name in ["lk", "cp"]) else 0.35
		tg.sy = lerpf(1.0, tg.sy, keep)
		var girando: bool = st == "special" and String(f.cur_atk.get("kind", "")) in ["spin", "sweep", "kv_tornado"]
		if not girando: tg.sx = lerpf(1.0, tg.sx, keep)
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
	if st in ["idle", "intro"] and not rigged and not PARADO_FIRME:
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
	if st == "special" and String(f.cur_atk.get("kind", "")) in ["spin", "sweep", "kv_tornado"]:
		spv.sx = tg.sx
	_update_hypno(f, t)
	if rigged:
		var rg := _rig_targets(f, st, t)
		if mset.get("bio", false):
			_bio(rg, f, st, t)
		if mset.has("violao"):
			_violao_golpe(rg, f, st, t)
		if GESTOS and natural and not char_id in SEM_GESTOS:
			_gestos(rg, f, st, t)
		if mset.has("giro"):
			# tronco gira menos (o objeto da mão fixa não atravessa para o outro lado do corpo)
			rg.chest = float(rg.chest) * float(mset.giro)
			rg.hip = float(rg.hip) * float(mset.giro)
		if not QUIETO and mset.has("ginga") and st in ["idle", "walk", "intro"]:
			# ginga da capoeira: o corpo vai e volta, quadril gira e os braços trocam de lado
			var hs_g := sprite_h / 1.9
			var gw := sin(t * 3.4) * float(mset.ginga)
			rg.hip = float(rg.hip) + gw * 16.0
			rg.hx = float(rg.hx) + gw * 0.07 * hs_g
			rg.lean = float(rg.lean) + 4.0 + absf(gw) * 6.0
			rg.hy = float(rg.hy) - (0.05 + 0.03 * absf(gw)) * hs_g
			rg.fhx = float(rg.fhx) - gw * 0.06 * hs_g
			if st != "walk":
				# parado: a ginga fica bem mais calma (o corpo não "dança" de um lado para o outro)
				for kg in ["hip", "hx", "fhx"]:
					rg[kg] = lerpf(float(rg[kg]), 0.0, 0.6)
		if mset.has("flutua") and st not in ["knockdown", "getup", "dead", "ko", "captured", "fatal"]:
			# flutua em cima da prancha (Fábio): sobe um pouco e balança no vento, sem dar passos
			var hs_ := sprite_h / 1.9
			var onda := 0.0 if (PARADO_FIRME and st in ["idle", "intro"]) else sin(t * 2.3) * 0.025 * hs_
			rg.hy = float(rg.hy) * 0.35 + float(mset.flutua) * hs_ + onda
		_emocao(rg, f, st, dt)
		var ez: float = float(pers.ease) * (3.0 if emo_k > 0.3 or st in ["attack", "special", "super", "hitstun", "superhit"] or not dj.is_empty() else 1.35)   # golpe seco e rápido
		var rk := clampf(1.0 - exp(-ez * dt), 0, 1)
		var golpe: bool = st in ["attack", "special", "super", "hitstun", "superhit"] or not dj.is_empty()
		# molas só onde não muda a luta: agachar, defender, pular e esquivar continuam com a resposta
		# rápida de antes (senão o corpo demora a abaixar e leva o golpe que ia desviar)
		if natural and not golpe and st in MOLAS_ESTADOS:
			_molas(rg, dt)
		else:
			# golpes e reações continuam exatamente como antes (o acerto depende da posição da mão/pé)
			for key in rg.keys():
				var antes: float = rp[key]
				rp[key] = lerpf(rp[key], rg[key], rk)
				if natural and dt > 0.0:
					rv[key] = (float(rp[key]) - antes) / dt   # a mola continua do mesmo embalo depois do golpe
		land_t = maxf(land_t - dt, 0.0)
		if mao_mat != null and (float(rp.canta) > 0.12) != mao_canta:
			mao_canta = not mao_canta
			mao_mat.set_shader_parameter("tex", mao_com if mao_canta else mao_sem)
		mixa_t = maxf(mixa_t - dt, 0.0); mixa_f += dt
		_update_secondary(f, st, t, dt)
		pe_reto = st in ["idle", "intro", "walk"] or (LEVANTA_RETO and st == "getup")
		_update_feet(f, st, dt)
		if natural and PERNA_MOLA > 0.0:
			# altura do quadril pelas pernas, com mola (sem tranco a cada passo)
			var alvo_hy := _hy_pernas(f)
			var hh := minf(dt, 0.05); var wm := PERNA_MOLA
			hy_pe_v += (wm * wm * (alvo_hy - hy_pe) - 2.0 * wm * hy_pe_v) * hh
			hy_pe += hy_pe_v * hh
		var po := _peso(f, st, dt) if (REALISTA and not char_id in SEM_REALISTA) else {}
		for kp in po: rp[kp] = float(rp[kp]) + float(po[kp])
		_apply_rig(f)
		for kp in po: rp[kp] = float(rp[kp]) - float(po[kp])
	var fac: float = float(f.facing)
	# quique: bate no chão, sobe um pouco, bate de novo menor e assenta
	var bounce := 0.0; var brot := 0.0
	if kd_bounce_t >= 0.0:
		kd_bounce_t += dt
		var bt := kd_bounce_t; var hs2 := sprite_h / 1.9
		# quique curto e pesado (antes subia 24 cm e parecia flutuar)
		if bt < 0.16:
			bounce = 0.09 * hs2 * sin(PI * bt / 0.16); brot = 6.0 * sin(PI * bt / 0.16)
		elif bt < 0.26:
			bounce = 0.025 * hs2 * sin(PI * (bt - 0.16) / 0.1); brot = 2.0 * sin(PI * (bt - 0.16) / 0.1)
		elif bt < 0.28 + dt:
			_dust_puff(10, 0.9)
	var psc := lerpf(1.0, power_scale, power_k)
	body.scale = Vector3(spv.sx * psc, spv.sy * psc, 1.0)
	var rot_deg: float = -(float(spv.rot) + brot) * fac
	body.rotation_degrees = Vector3(0, 0, rot_deg)
	body.position = Vector3(spv.ox * fac, spv.oy + bounce + _ground_lift(st, deg_to_rad(rot_deg)), 0)
	_sp("shear", spv.shear * fac)
	flip_now = f.facing != art_face
	_sp("flip", 1.0 if flip_now else 0.0)
	# conferência final: mede o contorno de verdade (já girado e escalado) e sobe o que
	# ainda estiver abaixo do chão. Deitado nada do corpo entra no chão.
	if st in ["knockdown", "getup", "defeat"] and f.on_ground() and not hull.is_empty() and absf(rot_deg) > 15.0:
		# (pontas finas podem afundar até 4 cm: senão uma ponta de pano deixa o corpo flutuando)
		var below: float = f.global_position.y - _folga_chao() * sprite_h / 1.9 - outline_low()
		if below > 0.0:
			var ps: float = maxf(body.get_parent().global_transform.basis.y.length(), 0.01)
			body.position.y += below / ps
	if tem_cauda and rigged and st in CAUDA_EST:
		# o rabo confere de novo com o corpo já no lugar deste quadro (na hora em que bate no chão o
		# giro pula 20 graus de um quadro para o outro e a ponta do rabo ficava de fora, solta)
		var antes_c := cauda_off
		_cauda_no_chao(f, st, dt, true)
		if cauda_off != antes_c and last_bones.size() > 13:
			last_bones[13] = (last_bones[0] as Transform2D) * _rot_about(rpiv.sec, -(sec_a + cauda_off) * float(art_face))
			if rpiv.has("cauda"):
				pts["cauda"] = (last_bones[13] as Transform2D) * (rpiv.cauda as Vector2)
			_sp("bone_q", _dual_quats(last_bones))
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
	if sombra:
		tcol = tcol * Vector3(0.2, 0.14, 0.3)
		_sp("alpha_mul", al * 0.94)
	_sp("tint", tcol)
	_update_power(f, dt)
	_update_cape(f, dt)
	if shadow:
		var hgt: float = f.pos.y
		shadow.scale = Vector3.ONE * clampf(1.0 - hgt * 0.35, 0.4, 1.0) * (1.6 if st == "knockdown" and f.on_ground() else 1.0)
		shadow.global_position = Vector3(global_position.x, 0.015, global_position.z)
	if chao_prop:
		# fica parada onde o round começou: só se ajeita na entrada, depois ele anda e ela não vai junto
		if is_nan(chao_x) or st == "intro":
			var fc := float(f.facing)
			chao_prop.flip_h = (fc * float(art_face)) < 0.0
			chao_x = global_position.x + chao_dx * fc * float(art_face)
		chao_prop.global_transform = Transform3D(Basis.IDENTITY, Vector3(chao_x, 0.0, global_position.z - 0.06))   # não inclina com ele
	rotation_degrees.y = 0.0


var chao_prop: Sprite3D = null   # objeto no chão (ficha "no_chao")
var chao_dx := 0.0
var chao_x := NAN                # lugar dela no cenário (NAN = ainda não colocada neste round)

## Capa nas costas (ficha com "capa"): presa nos ombros, segue o tronco e balança com o movimento
var cape: Sprite3D = null
var cape_sway := 0.0


func _update_cape(f, dt: float) -> void:
	if cape == null:
		return
	var sf := sprite_point("sh_f"); var sb := sprite_point("sh_b")
	var nk := sprite_point("neck"); var hp := sprite_point("hips")
	if sf == Vector3.INF or hp == Vector3.INF:
		return
	var top := (sf + sb) * 0.5 + (hp - (sf + sb) * 0.5) * 0.06
	var down := hp - nk
	var ang := atan2(down.x, -down.y)
	# balanço: o vento da corrida/pulo joga a capa para trás
	var alvo := clampf(-f.vel.x * 0.06, -0.5, 0.5) + clampf(f.vel.y * 0.03, -0.3, 0.3) * signf(-f.vel.x + 0.001)
	cape_sway = lerpf(cape_sway, alvo, 1.0 - exp(-5.0 * dt))
	cape.global_position = top + Vector3(0, 0, -0.07)
	cape.rotation = Vector3(0, 0, ang + cape_sway + sin(f.anim_t * 2.6) * 0.04)
	var larg := maxf(sf.distance_to(sb) * 1.45, 0.3)
	cape.scale = Vector3(clampf(larg / cape_w, 0.7, 1.7), 1.0, 1.0)


var cape_w := 1.0


func _build_cape(nome: String) -> void:
	cape = Powers.sprite(nome, sprite_h * 0.62)
	cape.centered = true
	cape.offset = Vector2(0, -cape.texture.get_height() * 0.5)   # preso pelo alto (ombros)
	cape.render_priority = -1
	cape_w = cape.texture.get_width() * cape.pixel_size
	add_child(cape)


func has_bones() -> bool:
	return rigged and not pts.is_empty()


## posição no mundo de um ponto do corpo desenhado (hand_f, foot_b, tip_f...)
func sprite_point(nm: String) -> Vector3:
	if not pts.has(nm) or quad == null:
		return Vector3.INF
	var p: Vector2 = pts[nm]
	return quad.global_transform * Vector3(-p.x if flip_now else p.x, p.y, 0.0)


## Quanto a ponta mais baixa do desenho pode entrar no chão deitado (pano, cabelo, rabo).
## Movimento natural: só 1,5 cm (com 4 cm o violão do Sanka afundava no chão).
func _folga_chao() -> float:
	return 0.015 if natural else 0.04


## Ossos dos braços na lista de ossos do esqueleto (braço e antebraço, frente e trás).
const OSSOS_BRACO := [3, 4, 5, 6]
func _sem_bracos() -> bool:
	return natural and float(rp.get("flat", 0.0)) > 0.5


## Deitado (movimento natural): quem encosta no chão são as costas, o quadril e a cabeça. Braços,
## pernas e a frente do corpo podem entrar até 15 cm a mais no chão (o desenho de frente tem a perna
## de trás e o braço de trás "abaixo" das costas) e o rabo/capa não conta: nada disso segura o
## corpo no ar.
func _folga_extra(hp: Array) -> float:
	if not _sem_bracos():
		return 0.0
	var b: int = hp[1]
	if b == 13:
		return 1.0    # rabo/capa: deita junto e não levanta o corpo (pode passar por baixo do chão)
	if mset.has("flutua") and b in [11, 12]:
		return 1.0    # 5.10.30: prancha presa nos pés (Fábio no kite): caído, ela não deixa o corpo em pé no ar
	if mset.has("flutua") and b in [8, 10]:
		return 0.5
	if _longe_atras(hp):
		return 0.35   # capa/objeto bem atrás das costas: deita por baixo do corpo (como a capa no chão)
	if b == 1 and mset.get("deitado_sobre_objeto", false) and _atras_do_tronco(hp):
		return 0.1    # 5.10.36: o rolo de massa do Barolo (do tronco) afunda um pouco: o corpo deita no chão e o rolo aparece
	if b in OSSOS_BRACO or b > 2 or _na_frente(hp):
		return 0.15   # braços, pernas e a frente do corpo: encostam, mas não seguram o corpo no ar
	return 0.0


## Ponto do quadril bem atrás das costas (a capa do Evilásio): deitado fica por baixo do corpo.
## Só o quadril: o rolo de massa do Barolo (no tronco) continua no chão, visível.
func _longe_atras(hp: Array) -> bool:
	var b: int = hp[1]
	if b != 0:
		return false
	var p: Vector2 = hp[0]
	var hp0: Vector2 = rpiv.hip; var nk0: Vector2 = rpiv.neck
	var u := clampf((p.y - hp0.y) / maxf(nk0.y - hp0.y, 0.01), 0.0, 1.0)
	return (lerpf(hp0.x, nk0.x, u) - p.x) * float(art_face) > 0.25 * sprite_h


## Ponto do tronco bem atrás das costas (o rolo de massa do Barolo, POSTURA "deitado_sobre_objeto").
func _atras_do_tronco(hp: Array) -> bool:
	var p: Vector2 = hp[0]
	var hp0: Vector2 = rpiv.hip; var nk0: Vector2 = rpiv.neck
	var u := clampf((p.y - hp0.y) / maxf(nk0.y - hp0.y, 0.01), 0.0, 1.0)
	return (lerpf(hp0.x, nk0.x, u) - p.x) * float(art_face) > 0.12 * sprite_h


## Ponto do contorno do tronco/quadril que fica na FRENTE do corpo (barriga, violão, objeto no
## peito). Deitado de costas isso fica para cima: não encosta no chão.
func _na_frente(hp: Array) -> bool:
	var b: int = hp[1]
	if not (b in [0, 1]):
		return false
	var p: Vector2 = hp[0]
	var hp0: Vector2 = rpiv.hip; var nk0: Vector2 = rpiv.neck
	var u := clampf((p.y - hp0.y) / maxf(nk0.y - hp0.y, 0.01), 0.0, 1.0)
	var meio := lerpf(hp0.x, nk0.x, u)   # linha da coluna na altura do ponto
	return (p.x - meio) * float(art_face) > 0.03 * sprite_h


## Altura (no mundo) do ponto mais baixo do contorno do desenho, já com a pose (testes).
## ossos: se não vazio, só esses ossos contam. Deitado (movimento natural) braços e a frente do
## corpo contam com folga maior (_folga_extra): não seguram o corpo no ar.
func outline_low(ossos := []) -> float:
	var lo := INF
	if quad == null:
		return lo
	for hp in hull:
		var b: int = hp[1]
		if b < 0 or b >= last_bones.size():
			continue
		if not ossos.is_empty() and not (b in ossos):
			continue
		var ex := 0.0 if not ossos.is_empty() else _folga_extra(hp) * sprite_h / 1.9
		var p2: Vector2 = (last_bones[b] as Transform2D) * (hp[0] as Vector2)
		lo = minf(lo, (quad.global_transform * Vector3(-p2.x if flip_now else p2.x, p2.y, 0.0)).y + ex)
	return lo


func body_scale() -> float:
	var r: Node3D = joints.get("rig")
	return r.scale.x if r else 1.0


func bone_world(nm: String) -> Vector3:
	# nomes antigos de ossos (_l/_r) viram os pontos do desenho (_f/_b)
	if not rigged or nm.begins_with("f10_") or nm.begins_with("toe_"):
		return Vector3.INF
	return sprite_point(nm.replace("_l", "_f").replace("_r", "_b"))


static func sph(r: float) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0
	s.radial_segments = 16; s.rings = 8
	return s


static func box(sx: float, sy: float, sz: float) -> BoxMesh:
	var b := BoxMesh.new(); b.size = Vector3(sx, sy, sz)
	return b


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


## Silhueta de luz de uma cor só (dançarinos da Dança em Grupo).
func set_silhueta(cor: Color) -> void:
	_sp("ghost", 0.72)
	_sp("ghost_color", Vector3(cor.r, cor.g, cor.b))
	_sp("alpha_mul", 0.8)


func set_flash(v: float, col := Color.WHITE) -> void:
	if absf(v - flash_amount) < 0.01:
		return
	flash_amount = v
	if smat:
		_sp("flash", v)
		_sp("flash_color", Vector3(col.r, col.g, col.b))


## Coqueteleira Gigante (super do Kelvin): bebe, quebra a garrafa, estufa o peito, espreme, bate e serve.
## Os tempos são os DR_* de fight.gd.
## as duas mãos num objeto: x, y (a partir do pescoço, em metros de um lutador de 1,9 m) e meia distância entre as mãos
func _duas_maos(g: Dictionary, w: float, x: float, y: float, dx: float, dy: float, hs: float) -> void:
	g.abr = w; g.abx = x * hs; g.aby = y * hs; g.abw = dx * hs; g.abh = dy * hs


## Solo de Joelhos: rastro só enquanto desliza
func kind_sk_corre(f) -> bool:
	return (f.cur_name in ["sk_joelhos", "ml_patins"] or (f.cur_name.begins_with("pd_") and f.cur_name.ends_with("_frente"))) and absf(f.vel.x) > 3.0


## Poderes de comando do Kelvin
func _pose_kv(g: Dictionary, f, kind: String, hs: float) -> void:
	var t: float = f.state_t; var a: Dictionary = f.cur_atk
	var su: float = a.startup; var fim: float = su + float(a.active)
	g.guard = 0.0
	match kind:
		"kv_tornado":
			var k := clampf(t / su, 0.0, 1.0) * (1.0 - clampf((t - fim) / 0.2, 0.0, 1.0))
			g.fpunch = k; g.fpang = 6.0; g.bpunch = 0.0; g.bhx = -0.42 * hs * k; g.bhy = 0.5 * hs * k
			g.hy = -0.05 * hs * k; g.lean = -8.0 if t < su else 5.0 * k
		"kv_fogo":
			if t < su * 0.42: _duas_maos(g, 1.0, 0.0, -0.28 + 0.05 * sin(t * 60.0), 0.12, 0.05, hs); g.hy = -0.03 * hs
			elif t < su: _duas_maos(g, 1.0, 0.14, -0.36, 0.1, 0.0, hs); g.lean = -7.0; g.nod = -4.0
			else:
				var e := 1.0 - clampf((t - fim - 0.1) / 0.25, 0.0, 1.0)
				g.fpunch = e; g.fpang = -4.0; g.lean = 16.0 * e; g.hip = 10.0 * e; g.hy = -0.07 * hs * e; g.hx = 0.08 * hs * e
		"kv_escorrega":
			var s: float = f.spin_angle
			if s <= 0.0:
				var k := clampf(t / su, 0.0, 1.0) * (1.0 - clampf((t - fim) / 0.25, 0.0, 1.0))
				g.kick = k; g.kang = 82.0; g.hy = -0.42 * hs * k; g.lean = -34.0 * k; g.nod = 12.0 * k; g.bhy = -0.1 * hs * k; g.fhy = 0.12 * hs * k
			else:
				var k := smoothstep(0.06, 0.2, s) * (1.0 - smoothstep(0.42, 0.62, s))
				g.knee = k; g.lean = -8.0 * k; g.hx = 0.06 * hs * k; g.hy = lerpf(-0.3, 0.05, smoothstep(0.0, 0.2, s)) * hs * (1.0 - smoothstep(0.45, 0.7, s))
				g.fhy = 0.2 * hs * k; g.bhy = 0.15 * hs * k
		"kv_gelo":
			var n := fmod(maxf(t - su, 0.0), 0.13) / 0.13
			var on := t >= su and t < fim
			if t < su: _duas_maos(g, clampf(t / 0.12, 0.0, 1.0), 0.02, -0.16, 0.14, 0.0, hs); g.lean = -6.0
			elif on:
				g.fpunch = 0.65 + 0.35 * (1.0 - n); g.fpang = lerpf(18.0, 70.0, n); g.lean = lerpf(12.0, 2.0, n); g.hip = 8.0
		"kv_malabar":
			if t < su:
				# joga para cima: as mãos sobem e descem alternadas, olhando para as garrafas
				var o := sin(t * 15.0)
				_duas_maos(g, clampf(t / 0.1, 0.0, 1.0), 0.0, -0.12, 0.3, 0.13 * o, hs); g.nod = -14.0; g.lean = -4.0
			else:
				var v := (t - su) if t < su + 0.24 else (t - su - 0.3)
				var e := exp(-maxf(v, 0.0) * 7.0) if v >= 0.0 else 0.3
				g.fpunch = 0.4 + 0.6 * e; g.fpang = lerpf(60.0, 2.0, e); g.lean = 14.0 * e; g.hip = 12.0 * e; g.hx = 0.05 * hs * e


## O ÚLTIMO DRINK DA CASA (tempos em BarmanFX)
func _pose_ultimo(g: Dictionary, t: float, hs: float) -> void:
	g.guard = 0.0
	if t < BarmanFX.UD_LANCA:
		var k := clampf((t - BarmanFX.UD_BATE) / 1.2, 0.0, 1.0)
		var an := t * 24.0
		_duas_maos(g, clampf(t / 0.25, 0.0, 1.0), 0.1 * k * cos(an), -0.2 + 0.11 * k * sin(an), 0.1, 0.1, hs)
		g.hip = 9.0 * k * sin(t * 8.0); g.chest = -8.0 * k * sin(t * 8.0); g.lean = 4.0 * k * cos(an * 0.5); g.nod = 4.0 * k * sin(an * 0.5); g.hy = -0.03 * hs * k * absf(sin(t * 12.0))
	elif t < BarmanFX.UD_FINAL:
		var n := fmod(t - BarmanFX.UD_LANCA, BarmanFX.UD_PASSO) / BarmanFX.UD_PASSO
		g.fpunch = lerpf(1.0, 0.45, n); g.fpang = lerpf(2.0, 62.0, n); g.lean = lerpf(13.0, 0.0, n); g.hip = lerpf(12.0, 0.0, n); g.hx = lerpf(0.06, 0.0, n) * hs
	elif t < BarmanFX.UD_COLA:
		var e := clampf((t - BarmanFX.UD_FINAL) / 0.15, 0.0, 1.0)
		g.fpunch = 1.0; g.fpang = lerpf(100.0, 25.0, e); g.lean = lerpf(-10.0, 18.0, e); g.hip = 14.0 * e
	else:   # braços abertos, esperando a explosão
		g.fpunch = 0.8; g.fpang = 48.0; g.bhy = 0.45 * hs; g.bhx = -0.25 * hs; g.lean = -7.0; g.nod = -8.0


## SUPER COQUETELEIRA HUMANA (tempos em BarmanFX)
func _pose_humana(g: Dictionary, t: float, hs: float) -> void:
	g.guard = 0.0
	if t < BarmanFX.CH_ANDA:
		var e := clampf(t / 0.2, 0.0, 1.0)
		g.fpunch = 0.8 * e; g.fpang = lerpf(75.0, 20.0, clampf(t / BarmanFX.CH_CAIU, 0.0, 1.0)); g.lean = -5.0 * e; g.nod = -8.0 * e   # chama a coqueteleira
	elif t < BarmanFX.CH_APERTA:
		g.lean = 6.0; g.hy = -0.02 * hs * absf(sin(t * 9.0)); g.fhx = 0.12 * hs * sin(t * 9.0); g.bhx = -0.12 * hs * sin(t * 9.0)   # caminha
	elif t < BarmanFX.CH_PEITO:
		var u := fmod((t - BarmanFX.CH_APERTA) / ((BarmanFX.CH_PEITO - BarmanFX.CH_APERTA) / 3.0), 1.0)
		var f3 := sin(clampf((u - 0.15) / 0.75, 0.0, 1.0) * PI)
		_duas_maos(g, 1.0, 0.42 + 0.06 * f3, -0.12, 0.08, 0.34 - 0.12 * f3, hs)   # uma mão em cima e a outra embaixo
		g.lean = 6.0 + 9.0 * f3; g.hy = (-0.05 - 0.06 * f3) * hs; g.nod = 7.0 * f3
	elif t < BarmanFX.CH_SOLTA:
		var leva := clampf((t - BarmanFX.CH_PEITO) / (BarmanFX.CH_SHAKE - BarmanFX.CH_PEITO), 0.0, 1.0)
		var k := clampf((t - BarmanFX.CH_SHAKE) / 1.0, 0.0, 1.0) * (1.0 - clampf((t - BarmanFX.CH_PARA + 0.12) / 0.12, 0.0, 1.0))
		var an := t * 21.0
		# círculos na altura do peito: braços, ombros e tronco juntos
		_duas_maos(g, 1.0, lerpf(0.42, 0.12, leva) + 0.1 * k * cos(an), lerpf(-0.12, -0.31, leva) + 0.09 * k * sin(an), lerpf(0.08, 0.27, leva), lerpf(0.22, 0.05, leva), hs)
		g.hip = 7.0 * k * sin(an); g.chest = -9.0 * k * sin(an); g.lean = 2.0 + 5.0 * k * cos(an); g.nod = 4.0 * k * cos(an + 0.6); g.hy = -0.035 * hs * k * absf(sin(an * 0.5))
	else:   # soltou: abre os braços e se afasta
		var e := clampf((t - BarmanFX.CH_SOLTA) / 0.2, 0.0, 1.0)
		g.fpunch = 0.85 * e; g.fpang = 40.0; g.bhy = 0.4 * hs * e; g.bhx = -0.25 * hs * e; g.lean = -8.0 * e; g.nod = -6.0 * e


func _pose_barman(g: Dictionary, t: float, hs: float) -> void:
	g.guard = 0.0
	if t < 1.35:                       # vira a garrafa
		var c := clampf(t / 0.25, 0.0, 1.0)
		g.fpunch = 0.75 * c; g.fpang = 35.0; g.lean = -8.0 * c; g.nod = -14.0 * c + 2.0 * sin(t * 18.0); g.chest = -4.0 * c
	elif t < 2.0:                      # ergue e quebra na cabeça
		var b := clampf((t - 1.62) / 0.18, 0.0, 1.0)
		g.fpunch = lerpf(0.6, 1.0, b); g.fpang = lerpf(85.0, 8.0, b); g.lean = lerpf(-9.0, 15.0, b); g.hip = 10.0 * b; g.hx = 0.08 * hs * b
	elif t < 3.4:                      # fortão: peito aberto, braços armados
		var e := clampf((t - 2.0) / 0.3, 0.0, 1.0)
		g.lean = -8.0 * e; g.nod = -10.0 * e; g.chest = -7.0 * e; g.fhy = 0.24 * hs * e; g.bhy = 0.12 * hs * e
		g.fhx = 0.1 * hs * e; g.hy = 0.012 * hs * sin(t * 24.0) * (1.0 - clampf((t - 2.5) / 0.5, 0.0, 1.0))
	elif t < 4.5:                      # espreme com os braços esticados, um tranco em cada aperto
		var u := fmod((t - 3.4) / (1.1 / 3.0), 1.0)
		var f3 := sin(clampf((u - 0.2) / 0.7, 0.0, 1.0) * PI)
		g.fpunch = 0.85 + 0.15 * f3; g.fpang = 14.0; g.bpunch = 0.85 + 0.15 * f3; g.lean = 6.0 + 8.0 * f3; g.hy = (-0.05 - 0.05 * f3) * hs; g.nod = 6.0 * f3
	elif t < 5.8:                      # gira a coqueteleira em volta do corpo, batendo o drinque
		var fi := TAU * 3.0 * clampf((t - 4.5) / 1.3, 0.0, 1.0)
		g.fpunch = 0.6 + 0.3 * sin(t * 34.0); g.fpang = 48.0; g.fhy = 0.1 * hs; g.bhy = 0.3 * hs; g.bhx = 0.12 * hs * sin(t * 34.0)
		g.hip = 14.0 * sin(fi); g.chest = -12.0 * sin(fi); g.lean = 5.0 * cos(fi); g.hy = -0.03 * hs * absf(sin(t * 17.0))
	elif t < 6.7:                      # derrama por cima da taça
		g.fpunch = 0.9; g.fpang = 40.0; g.lean = 7.0; g.nod = 5.0
	else:                              # apresenta o drinque, orgulhoso
		g.fpunch = 0.55; g.fpang = 6.0; g.lean = -4.0; g.nod = -6.0 + 3.0 * sin(t * 5.0); g.hip = 4.0 * sin(t * 2.5)


## Capoeira (super do Evilásio): ginga na entrada e, a cada pancada, um golpe da roda:
## meia-lua de frente, armada (com giro), martelo, queixada e, no fim, a meia-lua de compasso
## com a mão no chão.
func _capoeira(g: Dictionary, f, t: float, hs: float) -> void:
	var n: int = f.super_step
	if n == 0:
		# ginga: vai e volta, braço da frente protegendo o rosto
		var w := sin(t * 5.5)
		g.hip = w * 16.0; g.lean = 8.0 + w * 6.0; g.hy = -0.1 * hs
		g.fhx = w * 0.1 * hs; g.bhx = -w * 0.08 * hs; g.fhy = 0.12 * hs; g.bhy = -0.04 * hs
		g.guard = 0.4
		return
	match 3 if n >= 7 else (n - 1) % 6:
		0, 4:   # meia-lua de frente / queixada: perna sobe em arco por fora
			g.kick = 1.0; g.kang = 118.0; g.lean = -16.0; g.hip = -22.0; g.hy = -0.03 * hs
			g.fhy = 0.1 * hs; g.bhy = -0.06 * hs
		1, 5:   # armada: corpo gira e a perna passa alta
			g.kick = 1.0; g.kang = 100.0; g.lean = -8.0; g.hip = 26.0; g.hy = -0.02 * hs
			g.fhx = -0.1 * hs; g.bhx = 0.1 * hs
		2:      # martelo: chute reto de peito do pé
			g.kick = 1.0; g.kang = 86.0; g.lean = -12.0; g.hip = 10.0; g.guard = 0.5
		3:      # meia-lua de compasso: tronco desce, mão no chão, perna de trás varre alto
			g.kick = 1.0; g.kang = 128.0; g.lean = 42.0; g.hy = -0.22 * hs
			g.fhy = -0.3 * hs; g.fhx = 0.12 * hs; g.bhy = 0.05 * hs; g.nod = 14.0


## Animação trocada pelo kit: {"pose": "k2"} no golpe normal faz o botão usar a animação de outro golpe.
func _pose_override(f, n: String) -> String:
	if f.kit.is_empty():
		return ""
	var i := ["p1", "hp", "k1", "k2"].find("p1" if n == "p2" else n)
	if i < 0 or i >= f.kit.n.size():
		return ""
	return String(f.kit.n[i][1].get("pose", ""))


## Estilo da sequência do supremo: o kit pode escolher ("estilo"); senão vem do jeito de lutar.
const ULT_POR_ESTILO := {"rapido": "boxe", "pesado": "pancada", "acrobatico": "chutes", "imprevisivel": "giro", "tecnico": "tecnico"}

func _ult_estilo(f) -> String:
	if f.kit.is_empty() or mset.get("soco_reto", false):
		return "tecnico"   # braços aprovados (ex.: Gaston) ficam com a sequência de sempre
	var e := String(f.kit.get("ult", {}).get("estilo", ""))
	if e != "":
		return e
	return String(ULT_POR_ESTILO.get(Elenco.estilo(f.char_id), "tecnico"))


## Sequências do supremo por estilo de luta (cada pancada da cena cinematográfica é um golpe):
##   boxe: jabs alternados bem rápidos e um uppercut no fim
##   pancada: martela com as duas mãos de cima para baixo e fecha com um pulo e pancada no chão
##   chutes: chutes em alturas diferentes e uma voadora no fim
##   giro: gira o corpo entre os golpes (soco, chute, soco...) e fecha com um giro alto
func _super_estilo(g: Dictionary, f, es: String, t: float, hs: float) -> void:
	var n: int = f.super_step
	var fin: bool = n >= 7
	if n == 0:
		# investida: corpo baixo, vai para cima
		g.lean = 18.0; g.hy = -0.08 * hs; g.guard = 0.8; g.hx = 0.05 * hs
		return
	var even := n % 2 == 0
	match es:
		"boxe":
			if fin:
				g.fpunch = 1.0; g.fpang = 75.0; g.hy = 0.04 * hs; g.lean = -6.0; g.hip = 14.0
			else:
				g.fpunch = 1.0 if even else 0.0; g.bpunch = 0.0 if even else 1.0
				g.fpang = 4.0; g.hip = 14.0 if even else -14.0; g.chest = -10.0 if even else 10.0
				g.lean = 8.0; g.hx = 0.05 * hs; g.hy = -0.06 * hs; g.guard = 0.6
		"pancada":
			if fin:
				g.fpunch = 1.0; g.bpunch = 1.0; g.fpang = -45.0; g.lean = 30.0; g.hy = -0.18 * hs; g.nod = 12.0
			else:
				var cima := sin(t * 18.0) > 0.0
				g.fpunch = 0.7; g.bpunch = 0.7
				g.fpang = 70.0 if cima else -30.0
				g.lean = -6.0 if cima else 22.0; g.hy = (-0.02 if cima else -0.12) * hs; g.hip = 6.0
		"chutes":
			if fin:
				g.kick = 1.0; g.kang = 95.0; g.tuck = 0.6; g.lean = -22.0; g.hy = 0.22 * hs; g.guard = 0.5
			else:
				g.kick = 1.0; g.kang = [70.0, 118.0, 92.0, 130.0, 80.0, 110.0][n % 6]
				g.lean = -10.0 - g.kang * 0.08; g.hip = -10.0 if even else 12.0
				g.bhx = 0.08 * hs; g.bhy = 0.08 * hs; g.guard = 0.5
		"giro":
			if fin:
				g.kick = 1.0; g.kang = 125.0; g.lean = -18.0; g.hy = 0.06 * hs; g.hip = -24.0
			elif even:
				g.kick = 1.0; g.kang = 100.0; g.lean = -12.0; g.hip = 24.0
			else:
				g.fpunch = 1.0; g.bpunch = 0.5; g.lean = 12.0; g.hip = -16.0; g.hx = 0.06 * hs
