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
	"speed": 3.7,
	"power": 1.102,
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
		"spd": 1.3,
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
