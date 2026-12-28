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
	## poderes de comando próprios (scripts/fichas/carneiro.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "cr_novelo", "volta": "cr_cajado", "frente": "cr_nuvem", "baixo": "cr_cogumelo", "tras": "cr_paz"},
	"cpu_cmds": {"perto": ["cr_cajado", "cr_nuvem", "cr_cogumelo", "cr_cajado"], "meio": ["cr_nuvem", "cr_cogumelo", "cr_cajado"], "longe": ["cr_novelo", "cr_cogumelo"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Contando Carneirinhos", "cena": "carneirinhos"}, "tras": {"name": "Van da Paz", "cena": "van_paz"}},
	"n": [
		["Paz no Peito", {"push": 1.2, "fx": "peace"}],
		["Cabeçada Roots", {"kd": true, "dmg": 1.1, "fx": "peace"}],
		["Passo do Poncho", {"fx": "leaf"}],
		["Chifrada Alta", {"launch": true, "fx": "peace"}],
	],
	"spc": {
		"cr_novelo": {"name": "Novelo Rolante", "fx": "peace", "cmd": "↓↘→ + SP", "desc": "o novelo vai quicando e crescendo"},
		"cr_cajado": {"name": "Cajado Roots", "fx": "peace", "cmd": "↓↙← + SP", "desc": "duas pancadas com o cajado"},
		"cr_nuvem": {"name": "Nuvem de Lã", "fx": "wind", "cmd": "→→ + SP", "desc": "vem na nuvem e atropela"},
		"cr_cogumelo": {"name": "Cogumelo Mola", "fx": "peace", "cmd": "↓↓ + SP", "desc": "o cogumelo sobe do chão e joga para o alto"},
		"cr_paz": {"name": "Escudo da Paz", "fx": "peace", "cmd": "←→ + SP", "desc": "espera o golpe e responde"},
	},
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
