extends RefCounted
## ZÉ ARTISTA — O Pintor
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "ZÉ ARTISTA",
	"title": "O Pintor",
	"height": 1.85,
	"face": 1,
	"bio": "Artista da vila, de cabelo grisalho, óculos escuros e macacão todo manchado de tinta. Diz que toda luta é uma tela em branco, e pinta o adversário de todas as cores.",
	"style": "Golpes longos com o pincel e jatos de tinta à distância.",
	"color": Color(0.2, 0.45, 0.95),
	"speed": 2.8,
	"power": 0.991,
	"specials": {
		"projectile": "Jato de Tinta",
		"spin": "Pincelada Giratória",
		"sweep": "Respingo Arco-Íris",
		"dash": "Traço de Mestre",
		"super": "Obra-Prima",
	},
	"win_quotes": [
		"Mais uma obra assinada pelo Zé!",
		"Faltou cor nessa sua luta, meu caro.",
		"Arte é isso: uma pincelada e pronto.",
	],
	"voice": "whoosh",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "tecnico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "paint", "color": Color(0.3, 0.6, 1.0), "motion": "spread"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.03, "lean": 2.0, "guard": 0.4, "bounce": 0.3, "swag": 0.4, "v": "paint", "d": "sit"}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Spray na Cara", {"stun": 0.35, "reach": -0.1, "fx": "splash"}],
		["Latada de Tinta", {"kd": true, "fx": "splash"}],
		["Rasteira do Andaime", {"low": true, "fx": "rock"}],
		["Chute Grafite", {"launch": true, "fx": "splash"}],
	],
	"sig": {"kind": "sweep", "name": "Poça de Tinta", "mech": "trap", "fx": "splash"},
	"def": {"name": "Lona Protetora", "type": "armor"},
	"tr": {
		"name": "Grafiteiro Lendário",
		"aura": "paint",
		"col": Color(0.2, 0.85, 1.0),
		"scale": 1.08,
		"spd": 1.15,
		"dmg": 1.2,
		"pose": "tall",
		"sp": "Mural Relâmpago",
	},
	"ult": {"name": "Mural do Zé", "fx": "splash", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch_h", "kick"],
		"name": "Rabisco Triplo",
	},
	"win": {"pose": "paint", "fx": "splash"},
	"names": {
		"projectile": "Spray Triplo",
		"spin": "Rolinho Giratório",
		"sweep": "Poça de Tinta",
		"dash": "Grafite Relâmpago",
		"super": "Mural do Zé",
	},
}
