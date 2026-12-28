extends RefCounted
## PORCO ARANHA — O Grito do Rock
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "PORCO ARANHA",
	"title": "O Grito do Rock",
	"height": 1.75,
	"face": -1,
	"bio": "Porco cantor de bandana vermelha, corrente da paz e tênis vermelhos. Vive no palco e luta no ritmo da música, com o microfone na mão.",
	"style": "Imprevisível: gritos que empurram e chutes de tênis pesados.",
	"color": Color(0.9, 0.2, 0.15),
	"speed": 3.4,
	"power": 1.223,
	"specials": {
		"projectile": "Canto Hipnótico",
		"spin": "Microfone Giratório",
		"sweep": "Rasteira do Pogo",
		"dash": "Mosh Pit",
		"super": "Show de Encerramento",
	},
	"win_quotes": ["Rock and roll, bebê!", "Mais um sucesso!", "Valeu, galera! Boa noite!"],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "imprevisivel"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "hypno", "color": Color(0.85, 0.3, 1.0), "motion": "straight", "sing": true, "hypno": true}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.04, "lean": -4.0, "guard": 0.2, "bounce": 1.0, "swag": 1.0, "v": "rock", "d": "slump", "descanso": {"b": [-0.5, -0.62]}}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_roqueiro_meia", "volta": "pd_roqueiro_volta", "frente": "pd_roqueiro_frente", "baixo": "pd_roqueiro_baixo", "tras": "pd_roqueiro_tras"},
	"cpu_cmds": {"perto": ["pd_roqueiro_volta", "pd_roqueiro_frente", "pd_roqueiro_baixo"], "meio": ["pd_roqueiro_frente", "pd_roqueiro_volta", "pd_roqueiro_baixo", "pd_roqueiro_tras"], "longe": ["pd_roqueiro_meia", "pd_roqueiro_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Roda Punk; ← + ULT = Amplificador Gigante
	"ults": {"frente": {"name": "Roda Punk", "cena": "pd_seq"}, "tras": {"name": "Amplificador Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_roqueiro_meia": {"name": "Grito Bala", "fx": "note", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_roqueiro_volta": {"name": "Microfone no Fio", "fx": "note", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_roqueiro_frente": {"name": "Mergulho do Palco", "fx": "note", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_roqueiro_baixo": {"name": "Bumbo no Chão", "fx": "note", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_roqueiro_tras": {"name": "Teia do Palco", "fx": "note", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Microfonada", {"fx": "note"}],
		["Grito no Ouvido", {"stun": 0.5, "fx": "ring"}],
		["Chute de Palco", {"fx": "star"}],
		["Mosh", {"lunge": 0.35, "kd": true, "fx": "note"}],
	],
	"sig": {"kind": "spin", "name": "Microfone Giratório", "mech": "hypno", "fx": "note"},
	"def": {"name": "Microfonia", "type": "reflect"},
	"tr": {
		"name": "Porco Aranha no Palco",
		"aura": "sound",
		"col": Color(0.85, 0.3, 1.0),
		"scale": 1.1,
		"spd": 1.1,
		"dmg": 1.2,
		"pose": "wild",
		"sp": "Bis Hipnótico",
		"sp_mech": "hypno",
	},
	"ult": {"name": "Show de Encerramento", "fx": "note", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch_h", "punch"],
		"name": "Refrão",
	},
	"win": {"pose": "rock", "fx": "note"},
}
