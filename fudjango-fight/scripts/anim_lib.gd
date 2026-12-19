class_name AnimLib
## Biblioteca de animações por quadros-chave (clipes separados).
## Golpes usam tempo em FASES: 0..1 preparação, 1..2 golpe ativo (dano), 2..3 recuperação.
## Assim a animação fica sincronizada com a janela de dano do combate.
## Chaves: juntas com _n (lado perto da câmera) e _f (lado longe), graus (x, y, z).
## Extras: y, z, lay, tail, fist (0..1), jaw (graus), brow (-1 triste..+1 bravo), ears (graus).

const EASE_IO := 0
const EASE_OUT := 1     # começa rápido (golpes)
const EASE_BACK := 2    # passa do ponto e volta (impacto)
const EASE_IN := 3


static func guard(breath: float) -> Dictionary:
	return {
		"spine": Vector3(8 + breath * 1.5, 0, 0), "chest": Vector3(5 + breath, 0, 0),
		"neck": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0),
		"cl_n": Vector3(0, 0, -4), "cl_f": Vector3(0, 0, -4),
		"sh_n": Vector3(-38, 0, 16), "el_n": Vector3(-108, 0, 0),
		"sh_f": Vector3(-52, 0, 12), "el_f": Vector3(-118, 0, 0),
		"hand_n": Vector3(-10, 0, 0), "hand_f": Vector3(-10, 0, 0),
		"hip_n": Vector3(-26, 0, 7), "kn_n": Vector3(34, 0, 0), "foot_n": Vector3(-6, 0, 0),
		"hip_f": Vector3(16, 0, 7), "kn_f": Vector3(30, 0, 0), "foot_f": Vector3(-14, 0, 0),
		"y": -0.08 + breath * 0.012, "tail": 25.0, "fist": 1.0, "brow": 0.4, "jaw": 0.0, "ears": 0.0,
	}


