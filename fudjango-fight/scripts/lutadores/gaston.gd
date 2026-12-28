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
	"capa_so_forma": true,     # arte nova (24/12/2026): a capa já vem pintada; a que balança fica só no Rato Poderoso
	"bio": "De máscara de rato, capa vermelha, cabelo cacheado e barba, o Gaston é forte, ligeirinho, provocador e imprevisível. Quando a fome bate, ele chama a Pizza Faminta.",
	"style": "Imprevisível: finta, provoca, morde e manda pizza gigante na cara do adversário.",
	"color": Color(0.95, 0.55, 0.15),
	"speed": 3.9,
	"power": 1.257,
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

## corpo reto, braços sempre para baixo ao lado do corpo (também na defesa); só saem no soco, que estica
## reto para a frente ("soco_reto") e volta
const POSTURA := {"stance": 0.004, "lean": 0.0, "guard": 0.0, "base": 1.0, "bounce": 0.6, "swag": 0.2, "v": "hop_punch", "d": "head_shake", "guarda": {"f": [0.297, -0.975], "b": [-0.297, -0.975]}, "alcance": 1.03, "soco_reto": true,
	"braco_tras_atras": true}   # 5.10.30: braço de trás passa por trás da camiseta (sem buraco no peito)

const KIT := {
	## poderes de comando próprios (scripts/fichas/gaston.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "ga_queijo", "volta": "ga_cauda", "frente": "ga_patins", "baixo": "ga_bueiro", "tras": "ga_ratoeira"},
	"cpu_cmds": {"perto": ["ga_cauda", "ga_patins", "ga_bueiro"], "meio": ["ga_patins", "ga_bueiro", "ga_ratoeira", "ga_cauda"], "longe": ["ga_queijo", "ga_bueiro", "ga_ratoeira"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Invasão dos Ratos", "cena": "invasao_ratos"}, "tras": {"name": "Entrega Expressa", "cena": "entrega_expressa"}},
	"n": [
		["Tapa de Rato", {"spd": 0.85, "fx": "spark"}],
		["Cabeçada da Máscara", {"stun": 0.45, "reach": -0.15, "fx": "star"}],
		["Chute de Chinelo", {"push": 1.3, "fx": "spark"}],
		["Voadora Muchacho", {"launch": true, "lunge": 0.4, "fx": "rock"}],
	],
	"spc": {
		"ga_queijo": {"name": "Queijo Bumerangue", "fx": "pasta", "cmd": "↓↘→ + SP", "desc": "o queijo vai girando e volta"},
		"ga_cauda": {"name": "Chicote de Cauda Duplo", "fx": "rock", "cmd": "↓↙← + SP", "desc": "duas chicotadas"},
		"ga_patins": {"name": "Patins de Queijo", "fx": "pasta", "cmd": "→→ + SP", "desc": "vem de patins e atropela"},
		"ga_bueiro": {"name": "Bueiro Surpresa", "fx": "rock", "cmd": "↓↓ + SP", "desc": "a tampa do bueiro voa debaixo do adversário"},
		"ga_ratoeira": {"name": "Ratoeira", "fx": "star", "cmd": "←→ + SP", "desc": "prende de longe e puxa"},
		"projectile": {"fx": "pizza", "psize": 1.35, "pspeed": 7.0, "dmg_mul": 1.15},
	},
	"sig": {"kind": "dash", "name": "Mordida de Rato", "mech": "multi", "hits": 3, "fx": "pizza"},
	"def": {"name": "Finta do Rato", "type": "evade"},
	## RATO PODEROSO: fica gigante e musculoso, com mordida, investida, golpes de cauda e combos próprios.
	## "¡Dale, dale! ¡Ahora van a conocer al verdadero ratón!"
	"tr": {
		"name": "Rato Poderoso",
		## corpo próprio (tools/gaston_rato.py): tronco largo, pelo cinza e cauda; rosto e máscara iguais
		"arte": "gaston_rato",
		"anim": {"p1": "mordida", "hp": "investida", "k1": "rabada_baixa", "k2": "rabada_alta",
			"dash": "mordida", "sweep": "rabada_baixa", "spin": "rabada_alta"},
		"aura": "pasta",
		"col": Color(0.85, 0.65, 0.45),
		"scale": 1.25,
		"spd": 1.12,
		"dmg": 1.3,
		"pose": "wild",
		"sp": "Mordida do Rato Poderoso",
		"names": {"projectile": "Pizza Gigante", "spin": "Chicote de Cauda", "sweep": "Rabada Rasteira"},
	},
	## golpes do rato gigante (A, B, X, Y)
	"tr_n": [
		["Mordida", {"limb": "head", "drain": 6.0, "fx": "star"}],
		["Investida do Rato", {"lunge": 0.5, "kd": true, "dmg": 1.15, "fx": "rock"}],
		["Rabada", {"limb": "cauda", "low": true, "kd": true, "reach": 0.25, "fx": "spark"}],
		["Chicote de Cauda", {"limb": "cauda", "launch": true, "hits": 2, "reach": 0.3, "fx": "rock"}],
	],
	"spc_tr": {
		"spin": {"mech": "multi", "hits": 3, "fx": "rock", "dmg_mul": 1.2, "reach": 0.3},
		"sweep": {"fx": "rock", "dmg_mul": 1.15},
	},

	"ult": {"name": "Rodízio de Pizza", "fx": "pizza", "finish": "explode"},
	"combo": {"seq": ["punch", "kick", "kick_h"], "name": "Dale, Dale, Arriba"},
	"win": {"pose": "hop_punch", "fx": "pasta"},
	"react": true,
	"names": {"projectile": "Pizza Faminta", "dash": "Mordida de Rato"},
}
