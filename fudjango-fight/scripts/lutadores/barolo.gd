extends RefCounted
## BAROLO PUNK — O Rebelde
## Tudo deste lutador num lugar só: ficha, estilo de luta, poder à distância,
## postura/animação e kit de superpoderes (ClanSuperPowerSystem).

const INFO := {
	"name": "BAROLO PUNK",
	"title": "O Rebelde",
	"height": 1.7,
	"face": -1,
	"bio": "Velho punk careca de barba branca, colete de couro com tachas e calça xadrez vermelha. Briga com um rolo de massa numa mão e um punhado de espaguete na outra. Não respeita regra nenhuma.",
	"style": "Imprevisível: avança, provoca e bate sem parar.",
	"color": Color(0.95, 0.15, 0.6),
	"speed": 3.1,
	"power": 1.070,
	"specials": {
		"projectile": "Espaguete e Nhoque do Poder",
		"spin": "Rolo Giratório",
		"sweep": "Rasteira de Talharim",
		"dash": "Pogo Bate-Cabeça",
		"super": "Macarronada Suprema",
	},
	"win_quotes": ["Mamma mia! Sem chance pra tu!", "Isso aqui é punk... e al dente!", "Espaguete, bagunça e vitória!"],
	"voice": "screech",
}

## estilo de luta (CombatData.STYLES): rapido, pesado, acrobatico, tecnico ou imprevisivel
const ESTILO := "imprevisivel"

## poder à distância: forma, cor e trajetória (Powers)
const PODER := {"shape": "spaghetti_nhoque", "color": Color(1.0, 0.85, 0.45), "motion": "wave"}

## postura e personalidade da animação (FighterModel)
const POSTURA := {"stance": 0.04, "lean": -2.0, "guard": 0.3, "bounce": 0.8, "swag": 1.0, "v": "rock", "d": "slump",
	"mao_fixa": "b",   # a mão do rolo de massa não sobe na frente do rosto; os golpes saem da outra
	"deitado_sobre_objeto": true}   # 5.10.36: caído, deita por cima do rolo (não fica apoiado nele no ar)

## superpoderes: golpes, especiais, defesa, transformação, Ultimate, combo e vitória
const KIT := {
	"n": [
		["Rolo na Testa", {"fx": "spark", "stun": 0.25}],
		["Rolada de Massa", {"kd": true, "push": 1.5, "fx": "rock"}],
		["Bota Punk", {"fx": "star"}],
		["Chicote de Espaguete", {"reach": 0.65, "pull": true, "fx": "pasta"}],
	],
	"sig": {"kind": "spin", "name": "Tornado de Macarrão", "mech": "multi", "hits": 4, "pull": true, "fx": "pasta"},
	"spc": {
		"projectile": {"fx": "nhoque"},   # o nhoque só muda o visual: dano e alcance iguais
		## poderes de comando (27/12/2026, scripts/fichas/barolo.gd); os quatro de sempre continuam nos mesmos botões
		"ba_pizza": {"name": "Pizza Voadora", "fx": "pasta", "cmd": "↓↘→ + SP", "desc": "a pizza vai girando e volta para a mão"},
		"ba_compressor": {"name": "Rolo Compressor", "fx": "rock", "cmd": "↓↙← + SP", "desc": "um rolo de massa gigante passa por cima"},
		"ba_molho": {"name": "Deslize no Molho", "fx": "splash", "cmd": "→→ + SP", "desc": "escorrega no molho e derruba por baixo"},
		"ba_parmesao": {"name": "Chuva de Parmesão", "fx": "pasta", "cmd": "↓↓ + SP", "desc": "três pedaços de queijo caem na cabeça"},
		"ba_laco": {"name": "Laço de Espaguete", "fx": "pasta", "cmd": "←→ + SP", "desc": "laça de longe e puxa"},
	},
	"cmds": {"meia": "ba_pizza", "volta": "ba_compressor", "frente": "ba_molho", "baixo": "ba_parmesao", "tras": "ba_laco"},
	"cpu_cmds": {"perto": ["ba_molho", "ba_parmesao", "ba_molho"], "meio": ["ba_molho", "ba_laco", "ba_molho"], "longe": ["ba_pizza", "ba_laco", "ba_pizza"]},   # 28/12: golpes mais rápidos primeiro
	"ults": {"frente": {"name": "Forno a Lenha", "cena": "forno_lenha"}, "tras": {"name": "Panela de Pressão", "cena": "panela_pressao"}},
	"def": {"name": "Muralha de Massa", "type": "shell"},
	"tr": {
		"name": "Chef Punk Supremo",
		"aura": "pasta",
		"col": Color(1.0, 0.85, 0.45),
		"scale": 1.1,
		"spd": 1.05,
		"dmg": 1.25,
		"armor": true,
		"pose": "heavy",
		"sp": "Enrolada Total",
	},
	"ult": {"name": "Macarronada Suprema", "fx": "nhoque", "finish": "spin"},
	"combo": {
		"seq": ["kick", "punch_h", "punch", "kick_h"],
		"name": "Al Dente",
	},
	"win": {"pose": "hat_tip", "fx": "pasta", "prop": "campari"},   # comemora bebendo um Campari
}
