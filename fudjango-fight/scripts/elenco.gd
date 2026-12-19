class_name Elenco
## Elenco do jogo: cada lutador tem um arquivo só em scripts/lutadores/<id>.gd com
## INFO (ficha), ESTILO (estilo de luta), PODER (poder à distância), POSTURA (animação)
## e KIT (superpoderes). Para criar um lutador: copie um desses arquivos, ajuste,
## coloque a arte em assets/sprites/<id>.png, gere o esqueleto (tools/make_rigs.py <id>)
## e acrescente o id nas listas abaixo.

const ROSTER := ["fujango", "curumim", "ze", "gastao", "leo", "barolo", "ratoneon", "jaguar", "pantera", "gorila", "cobra", "boto", "galoouro", "galoturbo", "javali", "tatuferro", "jacare", "macaco", "puma", "raposa", "carneiro", "onca", "touro", "naja", "tatubala", "jurema", "galobravo", "roqueiro", "mathias", "alexandre"]
## adversários da CPU (todos menos o Fudjango, que é o herói da história)
const OPPONENTS := ["curumim", "ze", "gastao", "leo", "barolo", "ratoneon", "jaguar", "pantera", "gorila", "cobra", "boto", "galoouro", "galoturbo", "javali", "tatuferro", "jacare", "macaco", "puma", "raposa", "carneiro", "onca", "touro", "naja", "tatubala", "jurema", "galobravo", "roqueiro", "mathias", "alexandre"]

const ARQ := {
	"fujango": preload("res://scripts/lutadores/fujango.gd"),
	"curumim": preload("res://scripts/lutadores/curumim.gd"),
	"ze": preload("res://scripts/lutadores/ze.gd"),
	"gastao": preload("res://scripts/lutadores/gastao.gd"),
	"leo": preload("res://scripts/lutadores/leo.gd"),
	"barolo": preload("res://scripts/lutadores/barolo.gd"),
	"ratoneon": preload("res://scripts/lutadores/ratoneon.gd"),
	"jaguar": preload("res://scripts/lutadores/jaguar.gd"),
	"pantera": preload("res://scripts/lutadores/pantera.gd"),
	"gorila": preload("res://scripts/lutadores/gorila.gd"),
	"cobra": preload("res://scripts/lutadores/cobra.gd"),
	"boto": preload("res://scripts/lutadores/boto.gd"),
	"galoouro": preload("res://scripts/lutadores/galoouro.gd"),
	"galoturbo": preload("res://scripts/lutadores/galoturbo.gd"),
	"javali": preload("res://scripts/lutadores/javali.gd"),
	"tatuferro": preload("res://scripts/lutadores/tatuferro.gd"),
	"jacare": preload("res://scripts/lutadores/jacare.gd"),
	"macaco": preload("res://scripts/lutadores/macaco.gd"),
	"puma": preload("res://scripts/lutadores/puma.gd"),
	"raposa": preload("res://scripts/lutadores/raposa.gd"),
	"carneiro": preload("res://scripts/lutadores/carneiro.gd"),
	"onca": preload("res://scripts/lutadores/onca.gd"),
	"touro": preload("res://scripts/lutadores/touro.gd"),
	"naja": preload("res://scripts/lutadores/naja.gd"),
	"tatubala": preload("res://scripts/lutadores/tatubala.gd"),
	"jurema": preload("res://scripts/lutadores/jurema.gd"),
	"galobravo": preload("res://scripts/lutadores/galobravo.gd"),
	"roqueiro": preload("res://scripts/lutadores/roqueiro.gd"),
	"mathias": preload("res://scripts/lutadores/mathias.gd"),
	"alexandre": preload("res://scripts/lutadores/alexandre.gd"),
}

const POSTURA_PADRAO := {"stance": 0.05, "lean": 4.0, "guard": 0.5, "bounce": 0.6, "swag": 0.4, "v": "flex", "d": "slump"}


static func existe(id: String) -> bool:
	return ARQ.has(id)


static func _arq(id: String) -> GDScript:
	return ARQ.get(id, ARQ["fujango"])


static func info(id: String) -> Dictionary:
	return _arq(id).INFO


static func estilo(id: String) -> String:
	return _arq(id).ESTILO if ARQ.has(id) else "tecnico"


static func poder(id: String) -> Dictionary:
	return _arq(id).PODER if ARQ.has(id) else {}


static func postura(id: String) -> Dictionary:
	var p: Dictionary = _arq(id).POSTURA if ARQ.has(id) else {}
	return p if not p.is_empty() else POSTURA_PADRAO


static func kit(id: String) -> Dictionary:
	return _arq(id).KIT if ARQ.has(id) else {}