const CLIPS := {
	# ------------------------------------------------ garras felinas (Fudjango)
	"claw_p1": [  # arranhão rápido: pata sobe aberta e corta na diagonal para baixo
		[0.0, {"fist": 0.0}, 0], [0.7, {"sh_n": Vector3(-150, 0, 20), "el_n": Vector3(-70, 0, 0), "hand_n": Vector3(30, 0, 0), "spine": Vector3(0, 12, 0), "fist": 0.0, "ears": -15.0}, 0],
		[1.0, {"sh_n": Vector3(-62, 0, 4), "el_n": Vector3(-14, 0, 0), "hand_n": Vector3(-30, 0, 0), "spine": Vector3(22, -8, 0), "chest": Vector3(10, -6, 0), "fist": 0.0, "brow": 1.0, "jaw": 16.0, "ears": -30.0}, 1],
		[1.8, {"sh_n": Vector3(-45, 0, 8), "el_n": Vector3(-30, 0, 0), "spine": Vector3(16, -10, 0), "fist": 0.0}, 0],
		[3.0, {}, 0]],
	"claw_p2": [  # arranhão de volta: a outra pata sobe cortando de baixo para cima
		[0.0, {"fist": 0.0}, 0], [0.7, {"sh_f": Vector3(-8, 0, 30), "el_f": Vector3(-95, 0, 0), "spine": Vector3(14, 16, 0), "y": -0.12, "fist": 0.0}, 0],
		[1.0, {"sh_f": Vector3(-138, 0, -8), "el_f": Vector3(-20, 0, 0), "hand_f": Vector3(40, 0, 0), "spine": Vector3(-6, -24, 0), "chest": Vector3(-4, -12, 0), "foot_f": Vector3(-30, 0, 0), "y": -0.02, "fist": 0.0, "brow": 1.0, "jaw": 20.0, "ears": -30.0, "tail": 60.0}, 1],
		[1.8, {"sh_f": Vector3(-120, 0, -6), "el_f": Vector3(-35, 0, 0), "spine": Vector3(0, -18, 0), "fist": 0.0}, 0],
		[3.0, {}, 0]],
	"claw_hp": [  # arranhão duplo: as duas patas sobem e descem juntas (finalizador)
		[0.0, {"fist": 0.0}, 0], [0.8, {"sh_n": Vector3(-165, 0, 18), "el_n": Vector3(-60, 0, 0), "sh_f": Vector3(-160, 0, 18), "el_f": Vector3(-60, 0, 0), "spine": Vector3(-14, 0, 0), "chest": Vector3(-8, 0, 0), "y": 0.02, "fist": 0.0, "brow": 1.0, "jaw": 22.0, "ears": -35.0, "tail": 80.0}, 0],
		[1.0, {"sh_n": Vector3(-58, 0, 2), "el_n": Vector3(-8, 0, 0), "sh_f": Vector3(-64, 0, 2), "el_f": Vector3(-10, 0, 0), "hand_n": Vector3(-35, 0, 0), "hand_f": Vector3(-35, 0, 0), "spine": Vector3(34, 0, 0), "chest": Vector3(12, 0, 0), "hip_f": Vector3(-48, 0, 7), "kn_f": Vector3(58, 0, 0), "hip_n": Vector3(26, 0, 7), "foot_n": Vector3(-35, 0, 0), "y": -0.16, "fist": 0.0, "brow": 1.0, "jaw": 26.0, "ears": -40.0}, 2],
		[2.0, {"sh_n": Vector3(-50, 0, 6), "el_n": Vector3(-20, 0, 0), "sh_f": Vector3(-55, 0, 6), "el_f": Vector3(-22, 0, 0), "spine": Vector3(28, 0, 0), "y": -0.14, "fist": 0.0}, 0],
		[3.0, {}, 0]],
	"claw_jp": [  # bote: mergulho do alto com as duas patas
		[0.0, {"_base": "air", "fist": 0.0}, 0], [0.6, {"_base": "air", "sh_n": Vector3(-160, 0, 20), "el_n": Vector3(-50, 0, 0), "sh_f": Vector3(-150, 0, 20), "el_f": Vector3(-50, 0, 0), "spine": Vector3(-10, 0, 0), "fist": 0.0, "ears": -35.0}, 0],
		[1.0, {"_base": "air", "sh_n": Vector3(-55, 0, 4), "el_n": Vector3(-6, 0, 0), "sh_f": Vector3(-62, 0, 4), "el_f": Vector3(-8, 0, 0), "spine": Vector3(38, 0, 0), "hip_n": Vector3(-30, 0, 8), "kn_n": Vector3(60, 0, 0), "fist": 0.0, "brow": 1.0, "jaw": 24.0, "ears": -40.0, "tail": 90.0}, 1],
		[3.0, {"_base": "air", "fist": 0.0}, 0]],
	# ------------------------------------------------ golpes normais
	"p1": [  # soco rápido (jab)
		[0.0, {}, 0], [0.7, {"sh_n": Vector3(-28, 0, 26), "el_n": Vector3(-138, 0, 0), "spine": Vector3(6, 10, 0)}, 0],
		[1.0, {"sh_n": Vector3(-94, 0, 2), "el_n": Vector3(-2, 0, 0), "spine": Vector3(18, -4, 0), "chest": Vector3(8, -4, 0), "brow": 1.0, "jaw": 6.0}, 1],
		[1.8, {"sh_n": Vector3(-90, 0, 4), "el_n": Vector3(-8, 0, 0), "spine": Vector3(15, -12, 0)}, 0],
		[3.0, {}, 0]],
	"p2": [  # direto (cruzado)
		[0.0, {}, 0], [0.7, {"sh_f": Vector3(-18, 0, 32), "el_f": Vector3(-135, 0, 0), "spine": Vector3(5, 18, 0)}, 0],
		[1.0, {"sh_f": Vector3(-92, 0, -10), "el_f": Vector3(-2, 0, 0), "spine": Vector3(20, -24, 0), "chest": Vector3(6, -12, 0), "hip_f": Vector3(8, -15, 7), "foot_f": Vector3(-30, 0, 0), "sh_n": Vector3(-22, 0, 22), "el_n": Vector3(-125, 0, 0), "brow": 1.0, "jaw": 10.0}, 1],
		[1.8, {"sh_f": Vector3(-88, 0, -8), "el_f": Vector3(-10, 0, 0), "spine": Vector3(18, -20, 0)}, 0],
		[3.0, {}, 0]],
	"hp": [  # soco forte
		[0.0, {}, 0], [0.8, {"sh_n": Vector3(-8, 0, 48), "el_n": Vector3(-145, 0, 0), "spine": Vector3(-4, -32, 0), "chest": Vector3(0, -14, 0), "hip_f": Vector3(-30, 0, 7), "kn_f": Vector3(45, 0, 0), "y": -0.12, "brow": 1.0, "jaw": 14.0}, 0],
		[1.0, {"sh_n": Vector3(-96, 0, -6), "el_n": Vector3(0, 0, 0), "spine": Vector3(30, 30, 0), "chest": Vector3(10, 15, 0), "hip_f": Vector3(-50, 0, 7), "kn_f": Vector3(55, 0, 0), "hip_n": Vector3(28, -10, 7), "kn_n": Vector3(10, 0, 0), "foot_n": Vector3(-35, 0, 0), "y": -0.14, "brow": 1.0, "jaw": 18.0, "sh_f": Vector3(10, 0, 30), "el_f": Vector3(-90, 0, 0)}, 2],
		[2.0, {"sh_n": Vector3(-90, 0, -4), "el_n": Vector3(-12, 0, 0), "spine": Vector3(26, 26, 0), "y": -0.13}, 0],
		[3.0, {}, 0]],
	"k1": [  # chute médio
		[0.0, {}, 0], [0.75, {"hip_n": Vector3(-62, 0, 8), "kn_n": Vector3(112, 0, 0), "spine": Vector3(-4, 0, 0), "foot_n": Vector3(20, 0, 0)}, 0],
		[1.0, {"hip_n": Vector3(-96, 0, 10), "kn_n": Vector3(4, 0, 0), "foot_n": Vector3(30, 0, 0), "spine": Vector3(-16, 0, 0), "hip_f": Vector3(6, 0, 6), "kn_f": Vector3(14, 0, 0), "sh_n": Vector3(-20, 0, 40), "sh_f": Vector3(-30, 0, 40), "brow": 1.0, "jaw": 8.0}, 1],
		[2.2, {"hip_n": Vector3(-60, 0, 8), "kn_n": Vector3(100, 0, 0), "spine": Vector3(-6, 0, 0)}, 0],
		[3.0, {}, 0]],
	"k2": [  # chute alto (giratório)
		[0.0, {}, 0], [0.75, {"hip_n": Vector3(-72, 0, 32), "kn_n": Vector3(118, 0, 0), "spine": Vector3(-8, 0, 0), "hip_f": Vector3(8, 0, 6)}, 0],
		[1.0, {"hip_n": Vector3(-118, 0, 18), "kn_n": Vector3(0, 0, 0), "foot_n": Vector3(35, 0, 0), "spine": Vector3(-26, 0, 0), "chest": Vector3(-8, 0, 0), "hip_f": Vector3(6, 0, 6), "kn_f": Vector3(10, 0, 0), "y": 0.05, "sh_n": Vector3(-30, 0, 65), "sh_f": Vector3(-30, 0, 65), "el_n": Vector3(-40, 0, 0), "el_f": Vector3(-40, 0, 0), "brow": 1.0, "jaw": 12.0, "tail": 70.0}, 2],
		[2.3, {"hip_n": Vector3(-70, 0, 30), "kn_n": Vector3(108, 0, 0), "spine": Vector3(-10, 0, 0)}, 0],
		[3.0, {}, 0]],
	"lk": [  # chute baixo (rasteira curta, agachado)
		[0.0, {"_base": "crouch"}, 0], [0.7, {"_base": "crouch", "hip_n": Vector3(-50, 0, 20), "kn_n": Vector3(120, 0, 0)}, 0],
		[1.0, {"_base": "crouch", "hip_n": Vector3(-78, 0, 24), "kn_n": Vector3(4, 0, 0), "foot_n": Vector3(30, 0, 0), "spine": Vector3(30, 0, 0), "y": -0.4, "brow": 1.0}, 1],
		[2.2, {"_base": "crouch", "hip_n": Vector3(-60, 0, 20), "kn_n": Vector3(80, 0, 0)}, 0],
		[3.0, {"_base": "crouch"}, 0]],
	"cp": [  # soco agachado
		[0.0, {"_base": "crouch"}, 0], [0.7, {"_base": "crouch", "sh_n": Vector3(-30, 0, 26), "el_n": Vector3(-138, 0, 0)}, 0],
		[1.0, {"_base": "crouch", "sh_n": Vector3(-88, 0, 4), "el_n": Vector3(-2, 0, 0), "spine": Vector3(32, -12, 0), "brow": 1.0}, 1],
		[3.0, {"_base": "crouch"}, 0]],
	"jp": [
		[0.0, {"_base": "air"}, 0], [1.0, {"_base": "air", "sh_n": Vector3(-102, 0, 0), "el_n": Vector3(-2, 0, 0), "spine": Vector3(20, -10, 0), "brow": 1.0}, 1], [3.0, {"_base": "air"}, 0]],
	"jk": [
		[0.0, {"_base": "air"}, 0], [1.0, {"_base": "air", "hip_n": Vector3(-78, 0, 8), "kn_n": Vector3(0, 0, 0), "foot_n": Vector3(30, 0, 0), "spine": Vector3(-12, 0, 0), "brow": 1.0}, 1], [3.0, {"_base": "air"}, 0]],
	# ------------------------------------------------ especiais
	"projectile": [
		[0.0, {}, 0], [0.8, {"sh_n": Vector3(-15, 0, 42), "el_n": Vector3(-128, 0, 0), "sh_f": Vector3(-15, 0, 42), "el_f": Vector3(-128, 0, 0), "spine": Vector3(-10, 20, 0), "y": -0.12, "brow": 1.0, "jaw": 10.0, "fist": 0.0}, 0],
		[1.0, {"sh_n": Vector3(-90, 0, -4), "el_n": Vector3(-4, 0, 0), "sh_f": Vector3(-88, 0, -12), "el_f": Vector3(-4, 0, 0), "spine": Vector3(20, -10, 0), "hip_n": Vector3(-40, 0, 7), "kn_n": Vector3(50, 0, 0), "y": -0.14, "brow": 1.0, "jaw": 22.0, "fist": 0.0, "hand_n": Vector3(-60, 0, 0), "hand_f": Vector3(-60, 0, 0)}, 2],
		[2.2, {"sh_n": Vector3(-85, 0, -2), "el_n": Vector3(-10, 0, 0), "sh_f": Vector3(-82, 0, -8), "el_f": Vector3(-10, 0, 0), "fist": 0.0, "y": -0.12}, 0],
		[3.0, {}, 0]],
	"dash": [
		[0.0, {}, 0], [0.8, {"spine": Vector3(25, 10, 0), "y": -0.15, "sh_n": Vector3(-20, 0, 30), "el_n": Vector3(-130, 0, 0), "brow": 1.0}, 0],
		[1.0, {"spine": Vector3(42, -8, 0), "head": Vector3(-25, 0, 0), "sh_n": Vector3(-94, 0, 0), "el_n": Vector3(0, 0, 0), "sh_f": Vector3(28, 0, 25), "el_f": Vector3(-40, 0, 0), "hip_n": Vector3(-48, 0, 6), "kn_n": Vector3(62, 0, 0), "hip_f": Vector3(38, 0, 6), "kn_f": Vector3(48, 0, 0), "y": -0.14, "tail": 0.0, "brow": 1.0, "jaw": 20.0}, 1],
		[2.0, {"spine": Vector3(38, -6, 0), "sh_n": Vector3(-90, 0, 0), "el_n": Vector3(-6, 0, 0), "y": -0.12}, 0],
		[3.0, {}, 0]],
	"spin": [
		[0.0, {}, 0], [0.8, {"hip_n": Vector3(-60, 0, 25), "kn_n": Vector3(100, 0, 0), "sh_n": Vector3(-10, 0, 60), "sh_f": Vector3(-10, 0, 60), "y": -0.1}, 0],
		[1.0, {"spine": Vector3(-10, 0, 0), "sh_n": Vector3(0, 0, 85), "el_n": Vector3(-5, 0, 0), "sh_f": Vector3(0, 0, 85), "el_f": Vector3(-5, 0, 0), "hip_n": Vector3(-92, 0, 32), "kn_n": Vector3(0, 0, 0), "foot_n": Vector3(30, 0, 0), "hip_f": Vector3(0, 0, 5), "kn_f": Vector3(18, 0, 0), "tail": 90.0, "brow": 1.0, "jaw": 12.0}, 1],
		[2.0, {"spine": Vector3(-8, 0, 0), "sh_n": Vector3(0, 0, 80), "sh_f": Vector3(0, 0, 80), "hip_n": Vector3(-88, 0, 30), "kn_n": Vector3(5, 0, 0)}, 0],
		[3.0, {}, 0]],
	"sweep": [
		[0.0, {}, 0], [0.8, {"spine": Vector3(20, 25, 0), "y": -0.3, "kn_n": Vector3(90, 0, 0), "kn_f": Vector3(110, 0, 0), "tail": 60.0}, 0],
		[1.0, {"spine": Vector3(34, -10, 0), "head": Vector3(-20, 0, 0), "sh_n": Vector3(-10, 0, 50), "el_n": Vector3(-40, 0, 0), "sh_f": Vector3(10, 0, 40), "el_f": Vector3(-40, 0, 0), "hip_n": Vector3(-76, 0, 36), "kn_n": Vector3(15, 0, 0), "hip_f": Vector3(-15, 0, 10), "kn_f": Vector3(132, 0, 0), "y": -0.37, "tail": 105.0, "brow": 1.0, "jaw": 16.0}, 1],
		[2.2, {"spine": Vector3(30, -8, 0), "hip_n": Vector3(-70, 0, 30), "kn_n": Vector3(20, 0, 0), "kn_f": Vector3(125, 0, 0), "y": -0.34, "tail": 80.0}, 0],
		[3.0, {}, 0]],
	# ------------------------------------------------ reações
	"hit": [  # receber impacto (tempo 0..1)
		[0.0, {}, 0],
		[0.18, {"spine": Vector3(-28, 8, 0), "chest": Vector3(-10, 0, 0), "head": Vector3(-28, 12, 0), "sh_n": Vector3(-20, 0, 48), "el_n": Vector3(-35, 0, 0), "sh_f": Vector3(-10, 0, 44), "el_f": Vector3(-30, 0, 0), "hip_n": Vector3(-12, 0, 6), "kn_n": Vector3(28, 0, 0), "hip_f": Vector3(22, 0, 6), "y": -0.05, "tail": 65.0, "brow": -1.0, "jaw": 22.0, "ears": 45.0, "fist": 0.3}, 2],
		[0.6, {"spine": Vector3(-14, 4, 0), "head": Vector3(-12, 0, 0), "brow": -0.8, "jaw": 8.0, "ears": 30.0}, 0],
		[1.0, {"brow": -0.3}, 0]],
	"getup": [
		[0.0, {"lay": -80.0, "y": 0.22, "brow": -0.6, "ears": 30.0}, 0],
		[0.45, {"lay": -25.0, "y": -0.35, "spine": Vector3(40, 0, 0), "hip_n": Vector3(-95, 0, 8), "kn_n": Vector3(110, 0, 0), "hip_f": Vector3(-20, 0, 8), "kn_f": Vector3(120, 0, 0), "sh_n": Vector3(10, 0, 20), "sh_f": Vector3(10, 0, 20), "brow": 0.3}, 0],
		[1.0, {}, 0]],
	"dodge": [
		[0.0, {}, 0],
		[0.35, {"spine": Vector3(28, 0, -18), "head": Vector3(-10, 0, 10), "y": -0.3, "kn_n": Vector3(85, 0, 0), "kn_f": Vector3(90, 0, 0), "hip_n": Vector3(-62, 0, 14), "hip_f": Vector3(-12, 0, 14), "sh_n": Vector3(-60, 0, 30), "sh_f": Vector3(-60, 0, 30), "tail": 50.0, "brow": 0.6}, 1],
		[0.7, {"spine": Vector3(22, 0, -10), "y": -0.25, "kn_n": Vector3(70, 0, 0), "kn_f": Vector3(70, 0, 0)}, 0],
		[1.0, {}, 0]],
}


