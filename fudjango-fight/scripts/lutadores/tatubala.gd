extends RefCounted
## TATU BALA — A Velocidade
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "TATU BALA",
	"title": "A Velocidade",
	"height": 1.8,
	"face": 1,
	"bio": "Tatu de casca dura e roupa laranja. Vira uma bala quando enrola e ninguém consegue acompanhar.",
	"style": "Muito rápido; rola, foge e volta acertando.",
	"color": Color(0.85, 0.5, 0.2),
	"speed": 3.5,
	"power": 0.806,
	"specials": {
		"projectile": "Bala de Casca",
		"spin": "Rolamento Bala",
		"sweep": "Rasteira Rápida",
		"dash": "Disparo do Tatu",
		"super": "Tatu Bala Supremo",
	},
	"win_quotes": ["Rápido demais pra você!", "Pá! Pá! Pá! Acabou.", "Casca dura, perna ligeira."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "rapido"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "ball", "color": Color(0.9, 0.5, 0.2), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {
	"alcance": 0.937,
	"stance": 0.07,
	"lean": 8.0,
	"guard": 0.8,
	"bounce": 1.3,
	"swag": 0.2,
	"v": "spin",
	"d": "head_shake",
	"dodgy": true,
}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Soco de Casca", {"spd": 0.8, "fx": "spark"}],
		["Bala Curta", {"lunge": 0.3, "fx": "wind"}],
		["Chute Ligeiro", {"spd": 0.8, "fx": "wind"}],
		["Enrola e Bate", {"hits": 2, "kd": true, "fx": "rock"}],
	],
	"sig": {"kind": "dash", "name": "Disparo do Tatu", "mech": "multi", "hits": 4, "fx": "wind"},
	"def": {"name": "Enrolar", "type": "shell"},
	"tr": {
		"name": "Tatu Projétil",
		"aura": "wind",
		"col": Color(1.0, 0.55, 0.2),
		"scale": 1.06,
		"spd": 1.4,
		"dmg": 1.15,
		"pose": "low",
		"sp": "Ricochete",
	},
	"ult": {"name": "Tatu Bala Supremo", "fx": "wind", "finish": "spin"},
	"combo": {
		"seq": ["kick", "kick", "punch", "punch_h"],
		"name": "Rajada de Casca",
	},
	"win": {"pose": "spin", "fx": "wind"},
}
