extends RefCounted
## LÉO LOBO — O Lobo de Jeans
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "LÉO LOBO",
	"title": "O Lobo de Jeans",
	"height": 1.95,
	"face": -1,
	"bio": "Cabelo black power cacheado, colete jeans com patas de lobo, luvas sem dedo e correntes. Fala pouco, uiva alto e ataca como um lobo. Dizem que nunca perdeu uma briga na lua cheia.",
	"style": "Ágil e feroz: garras, botes e uivos de lobo.",
	"color": Color(0.45, 0.5, 0.6),
	"speed": 2.7,
	"power": 0.859,
	"specials": {
		"projectile": "Uivo Sônico",
		"spin": "Garra Giratória",
		"sweep": "Bote do Lobo",
		"dash": "Carga da Alcateia",
		"super": "Noite de Lua Cheia",
	},
	"win_quotes": ["Auuuuu! A noite é minha.", "Gato bom é gato correndo.", "A alcateia agradece."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "ring", "color": Color(0.7, 0.8, 1.0), "motion": "wave"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.07, "lean": 5.0, "guard": 0.7, "bounce": 0.5, "swag": 0.1, "v": "howl", "d": "kneel",
	"cotovelo": {"f": "baixo"}, "pescoco_reto": true}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando próprios (scripts/fichas/leo.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "le_lua", "volta": "le_garras", "frente": "le_lobo", "baixo": "le_boca", "tras": "le_corrente"},
	"cpu_cmds": {"perto": ["le_garras", "le_lobo", "le_boca"], "meio": ["le_lobo", "le_boca", "le_corrente", "le_garras"], "longe": ["le_lua", "le_boca", "le_corrente"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Lobo Gigante", "cena": "lobo_gigante"}, "tras": {"name": "Lua no Chão", "cena": "lua_chao"}},
	"n": [
		["Soco de Corrente", {"reach": 0.15, "fx": "spark"}],
		["Mordida do Lobo", {"stun": 0.45, "drain": 8, "fx": "slash"}],
		["Coice de Lobo", {"push": 1.4, "fx": "rock"}],
		["Patada Uivante", {"kd": true, "fx": "ring"}],
	],
	"spc": {
		"le_lua": {"name": "Meia-Lua Cortante", "fx": "slash", "cmd": "↓↘→ + SP", "desc": "uma lua que cresce no caminho"},
		"le_garras": {"name": "Garras do Lobo", "fx": "slash", "cmd": "↓↙← + SP", "desc": "duas garradas rápidas"},
		"le_lobo": {"name": "Lobo Fantasma", "fx": "slash", "cmd": "→→ + SP", "desc": "vem montado no lobo e atropela"},
		"le_boca": {"name": "Mordida do Chão", "fx": "slash", "cmd": "↓↓ + SP", "desc": "uma boca de lobo sobe do chão e joga para o alto"},
		"le_corrente": {"name": "Corrente da Alcateia", "fx": "slash", "cmd": "←→ + SP", "desc": "prende de longe e puxa"},
	},
	"sig": {"kind": "dash", "name": "Carga da Alcateia", "mech": "grab", "fx": "slash"},
	"def": {"name": "Uivo de Alerta", "type": "counter"},
	"tr": {
		"name": "Lobo da Lua Cheia",
		"aura": "moon",
		"col": Color(0.65, 0.8, 1.0),
		"scale": 1.1,
		"spd": 1.2,
		"dmg": 1.2,
		"pose": "wild",
		"sp": "Fúria do Lobo",
	},
	"ult": {"name": "Noite de Lua Cheia", "fx": "ring", "finish": "slam"},
	"combo": {
		"seq": ["kick", "kick", "punch_h"],
		"name": "Matilha",
	},
	"win": {"pose": "howl", "fx": "ring"},
}
