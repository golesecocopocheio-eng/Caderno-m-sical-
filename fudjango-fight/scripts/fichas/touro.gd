extends RefCounted
## TOURO BRAVO: poderes e supremos do sertão e do rodeio (28/12/2026). Ver scripts/comando_fx.gd.
const ACO := Color(0.85, 0.9, 1.0)
const PALHA := Color(1.0, 0.84, 0.42)
const VERMELHO := Color(1.0, 0.34, 0.3)
const TERRA := Color(0.88, 0.62, 0.38)
const FOGO := Color(1.0, 0.6, 0.2)

const CMDS := {
	"to_ferradura": {"tipo": "lanca", "cor": [ACO, PALHA, VERMELHO], "fx": "spark", "pecas": [["to_ferradura", 0.46]], "gira_mao": 14.0,
		"golpe": {"startup": 0.33, "push": 2.4, "sound": "kick"}, "sons": [[0.05, "whoosh", 1.2, 0.6], [0.33, "whoosh", 0.95, 1.0], [0.34, "bell", 1.2, 0.5]],
		"tiros": [[0.0, {"pshape": "img:to_ferradura", "pmotion": "boomerang", "pspeed": 7.8, "py": 1.1, "gira": 17.0}]]},
	"to_porteira": {"tipo": "arma", "cor": [TERRA, PALHA, ACO], "fx": "rock", "pecas": [["to_porteira", 1.6]], "balancos": [0.06, 0.4],
		"golpe": {"startup": 0.2, "active": 0.56, "partes": 2.0, "reach": 1.95, "push": 1.0, "speed": 1.5, "sound": "kick"}, "sons": [[0.22, "whoosh", 0.65, 1.0], [0.26, "block", 0.8, 1.2], [0.56, "whoosh", 0.75, 1.0], [0.6, "block", 0.6, 1.3]]},
	"to_carro": {"tipo": "desliza", "corpo": "surfa", "cima": 0.26, "cor": [PALHA, TERRA, VERMELHO], "fx": "rock", "pecas": [["to_carro", 1.0]], "altura": 0.5, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.14, "active": 0.42, "reach": 1.35, "hy": 0.7, "push": 3.2, "speed": 9.3, "sound": "kick"}, "sons": [[0.06, "g7_mugido", 1.3, 0.8], [0.14, "kv_desliza", 0.6, 1.1]]},
	"to_bigorna": {"tipo": "chao", "cor": [ACO, FOGO, TERRA], "fx": "rock", "pecas": [["to_bigorna", 0.85]],
		"golpe": {"startup": 0.44, "active": 0.1, "recovery": 0.34, "reach": 3.2, "hy": 0.2, "low": true, "push": 2.0, "sound": "thunder"}, "sons": [[0.1, "whoosh", 0.6, 0.7], [0.44, "gr_canhao", 1.0, 1.1], [0.45, "bell", 0.5, 1.0]]},
	"to_laco": {"tipo": "puxa", "cor": [PALHA, VERMELHO, TERRA], "fx": "star", "pecas": [["ni_corda", 0.1], ["to_laco", 0.5]], "grito": "SEGURA, PEÃO!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.05, "whoosh", 1.4, 0.6], [0.18, "whoosh", 1.1, 0.9]], "sons_puxa": [[0.0, "sk_rebobina", 1.1, 0.7], [0.0, "g7_mugido", 1.5, 0.6]]},
}

