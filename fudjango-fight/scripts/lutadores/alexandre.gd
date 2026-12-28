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
	"speed": 3.1,
	"power": 1.105,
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
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_alexandre_meia", "volta": "pd_alexandre_volta", "frente": "pd_alexandre_frente", "baixo": "pd_alexandre_baixo", "tras": "pd_alexandre_tras"},
	"cpu_cmds": {"perto": ["pd_alexandre_volta", "pd_alexandre_frente", "pd_alexandre_baixo"], "meio": ["pd_alexandre_frente", "pd_alexandre_volta", "pd_alexandre_baixo", "pd_alexandre_tras"], "longe": ["pd_alexandre_meia", "pd_alexandre_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Rodada por Conta da Casa; ← + ULT = Troféu Gigante
	"ults": {"frente": {"name": "Rodada por Conta da Casa", "cena": "pd_seq"}, "tras": {"name": "Troféu Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_alexandre_meia": {"name": "Garrafa do Bolso", "fx": "coin", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_alexandre_volta": {"name": "Colar Vai e Volta", "fx": "coin", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_alexandre_frente": {"name": "Corrida de Bermuda", "fx": "coin", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_alexandre_baixo": {"name": "Pisão do Grande", "fx": "coin", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_alexandre_tras": {"name": "Piada e Sumiço", "fx": "coin", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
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
		"dmg": 1.2,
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