static func base_pose(nm: String, breath: float) -> Dictionary:
	var g := guard(breath)
	match nm:
		"crouch":
			g.merge({"spine": Vector3(26, 0, 0), "chest": Vector3(8, 0, 0), "head": Vector3(-24, 0, 0),
				"hip_n": Vector3(-82, 0, 12), "kn_n": Vector3(118, 0, 0), "foot_n": Vector3(-30, 0, 0),
				"hip_f": Vector3(-30, 0, 14), "kn_f": Vector3(128, 0, 0), "foot_f": Vector3(-50, 0, 0),
				"y": -0.4, "tail": 10.0}, true)
		"air":
			g.merge({"spine": Vector3(18, 0, 0), "sh_n": Vector3(-45, 0, 38), "el_n": Vector3(-80, 0, 0),
				"sh_f": Vector3(-35, 0, 38), "el_f": Vector3(-80, 0, 0),
				"hip_n": Vector3(-72, 0, 8), "kn_n": Vector3(108, 0, 0), "hip_f": Vector3(-52, 0, 8), "kn_f": Vector3(112, 0, 0),
				"y": 0.0, "tail": 55.0}, true)
	return g


static func _ease(t: float, e: int) -> float:
	t = clampf(t, 0.0, 1.0)
	match e:
		EASE_OUT: return 1.0 - pow(1.0 - t, 3.0)
		EASE_IN: return t * t * t
		EASE_BACK:
			var c := 1.9
			return 1.0 + (c + 1.0) * pow(t - 1.0, 3.0) + c * pow(t - 1.0, 2.0)
	return t * t * (3.0 - 2.0 * t)


