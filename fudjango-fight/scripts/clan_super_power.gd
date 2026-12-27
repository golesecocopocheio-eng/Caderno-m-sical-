class_name ClanSuperPowerSystem
## CLAN SUPER POWER ENGINEER: sistema de superpoderes individuais dos 29 lutadores.
##
## Cada lutador tem um kit próprio, só de dados (sem código repetido):
##   n     : 4 golpes normais exclusivos, nos botões A (p1), B (hp), X (k1), Y (k2)
##   sig   : golpe especial de assinatura (o 2º especial; o 1º é o poder à distância de Powers)
##   def   : habilidade defensiva especial (DEF + SP)
##   tr    : transformação (botão TRF) com aura, postura, atributos e especial próprio
##   ult   : ataque supremo (ULT) com efeito e finalização próprios
##   combo : sequência de botões exclusiva (finalizador mais forte)
##   win   : animação de vitória (pose + efeito)
##
## Modificadores dos golpes normais (todos opcionais):
##   dmg (×), spd (× tempo de preparação), reach (+m), hits (nº de acertos), launch (joga para o alto),
##   kd (derruba), low (baixo), over (aéreo/por cima), armor (não é interrompido), lunge (+avanço m),
##   stun (tonto s), drain (rouba energia), pull (puxa), hypno, push (× empurrão), fx (efeito do impacto)
##
## Tipos de defesa: counter (contra-golpe automático), reflect (devolve poderes), armor (aguenta golpes),
##   teleport (some e aparece atrás), heal (recupera vida), evade (esquiva com rastro),
##   thorns (quem bate se machuca), shell (casco: defende tudo), phase (fica intocável e anda)
## Mecânicas de assinatura: multi, pull, wave, teleport, pounce, drain, trap, grab, uppercut, stun, hypno
## Finalizações do supremo: launch, slam, spin, explode

const TR_COST := 50.0
const TR_TIME := 12.0
const DEF_COST := 25.0
const DEF_CD := 3.0
const COMBO_BONUS := 1.4

const BTN_MOVE := {"punch": "p1", "punch_h": "hp", "kick": "k1", "kick_h": "k2"}
const NORMAL_KEYS := ["p1", "hp", "k1", "k2"]

## os kits de cada lutador ficam em scripts/lutadores/<id>.gd (const KIT)


static func kit(id: String) -> Dictionary:
	return Elenco.kit(id)


static func has_kit(id: String) -> bool:
	return not Elenco.kit(id).is_empty()


## Nome mostrado para um golpe normal (p2 é a continuação do p1).
static func normal_name(id: String, nm: String, transformed := false) -> String:
	var k := kit(id)
	if k.is_empty():
		return ""
	var key := "p1" if nm == "p2" else nm
	var i := NORMAL_KEYS.find(key)
	if transformed and i >= 0 and k.has("tr_n"):
		return String(k.tr_n[i][0])
	if i < 0 and k.has("extra"):
		return String(k.extra.get(nm, ""))
	return String(k.n[i][0]) if i >= 0 else ""


## Nome de um especial (o kit pode sobrescrever os nomes do CharDB).
static func special_name(id: String, kind: String, transformed := false) -> String:
	var k := kit(id)
	if transformed and not k.is_empty() and kind == String(k.sig.kind):
		return String(k.tr.sp)
	if transformed and not k.is_empty() and k.tr.has("names") and k.tr.names.has(kind):
		return String(k.tr.names[kind])
	if not k.is_empty() and k.has("spc") and k.spc.has(kind) and k.spc[kind].has("name"):
		return String(k.spc[kind].name)
	if not k.is_empty() and k.has("names") and k.names.has(kind):
		return String(k.names[kind])
	if not k.is_empty() and kind == String(k.sig.kind):
		return String(k.sig.name)
	if not k.is_empty() and kind == "super":
		return String(k.ult.name)
	return String(CharDB.get_char(id).specials.get(kind, kind))


