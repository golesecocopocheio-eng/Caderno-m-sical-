extends RefCounted
## ALEXANDRE — O Grande entre os Grandes
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "ALEXANDRE",
	"title": "O Grande entre os Grandes",
	"height": 1.85,
	"face": 1,
	"bio": "Homem maduro de cabelão grisalho jogado para trás, camisa preta aberta, bermuda cargo com garrafas nos bolsos, colar e pulseiras. Carismático, provocador e engraçado: luta sorrindo e sempre tem uma piada pronta.",
	"style": "Briga de boteco com charme: socos curtos, agarrões, garrafada e a energia dourada do CHATGPT.",
	"color": Color(1.0, 0.78, 0.2),
	"speed": 3.19,
	"ritmo": 0.94,
	"power": 1.0,
	"specials": {
		"projectile": "CHATGPT!",
		"spin": "Giro da Bermuda",
		"sweep": "Rasteira de Bermuda",
		"dash": "Abraço do Grande",
		"super": "Saideira Lendária",
	},
	"win_quotes": [
		"Calma, calma... o grande aqui sou eu.",
		"CHAT! CHATGPT! Nem precisou de mais nada!",
		"A próxima rodada é por minha conta!",
	],
	"voice": "alexandre",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "orb", "color": Color(1.0, 0.82, 0.25), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {
	"stance": 0.03,
	"lean": 0.0,
	"guard": 0.3,
	"bounce": 0.35,
	"swag": 0.35,
	"base": 0.95,
	"v": "hair",
	"d": "dizzy_hair",
	"hair": true,
	"proud_run": true,
	"mao_fixa": "b",   # a mão da cerveja não atravessa o corpo; quem golpeia é a outra
}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Soco Direto", {"spd": 0.9, "fx": "spark"}],
		["Agarrão do Grande", {"throw": true, "reach": -0.3, "spd": 1.1, "anim": "grab", "fx": "star"}],
		["Chute Frontal", {"push": 1.35, "fx": "spark"}],
		[
			"Garrafada",
			{"stun": 0.6, "anim": "bottle", "limb": "hand_n", "reach": -0.2, "fx": "glass", "sound": "bottle"},
		],
	],
	"extra": {"lk": "Chute Baixo", "el": "Cotovelada", "kn": "Joelhada", "cp": "Gancho de Baixo"},
	"remap": {"projectile": "burst"},
	"sig": {"kind": "dash", "name": "Abraço do Grande", "mech": "grab", "fx": "star"},
	"def": {"name": "Charme Irresistível", "type": "counter"},
	"tr": {
		"name": "Modo Lenda Dourada",
		"aura": "star",
		"col": Color(1.0, 0.8, 0.25),
		"scale": 1.08,
		"spd": 1.15,
		"pose": "tall",
		"sp": "Abraço Dourado",
	},
	"ult": {"name": "Saideira Lendária", "fx": "coin", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch", "kick"],
		"name": "Três Doses",
	},
	"win": {"pose": "hair", "fx": "coin"},
	"names": {"burst": "CHATGPT!"},
	"shout": "CHAT! CHATGPT! CHAAAAT!",
}
