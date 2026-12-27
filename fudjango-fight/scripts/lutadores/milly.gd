extends RefCounted
## MILLY DJ MILAGROS — A DJ do Baile
## Arte oficial: cabelo cacheado avermelhado, fones de DJ, top azul de bolinhas, saia preta com zíperes,
## sandálias e tatuagens.
## Superpoderes: DISCO ONDA SONORA (vinil que puxa e prende o adversário) e MIXAGEM CORPORAL
## (o adversário fica de cabeça para baixo e com os lados trocados por um tempo).

const INFO := {
	"name": "MILLY",
	"title": "DJ Milagros",
	"height": 1.58,   # baixinha
	"face": 1,
	"bio": "A DJ mais animada do baile: fones no pescoço, top azul de bolinhas e saia preta com zíperes. Dança, luta e faz a festa. Quem é que tá com ela?",
	"style": "Luta no ritmo: passinhos, giros de quadril e o som que puxa e mistura o adversário.",
	"color": Color(0.85, 0.3, 1.0),
	"speed": 3.0,
	"power": 0.944,
	"specials": {
		"projectile": "Disco Onda Sonora",
		"spin": "Giro do Baile",
		"sweep": "Mixagem Corporal",
		"dash": "Passinho pra Lá",
		"super": "Baile da Milly",
	},
	"win_quotes": [
		"Dois passinhos pra lá, dois pra cá!",
		"Dança, luta e faz a festa! Quem é que tá comigo?",
		"Essa foi a última música da noite, amor!",
	],
	"voice": "whoosh",
}

const ESTILO := "acrobatico"

## Disco Onda Sonora: o vinil vai, para, puxa o adversário e prende ele dentro do disco
const PODER := {"shape": "img:vinil", "color": Color(0.85, 0.3, 1.0), "motion": "vortex"}

## "descanso": o braço desenhado num gesto (hang loose / pincel esticado) fica em posição natural parado
const POSTURA := {"stance": 0.04, "lean": 2.0, "guard": 0.35, "bounce": 1.0, "swag": 0.8, "v": "dance", "d": "sit"}

const KIT := {
	"n": [
		["Tapa no Ritmo", {"spd": 0.85, "fx": "note"}],
		["Cotovelada do Fone", {"stun": 0.4, "reach": -0.15, "fx": "note"}],
		["Passinho pra Cá", {"low": true, "fx": "note"}],
		["Chute da Batida", {"launch": true, "fx": "note"}],
	],
	"spc": {
		"projectile": {"cap": "vinil", "cap_t": 2.6, "cap_dmg": 70.0, "fx": "vinil", "dmg_mul": 0.6},
		## poderes de comando de DJ (27/12/2026, scripts/milly_fx.gd); os quatro de sempre continuam nos mesmos botões
		"ml_agulha": {"name": "Agulha Certeira", "fx": "note", "cmd": "↓↘→ + SP", "desc": "a agulha do toca-discos voa e fura a defesa"},
		"ml_scratch": {"name": "Scratch Duplo", "fx": "vinil", "cmd": "↓↙← + SP", "desc": "arranha o disco e acerta na ida e na volta"},
		"ml_patins": {"name": "Patins de Vinil", "fx": "vinil", "cmd": "→→ + SP", "desc": "desliza em cima de dois discos e atropela"},
		"ml_grave": {"name": "Grave no Chão", "fx": "ring", "cmd": "↓↓ + SP", "desc": "a caixa de som treme o chão e derruba"},
		"ml_faixa": {"name": "Troca de Faixa", "fx": "neon", "cmd": "←→ + SP", "desc": "some na batida e aparece atrás do adversário"},
	},
	"cmds": {"meia": "ml_agulha", "volta": "ml_scratch", "frente": "ml_patins", "baixo": "ml_grave", "tras": "ml_faixa"},
	"cpu_cmds": {"perto": ["ml_scratch", "ml_patins", "ml_grave"], "meio": ["ml_patins", "ml_scratch", "ml_grave", "ml_faixa"], "longe": ["ml_agulha", "ml_faixa"]},
	## três supremos pela direção (mesmo dano): ULT = Baile da Milly; → + ULT = Pista de Dança; ← + ULT = Drop Final
	"ults": {"frente": {"name": "Pista de Dança", "cena": "pista"}, "tras": {"name": "Drop Final", "cena": "drop"}},
	## Mixagem Corporal: onda de mixagem que vira o adversário de cabeça para baixo por 4 s
	"sig": {"kind": "sweep", "name": "Mixagem Corporal", "mech": "shot", "pshape": "sound", "pmotion": "wave", "pcolor": Color(0.95, 0.4, 1.0), "mix": 4.0, "fx": "vinil", "dmg_mul": 0.55, "knockdown": false},
	"def": {"name": "Fone Abafador", "type": "reflect"},
	"tr": {
		"name": "Rainha do Vinil",
		"aura": "sound",
		"col": Color(0.9, 0.35, 1.0),
		"scale": 1.05,
		"spd": 1.15,
		"dmg": 1.2,
		"pose": "dance",
		"sp": "Mixagem Dupla",
	},
	"ult": {"name": "Baile da Milly", "fx": "vinil", "finish": "spin"},
	"combo": {"seq": ["kick", "kick", "punch_h"], "name": "Dois pra Lá, Dois pra Cá"},
	"win": {"pose": "dance", "fx": "note"},
	"react": true,
	"names": {"projectile": "Disco Onda Sonora", "sweep": "Mixagem Corporal"},
}