## Aplica o golpe normal exclusivo do lutador sobre o golpe base.
static func mod_normal(id: String, nm: String, a: Dictionary, transformed: bool) -> Dictionary:
	var k := kit(id)
	if k.is_empty():
		return a
	var key := "p1" if nm == "p2" else nm
	var i := NORMAL_KEYS.find(key)
	if i < 0:
		if k.has("extra") and k.extra.has(nm):
			a["move_name"] = String(k.extra[nm])
		if transformed:
			a.dmg = float(a.dmg) * float(k.tr.get("dmg", 1.0))
		return a
	var lista: Array = k.tr_n if transformed and k.has("tr_n") else k.n
	var m: Dictionary = lista[i][1]
	a["move_name"] = String(lista[i][0])
	a.dmg = float(a.dmg) * float(m.get("dmg", 1.0))
	a.startup = float(a.startup) * float(m.get("spd", 1.0))
	a.reach = float(a.get("reach", 1.3)) + float(m.get("reach", 0.0))
	if m.has("push"): a.push = float(a.get("push", 1.5)) * float(m.push)
	for f in ["launch", "low", "armor", "pull", "hypno", "throw"]:
		if m.get(f, false): a[f] = true
	for f in ["anim", "limb", "sound"]:
		if m.has(f): a[f] = m[f]
	if m.get("kd", false): a["knockdown"] = true
	if m.get("over", false): a["overhead"] = true
	if m.has("stun"):
		a["stagger_t"] = float(m.stun)
		# golpe que promete deixar tonto não derruba (o chute forte derruba por padrão), a não ser que o kit peça
		if not m.get("kd", false) and not m.get("launch", false): a.erase("knockdown")
	if m.has("drain"): a["drain"] = float(m.drain)
	if m.has("lunge"): a["lunge"] = float(m.lunge)
	var hits := int(m.get("hits", 1))
	if hits > 1:
		_divide_multi(a, hits, int(a.get("hits", 1)))
		a["hits"] = hits
		a.active = maxf(float(a.active), 0.07 * hits)
	a["fx"] = String(m.get("fx", "spark"))
	if transformed:
		a.dmg = float(a.dmg) * float(k.tr.get("dmg", 1.0))
		a.startup = float(a.startup) * 0.92
	return a


## Especial de assinatura (e a versão turbinada durante a transformação).
static func mod_special(id: String, kind: String, a: Dictionary, transformed: bool) -> Dictionary:
	var k := kit(id)
	if k.is_empty():
		return a
	var sig: Dictionary = k.sig
	var hits0 := int(a.get("hits", 1))   # acertos do golpe base, antes do kit
	a["fx"] = String(sig.get("fx", "spark"))
	if k.has("spc") and k.spc.has(kind):
		var sp: Dictionary = k.spc[kind]
		if sp.has("mech"): a["mech"] = String(sp.mech)
		if sp.has("fx"): a["fx"] = String(sp.fx)
		_extras(sp, a)
		if sp.has("hits"): _divide_multi(a, int(sp.hits), hits0)
	if kind == String(sig.kind):
		a["mech"] = String(sig.get("mech", ""))
		_extras(sig, a)
		if sig.has("hits"):
			_divide_multi(a, int(sig.hits), hits0)
			a["hits"] = int(sig.hits)
			a.active = maxf(float(a.active), 0.09 * int(sig.hits))
		if sig.get("pull", false): a["pull"] = true
		if transformed:
			a.dmg = float(a.dmg) * 1.35
			# turbinada: um acerto a mais. Golpe de um acerto só que derruba, joga ou agarra continua com um
			# acerto (antes o acerto extra nunca entrava, porque o 1º já derrubava; agora ele tiraria a queda)
			var derruba: bool = a.get("knockdown", false) or a.get("launch", false) or a.get("throw", false) \
				or String(a.get("mech", "")) in ["pounce", "uppercut", "grab"]
			if int(a.get("hits", 1)) > 1 or not derruba:
				a["hits"] = int(a.get("hits", 1)) + 1
				a.active = maxf(float(a.active), 0.09 * int(a.hits))
			a["big"] = true
			if k.tr.has("sp_mech"): a["mech2"] = String(k.tr.sp_mech)
	if transformed and k.has("spc_tr") and k.spc_tr.has(kind):
		var st: Dictionary = k.spc_tr[kind]
		if st.has("mech"): a["mech"] = String(st.mech)
		if st.has("fx"): a["fx"] = String(st.fx)
		_extras(st, a)
		if st.has("hits"): _divide_multi(a, int(st.hits), hits0)
	if transformed:
		a.dmg = float(a.dmg) * float(k.tr.get("dmg", 1.0))
		if kind == "projectile":
			a["psize"] = float(a.get("psize", 1.0)) * 1.4
			a["pspeed"] = float(a.get("pspeed", 8.0)) * 1.2
	return a


