extends RefCounted
## KELVIN SANTANA — O Barman do Clandestino
## Arte oficial: boné preto, bigode e cavanhaque, camiseta preta, bermuda preta com listras cinza, corpo atlético e tênis (arte de 27/12/2026).
## Superpoderes: COQUETELEIRA HUMANA (prende, sacode e serve), SHAKE DUPLO e SEQUÊNCIA DE GARRAFADAS.

const INFO := {
	"name": "KELVIN",
	"title": "O Barman do Clandestino",
	"height": 2.02,   # mais alto que o Mathias (pedido do Sanka, 27/12/2026); alcance e força não mudam
	"face": 1,
	"bio": "Barman clássico do bar Clandestino: boné preto, camiseta preta e braços fortes de tanto sacudir coqueteleira. Mistura, serve e faz a festa.",
	"style": "Mão rápida de barman: sacudidas duplas, garrafas voando e a coqueteleira que prende o adversário.",
	"color": Color(0.95, 0.8, 0.2),
	"speed": 3.0,
	"power": 0.942,
	"specials": {
		"projectile": "Sequência de Garrafadas",
		"spin": "Shake Duplo",
		"sweep": "Taça Martini",
		"dash": "Coqueteleira Humana",
		"super": "O Último Drink da Casa",
	},
	"win_quotes": [
		"Mistura, serve e faz a festa!",
		"Esse drinque saiu batido, hein?",
		"No Clandestino a saideira é por minha conta.",
	],
	"voice": "whoosh",
}

const ESTILO := "pesado"

## Sequência de Garrafadas: três garrafas arremessadas de uma vez
const PODER := {"shape": "img:garrafa_verde", "color": Color(0.3, 0.75, 0.3), "motion": "spread"}

const POSTURA := {"stance": 0.04, "lean": 4.0, "guard": 1.0, "bounce": 0.6, "swag": 0.3, "v": "bow", "d": "hands_knees",
	## parado: braços como no desenho (o barman relaxado da referência); sem guarda cruzada
	## biomecânica de luta: o corpo participa dos golpes (ver FighterModel._bio)
	"bio": true,
	## parado na postura da arte: pernas abertas e firmes, como desenhado
	"base": 1.0,
	## arte nova (27/12/2026, três vistas do Sanka): de frente, braços soltos, punhos fechados e as duas mãos livres
	"sem_descanso": true}

const KIT := {
	"n": [
		["Jab do Balcão", {"spd": 0.85, "fx": "spark"}],
		["Garrafada", {"stun": 0.55, "anim": "bottle", "limb": "hand_n", "reach": -0.2, "fx": "vidro", "sound": "bottle"}],
		["Chute de Chinelo", {"push": 1.3, "fx": "spark"}],
		["Joelhada Atlética", {"launch": true, "fx": "rock"}],
	],
	"spc": {
		"projectile": {"fx": "vidro"},
		## Shake Duplo: dois golpes rápidos e sincronizados
		"spin": {"mech": "multi", "hits": 2, "fx": "splash", "dmg_mul": 1.25, "name": "Shake Duplo"},
		## Taça Martini: a taça voa em curva e deixa o adversário tonto (hipnotizado) 1,2 s
		"sweep": {"mech": "shot", "pshape": "img:martini", "pmotion": "arc", "pcolor": Color(0.95, 0.85, 0.45), "hypno": true, "fx": "vidro", "dmg_mul": 0.75, "low": false, "knockdown": false, "name": "Taça Martini"},
		## poderes de comando (27/12/2026, scripts/barman_fx.gd); os quatro de cima continuam nos mesmos botões
		"kv_fogo": {"name": "Drink Flamejante", "fx": "fire", "cmd": "↓↘→ + SP", "desc": "acende o drink e lança uma onda de fogo"},
		"kv_tornado": {"name": "Tornado de Coqueteleira", "fx": "splash", "cmd": "↓↙← + SP", "desc": "golpes giratórios e joga para trás"},
		"kv_escorrega": {"name": "Escorregão do Balcão", "fx": "rock", "cmd": "→→ + SP", "desc": "rasteira deslizando e joelhada"},
		"kv_gelo": {"name": "Chuva de Gelo", "fx": "gelo", "cmd": "↓↓ + SP", "desc": "cubos de gelo que deixam o adversário lento"},
		"kv_malabar": {"name": "Malabarismo Mortal", "fx": "vidro", "cmd": "←→ + SP", "desc": "duas garrafadas, a segunda derruba"},
	},
	"cmds": {"meia": "kv_fogo", "volta": "kv_tornado", "frente": "kv_escorrega", "baixo": "kv_gelo", "tras": "kv_malabar"},
	"cpu_cmds": {"perto": ["kv_tornado", "kv_escorrega"], "meio": ["kv_escorrega", "kv_malabar", "kv_fogo"], "longe": ["kv_fogo", "kv_gelo", "kv_malabar"]},
	## Coqueteleira Humana: avança, prende o adversário na coqueteleira, sacode 1,8 s e serve
	"sig": {"kind": "dash", "name": "Coqueteleira Humana", "mech": "", "cap": "coqueteleira", "cap_t": 1.8, "cap_dmg": 70.0, "fx": "splash", "dmg_mul": 0.45},
	"def": {"name": "Balcão Blindado", "type": "armor"},
	"tr": {
		"name": "Barman Lendário",
		"aura": "star",
		"col": Color(1.0, 0.85, 0.3),
		"scale": 1.07,
		"spd": 1.12,
		"dmg": 1.22,
		"pose": "tall",
		"sp": "Coqueteleira Dupla",
	},
	"ult": {"name": "O Último Drink da Casa", "fx": "vidro", "finish": "explode"},
	## três supremos com cena própria (ver Apoio.CENAS), escolhidos pela direção junto com o ULT. O dano é o mesmo do
	## supremo de todos: ULT = O Último Drink da Casa, → + ULT = Super Coqueteleira Humana, ← + ULT = Drinque da Casa
	"apoio": {"golpe": "super", "cena": "ultimo_drink", "escala": 0.5},
	"ults": {
		"frente": {"name": "Super Coqueteleira Humana", "cena": "coqueteleira_humana"},
		"tras": {"name": "Drinque da Casa", "cena": "drinque_gigante"},
	},
	## a recarga de fúria (segurar TRF) é beber da garrafa: a mão da frente leva a garrafa à boca
	"carga_bebe": true,
	"combo": {"seq": ["punch", "punch_h", "punch_h"], "name": "Sequência de Garrafadas"},
	"win": {"pose": "bow", "fx": "bubble"},
	"react": true,
	"names": {"projectile": "Sequência de Garrafadas", "spin": "Shake Duplo", "dash": "Coqueteleira Humana", "sweep": "Taça Martini"},
}
