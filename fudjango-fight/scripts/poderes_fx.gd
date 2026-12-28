class_name PoderesFX
extends RefCounted
## Liga cada poder de comando e cada cena de supremo ao arquivo do lutador (pedido do Sanka, 27/12/2026: todos com
## 9 poderes e 3 supremos). Lutador novo: crie scripts/<id>_fx.gd com as mesmas funções do sanka_fx.gd e ponha aqui.
##   POR_PREFIXO: começo do nome do poder -> arquivo; CENAS: nome da cena do supremo -> [captura, arquivo]

static var POR_PREFIXO := {"sk_": SankaFX, "ml_": MillyFX}
## os outros 21 lutadores (27/12/2026) usam TodosFX: poderes "pd_<id>_<botão>" e as cenas "pd_seq" e "pd_cai"
static var CENAS := {"gravando": ["grava", SankaFX], "banda": ["banda", SankaFX], "pista": ["pista", MillyFX], "drop": ["drop", MillyFX],
	"pd_seq": ["pd_seq", TodosFX], "pd_cai": ["pd_cai", TodosFX]}


static func poder(kind: String):
	if kind.begins_with("pd_"): return TodosFX
	return POR_PREFIXO.get(kind.substr(0, 3), null)


static func captura(cap: String):
	for c in CENAS:
		if CENAS[c][0] == cap: return CENAS[c][1]
	return null


static func cena(nome: String):
	return CENAS[nome][1] if CENAS.has(nome) else null