## Golpe que derruba (chute forte, investida) virando golpe de vários acertos: antes só o 1º acerto
## entrava (o adversário caía e os outros passavam por cima). Agora todos entram e só o último derruba;
## o dano de cada acerto diminui para o total ficar igual ao do golpe de um acerto só (o 1,15 compensa a
## redução normal de dano dentro da sequência).
const MULTI_TOTAL := 1.15


static func _divide_multi(a: Dictionary, hits: int, hits_base: int) -> void:
	if hits > 1 and (a.get("knockdown", false) or a.get("launch", false)) and hits_base <= 1 and not a.get("dividido", false) \
			and String(a.get("anim", "")) != "rajada":   # a rajada (Mama Cadela) já vem com o dano de cada soco no kit
		a.dmg = float(a.dmg) * MULTI_TOTAL / hits
		a["dividido"] = true


## Poderes com captura, mixagem ou projétil próprio (pizza, vinil, garrafas...)
const EXTRAS := ["pshape", "pmotion", "pcolor", "psize", "pspeed", "cap", "cap_t", "cap_dmg", "mix", "hypno", "knockdown", "launch", "low", "reach", "speed", "hits", "startup", "active", "recovery", "toca", "frase", "kb", "ruge"]


static func _extras(src: Dictionary, a: Dictionary) -> void:
	for key in EXTRAS:
		if src.has(key):
			a[key] = src[key]
	if src.has("dmg_mul"):
		a.dmg = float(a.dmg) * float(src.dmg_mul)
	if a.has("cap") and not src.has("knockdown"):
		a.erase("knockdown")


## Custo de um especial (a assinatura sai pela metade transformado).
static func special_cost(id: String, kind: String, base: float, transformed: bool) -> float:
	var k := kit(id)
	if transformed and not k.is_empty() and kind == String(k.sig.kind):
		return base * 0.5
	return base


## Próximo golpe do combo exclusivo, ou "" se o botão não continua a sequência.
static func combo_next(id: String, done: Array, btn: String, cur: String) -> String:
	var k := kit(id)
	if k.is_empty():
		return ""
	var seq: Array = k.combo.seq
	if done.size() >= seq.size() or seq[done.size()] != btn:
		return ""
	for i in done.size():
		if done[i] != seq[i]:
			return ""
	var nm: String = BTN_MOVE[btn]
	if btn == "punch" and cur == "p1": nm = "p2"
	return nm


## Os botões já apertados ainda batem com o começo do combo exclusivo?
static func combo_prefix(id: String, done: Array) -> bool:
	var k := kit(id)
	if k.is_empty() or done.is_empty():
		return false
	var seq: Array = k.combo.seq
	if done.size() > seq.size():
		return false
	for i in done.size():
		if done[i] != seq[i]:
			return false
	return true


static func combo_len(id: String) -> int:
	var k := kit(id)
	return 0 if k.is_empty() else (k.combo.seq as Array).size()


## Texto da sequência do combo para a lista de golpes (A, B, X, Y).
static func combo_text(id: String) -> String:
	var k := kit(id)
	if k.is_empty():
		return ""
	var lbl := {"punch": "A", "punch_h": "B", "kick": "X", "kick_h": "Y"}
	var parts := []
	for b in k.combo.seq:
		parts.append(lbl[b])
	return "-".join(parts)


## Cor do poder do lutador.
static func color(id: String) -> Color:
	var k := kit(id)
	if not k.is_empty() and k.tr.has("col"):
		return k.tr.col
	return Powers.get_for(id).get("color", Color.WHITE)


