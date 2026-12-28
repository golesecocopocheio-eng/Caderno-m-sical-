extends RefCounted
## NIKOLOCO — O Cantoneiro do Barco Pirata
## Arte oficial: bandana preta de caveira, bigode e cavanhaque, camiseta preta de caveira,
## bermuda verde e preta, chinelo vermelho e tatuagem no braço. Sempre com a garrafa de Fernet Cola.
## Superpoderes: JATO DE FERNET COM COLA, GARRAFA APRISIONADORA e GARRAFA CONGELADA.

const INFO := {
	"name": "NIKOLOCO",
	"title": "Cantoneiro do Barco Pirata",
	"height": 1.8,
	"face": 1,
	"bio": "Cantoneiro de um barco pirata, de bandana de caveira e bermuda verde. Nunca larga a garrafa de Fernet Cola: joga o jato, prende o adversário dentro da garrafa ou congela ele.",
	"style": "Malandro do convés: garrafa na mão, chute de chinelo e truques de pirata.",
	"color": Color(0.35, 0.8, 0.3),
	"speed": 3.1,
	"power": 0.927,
	"specials": {
		"projectile": "Jato de Fernet com Cola",
		"spin": "Garrafa Congelada",
		"sweep": "Garrafa Aprisionadora",
		"dash": "Abordagem Pirata",
		"super": "Saque do Barco Pirata",
	},
	"win_quotes": [
		"Dentro da garrafa até o poder acabar!",
		"Fernet com cola e vitória no convés!",
		"No meu barco quem manda é o cantoneiro.",
	],
	"voice": "whoosh",
}

const ESTILO := "tecnico"

## Jato de Fernet com Cola: jato rápido e reto
const PODER := {"shape": "jato", "color": Color(0.4, 0.18, 0.06), "motion": "beam"}

## "descanso": o braço desenhado num gesto (hang loose / pincel esticado) fica em posição natural parado
const POSTURA := {"stance": 0.04, "lean": 3.0, "guard": 0.4, "bounce": 0.5, "swag": 0.7, "v": "point", "d": "slump", "mao_fixa": "b"}   # a mão do hang loose fica no lugar; quem golpeia é a da garrafa

const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_nikoloco_meia", "volta": "pd_nikoloco_volta", "frente": "pd_nikoloco_frente", "baixo": "pd_nikoloco_baixo", "tras": "pd_nikoloco_tras"},
	"cpu_cmds": {"perto": ["pd_nikoloco_volta", "pd_nikoloco_frente", "pd_nikoloco_baixo"], "meio": ["pd_nikoloco_frente", "pd_nikoloco_volta", "pd_nikoloco_baixo", "pd_nikoloco_tras"], "longe": ["pd_nikoloco_meia", "pd_nikoloco_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Canhonaço Pirata; ← + ULT = Âncora Gigante
	"ults": {"frente": {"name": "Canhonaço Pirata", "cena": "pd_seq"}, "tras": {"name": "Âncora Gigante", "cena": "pd_cai"}},
	"n": [
		["Soco do Convés", {"spd": 0.9, "fx": "spark"}],
		["Garrafada de Fernet", {"stun": 0.55, "anim": "bottle", "limb": "hand_n", "reach": -0.2, "fx": "vidro", "sound": "bottle"}],
		["Chinelada Pirata", {"push": 1.3, "fx": "spark"}],
		["Chute de Âncora", {"kd": true, "fx": "rock"}],
	],
	"spc": {
		"pd_nikoloco_meia": {"name": "Tampinha Bala", "fx": "vidro", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_nikoloco_volta": {"name": "Garrafa Bumerangue", "fx": "vidro", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_nikoloco_frente": {"name": "Escorregão no Convés", "fx": "vidro", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_nikoloco_baixo": {"name": "Barril no Chão", "fx": "vidro", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_nikoloco_tras": {"name": "Some no Barril", "fx": "vidro", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
		
		"projectile": {"fx": "fernet", "pspeed": 9.0},
		## Garrafa Congelada: arremesso em curva; congela por 1,5 s e o gelo quebra
		"spin": {"mech": "shot", "pshape": "img:garrafa_gelo", "pmotion": "arc", "pcolor": Color(0.6, 0.9, 1.0), "cap": "gelo", "cap_t": 1.5, "cap_dmg": 35.0, "fx": "gelo", "dmg_mul": 0.5, "name": "Garrafa Congelada"},
	},
	## Garrafa Aprisionadora: a garrafa aparece onde o adversário está e prende ele por 2,2 s
	"sig": {"kind": "sweep", "name": "Garrafa Aprisionadora", "mech": "capzone", "pshape": "img:garrafa_prisao", "pcolor": Color(0.7, 0.9, 1.0), "cap": "garrafa", "cap_t": 2.2, "cap_dmg": 55.0, "fx": "vidro", "dmg_mul": 0.4, "low": false},
	"def": {"name": "Gole de Coragem", "type": "heal"},
	"tr": {
		"name": "Capitão do Fernet",
		"aura": "water",
		"col": Color(0.4, 0.85, 0.35),
		"scale": 1.06,
		"spd": 1.1,
		"dmg": 1.2,
		"pose": "tall",
		"sp": "Garrafão Aprisionador",
	},
	"ult": {"name": "Saque do Barco Pirata", "fx": "vidro", "finish": "launch"},
	"combo": {"seq": ["punch", "punch_h", "kick_h"], "name": "Fernet, Cola e Chinelo"},
	"win": {"pose": "point", "fx": "bubble"},
	"react": true,
	"names": {"projectile": "Jato de Fernet com Cola", "spin": "Garrafa Congelada", "sweep": "Garrafa Aprisionadora"},
}
