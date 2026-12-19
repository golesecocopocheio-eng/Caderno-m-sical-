extends RefCounted
## GASTÃO — Ligeirinho
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "GASTÃO",
	"title": "Ligeirinho",
	"height": 1.6,
	"face": 1,
	"bio": "O mais rápido do sertão. Jaqueta verde de corrida, luvas pretas e tênis nos pés. Quando você pisca, ele já bateu três vezes.",
	"style": "Velocidade máxima: golpes fracos, mas muitos e sem parar.",
	"color": Color(0.9, 0.15, 0.15),
	"speed": 4.3,
	"power": 1.178,
	"specials": {
		"projectile": "Poeira Ligeira",
		"spin": "Furacão de Tênis",
		"sweep": "Rasteira Relâmpago",
		"dash": "Arrancada do Gastão",
		"super": "Mil Patadas por Segundo",
	},
	"win_quotes": [
		"Rápido demais pra tu, hein?",
		"Já tô em casa, e tu ainda no chão!",
		"Ligeirinho não perde corrida nem briga!",
	],
	"voice": "meow",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "rapido"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "bolt", "color": Color(0.5, 1.0, 0.3), "motion": "beam"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {
	"stance": 0.06,
	"lean": 6.0,
	"guard": 0.8,
	"bounce": 1.2,
	"swag": 0.2,
	"v": "hop_punch",
	"d": "hands_knees",
	"dodgy": true,
}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Jab Ligeirinho", {"spd": 0.65, "dmg": 0.85, "fx": "wind"}],
		["Soco Turbinado", {"hits": 3, "dmg": 0.55, "fx": "wind"}],
		["Chute de Tênis", {"spd": 0.8, "fx": "spark"}],
		["Voadora", {"lunge": 0.45, "kd": true, "fx": "wind"}],
	],
	"sig": {"kind": "dash", "name": "Arrancada do Gastão", "mech": "teleport", "fx": "wind"},
	"def": {"name": "Piscou, Sumiu", "type": "teleport"},
	"tr": {
		"name": "Modo Ventania",
		"aura": "wind",
		"col": Color(0.55, 1.0, 0.35),
		"scale": 1.05,
		"spd": 1.45,
		"dmg": 1.05,
		"pose": "low",
		"sp": "Ciclone Ligeiro",
	},
	"ult": {"name": "Mil Patadas por Segundo", "fx": "wind", "finish": "launch"},
	"combo": {
		"seq": ["punch", "punch", "punch", "kick"],
		"name": "Corrida Maluca",
	},
	"win": {"pose": "hop_punch", "fx": "wind"},
}
