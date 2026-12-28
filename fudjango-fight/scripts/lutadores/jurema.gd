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
	## poderes de comando próprios (scripts/fichas/jurema.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "ju_sombrinha", "volta": "ju_triangulo", "frente": "ju_poeira", "baixo": "ju_cacto", "tras": "ju_ole"},
	"cpu_cmds": {"perto": ["ju_poeira", "ju_triangulo", "ju_cacto", "ju_triangulo"], "meio": ["ju_poeira", "ju_cacto", "ju_triangulo"], "longe": ["ju_sombrinha", "ju_cacto"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Noite de São João", "cena": "sao_joao"}, "tras": {"name": "Sanfona Gigante", "cena": "sanfona_gigante"}},
	"n": [
		["Leque de Saia", {"fx": "coin"}],
		["Rodopio", {"hits": 2, "fx": "coin"}],
		["Passo de Xote", {"fx": "star"}],
		["Chute de Forró", {"launch": true, "fx": "coin"}],
	],
	"spc": {
		"ju_sombrinha": {"name": "Sombrinha Girante", "fx": "star", "cmd": "↓↘→ + SP", "desc": "a sombrinha vai girando e volta"},
		"ju_triangulo": {"name": "Triângulo do Forró", "fx": "note", "cmd": "↓↙← + SP", "desc": "duas batidas com o triângulo"},
		"ju_poeira": {"name": "Poeira do Sertão", "fx": "wind", "cmd": "→→ + SP", "desc": "vem no redemoinho e atropela"},
		"ju_cacto": {"name": "Mandacaru", "fx": "star", "cmd": "↓↓ + SP", "desc": "um mandacaru sobe do chão e joga para o alto"},
		"ju_ole": {"name": "Olé da Jurema", "fx": "star", "cmd": "←→ + SP", "desc": "espera o golpe no lenço e responde"},
	},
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
