extends RefCounted
## JAGUAR BRAVO — O Rei da Mata
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "JAGUAR BRAVO",
	"title": "O Rei da Mata",
	"height": 1.95,
	"face": 1,
	"bio": "Jaguar de pelagem dourada, colar de contas e luvas pretas. Protege a mata e não foge de briga nenhuma.",
	"style": "Equilíbrio entre força e velocidade, com garras certeiras.",
	"color": Color(0.95, 0.75, 0.15),
	"speed": 3.3,
	"power": 1.044,
	"specials": {
		"projectile": "Rugido da Mata",
		"spin": "Garra Giratória",
		"sweep": "Bote Rasteiro",
		"dash": "Salto do Jaguar",
		"super": "Fúria da Selva",
	},
	"win_quotes": ["A mata é minha casa!", "Rugi e você caiu.", "Na selva, o mais forte manda."],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "claw", "color": Color(1.0, 0.8, 0.2), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.1, "lean": 9.0, "guard": 0.5, "bounce": 0.7, "swag": 0.2, "v": "kick_pose", "d": "hands_knees"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_jaguar_meia", "volta": "pd_jaguar_volta", "frente": "pd_jaguar_frente", "baixo": "pd_jaguar_baixo", "tras": "pd_jaguar_tras"},
	"cpu_cmds": {"perto": ["pd_jaguar_volta", "pd_jaguar_frente", "pd_jaguar_baixo"], "meio": ["pd_jaguar_frente", "pd_jaguar_volta", "pd_jaguar_baixo", "pd_jaguar_tras"], "longe": ["pd_jaguar_meia", "pd_jaguar_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Chuva de Folhas Douradas; ← + ULT = Tronco da Mata
	"ults": {"frente": {"name": "Chuva de Folhas Douradas", "cena": "pd_seq"}, "tras": {"name": "Tronco da Mata", "cena": "pd_cai"}},
	"spc": {
		"pd_jaguar_meia": {"name": "Folha Navalha", "fx": "slash", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_jaguar_volta": {"name": "Garra Dupla", "fx": "slash", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_jaguar_frente": {"name": "Corrida da Mata", "fx": "slash", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_jaguar_baixo": {"name": "Pisada da Onça", "fx": "slash", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_jaguar_tras": {"name": "Camuflagem", "fx": "slash", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Garra Dourada", {"fx": "slash"}],
		["Patada da Mata", {"kd": true, "fx": "slash"}],
		["Chute Felino", {"spd": 0.9, "fx": "leaf"}],
		["Salto do Jaguar", {"over": true, "launch": true, "fx": "leaf"}],
	],
	"sig": {"kind": "dash", "name": "Bote do Rei", "mech": "pounce", "fx": "slash"},
	"def": {"name": "Instinto Dourado", "type": "counter"},
	"tr": {
		"name": "Rei da Mata",
		"aura": "leaf",
		"col": Color(1.0, 0.78, 0.2),
		"scale": 1.12,
		"spd": 1.2,
		"dmg": 1.2,
		"pose": "low",
		"sp": "Salto Real",
	},
	"ult": {"name": "Fúria da Selva Dourada", "fx": "leaf", "finish": "slam"},
	"combo": {
		"seq": ["punch", "kick", "kick_h"],
		"name": "Trilha da Mata",
	},
	"win": {"pose": "kick_pose", "fx": "leaf"},
}