const CENAS := {
	# RODEIO: o adversário monta no touro mecânico, que vai acelerando até jogar ele longe
	"rodeio_bravo": {"dur": 6.0, "dist": 2.8, "txt": "MONTA, SE TU É HOMEM!", "grito": "OITO SEGUNDOS!", "cor": [PALHA, VERMELHO, ACO], "fx": "rock", "som_fim": "g7_mugido", "noite": Color(0.1, 0.05, 0.02), "escuro": 0.62,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.4, 0.64, 1.75, 5.5]], "auxiliar": [0.6, 5.0],
		"objs": {
			"touro": {"img": "to_mecanico", "h": 1.75, "vira": true, "camada": 26, "z": 0.12, "de": 0.5, "ate": 5.9, "x": [[0, 0.0]], "y": [[0.5, -1.2], [1.0, 0.9, "sobe"], [5.2, 0.9], [5.8, -1.2]], "treme": {"r": [[0.16, 7.0, 1.6, 2.7], [0.28, 12.0, 2.7, 3.8], [0.4, 19.0, 3.8, 4.8]], "y": [[0.05, 14.0, 1.6, 2.7], [0.09, 24.0, 2.7, 3.8], [0.12, 38.0, 3.8, 4.8]]}},
			"feno1": {"img": "to_feno", "h": 0.8, "camada": 22, "z": -0.3, "x": [[0, 1.9]], "y": [[0.3, 5.5], [0.7, 0.4, "cai"]]},
			"feno2": {"img": "to_feno", "h": 0.95, "camada": 21, "z": -0.35, "x": [[0, -1.6]], "y": [[0.4, 5.5], [0.85, 0.48, "cai"]]}},
		"opp": {"y": [[0.9, 0.0], [1.2, 1.5, "sobe"], [1.5, 0.62, "cai"], [4.8, 0.62], [5.15, 3.4, "sobe"], [5.5, 0.0, "cai"], [5.6, 0.25], [5.75, -0.3]], "x": [[4.8, 0.0], [5.5, 0.9]], "r": [[4.8, 0.0], [5.5, 6.9], [5.75, 7.85]], "treme": {"r": [[0.22, 7.0, 1.6, 2.7], [0.36, 12.0, 2.7, 3.8], [0.5, 19.0, 3.8, 4.8]], "y": [[0.07, 14.0, 1.6, 2.7], [0.13, 24.0, 2.7, 3.8], [0.17, 38.0, 3.8, 4.8]]}},
		"eu": [[0.0, "aponta"], [1.2, "ri"], [2.6, "aponta"], [3.7, "levanta"], [4.75, "manda"], [5.3, "ri"]], "preso": [[0.0, "medo"], [0.9, "voa"], [1.5, "senta"], [4.8, "voa"]],
		"ritmo": [[1.7, 4.8, 0.3, "sk_tambor", 0.9, 0.7]],
		"ev": [[0.2, "som", "g7_mugido", 0.9, 1.1], [0.7, "som", "block", 0.9, 0.8], [1.0, "treme", 0.25], [1.5, "bate", "star", 0, 1.4], [1.6, "pop", "FÁCIL...", 2], [2.2, "bate", "star", 1, 1.4], [2.7, "pop", "MÉDIO!", 0], [2.7, "som", "g7_mugido", 1.15, 0.9], [2.95, "bate", "star", 0, 1.6], [3.4, "bate", "star", 1, 1.6], [3.8, "pop", "BRAVO!!!", 1], [3.8, "som", "g7_mugido", 1.4, 1.0], [4.0, "bate", "star", 0, 1.8], [4.35, "bate", "star", 1, 1.9], [4.6, "voz", "golpe"], [4.8, "bate", "rock", 1, 2.4], [4.8, "som", "cm_boing", 0.7, 1.2], [4.8, "treme", 0.45],
			[5.5, "bate", "rock", 0, 3.0], [5.5, "som", "gr_canhao", 0.9, 1.3], [5.5, "tela", 0.4], [5.5, "treme", 0.7]]},
	# TRATOR BRAVO: os fardos de feno rolam na frente e o trator leva o adversário embora
	"trator_bravo": {"dur": 6.0, "dist": 2.9, "txt": "LIGA O TRATOR!", "grito": "FORÇA DO SERTÃO!", "cor": [PALHA, VERMELHO, TERRA], "fx": "rock", "som_fim": "gr_moto", "noite": Color(0.09, 0.06, 0.02), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.7, 5.5], [1.2, 0.6, 1.8, 6.0]], "auxiliar": [0.5, 5.0],
		"objs": {
			"f1": {"img": "to_feno", "h": 0.95, "camada": 43, "z": 0.48, "de": 1.0, "ate": 2.6, "x": [[1.0, -6.5], [1.7, -0.3, "reto"], [1.95, 0.6], [2.5, 6.0]], "y": [[1.0, 0.48], [1.7, 0.48], [1.95, 1.3, "sobe"], [2.3, 0.48, "cai"]], "r": [[1.0, 0.0], [2.5, 22.0, "reto"]]},
			"f2": {"img": "to_feno", "h": 1.15, "camada": 43, "z": 0.48, "de": 1.7, "ate": 3.4, "x": [[1.7, -6.5], [2.4, -0.3, "reto"], [2.65, 0.6], [3.2, 6.0]], "y": [[1.7, 0.58], [2.4, 0.58], [2.65, 1.5, "sobe"], [3.0, 0.58, "cai"]], "r": [[1.7, 0.0], [3.2, 20.0, "reto"]]},
			"f3": {"img": "to_feno", "h": 1.5, "camada": 43, "z": 0.48, "de": 2.4, "ate": 4.2, "x": [[2.4, -7.0], [3.15, -0.4, "reto"], [3.4, 0.6], [4.0, 7.0]], "y": [[2.4, 0.75], [3.15, 0.75], [3.4, 1.8, "sobe"], [3.8, 0.75, "cai"]], "r": [[2.4, 0.0], [4.0, 18.0, "reto"]]},
			"trator": {"img": "to_trator", "h": 2.5, "vira": true, "camada": 44, "z": 0.52, "de": 3.2, "x": [[3.2, -9.0], [4.2, -1.75, "reto"], [4.7, -0.45], [5.05, -0.9], [5.7, -9.0, "cai"]], "y": [[0, 1.24]], "r": [[4.15, 0.0], [4.25, -0.14], [4.5, 0.0]], "treme": {"y": [[0.03, 46.0, 3.2, 9.0]]}}},
		"opp": {"x": [[1.68, 0.0], [1.8, 0.3], [2.2, 0.0], [2.38, 0.0], [2.5, 0.3], [2.9, 0.0], [3.13, 0.0], [3.3, 0.45], [3.8, 0.0], [4.2, 0.0], [4.7, 1.3], [5.6, 1.9, "sobe"]], "y": [[1.68, 0.0], [1.85, 0.45, "sobe"], [2.1, 0.0, "cai"], [2.38, 0.0], [2.55, 0.5, "sobe"], [2.8, 0.0, "cai"], [3.13, 0.0], [3.35, 0.8, "sobe"], [3.7, 0.0, "cai"], [4.2, 0.0], [4.3, 0.6], [4.7, 0.6], [5.3, 1.9, "sobe"], [5.8, 0.6, "cai"]], "r": [[4.2, 0.0], [4.35, -0.9], [4.7, -0.9], [5.8, 5.6]]},
		"eu": [[0.0, "levanta"], [1.0, "manda"], [1.9, "aponta"], [2.6, "manda"], [3.3, "levanta"], [4.2, "empurra"], [5.0, "ri"]], "preso": [[0.0, "medo"], [1.7, "tonto"], [4.2, "voa"]],
		"ev": [[0.3, "som", "gr_moto", 0.5, 1.0], [0.9, "pop", "OLHA O FENO!", 0], [1.7, "bate", "rock", 0, 1.8], [1.7, "som", "block", 0.9, 1.2], [2.4, "bate", "rock", 0, 2.0], [2.4, "som", "block", 0.8, 1.2], [3.15, "bate", "rock", 0, 2.4], [3.15, "som", "block", 0.65, 1.3], [3.15, "treme", 0.4], [3.4, "som", "gr_moto", 0.65, 1.3], [3.7, "pop", "AGORA O TRATOR!", 1], [4.0, "voz", "golpe"], [4.2, "bate", "rock", 1, 2.8], [4.2, "som", "gr_canhao", 0.9, 1.3], [4.2, "treme", 0.6], [4.72, "bate", "star", 1, 2.6], [4.72, "som", "g3_buzina", 0.7, 0.8], [4.72, "tela", 0.35], [4.72, "treme", 0.5]]},
}
