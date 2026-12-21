extends RefCounted
## FUDJANGO — O Gato do Sertão
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "FUDJANGO",
	"title": "O Gato do Sertão",
	"height": 1.8,
	"face": -1,
	"bio": "Gato pirata tigrado de olhos verdes, chapéu de pirata com estrelas, colete vermelho rasgado, faixa vermelha na cintura e garras afiadas. Corajoso, engraçado e irreverente: briga com as unhas e com piada na ponta da língua.",
	"style": "Briga de rua sertaneja: rápido, acrobático e cheio de malandragem.",
	"color": Color(0.85, 0.12, 0.08),
	"speed": 3.3,
	"power": 1.134,
	"specials": {
		"projectile": "Patada do Sertão",
		"spin": "Giro das Botas",
		"sweep": "Rabo Relâmpago",
		"dash": "Investida do Cangaceiro",
		"super": "Fúria de Fudjango",
	},
	"win_quotes": [
		"Miau! Volte quando aprender a brigar, visse?",
		"Sete vidas e nenhuma gasta hoje!",
		"Arretado demais pra você, cabra!",
	],
	"voice": "meow",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "slashes", "color": Color(1.0, 0.6, 0.12), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
## "descanso": o braço desenhado erguido fica em posição natural parado
const POSTURA := {"stance": 0.09, "lean": 8.0, "guard": 0.6, "bounce": 1.1, "swag": 0.3, "v": "spin", "d": "kneel", "descanso": {"b": [0.12, -0.9]}}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Arranhão Ligeiro", {"spd": 0.85, "fx": "slash"}],
		["Patada Dupla", {"hits": 2, "fx": "slash"}],
		["Chute de Bota", {"lunge": 0.12, "fx": "spark"}],
		["Rabo Chicote", {"launch": true, "reach": 0.2, "fx": "slash"}],
	],
	"sig": {"kind": "dash", "name": "Investida Felina", "mech": "multi", "hits": 3, "fx": "slash"},
	"spc": {
		"spin": {"name": "Garras Cruzadas", "mech": "cross", "fx": "cross"},
	},
	"names": {"projectile": "Cortes de Energia", "spin": "Garras Cruzadas", "dash": "Investida Felina"},
	"claw_trail": true,
	"react": true,
	"def": {"name": "Sete Vidas", "type": "evade"},
	"tr": {
		"name": "Gato Guerreiro",
		"aura": "claws",
		"col": Color(1.0, 0.62, 0.08),
		"scale": 1.12,
		"spd": 1.25,
		"dmg": 1.15,
		"pose": "low",
		"sp": "Garras Gigantes",
	},
	"tr2": {
		"name": "Fudjango Supremo",
		"aura": "claws",
		"col": Color(0.92, 0.95, 1.0),
		"scale": 1.16,
		"spd": 1.4,
		"dmg": 1.35,
		"pose": "low",
		"sp": "Garras Supremas",
		"stripes": 1.0,
	},
	"ult": {"name": "Fúria de Fudjango", "fx": "cross", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch", "kick_h"],
		"name": "Miado Relâmpago",
	},
	"win": {"pose": "spin", "fx": "slash"},
}
