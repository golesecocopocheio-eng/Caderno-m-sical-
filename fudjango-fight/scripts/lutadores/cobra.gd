extends RefCounted
## COBRA REAL — A Rainha do Bote
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "COBRA REAL",
	"title": "A Rainha do Bote",
	"height": 1.95,
	"face": 1,
	"bio": "Cobra dourada de capuz aberto, armadura de couro e olhar hipnótico. Espera o momento certo para dar o bote.",
	"style": "Ataques longos e traiçoeiros, pune quem erra.",
	"color": Color(0.85, 0.65, 0.2),
	"speed": 3.2,
	"power": 1.045,
	"specials": {
		"projectile": "Cuspe de Veneno",
		"spin": "Espiral Dourada",
		"sweep": "Bote Rasteiro",
		"dash": "Bote Real",
		"super": "Abraço da Serpente",
	},
	"win_quotes": ["Sssss... perdeu.", "O veneno já está agindo.", "Ninguém escapa do bote real."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "venom", "color": Color(0.6, 1.0, 0.1), "motion": "arc"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.04, "lean": 4.0, "guard": 0.5, "bounce": 0.3, "swag": 1.2, "v": "sway", "d": "kneel"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Picada Dourada", {"spd": 0.8, "fx": "venom"}],
		["Bote Real", {"stun": 0.4, "fx": "venom"}],
		["Cauda Rasteira", {"low": true, "reach": 0.3, "fx": "venom"}],
		["Abraço da Cauda", {"pull": true, "kd": true, "fx": "venom"}],
	],
	"sig": {"kind": "dash", "name": "Bote Hipnótico", "mech": "hypno", "fx": "venom"},
	"def": {"name": "Escama Dourada", "type": "reflect"},
	"tr": {
		"name": "Rainha Serpente",
		"aura": "venom",
		"col": Color(0.95, 0.8, 0.2),
		"scale": 1.1,
		"spd": 1.15,
		"dmg": 1.2,
		"pose": "tall",
		"sp": "Olhar da Rainha",
		"sp_mech": "hypno",
	},
	"ult": {"name": "Abraço da Serpente", "fx": "venom", "finish": "spin"},
	"combo": {
		"seq": ["punch", "kick", "punch_h"],
		"name": "Espiral Real",
	},
	"win": {"pose": "sway", "fx": "venom"},
}
