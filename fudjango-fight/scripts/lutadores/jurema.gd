extends RefCounted
## JUREMA — A Dançarina do Sertão
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "JUREMA",
	"title": "A Dançarina do Sertão",
	"height": 1.8,
	"face": 1,
	"bio": "Gata de lenço vermelho, argolas douradas e saia rodada. Dança forró como ninguém e transforma cada passo em golpe.",
	"style": "Rápida e giratória: chutes em sequência e muitos rodopios.",
	"color": Color(0.9, 0.2, 0.2),
	"speed": 3.5,
	"power": 0.992,
	"specials": {
		"projectile": "Moeda Dourada",
		"spin": "Rodopio da Saia",
		"sweep": "Rasteira do Forró",
		"dash": "Passo de Xote",
		"super": "Dança da Jurema",
	},
	"win_quotes": ["Dançou, meu bem!", "Quem não sabe dançar, apanha.", "Arrasta-pé de vitória!"],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "coin", "color": Color(1.0, 0.82, 0.2), "motion": "spread"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.05, "lean": 2.0, "guard": 0.6, "bounce": 0.9, "swag": 1.1, "v": "dance", "d": "sit"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_jurema_meia", "volta": "pd_jurema_volta", "frente": "pd_jurema_frente", "baixo": "pd_jurema_baixo", "tras": "pd_jurema_tras"},
	"cpu_cmds": {"perto": ["pd_jurema_volta", "pd_jurema_frente", "pd_jurema_baixo"], "meio": ["pd_jurema_frente", "pd_jurema_volta", "pd_jurema_baixo", "pd_jurema_tras"], "longe": ["pd_jurema_meia", "pd_jurema_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Arrasta-Pé; ← + ULT = Sanfona Gigante
	"ults": {"frente": {"name": "Arrasta-Pé", "cena": "pd_seq"}, "tras": {"name": "Sanfona Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_jurema_meia": {"name": "Moeda Certeira", "fx": "coin", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_jurema_volta": {"name": "Leque Vai e Volta", "fx": "coin", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_jurema_frente": {"name": "Xote Deslizante", "fx": "coin", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_jurema_baixo": {"name": "Pisada do Forró", "fx": "coin", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_jurema_tras": {"name": "Rodopio Sumido", "fx": "coin", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Leque de Saia", {"fx": "coin"}],
		["Rodopio", {"hits": 2, "fx": "coin"}],
		["Passo de Xote", {"fx": "star"}],
		["Chute de Forró", {"launch": true, "fx": "coin"}],
	],
	"sig": {"kind": "spin", "name": "Rodopio da Saia", "mech": "pull", "fx": "coin"},
	"def": {"name": "Rodada de Forró", "type": "evade"},
	"tr": {
		"name": "Rainha do Forró",
		"aura": "coin",
		"col": Color(1.0, 0.82, 0.2),
		"scale": 1.06,
		"spd": 1.2,
		"dmg": 1.15,
		"pose": "float",
		"sp": "Xaxado Dourado",
	},
	"ult": {"name": "Dança da Jurema", "fx": "coin", "finish": "spin"},
	"combo": {
		"seq": ["kick", "kick", "kick_h"],
		"name": "Arrasta-Pé",
	},
	"win": {"pose": "dance", "fx": "coin"},
}
