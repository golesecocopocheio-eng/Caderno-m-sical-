extends RefCounted
## MATHIAS ARTE VIDA — O Pintor
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "MATHIAS ARTE VIDA",
	"title": "O Pintor",
	"height": 1.76,   # mais baixinho
	"face": -1,
	"bio": "Pintor argentino de cabelo grisalho, lenço vermelho e jaqueta respingada de tinta. Luta com o pincel numa mão e a paleta na outra: diz que toda luta é uma tela em branco.",
	"style": "Golpes longos com o pincel gigante e jatos de tinta à distância.",
	"color": Color(0.2, 0.45, 0.95),
	"speed": 2.8,
	"power": 1.204,
	"specials": {
		"projectile": "Jato de Tinta",
		"spin": "Pincelada Giratória",
		"sweep": "Respingo Arco-Íris",
		"dash": "Traço de Mestre",
		"super": "Obra-Prima",
	},
	"win_quotes": [
		"Também, mano, também!",
		"Tamo junto sempre, mano!",
		"Mais uma obra assinada por Mathias!",
		"Faltou cor nessa sua luta, meu caro.",
		"Arte é isso: um golpe de pincel e pronto.",
	],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "imprevisivel"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "paint", "color": Color(0.15, 0.4, 1.0), "motion": "arc"}

## postura e personalidade da animação (FighterModel)
## parado: os braços ficam como no desenho (cotovelo dobrado, pincel à frente, paleta na outra mão)
const POSTURA := {"stance": 0.05, "lean": 4.0, "guard": 0.5, "bounce": 0.6, "swag": 0.4, "v": "flex", "d": "slump",
	## a paleta fica sempre na mão de trás; os golpes saem da mão do pincel, sem travar o cotovelo
	"mao_fixa": "b", "alcance": 0.88, "giro": 0.3}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_mathias_meia", "volta": "pd_mathias_volta", "frente": "pd_mathias_frente", "baixo": "pd_mathias_baixo", "tras": "pd_mathias_tras"},
	"cpu_cmds": {"perto": ["pd_mathias_volta", "pd_mathias_frente", "pd_mathias_baixo"], "meio": ["pd_mathias_frente", "pd_mathias_volta", "pd_mathias_baixo", "pd_mathias_tras"], "longe": ["pd_mathias_meia", "pd_mathias_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Galeria de Arte; ← + ULT = Moldura Gigante
	"ults": {"frente": {"name": "Galeria de Arte", "cena": "pd_seq"}, "tras": {"name": "Moldura Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_mathias_meia": {"name": "Gota de Tinta", "fx": "splash", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_mathias_volta": {"name": "Pincel Vai e Volta", "fx": "splash", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_mathias_frente": {"name": "Pincelada Corrida", "fx": "splash", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_mathias_baixo": {"name": "Balde no Chão", "fx": "splash", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_mathias_tras": {"name": "Some na Tela", "fx": "splash", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Pincelada", {"reach": 0.3, "fx": "paint"}],
		["Paletada", {"kd": true, "fx": "paint"}],
		["Chute Respingado", {"fx": "splash"}],
		["Traço Longo", {"reach": 0.55, "fx": "paint"}],
	],
	"sig": {"kind": "dash", "name": "Traço de Mestre", "mech": "teleport", "fx": "paint"},
	"def": {"name": "Tela em Branco", "type": "phase"},
	"tr": {
		"name": "Mestre das Cores",
		"aura": "paint",
		"col": Color(0.3, 0.5, 1.0),
		"scale": 1.08,
		"spd": 1.15,
		"dmg": 1.2,
		"pose": "tall",
		"sp": "Arco-Íris Total",
	},
	"ult": {"name": "Desenha a Alma", "fx": "paint", "finish": "alma"},   # puxa e desenha a alma do adversário
	"combo": {
		"seq": ["punch", "punch", "punch_h", "kick_h"],
		"name": "Três Pinceladas",
	},
	"win": {"pose": "paint", "fx": "paint"},
	# golpes de tinta que eram do Zé Artista (o Zé virou carpinteiro): agora são do Mathias
	"names": {
		"projectile": "Spray Triplo",
		"spin": "Rolinho Giratório",
		"sweep": "Poça de Tinta",
	},
}
