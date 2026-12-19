extends RefCounted
## TATU DE FERRO — O Caubói Blindado
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "TATU DE FERRO",
	"title": "O Caubói Blindado",
	"height": 1.85,
	"face": 1,
	"bio": "Tatu de chapéu de caubói, lenço vermelho e casca dura como ferro. Defende bem e devolve com força.",
	"style": "Defensivo: aguenta muito e contra-ataca pesado.",
	"color": Color(0.75, 0.45, 0.2),
	"speed": 2.8,
	"power": 0.989,
	"specials": {
		"projectile": "Laço do Tatu",
		"spin": "Bola de Ferro",
		"sweep": "Cavada Rasteira",
		"dash": "Rolamento Blindado",
		"super": "Casco de Aço",
	},
	"win_quotes": ["Casca grossa, meu filho.", "Aqui é ferro, não é lata.", "Iiiihá! Mais uma pra conta."],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "pesado"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "lasso", "color": Color(0.85, 0.65, 0.35), "motion": "boomerang"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.05, "lean": 2.0, "guard": 0.7, "bounce": 0.3, "swag": 0.5, "v": "hat_tip", "d": "sit"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Laçada Curta", {"reach": 0.4, "pull": true, "fx": "spark"}],
		["Coronhada", {"stun": 0.4, "fx": "spark"}],
		["Bota de Espora", {"fx": "spark"}],
		["Casco Giratório", {"hits": 2, "kd": true, "fx": "rock"}],
	],
	"sig": {"kind": "spin", "name": "Bola de Ferro", "mech": "multi", "hits": 3, "fx": "rock"},
	"def": {"name": "Casca de Ferro", "type": "shell"},
	"tr": {
		"name": "Tatu Blindado",
		"aura": "iron",
		"col": Color(0.75, 0.75, 0.82),
		"scale": 1.08,
		"spd": 1.0,
		"dmg": 1.2,
		"armor": true,
		"pose": "heavy",
		"sp": "Rolo Compressor",
	},
	"ult": {"name": "Casco de Aço", "fx": "rock", "finish": "slam"},
	"combo": {
		"seq": ["punch", "kick", "punch", "punch_h"],
		"name": "Laço e Espora",
	},
	"win": {"pose": "hat_tip", "fx": "star"},
}
