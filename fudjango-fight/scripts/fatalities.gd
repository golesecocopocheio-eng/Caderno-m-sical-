class_name Fatalities
## Fatality de cada lutador: o golpe final depois da última vitória ("TERMINE!").
## kind: explode (vira poeira de efeito), launch (voa para fora da tela), crush (achatado
## no chão), burn (escurece e se desfaz), vanish (some num redemoinho). fx = efeito visual.
## Nada de sangue: é tudo no estilo desenho animado.

const LISTA := {
	"alexandre": {"name": "Saideira Final", "kind": "explode", "fx": "glass"},
	"barolo": {"name": "Macarrão Estrangulador", "kind": "vanish", "fx": "pasta"},
	"boto": {"name": "Tsunami Final", "kind": "launch", "fx": "splash"},
	"carneiro": {"name": "Chifrada Cósmica", "kind": "launch", "fx": "peace"},
	"cobra": {"name": "Beijo da Serpente", "kind": "vanish", "fx": "venom"},
	"curumim": {"name": "Grito da Floresta", "kind": "explode", "fx": "leaf"},
	"fujango": {"name": "Sete Vidas, Zero Chance", "kind": "explode", "fx": "slash"},
	"galobravo": {"name": "Último Cocoricó", "kind": "launch", "fx": "feather"},
	"galoouro": {"name": "Galo Assado", "kind": "burn", "fx": "fire"},
	"galoturbo": {"name": "Atropelamento Turbo", "kind": "launch", "fx": "wind"},
	"gastao": {"name": "Mil Patadas Finais", "kind": "crush", "fx": "wind"},
	"gorila": {"name": "Esmagada do Morro", "kind": "crush", "fx": "rock"},
	"jacare": {"name": "Rolo da Morte", "kind": "crush", "fx": "splash"},
	"jaguar": {"name": "Coroa Dourada", "kind": "explode", "fx": "slash"},
	"javali": {"name": "Estouro Final", "kind": "launch", "fx": "rock"},
	"jurema": {"name": "Dança da Despedida", "kind": "vanish", "fx": "heart"},
	"leo": {"name": "Uivo da Lua", "kind": "launch", "fx": "star"},
	"macaco": {"name": "Chuva de Banana", "kind": "crush", "fx": "star"},
	"mathias": {"name": "Obra Final", "kind": "vanish", "fx": "paint"},
	"naja": {"name": "Veneno Fatal", "kind": "burn", "fx": "venom"},
	"onca": {"name": "Garra da Rainha", "kind": "explode", "fx": "slash"},
	"pantera": {"name": "Último Passo", "kind": "vanish", "fx": "star"},
	"puma": {"name": "Fim da Caçada", "kind": "explode", "fx": "slash"},
	"raposa": {"name": "Truque Final", "kind": "vanish", "fx": "fire"},
	"ratoneon": {"name": "Curto-Circuito", "kind": "burn", "fx": "neon"},
	"roqueiro": {"name": "Último Acorde", "kind": "explode", "fx": "note"},
	"tatubala": {"name": "Bala de Canhão", "kind": "launch", "fx": "rock"},
	"tatuferro": {"name": "Prensa de Ferro", "kind": "crush", "fx": "spark"},
	"touro": {"name": "Chifrada Final", "kind": "launch", "fx": "rock"},
	"ze": {"name": "Motosserra Final", "kind": "explode", "fx": "spark"},
}


static func of(id: String) -> Dictionary:
	return LISTA.get(id, {"name": "Golpe Final", "kind": "explode", "fx": "star"})
