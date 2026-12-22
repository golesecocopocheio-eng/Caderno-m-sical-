extends RefCounted
## EVILÁSIO PAKADELAO — O Rei da Resenha
## Arte oficial (foto de referência): cabeça raspada, barba, óculos escuros, sorriso, uniforme
## branco e dourado com coroa, capa preta e dourada, copo na mão e a caixa de som no ombro.
## Duas posturas: a normal (copo e óculos) e a forma de poder "Rei da Resenha" (segunda foto,
## hang loose e a caixa de som no alto), que entra na transformação.

const INFO := {
	"name": "EVILÁSIO PAKADELAO",
	"title": "O Rei da Resenha",
	"height": 1.86,
	"face": 1,
	"bio": "Onde ele chega a resenha começa: caixa de som no ombro, copo na mão e uma capa de rei. O grave da caixa derruba qualquer um.",
	"style": "Grave da caixa de som de longe, puxa o adversário para a resenha e bate com a caixa.",
	"color": Color(1.0, 0.8, 0.2),
	"speed": 3.2,
	"power": 1.04,
	"specials": {
		"projectile": "Grave Pesado",
		"spin": "Rodada de Resenha",
		"sweep": "Brinde do Rei",
		"dash": "Chama pra Resenha",
		"super": "Roda de Capoeira do Rei",
	},
	"win_quotes": [
		"Chegou o Rei da Resenha!",
		"Aumenta o som que a resenha não para!",
		"Coroa na cabeça e copo na mão.",
	],
	"voice": "whoosh",
}

const ESTILO := "tecnico"

## Grave Pesado: onda de som dourada que sai da caixa de som
const PODER := {"shape": "ring", "color": Color(1.0, 0.8, 0.25), "motion": "wave"}

## o copo fica sempre na mão de trás (não sai para golpear); os golpes saem da outra mão
const POSTURA := {"stance": 0.04, "lean": 2.0, "guard": 0.4, "bounce": 1.0, "swag": 1.0, "v": "dance", "d": "slump",
	"mao_fixa": "b", "alcance": 0.9}

const KIT := {
	"n": [
		["Tapinha do Rei", {"push": 1.2, "fx": "note"}],
		["Caixada", {"kd": true, "dmg": 1.15, "fx": "note"}],
		["Passinho Rasteiro", {"low": true, "fx": "coin"}],
		["Chute da Coroa", {"launch": true, "fx": "coin"}],
	],
	"spc": {
		"projectile": {"fx": "note"},
		## Rodada de Resenha: gira com a capa, dois golpes
		"spin": {"mech": "multi", "hits": 2, "fx": "coin", "dmg_mul": 1.15, "name": "Rodada de Resenha"},
		## Brinde do Rei: o brinde voa em curva e deixa o adversário tonto
		"sweep": {"mech": "shot", "pshape": "note", "pmotion": "arc", "pcolor": Color(1.0, 0.85, 0.3), "hypno": true, "fx": "note", "dmg_mul": 0.75, "low": false, "knockdown": false, "name": "Brinde do Rei"},
	},
	## Chama pra Resenha: puxa o adversário para perto
	"sig": {"kind": "dash", "name": "Chama pra Resenha", "mech": "pull", "fx": "note"},
	"def": {"name": "Capa Real", "type": "armor"},
	"tr": {
		"name": "Rei da Resenha",
		"aura": "sound",
		"col": Color(1.0, 0.8, 0.25),
		"scale": 1.06,
		"spd": 1.12,
		"dmg": 1.25,
		"pose": "tall",
		"sp": "Paredão de Som",
		## segunda postura: troca para a segunda foto (hang loose, caixa de som no alto)
		"arte": "evilasio_rei",
		## o hang loose fica parado na frente do peito; os golpes saem da mão da caixa de som
		"forma": {"postura": {"guard": 0.15}},
	},
	## Roda de Capoeira do Rei: joga capoeira (ginga, meia-lua, armada, martelo e meia-lua de compasso)
	## ao som do berimbau
	"ult": {"name": "Roda de Capoeira do Rei", "fx": "note", "finish": "spin", "estilo": "capoeira", "musica": "music_capoeira"},
	"combo": {"seq": ["punch", "punch_h", "kick_h"], "name": "Resenha Completa"},
	"win": {"pose": "dance", "fx": "coin"},
	"names": {"projectile": "Grave Pesado", "spin": "Rodada de Resenha", "dash": "Chama pra Resenha", "sweep": "Brinde do Rei"},
}
