extends RefCounted
## GALO TURBO — O Estiloso
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "GALO TURBO",
	"title": "O Estiloso",
	"height": 1.85,
	"face": 1,
	"bio": "Galo de óculos escuros, colete jeans e tênis de marca. Faz tudo com estilo, inclusive bater.",
	"style": "Rápido e provocador, adora combos curtos.",
	"color": Color(0.95, 0.15, 0.2),
	"speed": 3.6,
	"power": 1.03,
	"specials": {
		"projectile": "Joinha Explosivo",
		"spin": "Turbo Giro",
		"sweep": "Rasteira Turbo",
		"dash": "Arrancada Turbo",
		"super": "Modo Turbo",
	},
	"win_quotes": ["Joinha pra mim!", "Estilo é tudo, parceiro.", "Turbo ligado, adversário desligado."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "rapido"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "star", "color": Color(1.0, 0.2, 0.2), "motion": "spread"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.04, "lean": 2.0, "guard": 0.5, "bounce": 1.1, "swag": 0.7, "v": "point", "d": "head_shake"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Joinha", {"fx": "star"}],
		["Soco Estiloso", {"hits": 2, "fx": "star"}],
		["Chute de Marca", {"spd": 0.85, "fx": "star"}],
		["Turbo Kick", {"lunge": 0.35, "kd": true, "fx": "wind"}],
	],
	"sig": {"kind": "dash", "name": "Arrancada Turbo", "mech": "multi", "hits": 3, "fx": "star"},
	"def": {"name": "Pose de Óculos", "type": "teleport"},
	"tr": {
		"name": "Modo Turbo",
		"aura": "star",
		"col": Color(1.0, 0.25, 0.25),
		"scale": 1.06,
		"spd": 1.4,
		"dmg": 1.1,
		"pose": "wild",
		"sp": "Turbo Giro Total",
	},
	"ult": {"name": "Show Turbo", "fx": "star", "finish": "launch"},
	"combo": {
		"seq": ["kick", "punch", "punch", "kick_h"],
		"name": "Estilo Livre",
	},
	"win": {"pose": "point", "fx": "star"},
	"names": {"super": "Show Turbo"},
}
