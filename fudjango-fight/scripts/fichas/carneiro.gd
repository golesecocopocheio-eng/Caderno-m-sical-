extends RefCounted
## CARNEIRO ROOTS: poderes e supremos de lã, paz e reggae (28/12/2026). Ver scripts/comando_fx.gd.
const VERDE := Color(0.4, 0.9, 0.45)
const AMARELO := Color(1.0, 0.86, 0.3)
const VERMELHO := Color(1.0, 0.36, 0.32)
const LA := Color(0.95, 0.98, 1.0)

const CMDS := {
	"cr_novelo": {"tipo": "lanca", "cor": [AMARELO, VERDE, VERMELHO], "fx": "peace", "pecas": [["cr_novelo", 0.46]], "gira_mao": 8.0,
		"golpe": {"startup": 0.36, "push": 2.2}, "sons": [[0.36, "whoosh", 1.0, 1.0], [0.38, "cm_boing", 1.3, 0.6]],
		"tiros": [[0.0, {"pshape": "img:cr_novelo", "pmotion": "reto", "pspeed": 8.8, "py": 0.95, "gira": 13.0, "quica": true, "cresce": 0.5}]]},
	"cr_cajado": {"tipo": "arma", "cor": [AMARELO, VERDE, VERMELHO], "fx": "peace", "pecas": [["cr_cajado", 1.75]], "balancos": [0.06, 0.36],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.5, "sound": "kick"}, "sons": [[0.2, "whoosh", 1.0, 1.0], [0.24, "block", 1.2, 1.0], [0.5, "whoosh", 1.15, 1.0], [0.54, "block", 1.0, 1.1]]},
	"cr_nuvem": {"tipo": "desliza", "corpo": "surfa", "cima": 0.2, "cor": [LA, VERDE, AMARELO], "fx": "wind", "pecas": [["cr_nuvem", 0.6]], "altura": 0.34, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.2, "hy": 0.8, "push": 3.0, "speed": 9.5, "sound": "kick"}, "sons": [[0.13, "whoosh", 0.8, 1.1], [0.15, "g7_ovelha", 1.3, 0.6]]},
	"cr_cogumelo": {"tipo": "brota", "jorra": true, "cor": [VERDE, AMARELO, VERMELHO], "fx": "peace", "pecas": [["cr_cogumelo", 1.35]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "cm_plim", 0.8, 0.6], [0.5, "cm_boing", 0.8, 1.4]]},
	"cr_paz": {"tipo": "contra", "cor": [AMARELO, VERDE, VERMELHO], "fx": "peace", "pecas": [["cr_paz", 1.05]], "onde": [0.6, 0.5], "grito": "PAZ, IRMÃO!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.55, "push": 3.2, "sound": "kick"}, "sons": [[0.05, "sk_acorde", 1.2, 0.7]]},
}

