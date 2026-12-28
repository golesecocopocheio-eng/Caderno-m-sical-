extends RefCounted
## EVILÁSIO PAKADELAO: poderes e supremos do Rei da Resenha (28/12/2026). Ver scripts/comando_fx.gd.
const OURO := Color(1.0, 0.82, 0.3)
const VERMELHO := Color(1.0, 0.3, 0.3)
const AZUL := Color(0.4, 0.65, 1.0)
const GELO := Color(0.75, 0.94, 1.0)
const FOGO := Color(1.0, 0.58, 0.18)

const CMDS := {
	"ev_coroa": {"tipo": "lanca", "cor": [OURO, VERMELHO, AZUL], "fx": "coin", "pecas": [["ev_coroa", 0.4]], "gira_mao": 12.0,
		"golpe": {"startup": 0.32, "push": 2.0}, "sons": [[0.05, "whoosh", 1.4, 0.6], [0.32, "whoosh", 1.05, 1.0], [0.33, "cm_plim", 1.3, 0.7]],
		"tiros": [[0.0, {"pshape": "img:ev_coroa", "pmotion": "boomerang", "pspeed": 7.8, "py": 1.15, "gira": 16.0}]]},
	"ev_berimbau": {"tipo": "arma", "cor": [OURO, FOGO, AZUL], "fx": "note", "pecas": [["ev_berimbau", 1.75]], "balancos": [0.06, 0.4],
		"golpe": {"startup": 0.2, "active": 0.56, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.4, "sound": "kick"}, "sons": [[0.22, "whoosh", 1.0, 1.0], [0.26, "sk_corda", 1.0, 1.0], [0.56, "whoosh", 1.15, 1.0], [0.6, "sk_corda", 1.25, 1.0]]},
	"ev_tapete": {"tipo": "desliza", "corpo": "deita", "cor": [VERMELHO, OURO, OURO], "fx": "coin", "pecas": [["ev_tapete", 0.38]], "altura": 0.13, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.2, "hy": 0.5, "low": true, "push": 2.6, "speed": 9.4, "sound": "kick"}, "sons": [[0.13, "kv_desliza", 0.9, 1.0], [0.14, "cm_plim", 0.8, 0.6]]},
	"ev_gelo": {"tipo": "chuva", "cor": [GELO, AZUL, OURO], "fx": "gelo", "pecas": [["kv_cubo", 0.55], ["kv_cubo", 0.48], ["kv_cubo", 0.66]], "n": 3, "passo": 0.2, "antes": 0.3, "raio": 0.7,
		"golpe": {"startup": 0.5, "active": 0.45, "partes": 3.0, "push": 0.4, "hitstun": 0.5}, "sons": [[0.2, "whoosh", 1.0, 0.8], [0.5, "cm_vidro", 1.6, 0.6], [0.7, "cm_vidro", 1.8, 0.6], [0.9, "cm_vidro", 1.4, 0.8]]},
	"ev_ginga": {"tipo": "contra", "cor": [OURO, AZUL, FOGO], "fx": "wind", "pecas": [["ev_coroa", 0.42]], "onde": [0.0, 1.16], "grito": "RESPEITA O REI!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.55, "push": 3.0, "sound": "kick"}, "sons": [[0.05, "sk_corda", 0.8, 0.8], [0.3, "sk_corda", 1.0, 0.7]]},
}

