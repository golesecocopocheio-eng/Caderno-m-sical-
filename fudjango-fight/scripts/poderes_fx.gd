class_name PoderesFX
extends RefCounted
## Liga cada poder de comando e cada cena de supremo ao arquivo que cuida dele (27/12/2026: todos com 9 poderes e 3 supremos).
## Jeito normal de fazer um lutador: uma ficha em scripts/fichas/<id>.gd, que o ComandoFX executa (ver comando_fx.gd).
## Sanka, Milly e Kelvin foram feitos antes, cada um com o seu arquivo.

static var POR_PREFIXO := {"sk_": SankaFX, "ml_": MillyFX}
## Os outros 18 (Zé, Gaston, Léo...) usam TodosFX: poderes "pd_<id>_<botão>" e as cenas "pd_seq" e "pd_cai" (scripts/todos_fx.gd)
static var CENAS := {"gravando": ["grava", SankaFX], "banda": ["banda", SankaFX], "pista": ["pista", MillyFX], "drop": ["drop", MillyFX],
	"pd_seq": ["pd_seq", TodosFX], "pd_cai": ["pd_cai", TodosFX]}


static func poder(kind: String):
	if ComandoFX.tem(kind): return ComandoFX
	if kind.begins_with("pd_"): return TodosFX
	return POR_PREFIXO.get(kind.substr(0, 3), null)


static func captura(cap: String):
	for c in CENAS:
		if CENAS[c][0] == cap: return CENAS[c][1]
	return ComandoFX if ComandoFX.CENAS.has(cap) else null


static func cena(nome: String):
	if CENAS.has(nome): return CENAS[nome][1]
	return ComandoFX if ComandoFX.CENAS.has(nome) else null
