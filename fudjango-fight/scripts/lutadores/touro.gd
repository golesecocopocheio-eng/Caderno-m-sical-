extends RefCounted
## TOURO BRAVO — Força do Sertão
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "TOURO BRAVO",
	"title": "Força do Sertão",
	"height": 2.0,
	"face": 1,
	"bio": "Touro musculoso de colete vermelho e chifres afiados. A força do sertão em pessoa: quando avança, derruba tudo.",
	"style": "Muito forte e resistente; investidas devastadoras.",
	"color": Color(0.85, 0.15, 0.1),
	"speed": 2.6,
	"power": 1.021,
	"specials": {
		"projectile": "Bufo de Fogo",
		"spin": "Chifrada Giratória",
		"sweep": "Pisada do Sertão",
		"dash": "Investida do Touro",
		"super": "Estouro da Boiada",
	},
	"win_quotes": ["Força do sertão, meu filho!", "Bateu de frente com o touro? Caiu.", "Muuuu... ganhei!"],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "fire", "color": Color(1.0, 0.25, 0.05), "motion": "ground"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"alcance": 0.775, "stance": 0.08, "lean": 11.0, "guard": 0.6, "bounce": 0.2, "swag": 0.3, "v": "chest_beat", "d": "slump",
	"deitado_desenho": ["b"]}   # 5.10.30: caído, o braço de trás fica dobrado como no desenho (sem mancha rosa)

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_touro_meia", "volta": "pd_touro_volta", "frente": "pd_touro_frente", "baixo": "pd_touro_baixo", "tras": "pd_touro_tras"},
	"cpu_cmds": {"perto": ["pd_touro_volta", "pd_touro_frente", "pd_touro_baixo"], "meio": ["pd_touro_frente", "pd_touro_volta", "pd_touro_baixo", "pd_touro_tras"], "longe": ["pd_touro_meia", "pd_touro_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Rodeio de Fogo; ← + ULT = Ferradura Gigante
	"ults": {"frente": {"name": "Rodeio de Fogo", "cena": "pd_seq"}, "tras": {"name": "Ferradura Gigante", "cena": "pd_cai"}},
	"spc": {
		"pd_touro_meia": {"name": "Bufo Bala", "fx": "fire", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_touro_volta": {"name": "Chifrada Dupla", "fx": "fire", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_touro_frente": {"name": "Arrancada do Touro", "fx": "fire", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_touro_baixo": {"name": "Casco no Chão", "fx": "fire", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_touro_tras": {"name": "Poeira do Sertão", "fx": "fire", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
	},
	"n": [
		["Murro de Arado", {"push": 1.4, "fx": "rock"}],
		["Chifrada", {"kd": true, "dmg": 1.15, "armor": true, "fx": "fire"}],
		["Pisada", {"low": true, "fx": "rock"}],
		["Coice do Sertão", {"launch": true, "fx": "fire"}],
	],
	"sig": {"kind": "dash", "name": "Investida do Touro", "mech": "grab", "fx": "fire"},
	"def": {"name": "Pele de Couro", "type": "armor"},
	"tr": {
		"name": "Touro em Chamas",
		"aura": "flame",
		"col": Color(1.0, 0.25, 0.05),
		"scale": 1.15,
		"spd": 1.05,
		"dmg": 1.35,
		"armor": true,
		"pose": "heavy",
		"sp": "Chifre de Fogo",
	},
	"ult": {"name": "Estouro da Boiada", "fx": "fire", "finish": "slam"},
	"combo": {
		"seq": ["kick", "punch_h", "kick", "kick_h"],
		"name": "Rodeio",
	},
	"win": {"pose": "chest_beat", "fx": "fire"},
}
