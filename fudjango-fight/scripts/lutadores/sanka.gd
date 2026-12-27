extends RefCounted
## SANKA BRUNELLI — Boas Vibrações
## Arte: pintura de corpo inteiro que o Sanka mandou (dez/2026): em pé tocando o violão, dreads, óculos escuros,
## camisa estampada com suspensório, jeans e botas pretas (recorte: tools/sanka_recorte.py).
## Bartender mixologista, dono do Clandestino e compositor: luta no ritmo do violão.
## Rascunho para o Sanka aprovar: poderes, frase e voz ainda podem mudar.

const INFO := {
	"name": "SANKA BRUNELLI",
	"title": "Boas Vibrações",
	"height": 1.905,   # pernas mais compridas (tools/pernas_sanka.py): a altura sobe só nas pernas
	"face": 1,
	"bio": "Sanka Brunelli: bartender mixologista, dono do bar Clandestino em Morro de São Paulo e compositor. Dreads, óculos escuros e o violão sempre na mão: luta no ritmo das boas vibrações.",
	"style": "Luta tocando: pancada de violão no compasso, notas, ondas de som e um paredão que empurra todo mundo.",
	"color": Color(0.35, 0.8, 0.3),
	"speed": 3.9,
	"power": 0.82,   # baixada a pedido do Sanka (26/12) para vencer perto de 50% como os outros (antes 1,257, a mesma do Gaston)
	"specials": {
		"projectile": "Acorde das Boas Vibrações",
		"spin": "Giro do Violão",
		"sweep": "Rasteira de Bota",
		"dash": "Arrastão do Clandestino",
		"super": "Super Disco da Destruição",
	},
	"win_quotes": [
		"Tem que ter dendê, meu bem!",
		"Vem cá pra ver, neném, o que tem pra ser?",
		"Espere! Vai pra onde? Vai pra onde?",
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
	"mao_fixa": "b", "mao_leve": "f", "toca": true,
	"violao": [0.95, 0.30]}   # as duas mãos ficam sempre no violão, tocando; quem golpeia é a ponta do violão

const KIT := {
	"n": [
		["Estocada de Violão", {"dmg": 1.07, "spd": 0.85, "reach": 0.3, "fx": "note"}],
		["Violada", {"dmg": 1.07, "reach": 0.15, "push": 1.3, "fx": "note"}],
		["Passo de Reggae", {"dmg": 1.09, "reach": 0.1, "fx": "peace"}],
		["Chute de Bota", {"dmg": 1.06, "kd": true, "lunge": 0.4, "fx": "spark"}],
	],
	## um poder diferente em cada direção do botão SP (o ↓ é a onda, em "sig")
	"spc": {
		"projectile": {"pshape": "note", "pmotion": "wave", "psize": 1.35, "dmg_mul": 0.875, "fx": "note"},
		"dash": {"name": "Arrastão do Clandestino", "mech": "multi", "hits": 3, "dmg_mul": 1.05, "fx": "note"},
		"spin": {"name": "Giro do Violão", "hits": 3, "dmg_mul": 0.7, "fx": "ring"},
	},
	## Modo Boas Vibrações: os quatro poderes mudam
	"spc_tr": {
		"projectile": {"pshape": "hypno", "pcolor": Color(0.5, 0.95, 0.35), "psize": 1.6, "fx": "ring"},
		"dash": {"mech": "multi", "hits": 4, "dmg_mul": 1.35, "fx": "peace"},
		"spin": {"hits": 4, "reach": 1.9, "dmg_mul": 0.94, "fx": "note"},
		"sweep": {"dmg_mul": 0.85, "fx": "ring"},
	},
	## golpes do Modo Boas Vibrações (A, B, X, Y)
	"tr_n": [
		["Dedilhado Rápido", {"dmg": 0.56, "reach": 0.3, "spd": 0.75, "hits": 2, "fx": "note"}],
		["Violada do Trovão", {"dmg": 1.23, "reach": 0.15, "kd": true, "lunge": 0.4, "fx": "ring"}],
		["Reggae Rasteiro", {"dmg": 1.1, "reach": 0.1, "low": true, "kd": true, "fx": "peace"}],
		["Bota no Refrão", {"dmg": 1.06, "lunge": 0.4, "launch": true, "reach": 0.15, "fx": "note"}],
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
		"spd": 1.12,
		"dmg": 1.3,
		"sp": "Tsunami de Som",
		"names": {"projectile": "Acorde Hipnótico", "dash": "Arrastão da Bahia", "spin": "Ciclone de Notas"},
	},
	"ult": {"name": "Super Disco da Destruição", "fx": "note", "finish": "launch"},
	# parceira de apoio exclusiva (scripts/apoio.gd): no Super Disco da Destruição a Milly aparece
	# sozinha em miniatura, faz o remix com o adversário virado disco e some quando o disco explode
	"apoio": {"golpe": "super", "cena": "dj_vinil", "escala": 0.5},
	"combo": {
		"seq": ["punch", "kick", "punch", "kick_h"],
		"name": "Batida Roots",
	},
	"win": {"pose": "point", "fx": "note"},
	"shout": "BOAS VIBRAÇÕES!",
}