## Amostra um clipe no tempo t (fases ou 0..1). Retorna a pose completa.
static func sample(clip: String, t: float, breath: float) -> Dictionary:
	var keys: Array = CLIPS.get(clip, [])
	if keys.is_empty():
		return guard(breath)
	var a: Array = keys[0]
	var b: Array = keys[keys.size() - 1]
	for i in keys.size() - 1:
		if t >= float(keys[i][0]) and t <= float(keys[i + 1][0]):
			a = keys[i]; b = keys[i + 1]
			break
	if t >= float(b[0]):
		a = b
	var span := maxf(float(b[0]) - float(a[0]), 0.0001)
	var f := _ease((t - float(a[0])) / span, int(b[2]))
	var pa := _full(a[1], breath)
	var pb := _full(b[1], breath)
	var out := {}
	for k in pa.keys():
		var va = pa[k]
		var vb = pb.get(k, va)
		if va is Vector3:
			out[k] = (va as Vector3).lerp(vb, f)
		elif va is float or va is int:
			out[k] = lerpf(float(va), float(vb), f)
	for k in pb.keys():
		if not out.has(k):
			out[k] = pb[k]
	return out


static func _full(over: Dictionary, breath: float) -> Dictionary:
	var g := base_pose(String(over.get("_base", "guard")), breath)
	for k in over.keys():
		if k != "_base":
			g[k] = over[k]
	return g
