extends RefCounted
## PUMA FURIOSA: poderes e supremos de caçadora da montanha (28/12/2026). Ver scripts/comando_fx.gd.
const NEVE := Color(0.9, 0.96, 1.0)
const GELO := Color(0.5, 0.8, 1.0)
const VERMELHO := Color(1.0, 0.32, 0.34)
const MADEIRA := Color(0.92, 0.68, 0.4)

const CMDS := {
	"pu_flecha": {"tipo": "lanca", "cor": [VERMELHO, NEVE, MADEIRA], "fx": "spark", "pecas": [["pu_flecha", 0.18]], "gira_mao": 0.0,
		"golpe": {"startup": 0.36, "push": 2.2}, "sons": [[0.1, "sk_rebobina", 0.8, 0.5], [0.36, "whoosh", 1.7, 1.1], [0.37, "sk_corda", 1.6, 0.6]],
		"tiros": [[0.0, {"pshape": "img:pu_flecha", "pmotion": "reto", "pspeed": 14.0, "py": 1.15, "gira": 0.0}]]},
	"pu_bastao": {"tipo": "arma", "cor": [MADEIRA, VERMELHO, NEVE], "fx": "slash", "pecas": [["pu_bastao", 1.75]], "ponta": "cima", "balancos": [0.06, 0.34],
		"golpe": {"startup": 0.17, "active": 0.5, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.6, "sound": "kick"}, "sons": [[0.18, "whoosh", 1.2, 1.0], [0.22, "block", 1.3, 1.0], [0.46, "whoosh", 1.4, 1.0], [0.5, "block", 1.1, 1.1]]},
	"pu_prancha": {"tipo": "desliza", "corpo": "surfa", "cima": 0.05, "cor": [NEVE, GELO, VERMELHO], "fx": "gelo", "pecas": [["pu_prancha", 0.4]], "altura": 0.16, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.2, "hy": 0.8, "push": 3.0, "speed": 9.8, "sound": "kick"}, "sons": [[0.13, "kv_desliza", 1.4, 1.1], [0.14, "g5_avalanche", 2.0, 0.5]]},
	"pu_gelo": {"tipo": "brota", "jorra": true, "cor": [GELO, NEVE, VERMELHO], "fx": "gelo", "pecas": [["pu_gelo", 1.6]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "cm_vidro", 0.7, 0.5], [0.5, "cm_vidro", 1.0, 1.1], [0.52, "block", 1.1, 0.9]]},
	"pu_bolas": {"tipo": "puxa", "fecho": "joelho", "cor": [MADEIRA, VERMELHO, NEVE], "fx": "star", "pecas": [["ni_corda", 0.1], ["pu_bolas", 0.46]], "grito": "PEGUEI A PRESA!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.08, "whoosh", 1.5, 0.6], [0.2, "whoosh", 1.2, 0.9]], "sons_puxa": [[0.0, "block", 1.5, 1.0], [0.0, "sk_rebobina", 1.3, 0.7]]},
}

