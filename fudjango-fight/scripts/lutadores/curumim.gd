extends RefCounted
## CURUMIM — Cara de Rato
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "CURUMIM",
	"title": "Cara de Rato",
	"height": 1.6,
	"face": 1,
	"bio": "Rato roqueiro de dreads, gorro e camisa nas cores do reggae, símbolo da paz no peito e guitarra vermelha na mão. Ligeiro e debochado: toca, canta e bate no ritmo.",
	"style": "Muito rápido, pulos e golpes curtos. Ataca com a guitarra e com ondas de som.",
	"color": Color(0.95, 0.55, 0.15),
	"speed": 3.8,
	"power": 1.092,
	"specials": {
		"projectile": "Cantoria do Curumim",
		"spin": "Pião da Feira",
		"sweep": "Rabada de Rato",
		"dash": "Carreira Ligeira",
		"super": "Arrastão do Curumim",
	},
	"win_quotes": ["Hihihi! Nem me viu passar!", "Rato pequeno, estrago grande!", "Cara de rato, mas quem caiu foi tu!"],
	"voice": "meow",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "rapido"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "note", "color": Color(1.0, 0.85, 0.2), "motion": "wave", "sing": true}

## postura e personalidade da animação (FighterModel)
const POSTURA := {
	"stance": 0.05,
	"lean": 4.0,
	"guard": 0.9,
	"bounce": 1.3,
	"swag": 0.2,
	"v": "point",
	"d": "head_shake",
	"dodgy": true,
}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Palhetada", {"spd": 0.85, "fx": "note"}],
		["Guitarrada", {"kd": true, "fx": "note"}],
		["Passo de Reggae", {"fx": "peace"}],
		["Riff Rasteiro", {"low": true, "reach": 0.25, "fx": "note"}],
	],
	"sig": {"kind": "sweep", "name": "Onda Sonora", "mech": "wave", "fx": "ring"},
	"def": {"name": "Acorde Defensivo", "type": "reflect"},
	"tr": {
		"name": "Rato Rockstar",
		"aura": "sound",
		"col": Color(1.0, 0.88, 0.25),
		"scale": 1.08,
		"spd": 1.2,
		"dmg": 1.15,
		"pose": "wild",
		"sp": "Solo Hipnótico",
		"sp_mech": "hypno",
	},
	"ult": {"name": "Arrastão do Curumim", "fx": "note", "finish": "launch"},
	"combo": {
		"seq": ["punch", "kick", "punch", "kick_h"],
		"name": "Ritmo Roots",
	},
	"win": {"pose": "point", "fx": "note"},
}
