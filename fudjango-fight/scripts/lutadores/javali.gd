extends RefCounted
## JAVALI FURIOSO — A Fera de Couro
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "JAVALI FURIOSO",
	"title": "A Fera de Couro",
	"height": 1.9,
	"face": 1,
	"bio": "Javali de presas afiadas, moicano e armadura de couro com tachas. Quando fica com raiva, ninguém segura.",
	"style": "Avanços brutais e muita resistência.",
	"color": Color(0.55, 0.3, 0.2),
	"speed": 2.7,
	"power": 0.949,
	"specials": {
		"projectile": "Bufada Selvagem",
		"spin": "Presas Giratórias",
		"sweep": "Fuçada Rasteira",
		"dash": "Investida do Javali",
		"super": "Estouro da Manada",
	},
	"win_quotes": ["Saiu da frente tarde demais.", "Fúria pura!", "Javali não recua."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "rock", "color": Color(0.5, 0.35, 0.25), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"alcance": 1.020, "stance": 0.09, "lean": 12.0, "guard": 0.5, "bounce": 0.3, "swag": 0.3, "v": "chest_beat", "d": "slump"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Fuçada", {"push": 1.4, "fx": "rock"}],
		["Presa Afiada", {"kd": true, "dmg": 1.1, "fx": "slash"}],
		["Coice Selvagem", {"armor": true, "fx": "rock"}],
		["Investida Curta", {"lunge": 0.4, "armor": true, "kd": true, "fx": "rock"}],
	],
	"sig": {"kind": "dash", "name": "Investida do Javali", "mech": "grab", "fx": "rock"},
	"def": {"name": "Couro Grosso", "type": "armor"},
	"tr": {
		"name": "Fera Enfurecida",
		"aura": "flame",
		"col": Color(0.9, 0.3, 0.15),
		"scale": 1.14,
		"spd": 1.1,
		"dmg": 1.3,
		"armor": true,
		"pose": "heavy",
		"sp": "Estouro Selvagem",
	},
	"ult": {"name": "Estouro da Manada", "fx": "rock", "finish": "slam"},
	"combo": {
		"seq": ["kick", "punch", "punch_h"],
		"name": "Chiqueiro",
	},
	"win": {"pose": "chest_beat", "fx": "rock"},
}
