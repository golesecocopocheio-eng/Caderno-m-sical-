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
	## arte nova (24/12/2026): a caixa de som fica no chão ao lado dele (recortada da arte, tools/evilasio_caixa.py)
	"no_chao": {"img": "evilasio_caixa", "altura": 0.236, "dx": -0.28},
	"bio": "Onde ele chega a resenha começa: caixa de som no ombro, copo na mão e uma capa de rei. O grave da caixa derruba qualquer um.",
	"style": "Capoeirista: ginga, esquiva, bênção, meia-lua, rasteira e armada; de longe, o grave da caixa de som.",
	"color": Color(1.0, 0.8, 0.2),
	"speed": 3.6,
	"power": 1.266,
	"specials": {
		"projectile": "Grave Pesado",
		"spin": "Armada Rodada",
		"sweep": "Rasteira do Rei",
		"dash": "Chama pra Roda",
		"super": "Roda de Capoeira do Rei",
	},
	"win_quotes": [
		"Chegou o Rei da Resenha!",
		"Aumenta o som que a resenha não para!",
		"Coroa na cabeça e copo na mão.",
	],
	"voice": "whoosh",
}

const ESTILO := "acrobatico"

## Grave Pesado: onda de som dourada que sai da caixa de som
const PODER := {"shape": "ring", "color": Color(1.0, 0.8, 0.25), "motion": "wave"}

## capoeirista: fica na ginga; o copo fica na mão de trás e os golpes são quase todos de perna
const POSTURA := {"stance": 0.06, "lean": 2.0, "guard": 0.4, "bounce": 1.0, "swag": 1.0, "v": "dance", "d": "slump",
	"mao_fixa": "f", "alcance": 0.9, "ginga": 1.0}   # arte nova (24/12/2026): o copo agora está na mão da frente

const KIT := {
	## poderes de comando próprios (scripts/fichas/evilasio.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "ev_coroa", "volta": "ev_berimbau", "frente": "ev_tapete", "baixo": "ev_gelo", "tras": "ev_ginga"},
	"cpu_cmds": {"perto": ["ev_tapete", "ev_berimbau", "ev_tapete", "ev_berimbau"], "meio": ["ev_tapete", "ev_berimbau", "ev_tapete"], "longe": ["ev_coroa", "ev_coroa", "ev_gelo"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre
	"ults": {"frente": {"name": "Churrasco da Resenha", "cena": "churrasco_rei"}, "tras": {"name": "Paredão da Resenha", "cena": "paredao_rei"}},
	"n": [
		## golpes de capoeira (sem o som do super: o berimbau só toca na Roda de Capoeira)
		["Bênção", {"dmg": 1.25, "spd": 0.85, "push": 1.5, "pose": "k1", "reach": 0.3}],
		["Meia-lua de Frente", {"kd": true, "dmg": 1.15, "pose": "k2", "reach": 0.2}],
		["Rasteira", {"low": true, "kd": true, "dmg": 1.35, "spd": 0.85, "pose": "lk"}],
		["Armada", {"launch": true, "pose": "k2", "reach": 0.15}],
	],
	"spc": {
		"ev_coroa": {"name": "Coroa Bumerangue", "fx": "coin", "cmd": "↓↘→ + SP", "desc": "a coroa vai girando e volta"},
		"ev_berimbau": {"name": "Berimbau Duplo", "fx": "note", "cmd": "↓↙← + SP", "desc": "duas batidas de berimbau"},
		"ev_tapete": {"name": "Tapete Real", "fx": "coin", "cmd": "→→ + SP", "desc": "desliza no tapete vermelho e derruba por baixo"},
		"ev_gelo": {"name": "Chuva de Gelo", "fx": "gelo", "cmd": "↓↓ + SP", "desc": "três pedras de gelo do copo caem na cabeça"},
		"ev_ginga": {"name": "Ginga do Rei", "fx": "wind", "cmd": "←→ + SP", "desc": "espera o golpe na ginga e responde"},
		"projectile": {"fx": "note"},
		## Armada Rodada: gira com a capa e passa a perna duas vezes
		"spin": {"mech": "multi", "hits": 2, "fx": "wind", "dmg_mul": 1.15, "name": "Armada Rodada"},
		## Rasteira do Rei: rasteira baixa que derruba
		"sweep": {"fx": "wind", "name": "Rasteira do Rei"},
	},
	## Chama pra Resenha: puxa o adversário para perto
	"sig": {"kind": "dash", "name": "Chama pra Roda", "mech": "pull", "fx": "wind"},
	## Esquiva da Ginga: sai do golpe com o corpo, deixando um rastro
	"def": {"name": "Esquiva da Ginga", "type": "evade"},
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
	"combo": {"seq": ["punch", "punch_h", "kick_h"], "name": "Volta ao Mundo"},
	"win": {"pose": "dance", "fx": "coin"},
	"names": {"projectile": "Grave Pesado", "spin": "Armada Rodada", "dash": "Chama pra Roda", "sweep": "Rasteira do Rei"},
}