const CENAS := {
	# CHURRASCO DA RESENHA: monta a churrasqueira, o adversário vai pro espeto, gira e sai no ponto
	"churrasco_rei": {"dur": 6.1, "dist": 2.8, "txt": "HOJE TEM CHURRASCO!", "grito": "TÁ NO PONTO!", "cor": [FOGO, OURO, VERMELHO], "fx": "fire", "som_fim": "kv_fogo", "noite": Color(0.12, 0.04, 0.01), "escuro": 0.62,
		"cam": [[0.0, 0.5, 1.65, 5.3], [1.5, 0.68, 1.6, 5.1]], "auxiliar": [0.7, 4.8],
		"objs": {
			"churras": {"img": "ev_churras", "h": 1.35, "camada": 43, "z": 0.45, "x": [[0, 0.0]], "y": [[0.9, 6.0], [1.35, 0.66, "cai"]], "sx": [[1.35, 1.0], [1.43, 1.12], [1.58, 1.0]], "treme": {"sy": [[0.03, 25.0, 1.6, 9.0]]}},
			"espeto": {"img": "ev_espeto", "h": 0.32, "vira": false, "camada": 44, "z": 0.5, "de": 1.5, "ate": 5.1, "x": [[1.5, -5.0], [1.9, 0.0, "cai"]], "y": [[1.5, 1.75], [5.0, 1.75], [5.1, 1.75]], "treme": {"y": [[0.03, 14.0, 2.0, 5.0]]}},
			"c1": {"img": "ev_picanha", "h": 0.42, "camada": 45, "z": 0.52, "de": 2.1, "ate": 5.1, "x": [[0, -0.95]], "y": [[2.1, 4.5], [2.35, 1.75, "cai"]], "treme": {"r": [[0.5, 6.0, 2.4, 5.1]], "sy": [[0.3, 6.0, 2.4, 5.1]]}},
			"c2": {"img": "ev_picanha", "h": 0.42, "camada": 45, "z": 0.52, "de": 2.3, "ate": 5.1, "x": [[0, 0.98]], "y": [[2.3, 4.5], [2.55, 1.75, "cai"]], "treme": {"r": [[0.5, 6.0, 2.6, 5.1]], "sy": [[0.3, 6.0, 2.6, 5.1]]}},
			"fogo": {"img": "kv_onda_fogo", "h": 1.3, "camada": 42, "z": 0.3, "de": 2.6, "ate": 5.9, "y": [[0, 1.35]], "s": [[2.6, 0.3], [3.0, 0.9], [4.2, 1.1], [5.1, 1.6]], "a": [[0, 0.85]], "treme": {"sy": [[0.16, 29.0, 0.0, 9.0]], "sx": [[0.08, 23.0, 0.0, 9.0]]}},
			"p1": {"img": "ev_picanha", "h": 0.45, "camada": 46, "z": 0.55, "de": 5.1, "x": [[5.1, -0.9], [6.1, -2.5]], "y": [[5.1, 1.7], [5.5, 2.9, "sobe"], [6.1, 1.4, "cai"]], "r": [[5.1, 0.0], [6.1, -8.0]]},
			"p2": {"img": "ev_picanha", "h": 0.45, "camada": 46, "z": 0.55, "de": 5.1, "x": [[5.1, 0.9], [6.1, 2.2]], "y": [[5.1, 1.7], [5.5, 3.0, "sobe"], [6.1, 1.6, "cai"]], "r": [[5.1, 0.0], [6.1, 8.0]]}},
		"opp": {"y": [[0.9, 0.0], [1.3, 1.6, "sobe"], [1.6, 0.85], [5.1, 0.85], [5.7, 1.7, "sobe"]], "r": [[0.9, 0.0], [1.6, 1.571], [5.1, 1.571], [5.9, 6.0]], "sx": [[2.0, 1.0], [2.4, 0.25], [2.8, 1.0], [3.2, 0.25], [3.6, 1.0], [4.0, 0.25], [4.4, 1.0], [4.8, 0.4], [5.1, 1.0]]},
		"eu": [[0.0, "aponta"], [0.85, "levanta"], [1.8, "mexe"], [3.6, "bebe"], [4.7, "manda"], [5.2, "ri"]], "preso": [[0.0, "medo"], [0.9, "voa"], [5.1, "voa"]],
		"ritmo": [[2.6, 5.0, 0.3, "kv_fogo", 1.4, 0.5]],
		"ev": [[0.9, "bate", "star", 1, 1.6], [0.9, "som", "cm_boing", 1.0, 0.9], [1.35, "som", "block", 0.5, 1.3], [1.35, "treme", 0.4], [1.95, "pop", "PRO ESPETO!", 2], [1.95, "som", "whoosh", 1.2, 1.0], [2.6, "bate", "fire", 0, 1.6], [2.9, "fx", 0.0, 3.0, "rock", 1, 1.1], [2.95, "pop", "SAL GROSSO!", 1], [3.1, "bate", "fire", 1, 1.5], [3.6, "bate", "fire", 0, 1.7], [4.1, "bate", "fire", 2, 1.7], [4.55, "bate", "fire", 0, 1.9], [4.6, "som", "cm_plim", 0.8, 1.2], [4.85, "voz", "golpe"],
			[5.1, "som", "kv_explode", 1.0, 1.4], [5.1, "bate", "fire", 0, 3.0], [5.1, "tela", 0.4], [5.1, "treme", 0.6]]},
	# PAREDÃO DA RESENHA: as caixas vão caindo e empilhando, o grave sobe e o paredão estoura
	"paredao_rei": {"dur": 6.0, "dist": 2.6, "txt": "MONTA O PAREDÃO!", "grito": "REI DA RESENHA!", "cor": [OURO, AZUL, VERMELHO], "fx": "note", "som_fim": "ml_grave", "noite": Color(0.03, 0.04, 0.12), "escuro": 0.68,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.4, 0.68, 1.85, 5.6]], "auxiliar": [0.7, 4.9],
		"objs": {
			"a1": {"img": "ev_som", "h": 1.02, "camada": 21, "z": -0.4, "x": [[0, 0.0]], "y": [[0.4, 6.0], [0.7, 0.5, "cai"], [5.0, 0.5], [5.8, 0.2]], "r": [[5.0, 0.0], [5.8, 1.2]], "treme": {"s": [[0.05, 19.6, 2.5, 5.0]]}},
			"a2": {"img": "ev_som", "h": 1.02, "camada": 21, "z": -0.4, "x": [[5.0, 1.36], [5.8, 2.6]], "y": [[0.65, 6.0], [0.95, 0.5, "cai"]], "r": [[5.0, 0.0], [5.8, 2.0]], "treme": {"s": [[0.05, 19.6, 2.5, 5.0]]}},
			"a3": {"img": "ev_som", "h": 1.02, "camada": 22, "z": -0.38, "x": [[5.0, 0.0], [5.8, -1.2]], "y": [[0.95, 6.5], [1.25, 1.5, "cai"], [5.0, 1.5], [5.8, 2.6, "sobe"]], "r": [[5.0, 0.0], [5.8, -2.0]], "treme": {"s": [[0.06, 19.6, 2.5, 5.0]]}},
			"a4": {"img": "ev_som", "h": 1.02, "camada": 22, "z": -0.38, "x": [[5.0, 1.36], [5.8, 2.9]], "y": [[1.2, 6.5], [1.5, 1.5, "cai"], [5.0, 1.5], [5.8, 2.9, "sobe"]], "r": [[5.0, 0.0], [5.8, 2.6]], "treme": {"s": [[0.06, 19.6, 2.5, 5.0]]}},
			"a5": {"img": "ev_som", "h": 1.02, "camada": 23, "z": -0.36, "x": [[0, 0.68]], "y": [[1.5, 7.0], [1.85, 2.5, "cai"], [5.0, 2.5], [5.8, 4.6, "sobe"]], "r": [[5.0, 0.0], [5.8, 1.6]], "treme": {"s": [[0.07, 19.6, 2.5, 5.0]]}},
			"onda": {"img": "sk_onda", "h": 1.6, "camada": 42, "z": 0.45, "de": 2.5, "ate": 4.7, "y": [[0, 1.2]], "s": [[2.5, 0.3], [2.95, 1.2], [2.96, 0.3], [3.4, 1.3], [3.41, 0.3], [3.85, 1.4], [3.86, 0.3], [4.3, 1.5], [4.31, 0.3], [4.7, 1.7]], "a": [[2.5, 1.0], [2.95, 0.0], [2.96, 1.0], [3.4, 0.0], [3.41, 1.0], [3.85, 0.0], [3.86, 1.0], [4.3, 0.0], [4.31, 1.0], [4.7, 0.0]]}},
		"opp": {"x": [[2.5, 0.0], [2.7, -0.2], [2.95, 0.0], [3.15, -0.25], [3.4, 0.0], [3.6, -0.3], [3.85, 0.0], [4.05, -0.35], [4.3, 0.0]], "y": [[4.98, 0.0], [5.8, 1.6, "sobe"]], "r": [[4.98, 0.0], [5.9, -5.5]], "treme": {"y": [[0.06, 19.6, 2.5, 4.9]]}},
		"eu": [[0.0, "levanta"], [2.0, "bebe"], [2.6, "danca"], [4.6, "levanta"], [5.0, "ri"]], "preso": [[0.0, "medo"], [2.5, "tonto"], [5.0, "voa"]],
		"ritmo": [[2.5, 4.9, 0.32, "beat", 1.0, 1.0], [2.5, 4.9, 0.64, "ml_grave", 0.9, 0.9]],
		"ev": [[0.7, "som", "block", 0.6, 1.0], [0.7, "treme", 0.2], [0.95, "som", "block", 0.7, 1.0], [0.95, "treme", 0.2], [1.25, "som", "block", 0.8, 1.0], [1.25, "treme", 0.25], [1.5, "som", "block", 0.9, 1.0], [1.5, "treme", 0.25], [1.85, "som", "block", 0.6, 1.3], [1.85, "treme", 0.4], [2.0, "pop", "AUMENTA O SOM!", 0], [2.65, "bate", "note", 0, 1.6], [3.1, "bate", "note", 1, 1.7], [3.55, "bate", "note", 2, 1.9], [4.0, "bate", "note", 0, 2.1], [4.4, "bate", "note", 1, 2.3], [4.45, "pop", "NO TALO!", 2], [4.8, "voz", "golpe"],
			[5.0, "som", "kv_explode", 0.9, 1.4], [5.0, "bate", "star", 0, 3.0], [5.0, "fx", 0.7, 2.0, "fire", 0, 2.6], [5.0, "tela", 0.45], [5.0, "treme", 0.7]]},
}
