extends RefCounted
## FUDJANGO — O Gato do Sertão
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "FUDJANGO",
	"title": "O Gato do Sertão",
	"height": 1.8,
	"face": -1,
	"bio": "Gato pirata tigrado de olhos verdes, chapéu de pirata com estrelas, colete vermelho rasgado, faixa vermelha na cintura e garras afiadas. Corajoso, engraçado e irreverente: briga com as unhas e com piada na ponta da língua.",
	"style": "Briga de rua sertaneja: rápido, acrobático e cheio de malandragem.",
	"color": Color(0.85, 0.12, 0.08),
	"speed": 3.3,
	"power": 1.093,
	"specials": {
		"projectile": "Patada do Sertão",
		"spin": "Giro das Botas",
		"sweep": "Rabo Relâmpago",
		"dash": "Investida do Cangaceiro",
		"super": "Fúria de Fudjango",
	},
	"win_quotes": [
		"Miau! Volte quando aprender a brigar, visse?",
		"Sete vidas e nenhuma gasta hoje!",
		"Arretado demais pra você, cabra!",
	],
	"voice": "meow",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "acrobatico"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "slashes", "color": Color(1.0, 0.6, 0.12), "motion": "straight"}

## postura e personalidade da animação (FighterModel)
## "descanso": o braço desenhado erguido fica em posição natural parado
const POSTURA := {"stance": 0.09, "lean": 8.0, "guard": 0.6, "bounce": 1.1, "swag": 0.3, "v": "spin", "d": "kneel", "descanso": {"b": [0.12, -0.9]}}

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Arranhão Ligeiro", {"spd": 0.85, "fx": "slash"}],
		["Patada Dupla", {"hits": 2, "fx": "slash"}],
		["Chute de Bota", {"lunge": 0.12, "fx": "spark"}],
		["Rabo Chicote", {"launch": true, "reach": 0.2, "fx": "slash"}],
	],
	"sig": {"kind": "dash", "name": "Investida Felina", "mech": "multi", "hits": 3, "fx": "slash"},
	"spc": {
		"spin": {"name": "Garras Cruzadas", "mech": "cross", "fx": "cross"},
	},
	"names": {"projectile": "Cortes de Energia", "spin": "Garras Cruzadas", "dash": "Investida Felina"},
	"claw_trail": true,
	"react": true,
	"def": {"name": "Sete Vidas", "type": "evade"},
	## GATO NEGRO: o pelo fica negro, cinza e listrado (os olhos verdes, o chapéu e a roupa ficam),
	## garras com energia verde, mais rápido e mais forte, golpes próprios. "EU SOU O GATO NEGRO!"
	## É também o chefão final do Arcade (uma vida só e mais forte, Fighter.chefe).
	"tr": {
		"name": "Gato Negro",
		"aura": "claws",
		"col": Color(0.4, 1.0, 0.45),
		"scale": 1.14,
		"spd": 1.32,
		"dmg": 1.25,
		"pose": "low",
		"pele": "negro",
		"anim": {"k1": "rasteira_felina", "k2": "bote"},
		"sp": "Bote do Gato Negro",
		"names": {"projectile": "Garra de Energia", "spin": "Redemoinho das Sete Vidas", "sweep": "Rasteira Felina"},
	},
	## golpes da forma felina (A, B, X, Y)
	"tr_n": [
		["Patada Sombria", {"spd": 0.8, "fx": "slash"}],
		["Garra Energizada", {"hits": 3, "fx": "cross", "dmg": 1.1}],
		["Rasteira Felina", {"limb": "hand_n", "low": true, "kd": true, "fx": "slash"}],
		["Salto do Gato Negro", {"limb": "hand_n", "launch": true, "lunge": 0.35, "reach": 0.2, "fx": "cross"}],
	],
	"spc_tr": {
		"projectile": {"pcolor": Color(0.4, 1.0, 0.45), "psize": 1.3, "fx": "slash"},
		"spin": {"mech": "multi", "hits": 4, "fx": "cross", "dmg_mul": 1.2},
		"sweep": {"fx": "slash", "dmg_mul": 1.2},
	},
	"tr2": {
		"name": "Fudjango Supremo",
		"aura": "claws",
		"col": Color(0.92, 0.95, 1.0),
		"scale": 1.16,
		"spd": 1.4,
		"dmg": 1.35,
		"pose": "low",
		"sp": "Garras Supremas",
		"stripes": 1.0,
	},
	"ult": {"name": "Fúria de Fudjango", "fx": "cross", "finish": "explode"},
	"combo": {
		"seq": ["punch", "punch", "kick_h"],
		"name": "Miado Relâmpago",
	},
	"win": {"pose": "spin", "fx": "slash"},
}
