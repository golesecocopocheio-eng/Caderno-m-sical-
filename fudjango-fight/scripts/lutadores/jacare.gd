extends RefCounted
## JACARÉ ZÉ — O Implacável
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "JACARÉ ZÉ",
	"title": "O Implacável",
	"height": 1.95,
	"face": 1,
	"bio": "Jacaré de boné, colete de couro e calça camuflada. Fica de braços cruzados esperando você errar.",
	"style": "Paciente e pesado: mordidas devastadoras.",
	"color": Color(0.4, 0.65, 0.25),
	"speed": 2.6,
	"power": 1.151,
	"specials": {
		"projectile": "Bocada d'Água",
		"spin": "Giro da Morte",
		"sweep": "Rabada do Pântano",
		"dash": "Bote do Jacaré",
		"super": "Mandíbula de Aço",
	},
	"win_quotes": ["Calma... eu espero.", "O rio é meu território.", "Implacável, já dizia o nome."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "wave", "color": Color(0.3, 0.7, 0.5), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.06, "lean": 5.0, "guard": 0.6, "bounce": 0.1, "swag": 0.3, "v": "flex", "d": "slump"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando próprios (scripts/fichas/jacare.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "jc_lama", "volta": "jc_tora", "frente": "jc_barco", "baixo": "jc_coturnos", "tras": "jc_couro"},
	"cpu_cmds": {"perto": ["jc_tora", "jc_barco", "jc_coturnos", "jc_tora"], "meio": ["jc_barco", "jc_coturnos", "jc_tora"], "longe": ["jc_lama", "jc_coturnos"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Tanque do Pântano", "cena": "tanque_pantano"}, "tras": {"name": "Rio de Jacarés", "cena": "rio_jacares"}},
	"n": [
		["Braço Cruzado", {"armor": true, "fx": "splash"}],
		["Mordida de Aço", {"stun": 0.55, "dmg": 1.1, "fx": "slash"}],
		["Rabada Baixa", {"low": true, "reach": 0.35, "fx": "splash"}],
		["Giro da Cauda", {"kd": true, "fx": "splash"}],
	],
	"spc": {
		"jc_lama": {"name": "Bola de Lama", "fx": "rock", "cmd": "↓↘→ + SP", "desc": "a lama deixa o adversário lento"},
		"jc_tora": {"name": "Tora do Pântano", "fx": "rock", "cmd": "↓↙← + SP", "desc": "duas pancadas com a tora"},
		"jc_barco": {"name": "Barco do Pântano", "fx": "splash", "cmd": "→→ + SP", "desc": "vem de barco e atropela"},
		"jc_coturnos": {"name": "Chuva de Coturnos", "fx": "star", "cmd": "↓↓ + SP", "desc": "três coturnos caem na cabeça"},
		"jc_couro": {"name": "Couro Duro", "fx": "star", "cmd": "←→ + SP", "desc": "espera o golpe no escudo e responde"},
	},
	"sig": {"kind": "spin", "name": "Giro da Morte", "mech": "grab", "fx": "splash"},
	"def": {"name": "Couro de Jacaré", "type": "thorns"},
	"tr": {
		"name": "Jacaré do Pântano",
		"aura": "water",
		"col": Color(0.3, 0.75, 0.45),
		"scale": 1.14,
		"spd": 1.0,
		"dmg": 1.3,
		"armor": true,
		"pose": "heavy",
		"sp": "Bocada Final",
	},
	"ult": {"name": "Mandíbula de Aço", "fx": "splash", "finish": "slam"},
	"combo": {
		"seq": ["kick", "punch_h", "punch_h"],
		"name": "Pântano",
	},
	"win": {"pose": "flex", "fx": "splash"},
}
