extends RefCounted
## GASTON: poderes e supremos do rato da pizza (lista aprovada pelo Sanka em 27/12/2026). Ver scripts/comando_fx.gd.
const QUEIJO := Color(1.0, 0.84, 0.3)
const CAPA := Color(1.0, 0.28, 0.25)
const ROSA := Color(1.0, 0.7, 0.72)
const PEDRA := Color(0.8, 0.84, 0.95)

const CMDS := {
	"ga_queijo": {"tipo": "lanca", "cor": [QUEIJO, ROSA, CAPA], "fx": "pasta", "pecas": [["ga_queijo", 0.5]], "gira_mao": 18.0,
		"golpe": {"startup": 0.32, "push": 2.0}, "sons": [[0.05, "whoosh", 1.5, 0.6], [0.32, "whoosh", 1.15, 1.0]],
		"tiros": [[0.0, {"pshape": "img:ga_queijo", "pmotion": "boomerang", "pspeed": 7.8, "py": 1.1, "gira": 19.0}]]},
	"ga_cauda": {"tipo": "arma", "cor": [ROSA, QUEIJO, PEDRA], "fx": "slash", "pecas": [["ga_cauda", 1.75]], "balancos": [0.06, 0.36],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.5, "sound": "kick"}, "sons": [[0.2, "whoosh", 1.5, 1.0], [0.25, "block", 1.8, 0.8], [0.5, "whoosh", 1.7, 1.0], [0.55, "block", 1.5, 1.0]]},
	"ga_patins": {"tipo": "desliza", "corpo": "surfa", "cima": 0.09, "cor": [QUEIJO, ROSA, CAPA], "fx": "pasta", "pecas": [["ga_patins", 0.42]], "altura": 0.2, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.15, "hy": 0.8, "push": 3.0, "speed": 9.6, "sound": "kick"}, "sons": [[0.13, "kv_desliza", 1.2, 1.0], [0.16, "gr_guincho", 1.0, 0.6]]},
	"ga_bueiro": {"tipo": "brota", "cor": [PEDRA, QUEIJO, ROSA], "fx": "rock", "pecas": [["ga_bueiro", 0.55]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "block", 0.5, 0.7], [0.5, "bell", 0.6, 0.8], [0.52, "ml_grave", 1.2, 0.9]]},
	"ga_ratoeira": {"tipo": "puxa", "cor": [QUEIJO, ROSA, PEDRA], "fx": "star", "pecas": [["ga_fio", 0.12], ["ga_ratoeira", 0.42]], "grito": "CAÍSTE!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 1.3, 0.9]], "sons_puxa": [[0.0, "block", 1.6, 1.2], [0.0, "gr_guincho", 1.2, 0.7]]},
}

