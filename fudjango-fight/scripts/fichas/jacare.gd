extends RefCounted
## JACARÉ ZÉ: poderes e supremos do pântano (28/12/2026). Ver scripts/comando_fx.gd.
const VERDE := Color(0.62, 0.88, 0.34)
const LAMA := Color(0.72, 0.52, 0.32)
const OSSO := Color(1.0, 0.98, 0.88)
const FOGO := Color(1.0, 0.6, 0.2)
const AGUA := Color(0.42, 0.78, 0.95)

const CMDS := {
	"jc_lama": {"tipo": "lanca", "cor": [LAMA, VERDE, OSSO], "fx": "rock", "pecas": [["jc_lama", 0.42]], "gira_mao": 6.0,
		"golpe": {"startup": 0.38, "push": 1.2}, "sons": [[0.06, "whoosh", 0.7, 0.6], [0.38, "whoosh", 0.8, 1.0], [0.4, "cm_splat", 0.8, 0.9]],
		"tiros": [[0.0, {"pshape": "img:jc_lama", "pmotion": "reto", "pspeed": 7.6, "py": 1.1, "psize": 0.8, "cresce": 0.9, "gira": 4.0, "gelado": true}]]},
	"jc_tora": {"tipo": "arma", "cor": [LAMA, VERDE, OSSO], "fx": "rock", "pecas": [["jc_tora", 1.65]], "balancos": [0.06, 0.4],
		"golpe": {"startup": 0.2, "active": 0.56, "partes": 2.0, "reach": 1.95, "push": 1.0, "speed": 1.4, "sound": "kick"}, "sons": [[0.22, "whoosh", 0.7, 1.0], [0.26, "block", 0.7, 1.2], [0.56, "whoosh", 0.8, 1.0], [0.6, "block", 0.55, 1.3]]},
	"jc_barco": {"tipo": "desliza", "corpo": "surfa", "cima": 0.16, "cor": [AGUA, VERDE, OSSO], "fx": "splash", "pecas": [["jc_barco", 1.15]], "altura": 0.52, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.14, "active": 0.42, "reach": 1.35, "hy": 0.7, "push": 3.0, "speed": 9.4, "sound": "kick"}, "sons": [[0.06, "gr_moto", 0.9, 1.0], [0.14, "cm_splash", 0.9, 0.9]]},
	"jc_coturnos": {"tipo": "chuva", "cor": [OSSO, LAMA, VERDE], "fx": "star", "pecas": [["jc_coturno", 0.6], ["jc_coturno", 0.54], ["jc_coturno", 0.76]], "n": 3, "passo": 0.2, "antes": 0.3, "raio": 0.7,
		"golpe": {"startup": 0.5, "active": 0.45, "partes": 3.0, "push": 0.4, "hitstun": 0.5}, "sons": [[0.2, "whoosh", 0.7, 0.8], [0.5, "block", 1.0, 1.0], [0.7, "block", 1.15, 1.0], [0.9, "block", 0.8, 1.2]]},
	"jc_couro": {"tipo": "contra", "cor": [VERDE, OSSO, FOGO], "fx": "star", "pecas": [["jc_escudo", 1.15]], "onde": [0.58, 0.5], "grito": "COURO DURO!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.55, "push": 3.2, "sound": "kick"}, "sons": [[0.05, "block", 0.8, 0.8]]},
}

