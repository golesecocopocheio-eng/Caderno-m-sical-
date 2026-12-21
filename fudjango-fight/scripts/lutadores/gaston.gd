extends RefCounted
## GASTON CARA DE RATO — O Provocador
## Arte oficial: cabelo cacheado, barba, máscara de rato, camiseta preta, bermuda preta e chinelo.
## Superpoder: PIZZA FAMINTA (pizza gigante que avança, morde e espalha queijo).

const INFO := {
	"name": "GASTON",
	"title": "Cara de Rato",
	"height": 1.8,
	"face": 1,
	"capa": "capa_vermelha",   # capa de herói nas costas (acompanha os ombros e balança)
	"bio": "De máscara de rato, capa vermelha, cabelo cacheado e barba, o Gaston é forte, ligeirinho, provocador e imprevisível. Quando a fome bate, ele chama a Pizza Faminta.",
	"style": "Imprevisível: finta, provoca, morde e manda pizza gigante na cara do adversário.",
	"color": Color(0.95, 0.55, 0.15),
	"speed": 3.9,
	"power": 1.06,
	"specials": {
		"projectile": "Pizza Faminta",
		"spin": "Rodopio do Rato",
		"sweep": "Rasteira de Chinelo",
		"dash": "Mordida de Rato",
		"super": "Rodízio de Pizza",
	},
	"win_quotes": [
		"¡Dale, dale, arriba muchacho!",
		"Essa pizza era pra mim, mas você comeu primeiro!",
		"Rato pequeno, mordida grande!",
	],
	"voice": "screech",
}

const ESTILO := "imprevisivel"

## Pizza Faminta: pizza gigante girando em direção ao adversário
const PODER := {"shape": "img:pizza", "color": Color(1.0, 0.7, 0.2), "motion": "straight"}

## "descanso": o braço desenhado num gesto (hang loose / pincel esticado) fica em posição natural parado
const POSTURA := {"stance": 0.05, "lean": 5.0, "guard": 0.45, "bounce": 0.8, "swag": 0.6, "v": "hop_punch", "d": "head_shake", "descanso": {"b": [0.12, -0.9]}}

const KIT := {
	"n": [
		["Tapa de Rato", {"spd": 0.85, "fx": "spark"}],
		["Cabeçada da Máscara", {"stun": 0.45, "reach": -0.15, "fx": "star"}],
		["Chute de Chinelo", {"push": 1.3, "fx": "spark"}],
		["Voadora Muchacho", {"launch": true, "lunge": 0.4, "fx": "rock"}],
	],
	"spc": {"projectile": {"fx": "pizza", "psize": 1.35, "pspeed": 7.0, "dmg_mul": 1.15}},
	"sig": {"kind": "dash", "name": "Mordida de Rato", "mech": "multi", "hits": 3, "fx": "pizza"},
	"def": {"name": "Finta do Rato", "type": "evade"},
	"tr": {
		"name": "Rato Esfomeado",
		"aura": "pasta",
		"col": Color(1.0, 0.75, 0.25),
		"scale": 1.06,
		"spd": 1.15,
		"dmg": 1.2,
		"pose": "wild",
		"sp": "Mordida Tripla",
	},
	"ult": {"name": "Rodízio de Pizza", "fx": "pizza", "finish": "explode"},
	"combo": {"seq": ["punch", "kick", "kick_h"], "name": "Dale, Dale, Arriba"},
	"win": {"pose": "hop_punch", "fx": "pasta"},
	"react": true,
	"names": {"projectile": "Pizza Faminta", "dash": "Mordida de Rato"},
}
