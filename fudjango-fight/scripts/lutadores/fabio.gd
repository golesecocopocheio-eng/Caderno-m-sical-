extends RefCounted
## FÁBIO MIRABELLE — O Senhor das Ondas
## Arte oficial: kitesurfista de roupa de neoprene preta e azul ("KITESURF"), barra do kite na mão
## de trás e a prancha nos pés. Luta sempre em cima da prancha, flutuando no vento.
## Superpoderes: voa com o kite em velocidade absurda, cria ondas gigantes com a prancha, lança
## ondas de energia que jogam o adversário para longe e domina o vento e o oceano.
## Frase de efeito: "Quando o vento chama, o oceano obedece!"

const INFO := {
	"name": "FÁBIO MIRABELLE",
	"title": "O Senhor das Ondas",
	"height": 1.88,   # a arte inclui a prancha e ele está inclinado para trás
	"face": -1,
	"bio": "Kitesurfista que virou super-herói: voa com o kite em velocidades absurdas, cria ondas gigantes com a prancha e manda no vento e no oceano.",
	"style": "Veloz e de longe: ondas de energia que empurram para muito longe e voos rasantes com o kite.",
	"color": Color(0.2, 0.6, 1.0),
	"speed": 3.6,
	"power": 1.0,
	"specials": {
		"projectile": "Onda de Energia",
		"spin": "Rodopio do Kite",
		"sweep": "Onda Gigante",
		"dash": "Voo do Kite",
		"super": "Tsunami Mirabelle",
	},
	"win_quotes": [
		"Quando o vento chama, o oceano obedece!",
		"Pegou a onda errada, parceiro.",
		"O mar hoje tá do meu lado.",
	],
	"voice": "whoosh",
}

const ESTILO := "acrobatico"

## Onda de Energia: onda azul que corre pelo chão e leva o adversário para longe
const PODER := {"shape": "wave", "color": Color(0.25, 0.65, 1.0), "motion": "ground"}

## flutua: ele luta em cima da prancha, sem passos (as pernas e a prancha andam com o quadril)
const POSTURA := {"stance": 0.02, "lean": -6.0, "guard": 0.3, "bounce": 0.9, "swag": 0.6, "v": "float", "d": "slump",
	"flutua": 0.12}

const KIT := {
	"n": [
		["Tapa de Vento", {"push": 1.4, "fx": "wind"}],
		["Barra do Kite", {"kd": true, "fx": "splash", "dmg": 1.1}],
		["Prancha Rasante", {"low": true, "push": 1.3, "fx": "splash"}],
		["Batida de Prancha", {"launch": true, "fx": "splash"}],
	],
	"spc": {
		## Onda de Energia: leva o adversário para muito longe
		"projectile": {"fx": "splash", "knockdown": true},
		## Rodopio do Kite: gira no vento, dois golpes
		"spin": {"mech": "multi", "hits": 2, "fx": "wind", "dmg_mul": 1.15, "name": "Rodopio do Kite"},
		## Onda Gigante: a prancha levanta uma onda enorme que corre pelo chão
		"sweep": {"mech": "wave", "fx": "splash", "dmg_mul": 1.1, "name": "Onda Gigante"},
	},
	## Voo do Kite: decola com o kite em velocidade absurda e cai por cima do adversário
	"sig": {"kind": "dash", "name": "Voo do Kite", "mech": "pounce", "fx": "wind", "speed": 1.5},
	## Escudo de Vento: domina o vento e devolve os poderes
	"def": {"name": "Escudo de Vento", "type": "reflect"},
	"tr": {
		"name": "Senhor das Ondas",
		"aura": "water",
		"col": Color(0.3, 0.75, 1.0),
		"scale": 1.08,
		"spd": 1.18,
		"dmg": 1.25,
		"pose": "float",
		"sp": "Maremoto",
	},
	"ult": {"name": "Tsunami Mirabelle", "fx": "splash", "finish": "launch"},
	"combo": {"seq": ["punch", "kick", "kick_h"], "name": "Manobra Radical"},
	"win": {"pose": "float", "fx": "splash"},
	"names": {"projectile": "Onda de Energia", "spin": "Rodopio do Kite", "dash": "Voo do Kite", "sweep": "Onda Gigante"},
}
