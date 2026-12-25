extends RefCounted
## ONÇA NEGRA — A Fúria da Selva
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "ONÇA NEGRA",
	"title": "A Fúria da Selva",
	"height": 1.95,
	"face": 1,
	"bio": "Onça pintada de colar de dentes e cinto de couro. Rainha da selva, ataca com fúria quando defende seu território.",
	"style": "Agressiva: pressão constante e garras pesadas.",
	"color": Color(0.85, 0.6, 0.15),
	"speed": 3.3,
	"power": 1.065,
	"specials": {
		"projectile": "Rugido Selvagem",
		"spin": "Garra Furacão",
		"sweep": "Rasteira da Onça",
		"dash": "Bote da Onça",
		"super": "Fúria da Selva",
	},
	"win_quotes": ["A selva tem rainha!", "Ninguém pisa no meu território.", "Garra afiada, luta resolvida."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "roar", "color": Color(1.0, 0.7, 0.2), "motion": "beam"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"alcance": 0.970, "stance": 0.1, "lean": 10.0, "guard": 0.5, "bounce": 0.7, "swag": 0.3, "v": "howl", "d": "kneel"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Unha da Onça", {"fx": "slash"}],
		["Rugido no Ouvido", {"stun": 0.5, "fx": "ring"}],
		["Chute Pintado", {"fx": "slash"}],
		["Salto Feroz", {"over": true, "kd": true, "lunge": 0.25, "fx": "slash"}],
	],
	"sig": {"kind": "spin", "name": "Garra Furacão", "mech": "multi", "hits": 4, "fx": "slash"},
	"def": {"name": "Território", "type": "thorns"},
	"tr": {
		"name": "Onça Ancestral",
		"aura": "claws",
		"col": Color(0.95, 0.7, 0.2),
		"scale": 1.12,
		"spd": 1.2,
		"dmg": 1.25,
		"pose": "wild",
		"sp": "Rugido Ancestral",
	},
	"ult": {"name": "Rainha da Selva", "fx": "slash", "finish": "slam"},
	"combo": {
		"seq": ["punch", "punch", "kick", "kick_h"],
		"name": "Pintas",
	},
	"win": {"pose": "howl", "fx": "slash"},
	"names": {"super": "Rainha da Selva"},
}
