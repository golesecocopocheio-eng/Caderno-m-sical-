extends RefCounted
## FÁBIO MIRABELLI — O Senhor das Ondas
## Arte oficial: kitesurfista de roupa de neoprene preta e azul ("KITESURF"), em pé, fazendo o
## "hang loose". Anda, corre e pula normal; só na forma de poder sobe na prancha com o kite.
## Superpoderes: voa com o kite em velocidade absurda, cria ondas gigantes com a prancha, lança
## ondas de energia que jogam o adversário para longe e domina o vento e o oceano.
## Frase de efeito: "Quando o vento chama, o oceano obedece!"

const INFO := {
	"name": "FÁBIO MIRABELLI",
	"title": "O Senhor das Ondas",
	"height": 1.84,
	"face": 1,
	"bio": "Kitesurfista que virou super-herói: voa com o kite em velocidades absurdas, cria ondas gigantes com a prancha e manda no vento e no oceano.",
	"style": "Veloz e de longe: ondas de energia que empurram para muito longe e voos rasantes com o kite.",
	"color": Color(0.2, 0.6, 1.0),
	"speed": 3.6,
	"power": 1.249,
	"specials": {
		"projectile": "Onda de Energia",
		"spin": "Rodopio do Kite",
		"sweep": "Onda Gigante",
		"dash": "Voo do Kite",
		"super": "Tsunami Mirabelli",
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

## em pé: anda, corre e pula normal (a prancha só aparece na forma de poder)
const POSTURA := {"stance": 0.04, "lean": 0.0, "guard": 0.5, "bounce": 0.9, "swag": 0.8, "v": "float", "d": "slump",
	## a mão do "hang loose" fica no lugar; quem soca é a outra mão
	"mao_fixa": "b"}

const KIT := {
	## poderes de comando próprios (scripts/fichas/fabio.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "fa_tromba", "volta": "fa_prancha", "frente": "fa_jet", "baixo": "fa_geiser", "tras": "fa_linha"},
	"cpu_cmds": {"perto": ["fa_jet", "fa_prancha", "fa_jet", "fa_prancha"], "meio": ["fa_jet", "fa_linha", "fa_jet", "fa_prancha"], "longe": ["fa_tromba", "fa_linha", "fa_tromba"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Levado pelo Vento", "cena": "levado_vento"}, "tras": {"name": "Baleia do Oceano", "cena": "baleia_oceano"}},
	"n": [
		["Tapa de Vento", {"push": 1.4, "fx": "wind"}],
		["Barra do Kite", {"kd": true, "fx": "splash", "dmg": 1.1}],
		["Prancha Rasante", {"low": true, "push": 1.3, "fx": "splash"}],
		["Batida de Prancha", {"launch": true, "fx": "splash"}],
	],
	"spc": {
		"fa_tromba": {"name": "Tromba d'Água", "fx": "splash", "cmd": "↓↘→ + SP", "desc": "um redemoinho do mar atravessa a tela"},
		"fa_prancha": {"name": "Pranchada Dupla", "fx": "splash", "cmd": "↓↙← + SP", "desc": "duas pancadas com a prancha"},
		"fa_jet": {"name": "Jet Ski", "fx": "splash", "cmd": "→→ + SP", "desc": "vem de jet ski e atropela"},
		"fa_geiser": {"name": "Gêiser", "fx": "splash", "cmd": "↓↓ + SP", "desc": "um jato de água sobe do chão e joga para o alto"},
		"fa_linha": {"name": "Linha do Kite", "fx": "wind", "cmd": "←→ + SP", "desc": "prende de longe e puxa"},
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
		## sobe na prancha com o kite: troca a arte e flutua no vento
		"arte": "fabio_kite",
		"forma": {"altura": 1.88, "face": -1, "postura": {"flutua": 0.12, "lean": -6.0, "stance": 0.02, "guard": 0.3}},
	},
	"ult": {"name": "Tsunami Mirabelli", "fx": "splash", "finish": "launch"},
	"combo": {"seq": ["punch", "kick", "kick_h"], "name": "Manobra Radical"},
	"win": {"pose": "float", "fx": "splash"},
	"names": {"projectile": "Onda de Energia", "spin": "Rodopio do Kite", "dash": "Voo do Kite", "sweep": "Onda Gigante"},
}
