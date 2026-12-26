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
	"speed": 3.34,
	"ritmo": 0.98,
	"power": 1.0,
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
	"n": [
		["Garra Dourada", {"fx": "slash"}],
		["Patada da Mata", {"kd": true, "fx": "slash"}],
		["Chute Felino", {"spd": 0.9, "fx": "leaf"}],
		["Salto do Jaguar", {"over": true, "launch": true, "fx": "leaf"}],
	],
	"sig": {"kind": "dash", "name": "Bote do Rei", "mech": "pounce", "fx": "slash"},
	"def": {"name": "Instinto Dourado", "type": "counter"},
	"tr": {
		"name": "Rei da Mata",
		"aura": "leaf",
		"col": Color(1.0, 0.78, 0.2),
		"scale": 1.12,
		"spd": 1.2,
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
