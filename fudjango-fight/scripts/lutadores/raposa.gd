extends RefCounted
## RAPOSA ASTUTA — A Esperta
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "RAPOSA ASTUTA",
	"title": "A Esperta",
	"height": 1.85,
	"face": 1,
	"bio": "Raposa de moletom verde e luvas pretas. Mais esperta que forte: engana, desvia e acerta onde dói.",
	"style": "Truques e contra-ataques; difícil de acertar.",
	"color": Color(0.3, 0.75, 0.3),
	"speed": 3.4,
	"power": 0.944,
	"specials": {
		"projectile": "Truque da Raposa",
		"spin": "Rabo Giratório",
		"sweep": "Rasteira Esperta",
		"dash": "Bote Astuto",
		"super": "Golpe de Mestre",
	},
	"win_quotes": ["Esperteza vence força.", "Caiu no meu truque!", "Pensou que ia me pegar?"],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "foxfire", "color": Color(0.3, 0.6, 1.0), "motion": "wave"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {
	"stance": 0.05,
	"lean": 3.0,
	"guard": 0.8,
	"bounce": 0.7,
	"swag": 0.5,
	"v": "bow",
	"d": "hands_knees",
	"dodgy": true,
}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando próprios (scripts/fichas/raposa.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "ra_cartas", "volta": "ra_placa", "frente": "ra_patinete", "baixo": "ra_surpresa", "tras": "ra_alvo"},
	"cpu_cmds": {"perto": ["ra_placa", "ra_patinete", "ra_surpresa", "ra_placa"], "meio": ["ra_patinete", "ra_surpresa", "ra_placa"], "longe": ["ra_cartas", "ra_surpresa"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Três Copos", "cena": "tres_copos"}, "tras": {"name": "Efeito Dominó", "cena": "efeito_domino"}},
	"n": [
		["Finta", {"spd": 0.8, "fx": "neon"}],
		["Golpe Esperto", {"stun": 0.4, "fx": "neon"}],
		["Rasteira Astuta", {"low": true, "fx": "wind"}],
		["Rabo Ilusório", {"over": true, "reach": 0.25, "fx": "neon"}],
	],
	"spc": {
		"ra_cartas": {"name": "Cartas Marcadas", "fx": "neon", "cmd": "↓↘→ + SP", "desc": "três cartas, uma atrás da outra"},
		"ra_placa": {"name": "Placa de Aviso", "fx": "star", "cmd": "↓↙← + SP", "desc": "duas placadas"},
		"ra_patinete": {"name": "Patinete Neon", "fx": "neon", "cmd": "→→ + SP", "desc": "vem de patinete e atropela"},
		"ra_surpresa": {"name": "Caixa-Surpresa", "fx": "star", "cmd": "↓↓ + SP", "desc": "o boneco de mola salta do chão e joga para o alto"},
		"ra_alvo": {"name": "Alvo Falso", "fx": "neon", "cmd": "←→ + SP", "desc": "espera o golpe no alvo e responde"},
	},
	"sig": {"kind": "dash", "name": "Bote Astuto", "mech": "teleport", "fx": "neon"},
	"def": {"name": "Ilusão", "type": "teleport"},
	"tr": {
		"name": "Raposa de Nove Caudas",
		"aura": "foxfire",
		"col": Color(0.35, 0.6, 1.0),
		"scale": 1.08,
		"spd": 1.25,
		"dmg": 1.15,
		"pose": "float",
		"sp": "Fogo-Fátuo",
	},
	"ult": {"name": "Golpe de Mestre", "fx": "neon", "finish": "explode"},
	"combo": {
		"seq": ["kick", "punch", "punch", "punch_h"],
		"name": "Truque Triplo",
	},
	"win": {"pose": "bow", "fx": "neon"},
}
