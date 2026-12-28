extends RefCounted
## LUCAS CURUMIM — O Menino da Bahia
## Arte: o Lucas do pôster novo que o Sanka mandou (25/12/2026): em pé, dreads, barba, regata branca, bermuda
## jeans estampada, chinelo, violão preto e microfone. O rosto não foi mexido.
## Lutador novo e independente: não é o CURUMIM (Cara de Rato), que saiu do jogo em 26/12/2026 (Elenco.FORA_DO_JOGO), nem o Sanka.
## Etapa 1: corpo, retrato e golpes. As cenas dos outros dois poderes (rugido da vaca preta,
## farol com o Sanka) e a voz entram nas próximas etapas; por enquanto os outros poderes usam os efeitos comuns do jogo.
## Etapa 2: A Maré Tá Cheia (onda, rede e peixes) pronta. Etapa 3: Vaca Preta (rugido) pronta. Etapa 4: O Farol (com o Sanka) pronto.

const INFO := {
	"name": "LUCAS CURUMIM",
	"title": "O Menino da Bahia",
	"height": 1.8,
	"face": 1,
	"bio": "Lucas Curumim, o Menino da Bahia: dreads, barba, chinelo no pé, violão preto e microfone na mão. Canta, encanta e faz a maré virar luta. Música, pesca e resistência!",
	"style": "Luta solta, no balanço do mar: socos, chutes, golpes com o violão e ondas de som.",
	"color": Color(0.15, 0.6, 0.95),
	"speed": 3.4,
	"power": 1.12,
	"specials": {
		"projectile": "Onda Sonora",
		"spin": "Giro da Rede",
		"sweep": "Rasteira na Areia",
		"dash": "Vaca Preta",
		"super": "O Farol",
	},
	"win_quotes": [
		"Música é vida!",
		"A maré virou pro meu lado!",
		"Canta comigo que a luta acaba!",
	],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: nota musical azul do mar
const PODER := {"shape": "note", "color": Color(0.25, 0.75, 1.0), "motion": "wave"}

## postura: em pé com o violão, como no desenho
const POSTURA := {"stance": 0.03, "lean": 2.0, "guard": 0.5, "bounce": 0.6, "swag": 0.4, "v": "point", "d": "head_shake",
	"mao_fixa": "b", "mao_leve": "f", "toca": true, "cotovelo": {"f": "baixo"},
	"descanso": {"f": [0.44, -0.24]}}   # 26/12/2026: a mão fica no braço do violão; o microfone (sem fio) só aparece cantando   # a mão de trás fica nas cordas do violão; os golpes saem da mão do microfone
	# parado, o braço fica como na arte: microfone perto da boca, por trás do violão (pedido do Sanka, 26/12/2026)

const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_lucas_meia", "volta": "pd_lucas_volta", "frente": "pd_lucas_frente", "baixo": "pd_lucas_baixo", "tras": "pd_lucas_tras"},
	"cpu_cmds": {"perto": ["pd_lucas_volta", "pd_lucas_frente", "pd_lucas_baixo"], "meio": ["pd_lucas_frente", "pd_lucas_volta", "pd_lucas_baixo", "pd_lucas_tras"], "longe": ["pd_lucas_meia", "pd_lucas_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Arrastão; ← + ULT = Canoa Gigante
	"ults": {"frente": {"name": "Arrastão", "cena": "pd_seq"}, "tras": {"name": "Canoa Gigante", "cena": "pd_cai"}},
	"n": [
		["Soco do Pescador", {"spd": 0.85, "fx": "note"}],
		["Chute de Chinelo", {"push": 1.3, "fx": "spark"}],
		["Balanço do Mar", {"fx": "peace"}],
		["Violada Roots", {"kd": true, "fx": "note"}],
	],
	"spc": {
		"pd_lucas_meia": {"name": "Nota Certeira", "fx": "note", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_lucas_volta": {"name": "Rede Vai e Volta", "fx": "note", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_lucas_frente": {"name": "Chinelo Deslizante", "fx": "note", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_lucas_baixo": {"name": "Batida do Violão", "fx": "note", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_lucas_tras": {"name": "Maré Baixa", "fx": "note", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
		
		## SUPER 2: enche o peito de força, a vaca preta aparece atrás dele e solta um rugido forte.
		## Golpe de perto, com força e custo iguais aos especiais dos outros (a manada saiu: estava apelão)
		"dash": {"name": "Vaca Preta", "mech": "shot", "toca": true, "ruge": true, "voz": "vaca", "frase": "FOI NO TEMPO DA VACA PRETA, DEUS ZEBU E CABROBÓ!",
			"pshape": "rugido", "pmotion": "rugido", "pcolor": Color(1.0, 0.75, 0.25),
			"startup": 0.42, "active": 0.1, "recovery": 0.5, "dmg_mul": 0.9, "knockdown": false, "fx": "note"},
	},
	## SUPER 1: canta e toca, a onda corre pelo chão cheia de peixes, a rede prende e os peixes mordem
	"sig": {"kind": "sweep", "name": "A Maré Tá Cheia", "mech": "shot", "toca": true,
		"frase": "A MARÉ TÁ CHEIA, A MARÉ TÁ PRA PEIXE!", "pshape": "mare", "pmotion": "mare", "pcolor": Color(0.3, 0.7, 1.0),
		"startup": 0.5, "active": 0.1, "recovery": 0.5, "cap": "rede", "cap_t": 2.4, "cap_dmg": 34.0, "dmg_mul": 0.45, "low": false, "fx": "splash"},
	"def": {"name": "Acorde da Paz", "type": "reflect"},
	"tr": {
		"name": "Energia Positiva",
		"aura": "sound",
		"col": Color(0.3, 0.8, 1.0),
		"scale": 1.06,
		"spd": 1.15,
		"dmg": 1.15,
		"sp": "Canto da Resistência",
	},
	"ult": {"name": "O Farol", "fx": "note", "finish": "launch"},
	## SUPER FATAL: o Lucas canta diante do farol e o Sanka entra tocando violão. É o único poder com o Sanka
	"apoio": {"golpe": "super", "cena": "farol", "escala": 1.0},
	"combo": {
		"seq": ["kick", "punch", "kick", "punch_h"],
		"name": "Rede Cheia",
	},
	"win": {"pose": "point", "fx": "note"},
}
