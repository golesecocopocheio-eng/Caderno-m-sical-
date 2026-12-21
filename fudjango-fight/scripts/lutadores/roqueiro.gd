extends RefCounted
## PORCO ARANHA — O Grito do Rock
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "PORCO ARANHA",
	"title": "O Grito do Rock",
	"height": 1.75,
	"face": -1,
	"bio": "Porco cantor de bandana vermelha, corrente da paz e tênis vermelhos. Vive no palco e luta no ritmo da música, com o microfone na mão.",
	"style": "Imprevisível: gritos que empurram e chutes de tênis pesados.",
	"color": Color(0.9, 0.2, 0.15),
	"speed": 3.4,
	"power": 1.162,
	"specials": {
		"projectile": "Canto Hipnótico",
		"spin": "Microfone Giratório",
		"sweep": "Rasteira do Pogo",
		"dash": "Mosh Pit",
		"super": "Show de Encerramento",
	},
	"win_quotes": ["Rock and roll, bebê!", "Mais um sucesso!", "Valeu, galera! Boa noite!"],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "imprevisivel"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "hypno", "color": Color(0.85, 0.3, 1.0), "motion": "straight", "sing": true, "hypno": true}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.04, "lean": -4.0, "guard": 0.2, "bounce": 1.0, "swag": 1.0, "v": "rock", "d": "slump", "descanso": {"b": [-0.22, -0.85]}}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Microfonada", {"fx": "note"}],
		["Grito no Ouvido", {"stun": 0.5, "fx": "ring"}],
		["Chute de Palco", {"fx": "star"}],
		["Mosh", {"lunge": 0.35, "kd": true, "fx": "note"}],
	],
	"sig": {"kind": "spin", "name": "Microfone Giratório", "mech": "hypno", "fx": "note"},
	"def": {"name": "Microfonia", "type": "reflect"},
	"tr": {
		"name": "Porco Aranha no Palco",
		"aura": "sound",
		"col": Color(0.85, 0.3, 1.0),
		"scale": 1.1,
		"spd": 1.1,
		"dmg": 1.2,
		"pose": "wild",
		"sp": "Bis Hipnótico",
		"sp_mech": "hypno",
	},
	"ult": {"name": "Show de Encerramento", "fx": "note", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch_h", "punch"],
		"name": "Refrão",
	},
	"win": {"pose": "rock", "fx": "note"},
}
