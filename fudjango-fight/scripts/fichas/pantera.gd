extends RefCounted
## LINDA PANTERA: poderes e supremos de dança, brilho e velocidade (28/12/2026). Ver scripts/comando_fx.gd.
const CARMIM := Color(1.0, 0.3, 0.4)
const OURO := Color(1.0, 0.85, 0.35)
const ROSA := Color(1.0, 0.62, 0.78)
const BRILHO := Color(1.0, 0.98, 0.9)

const CMDS := {
	"pa_bambole": {"tipo": "lanca", "cor": [CARMIM, OURO, ROSA], "fx": "heart", "pecas": [["pa_bambole", 0.6]], "gira_mao": 16.0,
		"golpe": {"startup": 0.32, "push": 2.0}, "sons": [[0.05, "whoosh", 1.5, 0.6], [0.32, "whoosh", 1.2, 1.0]],
		"tiros": [[0.0, {"pshape": "img:pa_bambole", "pmotion": "boomerang", "pspeed": 8.2, "py": 1.0, "gira": 18.0}]]},
	"pa_fita": {"tipo": "arma", "cor": [CARMIM, ROSA, OURO], "fx": "heart", "pecas": [["pa_fita", 1.75]], "balancos": [0.06, 0.34],
		"golpe": {"startup": 0.17, "active": 0.5, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.7, "sound": "kick"}, "sons": [[0.18, "whoosh", 1.6, 1.0], [0.22, "block", 2.0, 0.6], [0.46, "whoosh", 1.8, 1.0], [0.5, "block", 1.8, 0.7]]},
	"pa_moto": {"tipo": "desliza", "corpo": "surfa", "cima": 0.24, "cor": [CARMIM, OURO, BRILHO], "fx": "fire", "pecas": [["pa_moto", 1.0]], "altura": 0.48, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.14, "active": 0.42, "reach": 1.35, "hy": 0.7, "push": 3.0, "speed": 9.9, "sound": "kick"}, "sons": [[0.05, "gr_moto", 1.3, 1.0], [0.14, "kv_desliza", 1.1, 0.8]]},
	"pa_rosa": {"tipo": "brota", "jorra": true, "cor": [CARMIM, Color(0.4, 0.85, 0.4), ROSA], "fx": "heart", "pecas": [["pa_rosa", 1.8]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "cm_plim", 1.2, 0.6], [0.5, "cm_boing", 1.1, 0.9]]},
	"pa_espelho": {"tipo": "contra", "cor": [ROSA, OURO, BRILHO], "fx": "heart", "pecas": [["pa_espelho", 1.05]], "onde": [0.6, 0.6], "grito": "SE OLHA!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.55, "push": 3.0, "sound": "kick"}, "sons": [[0.05, "cm_plim", 1.5, 0.8]]},
}

