extends RefCounted
## MACACO MANÉ — O Atirador
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "MACACO MANÉ",
	"title": "O Atirador",
	"height": 1.6,
	"face": -1,
	"bio": "Macaco de boné para trás, óculos escuros e cordão de ouro. Pequeno, rápido e não para de zoar o adversário.",
	"style": "Muito rápido e acrobático, golpes fracos mas sem parar.",
	"color": Color(0.95, 0.8, 0.15),
	"speed": 3.8,
	"power": 0.958,
	"specials": {
		"projectile": "Banana Certeira",
		"spin": "Cambalhota Maluca",
		"sweep": "Rasteira do Mané",
		"dash": "Pulo de Galho",
		"super": "Zoeira Total",
	},
	"win_quotes": ["Ô mané, foi mal!", "Rapidinho, rapidinho!", "Hahaha! Caiu feito jaca!"],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "rapido"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "banana", "color": Color(1.0, 0.9, 0.2), "motion": "boomerang"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {
	"alcance": 0.620,
	"stance": 0.07,
	"lean": 7.0,
	"guard": 0.6,
	"bounce": 1.4,
	"swag": 0.6,
	"v": "hop_punch",
	"d": "head_shake",
	"dodgy": true,
}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_macaco_meia", "volta": "pd_macaco_volta", "frente": "pd_macaco_frente", "baixo": "pd_macaco_baixo", "tras": "pd_macaco_tras"},
	"cpu_cmds": {"perto": ["pd_macaco_volta", "pd_macaco_frente", "pd_macaco_baixo"], "meio": ["pd_macaco_frente", "pd_macaco_volta", "pd_macaco_baixo", "pd_macaco_tras"], "longe": ["pd_macaco_meia", "pd_macaco_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Chuva de Bananas; ← + ULT = Cacho Gigante
	"ults": {"frente": {"name": "Chuva de Bananas", "cena": "pd_seq"}, "tras": {"name": "Cacho Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_macaco_meia": {"name": "Casca de Banana", "fx": "star", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_macaco_volta": {"name": "Coco Bumerangue", "fx": "star", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_macaco_frente": {"name": "Cipó Voador", "fx": "star", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_macaco_baixo": {"name": "Pulo do Galho", "fx": "star", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_macaco_tras": {"name": "Sumiu no Mato", "fx": "star", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Tapinha Zoeiro", {"spd": 0.7, "dmg": 0.85, "fx": "star"}],
		["Cascudo", {"stun": 0.3, "fx": "star"}],
		["Chute de Galho", {"fx": "leaf"}],
		["Cambalhota", {"over": true, "launch": true, "fx": "leaf"}],
	],
	"sig": {"kind": "dash", "name": "Pulo de Galho", "mech": "teleport", "fx": "leaf"},
	"def": {"name": "Casca de Banana", "type": "evade"},
	"tr": {
		"name": "Macaco Maluco",
		"aura": "leaf",
		"col": Color(1.0, 0.9, 0.2),
		"scale": 1.05,
		"spd": 1.35,
		"dmg": 1.1,
		"pose": "wild",
		"sp": "Chuva de Bananas",
	},
	"ult": {"name": "Zoeira Total", "fx": "star", "finish": "spin"},
	"combo": {
		"seq": ["punch", "punch", "kick", "kick"],
		"name": "Macacada",
	},
	"win": {"pose": "hop_punch", "fx": "leaf"},
}