const CENAS := {
	# CONTANDO CARNEIRINHOS: um, dois, três carneiros pulam nele, ele cochila e o maior de todos cai em cima
	"carneirinhos": {"dur": 6.1, "dist": 2.9, "txt": "HORA DE DORMIR...", "grito": "BONS SONHOS!", "cor": [LA, VERDE, AMARELO], "fx": "peace", "som_fim": "g7_ovelha", "noite": Color(0.04, 0.05, 0.2), "escuro": 0.7,
		"cam": [[0.0, 0.5, 1.7, 5.5], [1.0, 0.6, 1.95, 6.0]], "auxiliar": [0.6, 5.0],
		"objs": {
			"lua": {"img": "le_lua", "h": 1.0, "camada": 19, "z": -0.6, "x": [[0, 2.2]], "y": [[0.2, 5.5], [0.9, 3.3]]},
			"n1": {"img": "cr_nuvem", "h": 0.6, "camada": 20, "z": -0.5, "a": [[0, 0.85]], "x": [[0.2, -5.0], [6.0, -2.6]], "y": [[0, 3.2]]},
			"n2": {"img": "cr_nuvem", "h": 0.45, "camada": 20, "z": -0.55, "a": [[0, 0.7]], "x": [[0.2, 4.5], [6.0, 1.2]], "y": [[0, 2.7]]},
			"o1": {"img": "cr_ovelha", "h": 1.0, "vira": true, "camada": 43, "z": 0.48, "de": 1.00, "ate": 2.50, "x": [[1.00, -4.6], [1.75, -0.05, "reto"], [2.45, 4.4, "reto"]], "y": [[1.00, 0.5], [1.30, 0.5], [1.55, 2.5, "sobe"], [1.75, 2.0, "cai"], [2.00, 2.7, "sobe"], [2.30, 0.5, "cai"]], "r": [[1.30, 0.0], [1.45, -0.35], [1.75, 0.1], [2.25, 0.3], [2.35, 0.0]]},
			"o2": {"img": "cr_ovelha", "h": 1.0, "vira": true, "camada": 43, "z": 0.48, "de": 1.85, "ate": 3.35, "x": [[1.85, -4.6], [2.60, -0.05, "reto"], [3.30, 4.4, "reto"]], "y": [[1.85, 0.5], [2.15, 0.5], [2.40, 2.5, "sobe"], [2.60, 2.0, "cai"], [2.85, 2.7, "sobe"], [3.15, 0.5, "cai"]], "r": [[2.15, 0.0], [2.30, -0.35], [2.60, 0.1], [3.10, 0.3], [3.20, 0.0]]},
			"o3": {"img": "cr_ovelha", "h": 1.0, "vira": true, "camada": 43, "z": 0.48, "de": 2.70, "ate": 4.20, "x": [[2.70, -4.6], [3.45, -0.05, "reto"], [4.15, 4.4, "reto"]], "y": [[2.70, 0.5], [3.00, 0.5], [3.25, 2.5, "sobe"], [3.45, 2.0, "cai"], [3.70, 2.7, "sobe"], [4.00, 0.5, "cai"]], "r": [[3.00, 0.0], [3.15, -0.35], [3.45, 0.1], [3.95, 0.3], [4.05, 0.0]]},
			"grande": {"img": "cr_ovelha", "h": 2.9, "vira": true, "camada": 45, "z": 0.52, "de": 4.4, "x": [[0, -0.1]], "y": [[4.4, 6.5], [4.95, 1.4, "cai"], [5.1, 1.75], [5.25, 1.4], [5.5, 1.4], [5.95, 4.5, "sobe"]], "sy": [[4.94, 1.0], [5.0, 0.72], [5.15, 1.0]], "sx": [[4.94, 1.0], [5.0, 1.15], [5.15, 1.0]]}},
		"opp": {"sy": [[1.73, 1.0], [1.8, 0.75], [2.0, 1.0], [2.58, 1.0], [2.65, 0.72], [2.85, 1.0], [3.43, 1.0], [3.5, 0.68], [3.8, 1.0], [4.94, 1.0], [5.0, 0.25], [5.5, 0.3], [5.65, 1.0]], "y": [[3.9, 0.0], [4.2, -0.58], [5.5, -0.58], [5.95, 1.1, "sobe"]], "r": [[3.9, 0.0], [4.2, 1.571], [5.5, 1.571], [6.0, 5.0]]},
		"eu": [[0.0, "aponta"], [1.0, "toca"], [3.9, "ri"], [4.4, "levanta"], [5.0, "danca"]], "preso": [[0.0, "medo"], [1.75, "tonto"], [5.5, "voa"]],
		"ritmo": [[0.8, 4.4, 0.64, "sk_acorde", 0.8, 0.45, "note", 0.4, 1.8]],
		"ev": [[0.9, "som", "g7_ovelha", 1.1, 0.8], [1.75, "bate", "star", 0, 1.6], [1.75, "som", "cm_boing", 1.1, 1.0], [1.8, "pop", "UM CARNEIRINHO...", 1], [2.3, "som", "g7_ovelha", 1.2, 0.7], [2.6, "bate", "star", 1, 1.7], [2.6, "som", "cm_boing", 1.25, 1.0], [2.65, "pop", "DOIS CARNEIRINHOS...", 2], [3.15, "som", "g7_ovelha", 1.3, 0.7], [3.45, "bate", "star", 2, 1.9], [3.45, "som", "cm_boing", 1.4, 1.0], [3.5, "pop", "TRÊS CARNEIRINHOS...", 1], [4.2, "som", "block", 0.6, 0.8], [4.25, "pop", "ZZZ...", 0], [4.45, "som", "g7_ovelha", 0.6, 1.2], [4.75, "voz", "golpe"],
			[4.95, "bate", "star", 0, 3.2], [4.95, "som", "gr_canhao", 0.9, 1.4], [4.95, "tela", 0.4], [4.95, "treme", 0.75]]},
	# VAN DA PAZ: a van colorida pega o adversário no teto, vai no balanço do reggae e freia de repente
	"van_paz": {"dur": 6.0, "dist": 2.8, "txt": "BORA VIAJAR!", "grito": "PAZ E PANCADA!", "cor": [VERDE, AMARELO, VERMELHO], "fx": "peace", "som_fim": "g3_buzina", "noite": Color(0.03, 0.09, 0.05), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.7, 5.5], [1.2, 0.6, 2.0, 6.2]], "auxiliar": [0.5, 5.0],
		"objs": {
			"van": {"img": "cr_van", "h": 1.9, "vira": true, "camada": 43, "z": 0.45, "de": 0.7, "x": [[0.7, -9.0], [1.6, -0.2, "reto"], [2.0, 0.6], [2.8, -0.5], [3.6, 0.6], [4.3, -0.8], [4.75, 0.5, "cai"], [5.3, 0.4], [6.0, 9.0, "cai"]], "y": [[0, 0.95]], "r": [[1.55, 0.0], [1.65, -0.12], [1.9, 0.0], [4.7, 0.0], [4.8, 0.2], [5.05, 0.0]], "treme": {"y": [[0.03, 40.0, 0.7, 1.6], [0.07, 9.8, 1.9, 4.4], [0.03, 40.0, 4.4, 6.0]], "r": [[0.05, 9.8, 1.9, 4.4]]}},
			"fum": {"img": "cr_nuvem", "h": 0.6, "camada": 42, "z": 0.4, "de": 4.75, "ate": 5.7, "x": [[4.75, -1.6], [5.6, -2.6]], "y": [[4.75, 0.3], [5.6, 1.1]], "s": [[4.75, 0.4], [5.6, 1.5]], "a": [[4.75, 0.9], [5.6, 0.0]]}},
		"opp": {"x": [[1.6, 0.0], [2.0, 0.6], [2.8, -0.5], [3.6, 0.6], [4.3, -0.8], [4.75, 0.5, "cai"], [5.4, 2.2, "sobe"]], "y": [[1.5, 0.0], [1.7, 2.7, "sobe"], [1.95, 1.85, "cai"], [4.75, 1.85], [5.0, 2.5, "sobe"], [5.4, 0.0, "cai"], [5.55, 0.3], [5.75, -0.4]], "r": [[1.5, 0.0], [1.95, 6.283], [4.75, 6.283], [5.4, 10.5], [5.75, 14.1]], "treme": {"y": [[0.07, 9.8, 1.95, 4.4]]}},
		"eu": [[0.0, "levanta"], [1.6, "danca"], [4.2, "aponta"], [4.7, "manda"], [5.2, "ri"]], "preso": [[0.0, "medo"], [1.5, "voa"], [1.95, "danca"], [4.3, "medo"], [4.75, "voa"]],
		"ritmo": [[1.9, 4.4, 0.64, "sk_acorde", 1.0, 0.7, "note", 0.4, 1.8], [2.22, 4.4, 0.64, "sk_tambor", 1.0, 0.7]],
		"ev": [[0.7, "som", "gr_moto", 0.8, 1.0], [1.2, "som", "g3_buzina", 1.3, 0.8], [1.58, "bate", "star", 1, 1.9], [1.58, "som", "cm_boing", 0.9, 1.1], [1.58, "treme", 0.3], [2.1, "pop", "SOBE O SOM!", 1], [2.5, "bate", "note", 0, 1.5], [3.1, "bate", "note", 1, 1.5], [3.7, "bate", "note", 2, 1.6], [4.2, "bate", "note", 0, 1.7], [4.35, "pop", "CHEGAMOS!", 0], [4.4, "som", "gr_moto", 1.1, 1.1], [4.6, "voz", "golpe"], [4.75, "som", "kv_desliza", 0.6, 1.3], [4.75, "bate", "star", 2, 2.2], [4.75, "treme", 0.4],
			[5.4, "bate", "rock", 1, 3.0], [5.4, "som", "gr_canhao", 1.0, 1.3], [5.4, "tela", 0.4], [5.4, "treme", 0.65]]},
}
