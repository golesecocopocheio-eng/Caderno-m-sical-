extends RefCounted
## GALO BRAVO — O Mestre da Faixa Vermelha
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "GALO BRAVO",
	"title": "O Mestre da Faixa Vermelha",
	"height": 1.95,
	"face": 1,
	"bio": "Galo musculoso de quimono azul e faixa vermelha. Treinou anos no terreiro e domina a arte marcial do bico e da espora.",
	"style": "Lutador marcial pesado: socos firmes e contra-ataques.",
	"color": Color(0.85, 0.1, 0.1),
	"speed": 3.0,
	"power": 0.873,
	"specials": {
		"projectile": "Bicada de Energia",
		"spin": "Furacão de Penas",
		"sweep": "Esporão Baixo",
		"dash": "Investida do Galo",
		"super": "Canto do Mestre",
	},
	"win_quotes": ["Disciplina vence tudo.", "Có-có-ri-CÓ!", "Volte quando treinar mais."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "orb", "color": Color(1.0, 0.3, 0.2), "motion": "beam"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.09, "lean": 6.0, "guard": 0.9, "bounce": 0.4, "swag": 0.1, "v": "bow", "d": "kneel"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Bico Reto", {"spd": 0.85, "fx": "feather"}],
		["Palma do Mestre", {"push": 1.5, "kd": true, "fx": "ring"}],
		["Esporão Baixo", {"low": true, "fx": "feather"}],
		["Chute da Faixa", {"launch": true, "fx": "feather"}],
	],
	"sig": {"kind": "dash", "name": "Investida do Mestre", "mech": "uppercut", "fx": "feather"},
	"def": {"name": "Postura do Terreiro", "type": "counter"},
	"tr": {
		"name": "Mestre da Faixa Vermelha",
		"aura": "feather",
		"col": Color(1.0, 0.3, 0.2),
		"scale": 1.08,
		"spd": 1.2,
		"dmg": 1.2,
		"pose": "tall",
		"sp": "Furacão de Penas",
	},
	"ult": {"name": "Canto do Mestre", "fx": "feather", "finish": "launch"},
	"combo": {
		"seq": ["punch", "kick", "kick", "punch_h"],
		"name": "Kata do Terreiro",
	},
	"win": {"pose": "bow", "fx": "feather"},
}
