extends RefCounted
## PUMA FURIOSA — A Caçadora
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "PUMA FURIOSA",
	"title": "A Caçadora",
	"height": 1.8,
	"face": 1,
	"bio": "Puma de top preto e camisa amarrada na cintura. Caçadora paciente: estuda a presa e ataca na hora certa.",
	"style": "Rápida e agressiva, pressiona sem dar descanso.",
	"color": Color(0.85, 0.55, 0.2),
	"speed": 3.5,
	"power": 0.855,
	"specials": {
		"projectile": "Garra Certeira",
		"spin": "Giro da Caçadora",
		"sweep": "Rasteira Felina",
		"dash": "Salto da Puma",
		"super": "Caçada Final",
	},
	"win_quotes": ["Presa fácil.", "A caçada terminou.", "Ninguém foge de mim."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "claw", "color": Color(1.0, 0.5, 0.2), "motion": "spread"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.09, "lean": 9.0, "guard": 0.7, "bounce": 0.8, "swag": 0.4, "v": "kick_pose", "d": "kneel", "soco_tras": -32.0}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Garra Rápida", {"spd": 0.85, "fx": "slash"}],
		["Golpe da Caçadora", {"stun": 0.35, "fx": "slash"}],
		["Chute Silencioso", {"fx": "wind"}],
		["Bote Alto", {"over": true, "kd": true, "fx": "slash"}],
	],
	"sig": {"kind": "dash", "name": "Salto da Puma", "mech": "pounce", "fx": "slash"},
	"def": {"name": "Olho da Caçadora", "type": "counter"},
	"tr": {
		"name": "Puma Selvagem",
		"aura": "claws",
		"col": Color(1.0, 0.55, 0.2),
		"scale": 1.08,
		"spd": 1.3,
		"dmg": 1.15,
		"pose": "low",
		"sp": "Caça Relâmpago",
	},
	"ult": {"name": "Caçada Final", "fx": "slash", "finish": "slam"},
	"combo": {
		"seq": ["punch", "punch_h", "kick", "kick_h"],
		"name": "Rastro de Caça",
	},
	"win": {"pose": "kick_pose", "fx": "slash"},
}
