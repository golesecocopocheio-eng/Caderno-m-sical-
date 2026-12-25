class_name Fatalities
## Fatality de cada lutador: o golpe final depois da última vitória ("TERMINE!").
## kind: explode (vira poeira de efeito), launch (voa para fora da tela), crush (achatado
## no chão), burn (escurece e se desfaz), vanish (some num redemoinho). fx = efeito visual.
## Nada de sangue: é tudo no estilo desenho animado.

const LISTA := {
	"sanka": {"name": "Último Acorde", "kind": "launch", "fx": "note"},
	"lucas": {"name": "O Farol", "kind": "launch", "fx": "note"},
	"alexandre": {"name": "Saideira Final", "kind": "explode", "fx": "glass"},
	"barolo": {"name": "Macarrão Estrangulador", "kind": "vanish", "fx": "pasta"},
	"carneiro": {"name": "Chifrada Cósmica", "kind": "launch", "fx": "peace"},
	"curumim": {"name": "Grito da Floresta", "kind": "explode", "fx": "leaf"},
	"fujango": {"name": "Sete Vidas, Zero Chance", "kind": "explode", "fx": "slash"},
	"gaston": {"name": "Pizza Devoradora", "kind": "explode", "fx": "pasta"},
	"kelvin": {"name": "Servido na Taça", "kind": "vanish", "fx": "splash"},
	"milly": {"name": "Último Disco da Noite", "kind": "vanish", "fx": "note"},
	"nikoloco": {"name": "Garrafa ao Mar", "kind": "launch", "fx": "glass"},
	"fabio": {"name": "Tsunami Final", "kind": "launch", "fx": "splash"},
	"jacare": {"name": "Rolo da Morte", "kind": "crush", "fx": "splash"},
	"jaguar": {"name": "Coroa Dourada", "kind": "explode", "fx": "slash"},
	"javali": {"name": "Estouro Final", "kind": "launch", "fx": "rock"},
	"jurema": {"name": "Dança da Despedida", "kind": "vanish", "fx": "heart"},
	"leo": {"name": "Uivo da Lua", "kind": "launch", "fx": "star"},
	"macaco": {"name": "Chuva de Banana", "kind": "crush", "fx": "star"},
	"mathias": {"name": "Obra Final", "kind": "vanish", "fx": "paint"},
	"onca": {"name": "Garra da Rainha", "kind": "explode", "fx": "slash"},
	"pantera": {"name": "Último Passo", "kind": "vanish", "fx": "star"},
	"puma": {"name": "Fim da Caçada", "kind": "explode", "fx": "slash"},
	"raposa": {"name": "Truque Final", "kind": "vanish", "fx": "fire"},
	"ratoneon": {"name": "Curto-Circuito", "kind": "burn", "fx": "neon"},
	"roqueiro": {"name": "Último Acorde", "kind": "explode", "fx": "note"},
	"tatubala": {"name": "Bala de Canhão", "kind": "launch", "fx": "rock"},
	"evilasio": {"name": "Paredão Final", "kind": "explode", "fx": "note"},
	"touro": {"name": "Chifrada Final", "kind": "launch", "fx": "rock"},
	"ze": {"name": "Motosserra Final", "kind": "explode", "fx": "spark"},
}


static func of(id: String) -> Dictionary:
	return LISTA.get(id, {"name": "Golpe Final", "kind": "explode", "fx": "star"})
