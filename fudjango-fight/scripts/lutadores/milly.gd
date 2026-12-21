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
	"power": 1.0,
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
const POSTURA := {"stance": 0.04, "lean": 2.0, "guard": 0.35, "bounce": 1.0, "swag": 0.8, "v": "dance", "d": "sit", "descanso": {"b": [0.1, -0.9]}}

const KIT := {
	"n": [
		["Tapa no Ritmo", {"spd": 0.85, "fx": "note"}],
		["Cotovelada do Fone", {"stun": 0.4, "reach": -0.15, "fx": "note"}],
		["Passinho pra Cá", {"low": true, "fx": "note"}],
		["Chute da Batida", {"launch": true, "fx": "note"}],
	],
	"spc": {
		"projectile": {"cap": "vinil", "cap_t": 1.6, "cap_dmg": 45.0, "fx": "vinil", "dmg_mul": 0.6},
	},
	## Mixagem Corporal: onda de mixagem que vira o adversário de cabeça para baixo por 4 s
	"sig": {"kind": "sweep", "name": "Mixagem Corporal", "mech": "shot", "pshape": "sound", "pmotion": "wave", "pcolor": Color(0.95, 0.4, 1.0), "mix": 4.0, "fx": "vinil", "dmg_mul": 0.55, "knockdown": false},
	"def": {"name": "Fone Abafador", "type": "reflect"},
	"tr": {
		"name": "Modo Pista Lotada",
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
