extends RefCounted
## GORILA DO MORRO — O Peso-Pesado
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "GORILA DO MORRO",
	"title": "O Peso-Pesado",
	"height": 2.05,
	"face": 1,
	"bio": "Gigante de óculos escuros, colete de couro e correntes de ouro. Manda no morro e resolve tudo na base da força.",
	"style": "Lento, mas cada soco tira muita vida.",
	"color": Color(0.35, 0.3, 0.3),
	"speed": 2.5,
	"power": 1.024,
	"specials": {
		"projectile": "Soco Sísmico",
		"spin": "Braços de Pilão",
		"sweep": "Pisão do Morro",
		"dash": "Avalanche",
		"super": "Terremoto do Morro",
	},
	"win_quotes": ["No morro, quem manda sou eu.", "Pesado demais pra você.", "Volta quando crescer."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "rock", "color": Color(0.6, 0.45, 0.3), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.08, "lean": 10.0, "guard": 0.4, "bounce": 0.2, "swag": 0.5, "v": "chest_beat", "d": "slump"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Tapa de Pilão", {"push": 1.3, "fx": "rock"}],
		["Martelada", {"kd": true, "armor": true, "dmg": 1.15, "fx": "rock"}],
		["Pisão", {"low": true, "fx": "rock"}],
		["Joelhada do Morro", {"launch": true, "armor": true, "fx": "rock"}],
	],
	"sig": {"kind": "sweep", "name": "Terremoto Local", "mech": "wave", "fx": "rock"},
	"def": {"name": "Peito de Aço", "type": "armor"},
	"tr": {
		"name": "Rei do Morro",
		"aura": "rock",
		"col": Color(0.85, 0.65, 0.35),
		"scale": 1.15,
		"spd": 0.95,
		"dmg": 1.35,
		"armor": true,
		"pose": "heavy",
		"sp": "Avalanche do Morro",
	},
	"ult": {"name": "Terremoto do Morro", "fx": "rock", "finish": "slam"},
	"combo": {
		"seq": ["punch", "punch_h", "punch_h", "kick_h"],
		"name": "Demolição",
	},
	"win": {"pose": "chest_beat", "fx": "rock"},
}
