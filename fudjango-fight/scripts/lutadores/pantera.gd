extends RefCounted
## LINDA PANTERA — A Felina Veloz
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "LINDA PANTERA",
	"title": "A Felina Veloz",
	"height": 1.8,
	"face": 1,
	"bio": "Lutadora de cabelos longos, faixa vermelha na testa e argolas douradas. Rápida como um raio e elegante até na hora do golpe.",
	"style": "Muito rápida, chutes altos e combos longos.",
	"color": Color(0.9, 0.2, 0.25),
	"speed": 3.85,
	"ritmo": 0.92,
	"power": 1.0,
	"specials": {
		"projectile": "Beijo Felino",
		"spin": "Pirueta da Pantera",
		"sweep": "Rasteira Elegante",
		"dash": "Pulo da Gata",
		"super": "Dança Mortal",
	},
	"win_quotes": ["Linda e perigosa, querido.", "Nem viu de onde veio, né?", "Elegância também derruba."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "heart", "color": Color(1.0, 0.25, 0.45), "motion": "wave"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.06, "lean": 3.0, "guard": 0.6, "bounce": 0.9, "swag": 0.9, "v": "dance", "d": "sit", "soco_tras": -32.0}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Unhada Elegante", {"spd": 0.85, "fx": "heart"}],
		["Giro de Argola", {"hits": 2, "fx": "star"}],
		["Chute Pantera", {"fx": "heart"}],
		["Meia-Lua", {"launch": true, "reach": 0.2, "fx": "star"}],
	],
	"sig": {"kind": "spin", "name": "Pirueta da Pantera", "mech": "multi", "hits": 4, "fx": "heart"},
	"def": {"name": "Passo de Gata", "type": "evade"},
	"tr": {
		"name": "Pantera Escarlate",
		"aura": "heart",
		"col": Color(1.0, 0.25, 0.45),
		"scale": 1.06,
		"spd": 1.3,
		"pose": "tall",
		"sp": "Valsa Mortal",
	},
	"ult": {"name": "Dança Mortal", "fx": "heart", "finish": "spin"},
	"combo": {
		"seq": ["kick", "punch", "kick", "punch_h"],
		"name": "Passo Duplo",
	},
	"win": {"pose": "dance", "fx": "heart"},
}
