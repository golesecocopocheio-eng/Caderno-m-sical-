extends RefCounted
## SANKA BRUNELLI — Boas Vibrações
## Arte normal: rosto da selfie do Sanka com o gorro rasta do desenho "boas vibrações", camisa verde, calça jeans, botas e o violão
## pendurado nas costas, com as mãos livres para lutar (tools/sanka_costas.py).
## No poder (Modo Boas Vibrações) o violão vem para a frente e ele toca: arte sanka_toca (tools/sanka_desenho.py).
## Bartender mixologista, dono do Clandestino e compositor: luta no ritmo do violão.
## Rascunho para o Sanka aprovar: poderes, frase e voz ainda podem mudar.

const INFO := {
	"name": "SANKA",
	"title": "Boas Vibrações",
	"height": 1.8,
	"face": 1,
	"bio": "Sanka Brunelli: bartender mixologista, dono do bar Clandestino em Morro de São Paulo e compositor. Gorro rasta, camisa verde e o violão nas costas, que vem para a frente na hora do poder.",
	"style": "Ginga de quem toca e serve: golpes no compasso, ondas de som do violão e um drinque que reanima.",
	"color": Color(0.35, 0.8, 0.3),
	"speed": 3.3,
	"power": 1.12,
	"specials": {
		"projectile": "Acorde das Boas Vibrações",
		"spin": "Giro do Violão",
		"sweep": "Rasteira de Bota",
		"dash": "Entrada do Clandestino",
		"super": "Show no Clandestino",
	},
	"win_quotes": [
		"Boas vibrações, irmão!",
		"No Clandestino a música não para!",
		"Um acorde e você dormiu.",
	],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: onda de som verde e amarela
const PODER := {"shape": "orb", "color": Color(0.55, 0.9, 0.3), "motion": "wave"}

## postura: parado natural, braços soltos (violão nas costas)
const POSTURA := {"stance": 0.0, "lean": 0.0, "guard": 0.6, "bounce": 0.2, "swag": 0.2, "v": "point", "d": "head_shake"}

const KIT := {
	"n": [
		["Soco no Compasso", {"spd": 0.85, "fx": "note"}],
		["Chute de Bota", {"push": 1.3, "fx": "spark"}],
		["Passo de Reggae", {"fx": "peace"}],
		["Violada", {"kd": true, "fx": "note"}],
	],
	"sig": {"kind": "sweep", "name": "Onda das Boas Vibrações", "mech": "wave", "fx": "ring"},
	"def": {"name": "Ginga Tranquila", "type": "counter"},
	"tr": {
		"name": "Modo Boas Vibrações",
		## o violão sai das costas e vem para a frente: ele luta tocando
		"arte": "sanka_toca",
		## braços ficam como no desenho (abraçando o violão), sem o descanso de braço solto da forma normal
		"forma": {"postura": {"sem_descanso": true, "guard": 0.0, "stance": 0.0, "lean": 0.0}, "sem": ["bio"]},
		"aura": "sound",
		"col": Color(0.5, 0.9, 0.3),
		"scale": 1.06,
		"spd": 1.15,
		"dmg": 1.15,
		"sp": "Acorde Hipnótico",
	},
	"ult": {"name": "Show no Clandestino", "fx": "note", "finish": "launch"},
	"combo": {
		"seq": ["punch", "kick", "punch", "kick_h"],
		"name": "Batida Roots",
	},
	"win": {"pose": "point", "fx": "note"},
	"shout": "BOAS VIBRAÇÕES!",
}
