extends RefCounted
## GALO DE OURO — O Campeão da Roça
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "GALO DE OURO",
	"title": "O Campeão da Roça",
	"height": 1.85,
	"face": 1,
	"bio": "Galo de crista vermelha, faixa de campeão e calça com chamas. Nunca perdeu uma rinha na roça e não pretende começar agora.",
	"style": "Lutador marcial clássico: socos rápidos e chutes de fogo.",
	"color": Color(0.95, 0.3, 0.1),
	"speed": 3.2,
	"power": 1.146,
	"specials": {
		"projectile": "Bicada de Fogo",
		"spin": "Asa Giratória",
		"sweep": "Esporão Rasteiro",
		"dash": "Voo do Campeão",
		"super": "Galo de Ouro Supremo",
	},
	"win_quotes": ["Có-có-ricó! Mais uma vitória!", "Campeão é campeão.", "A roça tem dono."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "fire", "color": Color(1.0, 0.45, 0.05), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.08, "lean": 5.0, "guard": 0.8, "bounce": 0.6, "swag": 0.2, "v": "flex", "d": "hands_knees"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Bicada de Fogo", {"spd": 0.85, "fx": "fire"}],
		["Asa de Ouro", {"hits": 2, "fx": "feather"}],
		["Esporada", {"fx": "fire"}],
		["Voo do Campeão", {"over": true, "launch": true, "fx": "fire"}],
	],
	"sig": {"kind": "spin", "name": "Redemoinho de Fogo", "mech": "multi", "hits": 4, "fx": "fire"},
	"def": {"name": "Penas Brasa", "type": "thorns"},
	"tr": {
		"name": "Fênix da Roça",
		"aura": "flame",
		"col": Color(1.0, 0.5, 0.05),
		"scale": 1.12,
		"spd": 1.2,
		"dmg": 1.25,
		"pose": "tall",
		"sp": "Asa Flamejante",
	},
	"ult": {"name": "Galo de Ouro Supremo", "fx": "fire", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch_h", "kick_h"],
		"name": "Rinha de Ouro",
	},
	"win": {"pose": "flex", "fx": "fire"},
}
