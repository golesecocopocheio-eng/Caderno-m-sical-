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
	## poderes de comando novos (27/12/2026, scripts/todos_fx.gd; nomes em tools/poderes_todos.py). Os de sempre continuam nos mesmos botões
	"cmds": {"meia": "pd_barolo_meia", "volta": "pd_barolo_volta", "frente": "pd_barolo_frente", "baixo": "pd_barolo_baixo", "tras": "pd_barolo_tras"},
	"cpu_cmds": {"perto": ["pd_barolo_volta", "pd_barolo_frente", "pd_barolo_baixo"], "meio": ["pd_barolo_frente", "pd_barolo_volta", "pd_barolo_baixo", "pd_barolo_tras"], "longe": ["pd_barolo_meia", "pd_barolo_tras"]},
	## três supremos pela direção (mesmo dano): ULT = o de sempre; → + ULT = Cozinha Punk; ← + ULT = Panelão de Macarrão
	"ults": {"frente": {"name": "Cozinha Punk", "cena": "pd_seq"}, "tras": {"name": "Panelão de Macarrão", "cena": "pd_cai"}},
	"n": [
		["Rolo na Testa", {"fx": "spark", "stun": 0.25}],
		["Rolada de Massa", {"kd": true, "push": 1.5, "fx": "rock"}],
		["Bota Punk", {"fx": "star"}],
		["Chicote de Espaguete", {"reach": 0.65, "pull": true, "fx": "pasta"}],
	],
	"sig": {"kind": "spin", "name": "Tornado de Macarrão", "mech": "multi", "hits": 4, "pull": true, "fx": "pasta"},
	"spc": {
		"pd_barolo_meia": {"name": "Almôndega Bala", "fx": "nhoque", "cmd": "↓↘→ + SP", "desc": "voa longe e fura a defesa"},
		"pd_barolo_volta": {"name": "Rolo Vai e Volta", "fx": "nhoque", "cmd": "↓↙← + SP", "desc": "vai e volta: acerta na ida e na volta"},
		"pd_barolo_frente": {"name": "Pogo Punk", "fx": "nhoque", "cmd": "→→ + SP", "desc": "avança e atropela"},
		"pd_barolo_baixo": {"name": "Panelada no Chão", "fx": "nhoque", "cmd": "↓↓ + SP", "desc": "treme o chão e derruba (quem pula escapa)"},
		"pd_barolo_tras": {"name": "Fumaça do Molho", "fx": "nhoque", "cmd": "←→ + SP", "desc": "some e aparece atrás do adversário"},
		"projectile": {"fx": "nhoque"}},   # o nhoque só muda o visual: dano e alcance iguais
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