const CENAS := {
	# PASSARELA: tapete, chuva de flashes, o adversário fica tonto e o tênis gigante pisa
	"passarela": {"dur": 6.0, "dist": 2.7, "txt": "ABRE A PASSARELA!", "grito": "LINDA E PERIGOSA!", "cor": [CARMIM, BRILHO, OURO], "fx": "heart", "som_fim": "g5_flash", "noite": Color(0.08, 0.02, 0.07), "escuro": 0.7,
		"cam": [[0.0, 0.5, 1.65, 5.3], [3.8, 0.62, 1.85, 5.8]], "auxiliar": [0.7, 4.9],
		"objs": {
			"tapete": {"img": "ev_tapete", "h": 0.55, "vira": true, "camada": 20, "z": 0.05, "x": [[0.2, -8.0], [0.8, -1.2, "sobe"]], "y": [[0, 0.02]], "sx": [[0, 3.0]]},
			"c1": {"img": "pa_camera", "h": 0.62, "camada": 43, "z": 0.45, "de": 1.0, "ate": 4.2, "x": [[1.0, 3.5], [1.3, 1.45, "sobe"]], "y": [[0, 2.0]], "r": [[0, 0.25]], "treme": {"y": [[0.03, 9.0, 0.0, 9.0]]}},
			"c2": {"img": "pa_camera", "h": 0.62, "camada": 43, "z": 0.45, "de": 1.2, "ate": 4.2, "x": [[1.2, -4.0], [1.5, -1.25, "sobe"]], "y": [[0, 2.25]], "r": [[0, -0.25]], "treme": {"y": [[0.03, 10.0, 0.0, 9.0]]}},
			"c3": {"img": "pa_camera", "h": 0.55, "camada": 43, "z": 0.45, "de": 1.4, "ate": 4.2, "x": [[1.4, 4.0], [1.7, 1.6, "sobe"]], "y": [[0, 0.75]], "treme": {"y": [[0.03, 11.0, 0.0, 9.0]]}},
			"f1": {"img": "pa_flash", "h": 1.5, "camada": 45, "z": 0.5, "de": 1.8, "ate": 3.9, "x": [[0, 1.4]], "y": [[0, 1.95]], "s": [[1.8, 1.0], [2.0, 0.0], [2.79, 0.0], [2.8, 1.1], [3.0, 0.0], [3.49, 0.0], [3.5, 1.3], [3.8, 0.0]]},
			"f2": {"img": "pa_flash", "h": 1.5, "camada": 45, "z": 0.5, "de": 2.15, "ate": 3.9, "x": [[0, -1.2]], "y": [[0, 2.2]], "s": [[2.15, 1.0], [2.35, 0.0], [3.09, 0.0], [3.1, 1.1], [3.3, 0.0], [3.54, 0.0], [3.55, 1.3], [3.85, 0.0]]},
			"f3": {"img": "pa_flash", "h": 1.4, "camada": 45, "z": 0.5, "de": 2.5, "ate": 3.9, "x": [[0, 1.55]], "y": [[0, 0.75]], "s": [[2.5, 1.0], [2.7, 0.0], [3.29, 0.0], [3.3, 1.1], [3.5, 0.0], [3.59, 0.0], [3.6, 1.3], [3.9, 0.0]]},
			"tenis": {"img": "pa_tenis", "h": 2.5, "vira": true, "camada": 46, "z": 0.55, "de": 4.2, "x": [[0, -0.1]], "y": [[4.2, 6.5], [4.5, 4.0], [4.7, 4.2], [4.95, 1.2, "cai"], [5.25, 1.2], [5.6, 4.8, "sobe"]], "r": [[4.5, -0.15], [4.95, 0.0], [5.25, 0.0], [5.6, -0.4]], "sy": [[4.94, 1.0], [5.0, 0.85], [5.15, 1.0]]}},
		"opp": {"sy": [[4.93, 1.0], [5.0, 0.18], [5.35, 0.18], [5.6, 1.1], [5.75, 1.0]], "sx": [[4.93, 1.0], [5.0, 1.5], [5.35, 1.5], [5.6, 0.9], [5.75, 1.0]], "y": [[5.35, 0.0], [5.9, 1.0, "sobe"]]},
		"eu": [[0.0, "aponta"], [0.9, "danca"], [3.9, "levanta"], [4.85, "manda"], [5.3, "danca"]], "preso": [[0.0, "medo"], [1.8, "tonto"], [4.3, "medo"], [5.4, "voa"]],
		"ritmo": [[0.9, 4.2, 0.32, "beat", 1.1, 0.7]],
		"ev": [[0.8, "som", "crowd", 1.0, 0.8], [1.5, "pop", "SORRIA!", 1], [1.8, "bate", "star", 1, 1.4], [1.8, "som", "g5_flash", 1.0, 1.2], [2.15, "bate", "star", 1, 1.4], [2.15, "som", "g5_flash", 1.1, 1.2], [2.5, "bate", "star", 1, 1.5], [2.5, "som", "g5_flash", 0.95, 1.2], [2.8, "bate", "star", 1, 1.5], [2.8, "som", "g5_flash", 1.15, 1.2], [3.1, "bate", "star", 1, 1.6], [3.1, "som", "g5_flash", 1.0, 1.2], [3.5, "bate", "star", 2, 2.0], [3.5, "som", "g5_flash", 0.8, 1.4], [3.55, "tela", 0.35], [3.9, "pop", "AGORA O SALTO!", 0], [4.75, "voz", "golpe"],
			[4.95, "bate", "heart", 0, 3.2], [4.95, "som", "gr_canhao", 0.9, 1.4], [4.95, "tela", 0.4], [4.95, "treme", 0.75], [5.4, "som", "cm_boing", 0.8, 1.0]]},
	# PRESENTE SURPRESA: a caixa fecha em cima dele, o laço aperta, sacode e estoura em corações
	"presente_surpresa": {"dur": 5.8, "dist": 2.6, "txt": "TROUXE UM PRESENTE!", "grito": "COM AMOR, PANTERA!", "cor": [ROSA, CARMIM, OURO], "fx": "heart", "som_fim": "cm_plim", "noite": Color(0.1, 0.02, 0.07), "escuro": 0.62,
		"cam": [[0.0, 0.5, 1.65, 5.2], [2.0, 0.62, 1.6, 4.9], [4.8, 0.58, 1.8, 5.6]], "auxiliar": [0.7, 4.5],
		"objs": {
			"caixa": {"img": "pa_caixa", "h": 1.9, "camada": 43, "z": 0.45, "de": 0.5, "ate": 5.05, "y": [[0.5, 6.0], [0.9, 0.95, "cai"]], "sx": [[0.9, 1.0], [0.98, 1.12], [1.1, 1.0], [4.0, 1.0], [5.0, 1.25]], "sy": [[0.9, 1.0], [0.98, 0.88], [1.1, 1.0], [2.0, 1.0], [2.1, 0.8], [2.25, 1.0], [2.7, 1.0], [2.8, 0.8], [2.95, 1.0], [4.0, 1.0], [5.0, 1.12]], "treme": {"r": [[0.05, 38.0, 2.0, 3.9], [0.09, 50.0, 3.9, 5.05]], "x": [[0.05, 57.0, 2.0, 5.05]]}},
			"tampa": {"img": "pa_tampa", "h": 1.1, "camada": 44, "z": 0.48, "de": 1.3, "y": [[1.3, 6.0], [1.65, 2.2, "cai"], [5.0, 2.35], [5.4, 5.5, "sobe"]], "x": [[5.0, 0.0], [5.5, 1.0]], "r": [[5.0, 0.0], [5.5, 4.0]], "treme": {"y": [[0.06, 44.0, 2.0, 5.0]]}},
			"f1": {"img": "pa_fita", "h": 2.2, "camada": 45, "z": 0.5, "de": 1.8, "ate": 5.0, "x": [[1.8, -4.0], [2.05, 0.0, "cai"]], "y": [[0, 1.3]], "r": [[1.8, 0.2], [2.05, 1.571]], "sx": [[2.05, 1.0], [2.15, 0.35]]}},
		"opp": {"vis": [[0.94, 1.0], [0.95, 0.0], [5.0, 0.0], [5.01, 1.0]], "y": [[5.0, 0.3], [5.6, 1.9, "sobe"]], "r": [[5.0, 0.0], [5.75, 5.5]]},
		"eu": [[0.0, "aponta"], [0.8, "manda"], [1.8, "puxa"], [2.4, "ri"], [3.8, "danca"], [4.9, "levanta"]], "preso": [[0.0, "medo"], [5.0, "voa"]],
		"ritmo": [[2.2, 5.0, 0.26, "block", 1.4, 0.45]],
		"ev": [[0.9, "bate", "ring", 0, 2.0], [0.9, "som", "block", 0.6, 1.2], [0.9, "treme", 0.4], [1.65, "som", "block", 0.8, 1.1], [1.65, "treme", 0.25], [2.05, "bate", "heart", 1, 1.7], [2.05, "som", "whoosh", 1.3, 1.0], [2.1, "pop", "LAÇO BEM APERTADO!", 2], [2.75, "bate", "heart", 0, 1.7], [2.75, "som", "cm_boing", 1.3, 0.8], [3.3, "bate", "heart", 1, 1.8], [3.3, "som", "cm_boing", 1.45, 0.8], [3.8, "bate", "heart", 2, 1.9], [4.1, "pop", "PODE ABRIR!", 1], [4.2, "som", "cm_apito", 0.9, 0.7], [4.75, "voz", "golpe"], [5.0, "som", "kv_explode", 1.1, 1.4], [5.0, "bate", "heart", 1, 3.2], [5.0, "tela", 0.45], [5.0, "treme", 0.7], [5.05, "fx", -0.9, 1.8, "heart", 0, 2.8], [5.12, "fx", 0.9, 2.2, "heart", 1, 2.8]]},
}