const DEF_INFO := {
	"counter": "contra-golpe automático", "reflect": "devolve poderes e defende tudo", "armor": "aguenta golpes sem cair",
	"teleport": "some e aparece atrás", "heal": "recupera vida", "evade": "esquiva com rastro",
	"thorns": "quem bate se machuca", "shell": "casco que defende tudo", "phase": "fica intocável e anda",
}
const MECH_INFO := {
	"multi": "vários golpes seguidos", "pull": "puxa o adversário", "wave": "onda pelo chão", "teleport": "aparece atrás e ataca",
	"pounce": "salto que cai por cima", "drain": "rouba energia", "trap": "armadilha no chão", "grab": "agarra e arremessa",
	"uppercut": "joga para o alto", "stun": "deixa tonto", "hypno": "hipnotiza",
	"shot": "lança o poder", "capzone": "a garrafa aparece e prende",
}
const CAP_INFO := {
	"garrafa": "prende o adversário dentro da garrafa", "coqueteleira": "prende, sacode e serve o adversário",
	"vinil": "puxa e prende o adversário dentro do vinil", "gelo": "congela o adversário",
}


## O que o golpe faz, para a lista de golpes (captura, mixagem ou mecânica)
static func _desc(sp: Dictionary) -> String:
	if sp.has("cap"):
		return String(CAP_INFO.get(String(sp.cap), ""))
	if sp.has("mix"):
		return "deixa o adversário de cabeça para baixo e com os lados trocados"
	if int(sp.get("hits", 1)) == 2 and String(sp.get("mech", "")) == "multi":
		return "dois golpes rápidos"
	return String(MECH_INFO.get(String(sp.get("mech", "")), ""))


static func _item(nome: String, desc: String) -> String:
	return nome if desc == "" else "%s (%s)" % [nome, desc]


## Lista de golpes do lutador (tela de personagens e pausa).
static func move_list(id: String) -> Array:
	var k := kit(id)
	if k.is_empty():
		return []
	var out := []
	var btn := ["A", "B", "X", "Y"]
	for i in 4:
		out.append([btn[i], String(k.n[i][0])])
	if k.has("remap") and k.remap.has("projectile"):
		out.append(["SP parado ou ↓↘→ + SP", "%s (explosão dourada em volta)" % special_name(id, String(k.remap.projectile))])
	else:
		var pd := _desc(k.spc.projectile) if k.has("spc") and k.spc.has("projectile") else ""
		out.append(["↓↘→ + SP", _item(special_name(id, "projectile"), pd)])
	if String(k.sig.kind) != "projectile":   # assinatura no SP parado já está na linha de cima
		out.append([_sig_cmd(String(k.sig.kind)), _item(String(k.sig.name), _desc(k.sig))])
	if k.has("spc"):
		for kind in k.spc:
			if kind != "projectile" and kind != String(k.sig.kind) and k.spc[kind].has("name"):
				out.append([String(k.spc[kind].get("cmd", _sig_cmd(String(kind)))), _item(String(k.spc[kind].name), String(k.spc[kind].get("desc", _desc(k.spc[kind]))))])
	out.append(["DEF + SP", "%s (%s)" % [String(k.def.name), DEF_INFO.get(String(k.def.type), "")]])
	out.append(["TRF", "%s: %s" % [String(k.tr.name), String(k.tr.sp)]])
	out.append(["ULT (barra cheia)", String(k.ult.name)])
	for v in k.get("ults", {}):
		out.append(["→ + ULT" if v == "frente" else "← + ULT", String(k.ults[v].name)])
	out.append([combo_text(id), "Combo %s" % String(k.combo.name)])
	if k.has("extra"):
		var cmd := {"lk": "↓ + X", "el": "→ + A colado", "kn": "→ + X colado", "cp": "↓ + A"}
		for e in k.extra:
			out.append([cmd.get(e, e), String(k.extra[e])])
	return out


## Especial trocado por um golpe próprio (ex.: Alexandre: poder à distância -> explosão dourada).
static func remap_special(id: String, kind: String) -> String:
	var k := kit(id)
	if k.is_empty() or not k.has("remap"):
		return kind
	return String(k.remap.get(kind, kind))


static func _sig_cmd(kind: String) -> String:
	match kind:
		"dash": return "→ + SP"
		"spin": return "← + SP"
		"sweep": return "↓ + SP"
	return "SP"
