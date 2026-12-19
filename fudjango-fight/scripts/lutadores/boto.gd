extends RefCounted
## BOTO DA BAHIA — O Malandro do Mar
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "BOTO DA BAHIA",
	"title": "O Malandro do Mar",
	"height": 1.95,
	"face": 1,
	"bio": "Boto risonho de camisa florida, bermuda jeans e corrente de ouro. Rei das praias da Bahia, luta sorrindo.",
	"style": "Golpes de impacto e muito jogo de cintura.",
	"color": Color(0.35, 0.55, 0.95),
	"speed": 3.0,
	"power": 1.263,
	"specials": {
		"projectile": "Jato d'Água",
		"spin": "Onda Giratória",
		"sweep": "Rabada do Mar",
		"dash": "Mergulho do Boto",
		"super": "Maremoto Baiano",
	},
	"win_quotes": ["Ô, meu rei, devagar!", "Na Bahia é assim, visse?", "O mar tá pra peixe... e pra boto!"],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "bubble", "color": Color(0.4, 0.8, 1.0), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.03, "lean": -3.0, "guard": 0.3, "bounce": 0.6, "swag": 1.0, "v": "dance", "d": "sit"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Tapa de Nadadeira", {"push": 1.3, "fx": "bubble"}],
		["Cabeçada Risonha", {"stun": 0.35, "fx": "bubble"}],
		["Rabada Baiana", {"reach": 0.3, "fx": "splash"}],
		["Onda de Bermuda", {"kd": true, "fx": "bubble"}],
	],
	"sig": {"kind": "sweep", "name": "Ressaca", "mech": "pull", "fx": "bubble"},
	"def": {"name": "Bolha Protetora", "type": "heal"},
	"tr": {
		"name": "Boto Encantado",
		"aura": "water",
		"col": Color(0.4, 0.8, 1.0),
		"scale": 1.1,
		"spd": 1.1,
		"dmg": 1.2,
		"pose": "float",
		"sp": "Redemoinho do Mar",
	},
	"ult": {"name": "Maremoto Baiano", "fx": "bubble", "finish": "spin"},
	"combo": {
		"seq": ["kick", "kick_h", "punch_h"],
		"name": "Maré Alta",
	},
	"win": {"pose": "dance", "fx": "bubble"},
}
