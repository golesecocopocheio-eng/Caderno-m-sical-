extends RefCounted
## RATO NEON — O Vilão das Sombras
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "RATO NEON",
	"title": "O Vilão das Sombras",
	"height": 1.95,
	"face": 1,
	"bio": "Rato sombrio de olhos que brilham como neon. Vive nos becos da cidade e roubou o Sino Sagrado da Vila do Sertão. Rápido, cruel e cheio de truques.",
	"style": "Ataques velozes com garras e cauda; foge e contra-ataca.",
	"color": Color(0.2, 0.85, 1.0),
	"speed": 3.6,
	"power": 1.124,
	"specials": {
		"projectile": "Olho de Neon",
		"spin": "Cauda Chicote",
		"sweep": "Garras Rasteiras",
		"dash": "Bote das Sombras",
		"super": "Apagão Neon",
	},
	"win_quotes": ["Nas sombras, eu sempre venço.", "O sino é meu, gatinho.", "Ninguém escapa do brilho do neon."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "imprevisivel"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "laser", "color": Color(0.2, 1.0, 0.9), "motion": "beam"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.05, "lean": 6.0, "guard": 0.2, "bounce": 0.4, "swag": 0.6, "v": "flex", "d": "kneel"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Garra Neon", {"fx": "neon"}],
		["Choque Neon", {"stun": 0.5, "fx": "neon"}],
		["Cauda Chicote", {"reach": 0.45, "fx": "neon"}],
		["Bote das Sombras", {"over": true, "lunge": 0.25, "fx": "neon"}],
	],
	"sig": {"kind": "spin", "name": "Dreno Neon", "mech": "drain", "fx": "neon"},
	"def": {"name": "Sombra Fugidia", "type": "phase"},
	"tr": {
		"name": "Rato Neon Sombrio",
		"aura": "neon",
		"col": Color(0.2, 1.0, 0.9),
		"scale": 1.1,
		"spd": 1.25,
		"dmg": 1.15,
		"pose": "low",
		"sp": "Curto-Circuito",
	},
	"ult": {"name": "Apagão Neon", "fx": "neon", "finish": "explode"},
	"combo": {
		"seq": ["kick", "punch", "kick_h"],
		"name": "Beco Escuro",
	},
	"win": {"pose": "flex", "fx": "neon"},
}
