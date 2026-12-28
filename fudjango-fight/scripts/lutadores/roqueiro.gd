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
	## poderes de comando próprios (scripts/fichas/roqueiro.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pq_palhetas", "volta": "pq_guitarra", "frente": "pq_amp", "baixo": "pq_prato", "tras": "pq_teia"},
	"cpu_cmds": {"perto": ["pq_guitarra", "pq_amp", "pq_prato"], "meio": ["pq_amp", "pq_prato", "pq_teia", "pq_guitarra"], "longe": ["pq_palhetas", "pq_prato", "pq_teia"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Solo de Bateria", "cena": "solo_bateria"}, "tras": {"name": "Teia Gigante", "cena": "teia_gigante"}},
	"n": [
		["Microfonada", {"fx": "note"}],
		["Grito no Ouvido", {"stun": 0.5, "fx": "ring"}],
		["Chute de Palco", {"fx": "star"}],
		["Mosh", {"lunge": 0.35, "kd": true, "fx": "note"}],
	],
	"spc": {
		"pq_palhetas": {"name": "Rajada de Palhetas", "fx": "note", "cmd": "↓↘→ + SP", "desc": "três palhetas, uma atrás da outra"},
		"pq_guitarra": {"name": "Guitarrada", "fx": "note", "cmd": "↓↙← + SP", "desc": "duas pancadas com a guitarra"},
		"pq_amp": {"name": "Amplificador a Jato", "fx": "fire", "cmd": "→→ + SP", "desc": "vem em cima do amplificador e atropela"},
		"pq_prato": {"name": "Prato Surpresa", "fx": "star", "cmd": "↓↓ + SP", "desc": "o prato da bateria sobe do chão e joga para o alto"},
		"pq_teia": {"name": "Teia do Rock", "fx": "star", "cmd": "←→ + SP", "desc": "gruda de longe e puxa"},
	},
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