const CENAS := {
	# BOLA DE NEVE: desce da montanha crescendo, engole o adversário, vai, volta e estoura
	"bola_neve": {"dur": 6.0, "dist": 2.8, "txt": "ESCUTA A MONTANHA!", "grito": "AVALANCHE!", "cor": [NEVE, GELO, VERMELHO], "fx": "gelo", "som_fim": "g5_avalanche", "noite": Color(0.05, 0.09, 0.2), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.75, 5.6], [1.6, 0.62, 1.9, 6.1]], "auxiliar": [0.6, 5.0],
		"objs": {
			"serra": {"img": "pu_montanha", "h": 3.6, "camada": 18, "z": -0.7, "x": [[0, 0.4]], "y": [[0.2, -2.0], [0.9, 1.75], [5.2, 1.75], [6.0, 1.2]], "a": [[5.3, 1.0], [5.9, 0.0]], "treme": {"x": [[0.04, 60.0, 0.2, 0.9], [0.03, 50.0, 1.2, 4.9]]}},
			"bola": {"img": "pu_bolaneve", "h": 2.8, "camada": 23, "z": -0.3, "de": 1.2, "ate": 5.0, "x": [[1.2, -7.0], [2.2, 0.0, "cai"], [2.9, 2.2, "sobe"], [3.8, -1.2], [4.95, 0.3, "cai"]], "y": [[1.2, 1.0], [2.2, 0.75], [2.9, 1.0], [3.8, 1.2], [4.95, 1.35]], "s": [[1.2, 0.25], [2.2, 0.6], [2.9, 0.75], [3.8, 0.95], [4.95, 1.15]], "r": [[1.2, 0.0], [2.2, 9.0], [2.9, 13.0], [3.8, 5.0], [4.95, 10.5]]}},
		"opp": {"x": [[2.2, 0.0], [2.9, 2.2, "sobe"], [3.8, -1.2], [4.95, 0.3, "cai"], [5.8, 1.0]], "y": [[2.15, 0.0], [2.25, 0.1], [2.9, 0.4], [3.8, 0.6], [4.95, 0.75], [5.6, 1.8, "sobe"]], "s": [[2.15, 1.0], [2.3, 0.7], [4.95, 0.7], [5.2, 1.0]], "r": [[2.2, 0.0], [2.9, 4.0], [3.8, -4.0], [4.95, 1.5], [5.9, 7.0]]},
		"eu": [[0.0, "levanta"], [1.6, "manda"], [2.4, "ri"], [3.7, "aponta"], [4.7, "levanta"]], "preso": [[0.0, "medo"], [2.2, "voa"]],
		"ev": [[0.15, "som", "g5_rugido", 1.3, 0.9], [0.5, "treme", 0.3], [1.1, "som", "g5_avalanche", 1.0, 1.3], [1.4, "pop", "CORRE!", 2], [2.2, "bate", "gelo", 0, 2.2], [2.2, "som", "block", 0.7, 1.3], [2.2, "treme", 0.4], [2.6, "som", "g5_avalanche", 1.1, 1.1], [2.9, "bate", "gelo", 1, 1.8], [3.0, "pop", "LÁ VEM ELA DE VOLTA!", 1], [3.4, "bate", "gelo", 0, 1.8], [3.8, "bate", "gelo", 1, 2.0], [3.9, "som", "g5_avalanche", 0.9, 1.1], [4.4, "bate", "gelo", 0, 2.0], [4.75, "voz", "golpe"],
			[4.95, "bate", "gelo", 0, 3.4], [4.95, "som", "gr_canhao", 0.8, 1.4], [4.95, "som", "cm_vidro", 0.7, 1.2], [4.95, "tela", 0.5], [4.95, "treme", 0.75], [5.0, "fx", -1.0, 1.6, "gelo", 1, 2.8], [5.05, "fx", 1.2, 1.9, "gelo", 0, 2.8]]},
	# REDE DA CAÇADORA: a armadilha sobe o adversário na árvore, ela bate de bastão e corta a corda
	"rede_cacadora": {"dur": 6.0, "dist": 2.8, "txt": "CAIU NA ARMADILHA!", "grito": "A CAÇA ACABOU!", "cor": [MADEIRA, VERMELHO, NEVE], "fx": "leaf", "som_fim": "block", "noite": Color(0.03, 0.07, 0.05), "escuro": 0.64,
		"cam": [[0.0, 0.5, 1.75, 5.6], [1.3, 0.64, 1.95, 5.9]], "auxiliar": [0.7, 4.9],
		"objs": {
			"arvore": {"img": "pu_arvore", "h": 4.4, "vira": false, "camada": 20, "z": -0.4, "x": [[0, 1.5]], "y": [[0.2, -2.4], [0.8, 2.15]], "a": [[5.3, 1.0], [5.9, 0.0]], "treme": {"r": [[0.012, 9.0, 1.5, 4.7]]}},
			"corda": {"img": "ni_corda", "h": 0.13, "camada": 41, "z": 0.35, "de": 1.3, "ate": 4.72, "x": [[0, 0.0]], "y": [[1.3, 2.6], [1.7, 3.0]], "r": [[0, 1.571]], "sx": [[1.3, 1.6], [1.7, 0.75]]},
			"rede": {"img": "pu_rede", "h": 2.0, "camada": 43, "z": 0.4, "de": 1.2, "ate": 5.05, "x": [[1.2, 0.0], [2.3, 0.0], [2.45, 0.45], [2.75, 0.0], [2.9, 0.0], [3.05, 0.5], [3.35, 0.0], [3.5, 0.0], [3.65, 0.6], [4.0, 0.0]], "y": [[1.2, 0.2], [1.7, 1.75, "sobe"], [4.7, 1.75], [4.98, 0.85, "cai"]], "sy": [[1.2, 0.3], [1.5, 1.0], [4.95, 1.0], [5.02, 0.6]], "r": [[2.3, 0.0], [2.45, -0.3], [2.75, 0.0], [2.9, 0.0], [3.05, -0.35], [3.35, 0.0], [3.5, 0.0], [3.65, -0.4], [4.0, 0.0]], "treme": {"r": [[0.05, 6.0, 1.7, 2.3]]}},
			"bastao": {"img": "pu_bastao", "h": 2.0, "camada": 45, "z": 0.5, "de": 2.0, "ate": 4.0, "x": [[2.0, -1.8], [2.15, -1.9], [2.35, -0.8, "cai"], [2.6, -1.8], [2.75, -1.9], [2.95, -0.8, "cai"], [3.2, -1.8], [3.35, -2.0], [3.55, -0.7, "cai"], [4.0, -2.4]], "y": [[0, 1.6]], "r": [[2.0, -0.4], [2.15, -0.7], [2.35, 1.1, "cai"], [2.6, -0.5], [2.75, -0.7], [2.95, 1.1, "cai"], [3.2, -0.5], [3.35, -0.9], [3.55, 1.3, "cai"], [4.0, 0.0]]},
			"flecha": {"img": "pu_flecha", "h": 0.26, "vira": true, "camada": 46, "z": 0.55, "de": 4.4, "ate": 4.95, "x": [[4.4, -4.0], [4.7, 0.0, "reto"], [4.95, 3.5, "reto"]], "y": [[4.4, 2.4], [4.7, 3.0, "reto"], [4.95, 3.5, "reto"]], "r": [[0, -0.15]]}},
		"opp": {"x": [[2.3, 0.0], [2.45, 0.45], [2.75, 0.0], [2.9, 0.0], [3.05, 0.5], [3.35, 0.0], [3.5, 0.0], [3.65, 0.6], [4.0, 0.0]], "y": [[1.25, 0.0], [1.7, 0.95, "sobe"], [4.7, 0.95], [4.98, 0.0, "cai"], [5.1, 0.0], [5.7, 1.3, "sobe"]], "s": [[1.25, 1.0], [1.5, 0.82], [5.0, 0.82], [5.2, 1.0]], "r": [[1.3, 0.0], [1.7, 0.4], [4.7, 0.4], [4.98, 1.3], [5.1, 1.3], [5.9, 6.5]]},
		"eu": [[0.0, "aponta"], [1.2, "puxa"], [2.1, "bate"], [3.7, "ri"], [4.35, "aponta"], [4.65, "manda"], [5.0, "ri"]], "preso": [[0.0, "medo"], [1.3, "voa"]],
		"ev": [[0.7, "som", "block", 0.7, 0.9], [1.25, "bate", "leaf", 0, 1.8], [1.25, "som", "whoosh", 0.8, 1.2], [1.3, "som", "cm_boing", 0.9, 0.9], [1.6, "pop", "TE PEGUEI!", 1], [2.35, "bate", "star", 1, 1.7], [2.35, "som", "block", 1.1, 1.2], [2.95, "bate", "star", 0, 1.8], [2.95, "som", "block", 1.0, 1.2], [3.55, "bate", "star", 1, 2.1], [3.55, "som", "block", 0.85, 1.3], [4.1, "pop", "SOLTA A CORDA!", 2], [4.4, "som", "whoosh", 1.7, 1.0], [4.5, "voz", "golpe"], [4.7, "fx", 0.0, 3.1, "spark", 2, 1.4], [4.7, "som", "gr_rasga", 1.6, 0.8],
			[4.98, "bate", "rock", 0, 3.0], [4.98, "som", "gr_canhao", 1.0, 1.3], [4.98, "tela", 0.4], [4.98, "treme", 0.65]]},
}