const CENAS := {
	# INVASÃO DOS RATOS: ele assobia, o bando passa por cima, carrega o adversário e o rato maior fecha a conta
	"invasao_ratos": {"dur": 6.0, "dist": 2.7, "txt": "¡VENGAN, MUCHACHOS!", "grito": "¡DALE, DALE!", "cor": [QUEIJO, CAPA, PEDRA], "fx": "star", "som_fim": "gr_guincho", "noite": Color(0.05, 0.04, 0.09), "escuro": 0.62,
		"cam": [[0.0, 0.5, 1.6, 5.2], [1.5, 0.65, 1.55, 5.3]], "auxiliar": [0.8, 5.0],
		"objs": {
			"r1": {"img": "ga_rato", "h": 0.62, "vira": true, "camada": 43, "z": 0.5, "de": 0.9, "x": [[0.9, -6.5], [2.9, 6.0, "reto"]], "y": [[0, 0.3]], "treme": {"y": [[0.07, 26.0, 0.0, 9.0]], "r": [[0.08, 26.0, 0.0, 9.0]]}},
			"r2": {"img": "ga_rato", "h": 0.55, "vira": true, "camada": 26, "z": 0.1, "de": 1.1, "x": [[1.1, -6.5], [3.1, 6.0, "reto"]], "y": [[0, 0.36]], "treme": {"y": [[0.07, 29.0, 0.0, 9.0]], "r": [[0.08, 29.0, 0.0, 9.0]]}},
			"r3": {"img": "ga_rato", "h": 0.7, "vira": true, "camada": 44, "z": 0.55, "de": 1.35, "x": [[1.35, -6.5], [3.4, 6.0, "reto"]], "y": [[0, 0.3]], "treme": {"y": [[0.08, 24.0, 0.0, 9.0]], "r": [[0.08, 24.0, 0.0, 9.0]]}},
			"r4": {"img": "ga_rato", "h": 0.58, "vira": true, "camada": 27, "z": 0.12, "de": 1.6, "x": [[1.6, -6.5], [3.7, 6.0, "reto"]], "y": [[0, 0.38]], "treme": {"y": [[0.07, 27.0, 0.0, 9.0]], "r": [[0.08, 27.0, 0.0, 9.0]]}},
			"r5": {"img": "ga_rato", "h": 0.66, "vira": true, "camada": 45, "z": 0.56, "de": 1.85, "x": [[1.85, -6.5], [2.9, -0.4, "reto"], [4.2, 0.1], [4.9, 6.0, "cai"]], "y": [[0, 0.3]], "treme": {"y": [[0.08, 25.0, 0.0, 9.0]], "r": [[0.08, 25.0, 0.0, 9.0]]}},
			"r6": {"img": "ga_rato", "h": 0.66, "vira": true, "camada": 45, "z": 0.56, "de": 2.05, "x": [[2.05, -6.0], [3.0, 0.5, "reto"], [4.2, 0.9], [4.9, 6.5, "cai"]], "y": [[0, 0.3]], "treme": {"y": [[0.08, 23.0, 0.0, 9.0]], "r": [[0.08, 23.0, 0.0, 9.0]]}},
			"r7": {"img": "ga_rato", "h": 0.6, "vira": true, "camada": 26, "z": 0.1, "de": 2.2, "x": [[2.2, -6.5], [3.1, 0.0, "reto"], [4.2, 0.5], [4.9, 6.5, "cai"]], "y": [[0, 0.36]], "treme": {"y": [[0.08, 28.0, 0.0, 9.0]], "r": [[0.08, 28.0, 0.0, 9.0]]}},
			"chefe": {"img": "ga_rato", "h": 1.85, "vira": true, "camada": 42, "z": 0.48, "de": 4.3, "x": [[4.3, -7.5], [5.2, -0.9, "reto"], [5.9, 0.6, "sobe"]], "y": [[0, 0.9]], "r": [[5.1, 0.0], [5.3, -0.25], [5.7, 0.0]], "treme": {"y": [[0.12, 20.0, 0.0, 5.2]]}}},
		"opp": {"x": [[3.0, 0.0], [4.2, 0.5], [4.5, 0.3], [5.2, 0.3], [5.9, 1.4, "sobe"]], "y": [[2.0, 0.0], [2.15, 0.3], [2.3, 0.0], [2.5, 0.35], [2.7, 0.1], [2.95, 0.15], [3.2, 0.45], [4.3, 0.45], [4.6, 0.0, "cai"], [5.2, 0.0], [5.7, 1.0, "sobe"]], "r": [[2.8, 0.0], [3.2, 1.45], [4.3, 1.5], [4.6, 0.0], [5.2, 0.0], [5.9, 2.4]], "treme": {"y": [[0.07, 26.0, 3.2, 4.3]]}},
		"eu": [[0.0, "levanta"], [1.0, "aponta"], [1.9, "ri"], [4.2, "levanta"], [4.9, "manda"]], "preso": [[0.0, "medo"], [2.0, "tonto"], [2.9, "voa"], [4.6, "tonto"], [5.2, "voa"]],
		"ritmo": [[0.9, 4.3, 0.24, "gr_guincho", 1.2, 0.45], [4.3, 5.2, 0.2, "ml_grave", 1.0, 0.6]],
		"ev": [[0.1, "som", "cm_apito", 1.5, 0.7], [0.9, "pop", "¿QUÉ ES ESO?", 0], [2.05, "bate", "star", 0, 1.5], [2.25, "bate", "star", 1, 1.4], [2.45, "bate", "star", 2, 1.5], [2.7, "bate", "star", 0, 1.5], [2.95, "bate", "star", 1, 1.6], [3.2, "pop", "CARREGA!", 0], [3.6, "bate", "star", 2, 1.4], [4.0, "bate", "star", 0, 1.4], [4.35, "pop", "¡EL JEFE!", 1], [4.6, "som", "block", 0.6, 1.0], [5.0, "voz", "golpe"],
			[5.2, "bate", "rock", 0, 2.8], [5.2, "som", "gr_canhao", 0.9, 1.2], [5.2, "tela", 0.4], [5.2, "treme", 0.6]]},
	# ENTREGA EXPRESSA: a moto da pizza passa indo e voltando, a caixa fecha em cima dele e explode
	"entrega_expressa": {"dur": 6.0, "dist": 2.7, "txt": "¡PEDIDO SALIENDO!", "grito": "¡PIDA Y RECIBA!", "cor": [CAPA, QUEIJO, Color(1.0, 0.55, 0.15)], "fx": "pasta", "som_fim": "kv_fogo", "noite": Color(0.09, 0.03, 0.04), "escuro": 0.58,
		"cam": [[0.0, 0.5, 1.6, 5.2], [1.4, 0.65, 1.65, 5.3]], "auxiliar": [0.6, 5.0],
		"objs": {
			"moto1": {"img": "ga_moto", "h": 1.5, "vira": true, "camada": 43, "z": 0.5, "de": 0.9, "ate": 2.6, "x": [[0.9, -8.0], [1.7, -0.6, "reto"], [2.5, 7.0, "reto"]], "y": [[0, 0.75]], "r": [[1.55, 0.0], [1.7, -0.3], [2.0, 0.0]], "treme": {"y": [[0.03, 50.0, 0.0, 9.0]]}},
			"moto2": {"img": "ga_moto", "h": 1.5, "vira": false, "camada": 43, "z": 0.5, "de": 2.7, "ate": 4.4, "x": [[2.7, 8.0], [3.4, 0.6, "reto"], [4.3, -8.0, "reto"]], "y": [[0, 0.75]], "r": [[3.25, 0.0], [3.4, 0.3], [3.7, 0.0]], "treme": {"y": [[0.03, 50.0, 0.0, 9.0]]}},
			"caixa": {"img": "ga_caixa", "h": 1.35, "camada": 44, "z": 0.52, "de": 4.1, "ate": 5.35, "y": [[4.1, 6.0], [4.45, 0.62, "cai"]], "sy": [[4.45, 1.0], [4.53, 0.75], [4.68, 1.0]], "s": [[4.7, 1.0], [5.3, 1.3]], "treme": {"r": [[0.06, 48.0, 4.7, 5.4]], "x": [[0.04, 60.0, 4.7, 5.4]]}},
			"p1": {"img": "ba_pizza", "h": 0.8, "camada": 45, "z": 0.55, "de": 5.35, "x": [[5.35, 0.0], [6.0, -2.4]], "y": [[5.35, 1.0], [5.65, 2.8, "sobe"], [6.0, 2.2, "cai"]], "r": [[5.35, 0.0], [6.0, -9.0]]},
			"p2": {"img": "ba_pizza", "h": 0.8, "camada": 45, "z": 0.55, "de": 5.35, "x": [[5.35, 0.0], [6.0, 2.0]], "y": [[5.35, 1.0], [5.65, 3.0, "sobe"], [6.0, 2.4, "cai"]], "r": [[5.35, 0.0], [6.0, 9.0]]}},
		"opp": {"x": [[1.7, 0.0], [2.2, 0.5], [2.6, 0.2], [3.4, 0.2], [3.8, -0.3], [4.2, 0.0]], "y": [[1.68, 0.0], [2.05, 1.5, "sobe"], [2.5, 0.0, "cai"], [3.38, 0.0], [3.75, 1.7, "sobe"], [4.25, 0.0, "cai"], [5.35, 0.1], [5.9, 1.0, "sobe"]], "r": [[1.68, 0.0], [2.5, 6.28], [3.38, 6.28], [4.25, 0.0], [5.35, 0.0], [6.0, 3.0]], "vis": [[4.44, 1.0], [4.45, 0.0], [5.34, 0.0], [5.35, 1.0]]},
		"eu": [[0.0, "aponta"], [0.8, "levanta"], [1.8, "ri"], [2.6, "aponta"], [3.5, "ri"], [4.1, "manda"], [4.7, "ri"], [5.2, "levanta"]], "preso": [[0.0, "medo"], [1.68, "voa"], [2.5, "tonto"], [3.38, "voa"], [4.25, "tonto"], [5.35, "voa"]],
		"ev": [[0.9, "som", "gr_moto", 1.0, 1.0], [1.1, "pop", "BI-BI!", 1], [1.7, "bate", "star", 1, 2.2], [1.7, "som", "cm_boing", 0.8, 1.1], [1.7, "treme", 0.45], [2.5, "som", "block", 0.7, 1.0], [2.65, "som", "gr_moto", 1.15, 1.0], [2.75, "pop", "ESQUECI O TROCO!", 1], [3.4, "bate", "star", 2, 2.4], [3.4, "som", "cm_boing", 1.0, 1.1], [3.4, "treme", 0.45], [4.45, "som", "block", 0.5, 1.4], [4.45, "treme", 0.45], [4.46, "fx", 0.0, 0.2, "ring", 1, 2.6], [4.5, "pop", "ASSINA AQUI!", 0],
			[4.9, "fx", 0.0, 1.3, "fire", 2, 1.4], [5.1, "voz", "golpe"], [5.35, "som", "kv_explode", 1.0, 1.4], [5.35, "tela", 0.45], [5.35, "treme", 0.65], [5.36, "bate", "pasta", 0, 2.8], [5.38, "fx", 0.0, 1.0, "fire", 2, 2.8]]},
}
