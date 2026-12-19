extends RefCounted
## NAJA VENENOSA — O Golpe Mortal
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "NAJA VENENOSA",
	"title": "O Golpe Mortal",
	"height": 1.9,
	"face": 1,
	"bio": "Naja de armadura verde e preta, com garras e língua de veneno. Um único golpe certo é tudo que ela precisa.",
	"style": "Rápida e traiçoeira, golpes longos e venenosos.",
	"color": Color(0.35, 0.65, 0.2),
	"speed": 3.4,
	"power": 0.9,
	"specials": {
		"projectile": "Cuspe Venenoso",
		"spin": "Serpente Giratória",
		"sweep": "Rasteira Mortal",
		"dash": "Bote Mortal",
		"super": "Veneno Supremo",
	},
	"win_quotes": ["Um golpe. Só precisava de um.", "Ssss... o veneno venceu.", "Não confie em uma naja."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "venom", "color": Color(0.3, 0.9, 0.2), "motion": "spread"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.05, "lean": 5.0, "guard": 0.6, "bounce": 0.4, "swag": 1.2, "v": "sway", "d": "kneel"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Presa Verde", {"spd": 0.8, "fx": "venom"}],
		["Veneno no Golpe", {"drain": 10, "stun": 0.3, "fx": "venom"}],
		["Rasteira Mortal", {"low": true, "fx": "venom"}],
		["Bote Mortal", {"lunge": 0.3, "kd": true, "fx": "venom"}],
	],
	"sig": {"kind": "spin", "name": "Serpente Giratória", "mech": "stun", "fx": "venom"},
	"def": {"name": "Capuz Aberto", "type": "counter"},
	"tr": {
		"name": "Naja Imperial",
		"aura": "venom",
		"col": Color(0.35, 0.95, 0.25),
		"scale": 1.1,
		"spd": 1.15,
		"dmg": 1.25,
		"pose": "tall",
		"sp": "Nuvem Tóxica",
		"sp_mech": "drain",
	},
	"ult": {"name": "Veneno Supremo", "fx": "venom", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch", "punch_h"],
		"name": "Três Presas",
	},
	"win": {"pose": "sway", "fx": "venom"},
}