const CENAS := {
	# TANQUE DO PÂNTANO: chega o tanque, três tiros e ele passa por cima
	"tanque_pantano": {"dur": 6.1, "dist": 3.0, "txt": "CHAMA O TANQUE!", "grito": "IMPLACÁVEL!", "cor": [FOGO, VERDE, OSSO], "fx": "fire", "som_fim": "gr_canhao", "noite": Color(0.05, 0.07, 0.03), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.7, 5.5], [1.2, 0.5, 1.75, 6.0]], "auxiliar": [0.5, 4.4],
		"objs": {
			"tanque": {"img": "jc_tanque", "h": 1.75, "vira": true, "camada": 44, "z": 0.5, "de": 0.6, "x": [[0.6, -9.0], [1.6, -3.3, "sobe"], [2.0, -3.3], [2.08, -3.6], [2.3, -3.3], [2.65, -3.3], [2.73, -3.6], [2.95, -3.3], [3.3, -3.3], [3.38, -3.7], [3.6, -3.3], [4.3, -3.6], [5.0, -0.9, "cai"], [5.7, 6.5, "reto"]], "y": [[0, 0.88], [4.95, 0.88], [5.05, 1.15], [5.25, 0.88]], "r": [[4.95, 0.0], [5.05, -0.15], [5.25, 0.0]], "treme": {"y": [[0.02, 50.0, 0.6, 9.0]]}},
			"b1": {"img": "ni_bala", "h": 0.42, "camada": 45, "z": 0.52, "de": 2.02, "ate": 2.22, "x": [[2.02, -1.7], [2.2, 0.0, "reto"]], "y": [[2.02, 1.35], [2.2, 1.15]]},
			"b2": {"img": "ni_bala", "h": 0.42, "camada": 45, "z": 0.52, "de": 2.67, "ate": 2.87, "x": [[2.67, -1.7], [2.85, 0.0, "reto"]], "y": [[2.67, 1.35], [2.85, 0.9]]},
			"b3": {"img": "ni_bala", "h": 0.62, "camada": 45, "z": 0.52, "de": 3.32, "ate": 3.52, "x": [[3.32, -1.7], [3.5, 0.0, "reto"]], "y": [[3.32, 1.35], [3.5, 1.1]]}},
		"opp": {"x": [[2.2, 0.0], [2.32, 0.3], [2.6, 0.0], [2.85, 0.0], [2.97, 0.35], [3.25, 0.0], [3.5, 0.0], [3.65, 0.5], [4.1, 0.0]], "sy": [[5.0, 1.0], [5.06, 0.2], [5.5, 0.2], [5.65, 1.0]], "sx": [[5.0, 1.0], [5.06, 1.45], [5.5, 1.45], [5.65, 1.0]], "y": [[5.55, 0.0], [6.05, 0.9, "sobe"]]},
		"eu": [[0.0, "levanta"], [1.6, "aponta"], [1.95, "manda"], [2.6, "manda"], [3.25, "manda"], [3.8, "ri"], [4.6, "levanta"]], "preso": [[0.0, "medo"], [2.2, "tonto"], [4.2, "medo"], [5.55, "voa"]],
		"ev": [[0.6, "som", "gr_moto", 0.45, 1.2], [1.6, "pop", "MIRA...", 2], [2.02, "fx", -1.6, 1.4, "fire", 0, 1.4], [2.02, "som", "gr_canhao", 1.3, 1.0], [2.2, "bate", "fire", 0, 2.0], [2.2, "treme", 0.3], [2.67, "fx", -1.6, 1.4, "fire", 0, 1.4], [2.67, "som", "gr_canhao", 1.2, 1.0], [2.85, "bate", "fire", 0, 2.1], [2.85, "treme", 0.3], [3.32, "fx", -1.6, 1.4, "fire", 0, 1.8], [3.32, "som", "gr_canhao", 0.95, 1.2], [3.5, "bate", "fire", 0, 2.6], [3.5, "treme", 0.45], [4.0, "pop", "ATROPELA!", 1], [4.3, "som", "gr_moto", 0.7, 1.3], [4.8, "voz", "golpe"],
			[5.03, "bate", "rock", 2, 3.0], [5.03, "som", "block", 0.4, 1.4], [5.03, "tela", 0.35], [5.03, "treme", 0.75]]},
	# RIO DE JACARÉS: o pântano sobe e o bando inteiro vem jantar
	"rio_jacares": {"dur": 6.0, "dist": 2.8, "txt": "O RIO TÁ COM FOME!", "grito": "MORDIDA FINAL!", "cor": [AGUA, VERDE, OSSO], "fx": "splash", "som_fim": "cm_splash", "noite": Color(0.03, 0.08, 0.05), "escuro": 0.66,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.2, 0.62, 1.8, 5.8]], "auxiliar": [0.6, 5.0],
		"objs": {
			"mar1": {"img": "onda", "h": 1.0, "vira": true, "camada": 46, "z": 0.62, "x": [[0, 0.2]], "y": [[0.3, -1.0], [1.1, 0.05], [5.4, 0.05], [6.0, -0.6]], "sx": [[0, 5.0]], "treme": {"y": [[0.06, 5.0, 0.0, 9.0]], "x": [[0.2, 2.4, 0.0, 9.0]]}},
			"mar2": {"img": "onda", "h": 1.3, "vira": false, "camada": 20, "z": -0.45, "a": [[0, 0.75]], "x": [[0, 0.6]], "y": [[0.3, -1.2], [1.2, 0.1], [5.4, 0.1], [6.0, -0.6]], "sx": [[0, 4.6]], "treme": {"y": [[0.07, 4.0, 0.0, 9.0]]}},
			"j1": {"img": "jc_jacare", "h": 0.95, "vira": true, "camada": 43, "z": 0.48, "de": 1.5, "ate": 2.5, "x": [[1.5, -3.2], [1.95, -0.9, "reto"], [2.4, 1.6, "reto"]], "y": [[1.5, -0.7], [1.95, 1.25, "sobe"], [2.4, -0.9, "cai"]], "r": [[1.5, -0.7], [1.95, 0.0], [2.4, 0.9]]},
			"j2": {"img": "jc_jacare", "h": 0.95, "vira": false, "camada": 43, "z": 0.48, "de": 2.1, "ate": 3.1, "x": [[2.1, 3.4], [2.55, 0.9, "reto"], [3.0, -1.6, "reto"]], "y": [[2.1, -0.7], [2.55, 1.1, "sobe"], [3.0, -0.9, "cai"]], "r": [[2.1, 0.7], [2.55, 0.0], [3.0, -0.9]]},
			"j3": {"img": "jc_jacare", "h": 1.05, "vira": true, "camada": 43, "z": 0.48, "de": 2.7, "ate": 3.7, "x": [[2.7, -3.2], [3.15, -0.9, "reto"], [3.6, 1.6, "reto"]], "y": [[2.7, -0.7], [3.15, 1.35, "sobe"], [3.6, -0.9, "cai"]], "r": [[2.7, -0.7], [3.15, 0.0], [3.6, 0.9]]},
			"j4": {"img": "jc_jacare", "h": 1.05, "vira": false, "camada": 43, "z": 0.48, "de": 3.3, "ate": 4.3, "x": [[3.3, 3.4], [3.75, 0.9, "reto"], [4.2, -1.6, "reto"]], "y": [[3.3, -0.7], [3.75, 1.2, "sobe"], [4.2, -0.9, "cai"]], "r": [[3.3, 0.7], [3.75, 0.0], [4.2, -0.9]]},
			"chefe": {"img": "jc_jacare", "h": 2.7, "vira": true, "camada": 44, "z": 0.5, "de": 4.3, "x": [[4.3, -4.5], [4.95, -1.9, "reto"], [5.3, -1.7], [5.8, -1.2]], "y": [[4.3, -2.4], [4.95, 1.1, "sobe"], [5.3, 1.0], [5.8, -2.6, "cai"]], "r": [[4.3, -0.8], [4.95, -0.1], [5.3, 0.0], [5.8, 0.6]], "treme": {"r": [[0.05, 40.0, 4.95, 5.25]]}}},
		"opp": {"x": [[1.95, 0.0], [2.1, 0.3], [2.4, 0.0], [2.55, 0.0], [2.7, -0.3], [3.0, 0.0], [3.15, 0.0], [3.3, 0.3], [3.6, 0.0], [3.75, 0.0], [3.9, -0.3], [4.2, 0.0]], "y": [[1.95, 0.0], [2.1, 0.35], [2.4, 0.0], [2.55, 0.0], [2.7, 0.35], [3.0, 0.0], [3.15, 0.0], [3.3, 0.4], [3.6, 0.0], [3.75, 0.0], [3.9, 0.4], [4.2, 0.0], [5.2, 0.4], [5.8, 1.9, "sobe"]], "r": [[5.2, 0.0], [5.9, 6.0]], "treme": {"x": [[0.12, 40.0, 4.95, 5.25]]}},
		"eu": [[0.0, "aponta"], [1.2, "ri"], [1.9, "aponta"], [2.6, "ri"], [4.1, "levanta"], [4.8, "manda"]], "preso": [[0.0, "medo"], [1.95, "tonto"], [5.2, "voa"]],
		"ev": [[0.2, "som", "onda", 0.8, 1.2], [1.3, "pop", "OLHA OS PRIMOS!", 1], [1.5, "som", "cm_splash", 1.1, 0.9], [1.95, "bate", "splash", 1, 1.8], [1.95, "som", "block", 1.1, 1.2], [2.1, "som", "cm_splash", 1.0, 0.9], [2.55, "bate", "splash", 0, 1.8], [2.55, "som", "block", 1.2, 1.2], [2.7, "som", "cm_splash", 1.15, 0.9], [3.15, "bate", "splash", 1, 1.9], [3.15, "som", "block", 1.0, 1.2], [3.3, "som", "cm_splash", 1.05, 0.9], [3.75, "bate", "splash", 0, 2.0], [3.75, "som", "block", 1.1, 1.2], [4.2, "pop", "LÁ VEM O AVÔ!", 1], [4.3, "som", "g5_rugido", 0.7, 1.2], [4.75, "voz", "golpe"],
			[4.95, "bate", "splash", 2, 3.2], [4.95, "som", "block", 0.5, 1.4], [4.95, "som", "gr_canhao", 0.9, 1.2], [4.95, "tela", 0.4], [4.95, "treme", 0.7], [5.0, "pop", "NHAC!", 1]]},
}
