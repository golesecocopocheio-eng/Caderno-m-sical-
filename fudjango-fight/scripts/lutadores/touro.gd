extends RefCounted
## TOURO BRAVO — Força do Sertão
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "TOURO BRAVO",
	"title": "Força do Sertão",
	"height": 2.0,
	"face": 1,
	"bio": "Touro musculoso de colete vermelho e chifres afiados. A força do sertão em pessoa: quando avança, derruba tudo.",
	"style": "Muito forte e resistente; investidas devastadoras.",
	"color": Color(0.85, 0.15, 0.1),
	"speed": 2.6,
	"power": 1.021,
	"specials": {
		"projectile": "Bufo de Fogo",
		"spin": "Chifrada Giratória",
		"sweep": "Pisada do Sertão",
		"dash": "Investida do Touro",
		"super": "Estouro da Boiada",
	},
	"win_quotes": ["Força do sertão, meu filho!", "Bateu de frente com o touro? Caiu.", "Muuuu... ganhei!"],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "fire", "color": Color(1.0, 0.25, 0.05), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"alcance": 0.775, "stance": 0.08, "lean": 11.0, "guard": 0.6, "bounce": 0.2, "swag": 0.3, "v": "chest_beat", "d": "slump",
	"deitado_desenho": ["b"]}   # 5.10.30: caído, o braço de trás fica dobrado como no desenho (sem mancha rosa)

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Murro de Arado", {"push": 1.4, "fx": "rock"}],
		["Chifrada", {"kd": true, "dmg": 1.15, "armor": true, "fx": "fire"}],
		["Pisada", {"low": true, "fx": "rock"}],
		["Coice do Sertão", {"launch": true, "fx": "fire"}],
	],
	"sig": {"kind": "dash", "name": "Investida do Touro", "mech": "grab", "fx": "fire"},
	"def": {"name": "Pele de Couro", "type": "armor"},
	"tr": {
		"name": "Touro em Chamas",
		"aura": "flame",
		"col": Color(1.0, 0.25, 0.05),
		"scale": 1.15,
		"spd": 1.05,
		"dmg": 1.35,
		"armor": true,
		"pose": "heavy",
		"sp": "Chifre de Fogo",
	},
	"ult": {"name": "Estouro da Boiada", "fx": "fire", "finish": "slam"},
	"combo": {
		"seq": ["kick", "punch_h", "kick", "kick_h"],
		"name": "Rodeio",
	},
	"win": {"pose": "chest_beat", "fx": "fire"},
}
