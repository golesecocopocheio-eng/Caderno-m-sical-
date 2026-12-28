extends RefCounted
## JAGUAR BRAVO — O Rei da Mata
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "JAGUAR BRAVO",
	"title": "O Rei da Mata",
	"height": 1.95,
	"face": 1,
	"bio": "Jaguar de pelagem dourada, colar de contas e luvas pretas. Protege a mata e não foge de briga nenhuma.",
	"style": "Equilíbrio entre força e velocidade, com garras certeiras.",
	"color": Color(0.95, 0.75, 0.15),
	"speed": 3.3,
	"power": 1.044,
	"specials": {
		"projectile": "Rugido da Mata",
		"spin": "Garra Giratória",
		"sweep": "Bote Rasteiro",
		"dash": "Salto do Jaguar",
		"super": "Fúria da Selva",
	},
	"win_quotes": ["A mata é minha casa!", "Rugi e você caiu.", "Na selva, o mais forte manda."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "claw", "color": Color(1.0, 0.8, 0.2), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.1, "lean": 9.0, "guard": 0.5, "bounce": 0.7, "swag": 0.2, "v": "kick_pose", "d": "hands_knees"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando próprios (scripts/fichas/jaguar.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "ja_abacaxi", "volta": "ja_cipo", "frente": "ja_tronco", "baixo": "ja_raiz", "tras": "ja_planta"},
	"cpu_cmds": {"perto": ["ja_tronco", "ja_cipo", "ja_tronco", "ja_cipo"], "meio": ["ja_tronco", "ja_planta", "ja_tronco", "ja_cipo"], "longe": ["ja_abacaxi", "ja_planta", "ja_abacaxi"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Templo do Jaguar", "cena": "templo_jaguar"}, "tras": {"name": "Cachoeira da Mata", "cena": "cachoeira_mata"}},
	"n": [
		["Garra Dourada", {"fx": "slash"}],
		["Patada da Mata", {"kd": true, "fx": "slash"}],
		["Chute Felino", {"spd": 0.9, "fx": "leaf"}],
		["Salto do Jaguar", {"over": true, "launch": true, "fx": "leaf"}],
	],
	"spc": {
		"ja_abacaxi": {"name": "Abacaxi Bravo", "fx": "leaf", "cmd": "↓↘→ + SP", "desc": "um abacaxi vai quicando"},
		"ja_cipo": {"name": "Cipó Duplo", "fx": "leaf", "cmd": "↓↙← + SP", "desc": "duas chicotadas de cipó"},
		"ja_tronco": {"name": "Tronco Rolante", "fx": "rock", "cmd": "→→ + SP", "desc": "vem em cima do tronco e atropela"},
		"ja_raiz": {"name": "Raiz Viva", "fx": "rock", "cmd": "↓↓ + SP", "desc": "as raízes sobem do chão e jogam para o alto"},
		"ja_planta": {"name": "Planta Faminta", "fx": "leaf", "cmd": "←→ + SP", "desc": "morde de longe e puxa"},
	},
	"sig": {"kind": "dash", "name": "Bote do Rei", "mech": "pounce", "fx": "slash"},
	"def": {"name": "Instinto Dourado", "type": "counter"},
	"tr": {
		"name": "Rei da Mata",
		"aura": "leaf",
		"col": Color(1.0, 0.78, 0.2),
		"scale": 1.12,
		"spd": 1.2,
		"dmg": 1.2,
		"pose": "low",
		"sp": "Salto Real",
	},
	"ult": {"name": "Fúria da Selva Dourada", "fx": "leaf", "finish": "slam"},
	"combo": {
		"seq": ["punch", "kick", "kick_h"],
		"name": "Trilha da Mata",
	},
	"win": {"pose": "kick_pose", "fx": "leaf"},
}
