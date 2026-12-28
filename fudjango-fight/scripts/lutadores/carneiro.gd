extends RefCounted
## CARNEIRO ROOTS — A Paz na Luta
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "CARNEIRO ROOTS",
	"title": "A Paz na Luta",
	"height": 1.8,
	"face": 1,
	"bio": "Carneiro de chifres enrolados, gorro e poncho nas cores do reggae. Prega a paz, mas dá cabeçadas que derrubam qualquer um.",
	"style": "Calmo e resistente, cabeçadas fortíssimas.",
	"color": Color(0.2, 0.7, 0.3),
	"speed": 2.9,
	"power": 1.476,
	"specials": {
		"projectile": "Vibração Positiva",
		"spin": "Chifre Giratório",
		"sweep": "Rasteira Roots",
		"dash": "Cabeçada Roots",
		"super": "Paz e Pancada",
	},
	"win_quotes": ["Paz, amor e cabeçada.", "Relaxa, irmão... acabou.", "Na vibe, sempre."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "peace", "color": Color(0.2, 0.85, 0.3), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.04, "lean": 0.0, "guard": 0.4, "bounce": 0.5, "swag": 0.9, "v": "peace", "d": "sit"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_carneiro_meia", "volta": "pd_carneiro_volta", "frente": "pd_carneiro_frente", "baixo": "pd_carneiro_baixo", "tras": "pd_carneiro_tras"},
	"cpu_cmds": {"perto": ["pd_carneiro_volta", "pd_carneiro_frente", "pd_carneiro_baixo"], "meio": ["pd_carneiro_frente", "pd_carneiro_volta", "pd_carneiro_baixo", "pd_carneiro_tras"], "longe": ["pd_carneiro_meia", "pd_carneiro_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Vibração Total; ← + ULT = Novelo Gigante
	"ults": {"frente": {"name": "Vibração Total", "cena": "pd_seq"}, "tras": {"name": "Novelo Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_carneiro_meia": {"name": "Onda Positiva", "fx": "note", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_carneiro_volta": {"name": "Chifre Bumerangue", "fx": "note", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_carneiro_frente": {"name": "Cabeçada Corrida", "fx": "note", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_carneiro_baixo": {"name": "Pisada Roots", "fx": "note", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_carneiro_tras": {"name": "Fumaça Zen", "fx": "note", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Paz no Peito", {"push": 1.2, "fx": "peace"}],
		["Cabeçada Roots", {"kd": true, "dmg": 1.1, "fx": "peace"}],
		["Passo do Poncho", {"fx": "leaf"}],
		["Chifrada Alta", {"launch": true, "fx": "peace"}],
	],
	"sig": {"kind": "dash", "name": "Cabeçada Roots", "mech": "uppercut", "fx": "peace"},
	"def": {"name": "Vibração Boa", "type": "heal"},
	"tr": {
		"name": "Carneiro Zen",
		"aura": "peace",
		"col": Color(0.25, 0.85, 0.35),
		"scale": 1.1,
		"spd": 1.05,
		"dmg": 1.25,
		"armor": true,
		"pose": "tall",
		"sp": "Chifrada Cósmica",
	},
	"ult": {"name": "Paz e Pancada", "fx": "peace", "finish": "launch"},
	"combo": {
		"seq": ["kick", "kick_h", "punch"],
		"name": "Um Amor",
	},
	"win": {"pose": "peace", "fx": "peace"},
}
