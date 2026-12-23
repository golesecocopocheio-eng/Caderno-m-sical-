extends RefCounted
## SANKA BRUNELLI — Boas Vibrações
## Rosto da foto do Sanka (gorro listrado, óculos escuros, brinco), corpo do desenho "boas vibrações":
## camisa verde, calça jeans e botas pretas (arte montada por tools/sanka_monta.py).
## Bartender mixologista, dono do Clandestino e compositor: luta no ritmo do violão.
## Rascunho para o Sanka aprovar: poderes, frase e voz ainda podem mudar.

const INFO := {
	"name": "SANKA",
	"title": "Boas Vibrações",
	"height": 1.8,
	"face": 1,
	"bio": "Sanka Brunelli: bartender mixologista, dono do bar Clandestino em Morro de São Paulo e compositor. Gorro na cabeça, óculos escuros e violão nas costas: luta no ritmo das boas vibrações.",
	"style": "Ginga de quem toca e serve: golpes no compasso, ondas de som do violão e um drinque que reanima.",
	"color": Color(0.35, 0.8, 0.3),
	"speed": 3.3,
	"power": 1.12,
	"specials": {
		"projectile": "Acorde das Boas Vibrações",
		"spin": "Giro do Violão",
		"sweep": "Rasteira de Bota",
		"dash": "Entrada do Clandestino",
		"super": "Show no Clandestino",
	},
	"win_quotes": [
		"Boas vibrações, irmão!",
		"No Clandestino a música não para!",
		"Um acorde e você dormiu.",
	],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: onda de som verde e amarela
const PODER := {"shape": "orb", "color": Color(0.55, 0.9, 0.3), "motion": "wave"}

## postura: parado relaxado, braços soltos (mesmo corpo de base do Kelvin)
const POSTURA := {"stance": 0.04, "lean": 2.0, "guard": 0.6, "bounce": 0.5, "swag": 0.45, "v": "point", "d": "head_shake",
	"bio": true}

const KIT := {
	"n": [
		["Soco no Compasso", {"spd": 0.85, "fx": "note"}],
		["Chute de Bota", {"push": 1.3, "fx": "spark"}],
		["Passo de Reggae", {"fx": "peace"}],
		["Violada", {"kd": true, "fx": "note"}],
	],
	"sig": {"kind": "sweep", "name": "Onda das Boas Vibrações", "mech": "wave", "fx": "ring"},
	"def": {"name": "Ginga Tranquila", "type": "counter"},
	"tr": {
		"name": "Modo Boas Vibrações",
		"aura": "sound",
		"col": Color(0.5, 0.9, 0.3),
		"scale": 1.06,
		"spd": 1.15,
		"dmg": 1.15,
		"pose": "tall",
		"sp": "Acorde Hipnótico",
	},
	"ult": {"name": "Show no Clandestino", "fx": "note", "finish": "launch"},
	"combo": {
		"seq": ["punch", "kick", "punch", "kick_h"],
		"name": "Batida Roots",
	},
	"win": {"pose": "point", "fx": "note"},
	"shout": "BOAS VIBRAÇÕES!",
}
