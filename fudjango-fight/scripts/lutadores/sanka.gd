extends RefCounted
## SANKA BRUNELLI — Boas Vibrações
## Arte: pintura de corpo inteiro que o Sanka mandou (dez/2026): em pé tocando o violão, dreads, óculos escuros,
## camisa estampada com suspensório, jeans e botas pretas (recorte: tools/sanka_recorte.py).
## Bartender mixologista, dono do Clandestino e compositor: luta no ritmo do violão.
## Rascunho para o Sanka aprovar: poderes, frase e voz ainda podem mudar.

const INFO := {
	"name": "SANKA BRUNELLI",
	"title": "Boas Vibrações",
	"height": 1.8,
	"face": 1,
	"bio": "Sanka Brunelli: bartender mixologista, dono do bar Clandestino em Morro de São Paulo e compositor. Dreads, óculos escuros e o violão sempre na mão: luta no ritmo das boas vibrações.",
	"style": "Ginga de quem toca e serve: golpes no compasso, ondas de som do violão e um drinque que reanima.",
	"color": Color(0.35, 0.8, 0.3),
	"speed": 3.3,
	"power": 0.92,
	"specials": {
		"projectile": "Acorde das Boas Vibrações",
		"spin": "Giro do Violão",
		"sweep": "Rasteira de Bota",
		"dash": "Entrada do Clandestino",
		"super": "Super Disco da Destruição",
	},
	"win_quotes": [
		"Tem que ter dendê, meu bem!",
		"Vem cá pra ver, neném, o que tem pra ser?",
		"Qual foi? Tá viajando, é?",
	],
	# o Sanka cantando a música dele (gravação dele): um trecho curto no Super Disco, logo depois da fala,
	# e o refrão inteiro como mais uma opção de comemoração quando ele vence a luta
	"canto": {"poder": "canto", "vitoria": "vitoria_5", "frase": "Menina mulher... acarajé!"},
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: onda de som verde e amarela
const PODER := {"shape": "orb", "color": Color(0.55, 0.9, 0.3), "motion": "wave"}

## postura: em pé tocando o violão (os braços ficam no violão, como no desenho)
const POSTURA := {"stance": 0.03, "lean": 2.0, "guard": 0.5, "bounce": 0.6, "swag": 0.4, "v": "point", "d": "head_shake",
	"mao_fixa": "b", "mao_leve": "f", "toca": true}   # a mão de trás fica tocando o violão; os golpes saem da outra

const KIT := {
	"n": [
		["Soco no Compasso", {"spd": 0.85, "fx": "note"}],
		["Chute de Bota", {"push": 1.3, "fx": "spark"}],
		["Passo de Reggae", {"fx": "peace"}],
		["Violada", {"kd": true, "fx": "note"}],
	],
	"sig": {"kind": "sweep", "name": "Onda das Boas Vibrações", "mech": "wave", "fx": "ring"},
	"def": {"name": "Ginga Tranquila", "type": "counter"},
	# a figura do Sanka muda conforme ele solta os poderes (artes dele): golpe especial = arte 2,
	# super = arte 3, Modo Boas Vibrações = arte 4. A arte 1 (dreads) é o boneco normal.
	"visuais": {"special": "sanka_2", "skill": "sanka_2", "super": "sanka_3"},
	"tr": {
		"name": "Modo Boas Vibrações",
		"arte": "sanka_4",
		"aura": "sound",
		"col": Color(0.5, 0.9, 0.3),
		"scale": 1.06,
		"spd": 1.15,
		"dmg": 1.15,
		"sp": "Acorde Hipnótico",
	},
	"ult": {"name": "Super Disco da Destruição", "fx": "note", "finish": "launch"},
	# parceira de apoio exclusiva (scripts/apoio.gd): no Super Disco da Destruição a Milly aparece
	# sozinha em miniatura, faz o remix com o adversário virado disco e some quando o disco explode
	"apoio": {"quem": "milly", "golpe": "super", "cena": "dj_vinil", "escala": 0.5},
	"combo": {
		"seq": ["punch", "kick", "punch", "kick_h"],
		"name": "Batida Roots",
	},
	"win": {"pose": "point", "fx": "note"},
	"shout": "BOAS VIBRAÇÕES!",
}
