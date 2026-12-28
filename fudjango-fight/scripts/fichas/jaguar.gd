extends RefCounted
## JAGUAR BRAVO: poderes e supremos da mata (28/12/2026). Ver scripts/comando_fx.gd.
const OURO := Color(1.0, 0.82, 0.28)
const FOLHA := Color(0.42, 0.88, 0.38)
const TERRA := Color(0.86, 0.6, 0.35)
const RAIO := Color(0.4, 1.0, 0.62)
const AGUA := Color(0.4, 0.8, 1.0)

const CMDS := {
	"ja_abacaxi": {"tipo": "lanca", "cor": [OURO, FOLHA, TERRA], "fx": "leaf", "pecas": [["ja_abacaxi", 0.5]], "gira_mao": 6.0,
		"golpe": {"startup": 0.34, "push": 2.4, "sound": "kick"}, "sons": [[0.34, "whoosh", 0.9, 1.0]],
		"tiros": [[0.0, {"pshape": "img:ja_abacaxi", "pmotion": "reto", "pspeed": 9.6, "py": 1.1, "gira": 11.0, "quica": true}]]},
	"ja_cipo": {"tipo": "arma", "cor": [FOLHA, OURO, TERRA], "fx": "leaf", "pecas": [["ja_cipo", 1.75]], "balancos": [0.06, 0.36],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.5, "sound": "kick"}, "sons": [[0.2, "whoosh", 1.3, 1.0], [0.24, "block", 1.7, 0.8], [0.5, "whoosh", 1.5, 1.0], [0.54, "block", 1.5, 0.9]]},
	"ja_tronco": {"tipo": "desliza", "corpo": "surfa", "cima": 0.4, "rola": true, "cor": [TERRA, FOLHA, OURO], "fx": "rock", "pecas": [["ja_tronco", 0.72]], "altura": 0.36, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.15, "active": 0.42, "reach": 1.15, "hy": 0.7, "push": 3.0, "speed": 9.4, "sound": "kick"}, "sons": [[0.1, "block", 0.5, 1.0], [0.15, "ml_grave", 1.2, 0.9]]},
	"ja_raiz": {"tipo": "brota", "jorra": true, "cor": [TERRA, FOLHA, OURO], "fx": "rock", "pecas": [["ja_raiz", 1.7]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "ml_grave", 1.2, 0.7], [0.5, "block", 0.6, 1.2]]},
	"ja_planta": {"tipo": "puxa", "cor": [FOLHA, OURO, TERRA], "fx": "leaf", "pecas": [["ja_corda", 0.16], ["ja_planta", 0.6]], "grito": "NHAM!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 0.9, 0.9]], "sons_puxa": [[0.0, "block", 1.3, 1.1], [0.0, "cm_boing", 1.2, 0.7]]},
}

const CENAS := {
	# TEMPLO DO JAGUAR: o templo sobe da terra, os olhos da onça atiram e o templo inteiro cai em cima
	"templo_jaguar": {"dur": 6.1, "dist": 2.8, "txt": "ACORDA, TEMPLO!", "grito": "REI DA MATA!", "cor": [OURO, RAIO, TERRA], "fx": "rock", "som_fim": "g5_rugido", "noite": Color(0.03, 0.08, 0.04), "escuro": 0.66,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.0, 0.66, 2.0, 6.2]], "auxiliar": [0.7, 4.9],
		"objs": {
			"templo": {"img": "ja_templo", "h": 3.4, "camada": 21, "z": -0.45, "de": 0.5, "ate": 4.45, "x": [[0, 1.35]], "y": [[0.5, -1.9], [1.7, 1.68], [3.8, 1.68], [4.4, 6.5, "cai"]], "treme": {"x": [[0.05, 60.0, 0.5, 1.7], [0.05, 60.0, 3.7, 4.4]]}},
			"r1": {"img": "ja_raio", "h": 0.3, "camada": 43, "z": 0.45, "de": 2.1, "ate": 2.35, "x": [[0, 0.68]], "y": [[0, 1.98]], "r": [[0, -0.98]], "sx": [[2.1, 0.3], [2.2, 1.15]], "treme": {"sy": [[0.3, 70.0, 0.0, 9.0]]}},
			"r2": {"img": "ja_raio", "h": 0.34, "camada": 43, "z": 0.45, "de": 2.6, "ate": 2.85, "x": [[0, 0.68]], "y": [[0, 1.98]], "r": [[0, -0.98]], "sx": [[2.6, 0.3], [2.7, 1.0]], "treme": {"sy": [[0.3, 70.0, 0.0, 9.0]]}},
			"r3": {"img": "ja_raio", "h": 0.44, "camada": 43, "z": 0.45, "de": 3.1, "ate": 3.6, "x": [[0, 0.68]], "y": [[0, 1.98]], "r": [[0, -0.98]], "sx": [[3.1, 0.3], [3.2, 0.78]], "treme": {"sy": [[0.4, 70.0, 0.0, 9.0]]}},
			"cai": {"img": "ja_templo", "h": 3.4, "camada": 43, "z": 0.45, "de": 4.45, "x": [[0, 0.0]], "y": [[4.45, 7.0], [4.95, 1.68, "cai"], [5.3, 1.68], [6.0, -1.8]], "sy": [[4.94, 1.0], [5.0, 0.85], [5.15, 1.0]], "treme": {"x": [[0.05, 60.0, 5.3, 6.1]]}}},
		"opp": {"x": [[2.1, 0.0], [2.25, -0.25], [2.55, 0.0], [2.75, -0.3], [3.05, 0.0], [3.5, -0.35], [4.0, 0.0]], "sy": [[4.93, 1.0], [5.0, 0.4], [5.4, 0.6], [5.8, 1.0]], "y": [[5.5, 0.0], [6.1, 0.6]], "vis": [[4.97, 1.0], [4.98, 0.0], [5.49, 0.0], [5.5, 1.0]], "treme": {"y": [[0.05, 40.0, 0.6, 1.6]]}},
		"eu": [[0.0, "levanta"], [1.8, "aponta"], [3.8, "levanta"], [4.8, "manda"], [5.3, "ri"]], "preso": [[0.0, "medo"], [2.1, "tonto"], [4.0, "medo"], [5.5, "voa"]],
		"ev": [[0.2, "som", "g5_rugido", 1.0, 1.0], [0.6, "som", "g5_avalanche", 0.8, 1.1], [0.7, "treme", 0.4], [1.2, "treme", 0.3], [1.7, "pop", "O TEMPLO!", 0], [2.15, "bate", "neon", 1, 1.7], [2.15, "som", "g4_foguete", 1.8, 0.5], [2.65, "bate", "neon", 1, 1.9], [2.65, "som", "g4_foguete", 2.0, 0.5], [3.15, "bate", "neon", 1, 2.1], [3.4, "bate", "neon", 0, 1.9], [3.85, "pop", "OLHA PRA CIMA!", 0], [3.9, "som", "whoosh", 0.4, 1.2], [4.7, "voz", "golpe"],
			[4.95, "bate", "rock", 0, 3.2], [4.95, "som", "gr_canhao", 0.7, 1.5], [4.95, "tela", 0.45], [4.95, "treme", 0.8], [5.0, "fx", -1.4, 0.3, "rock", 2, 2.4], [5.0, "fx", 1.4, 0.3, "rock", 2, 2.4]]},
	# CACHOEIRA DA MATA: o rochedo aparece no alto, a água despenca, vêm os troncos e a enxurrada leva
	"cachoeira_mata": {"dur": 6.0, "dist": 2.7, "txt": "OUVE A ÁGUA...", "grito": "A MATA TEM DONO!", "cor": [AGUA, FOLHA, TERRA], "fx": "splash", "som_fim": "cm_splash", "noite": Color(0.02, 0.09, 0.09), "escuro": 0.64,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.0, 0.62, 2.0, 6.1]], "auxiliar": [0.7, 4.9],
		"objs": {
			"pedra": {"img": "ja_penhasco", "h": 1.15, "camada": 44, "z": 0.5, "x": [[0, 0.1]], "y": [[0.3, 6.5], [0.9, 3.45, "cai"], [5.0, 3.45], [5.8, 6.0]], "treme": {"y": [[0.03, 40.0, 1.2, 5.0]]}},
			"agua": {"img": "ja_cachoeira", "h": 3.5, "camada": 42, "z": 0.35, "de": 1.4, "ate": 5.2, "x": [[0, 0.05]], "y": [[1.4, 4.4], [1.8, 1.5, "cai"], [4.8, 1.5], [5.2, -1.4, "cai"]], "sx": [[1.4, 0.25], [2.0, 0.45], [3.0, 0.6], [4.2, 0.95], [4.8, 1.15]], "a": [[0, 0.88]], "treme": {"sx": [[0.05, 30.0, 0.0, 9.0]]}},
			"t1": {"img": "ja_tronco", "h": 0.7, "camada": 45, "z": 0.52, "de": 2.3, "x": [[2.3, 0.1], [2.75, 0.0], [3.3, -1.8]], "y": [[2.3, 3.9], [2.75, 1.6, "cai"], [2.95, 2.2, "sobe"], [3.3, -0.6, "cai"]], "r": [[2.3, 0.0], [3.3, -9.0]]},
			"t2": {"img": "ja_tronco", "h": 0.8, "camada": 45, "z": 0.52, "de": 2.9, "x": [[2.9, 0.0], [3.35, 0.0], [3.9, 1.9]], "y": [[2.9, 3.9], [3.35, 1.6, "cai"], [3.55, 2.3, "sobe"], [3.9, -0.6, "cai"]], "r": [[2.9, 0.0], [3.9, 9.0]]},
			"t3": {"img": "ja_tronco", "h": 1.1, "camada": 45, "z": 0.52, "de": 3.6, "x": [[3.6, 0.1], [4.1, 0.0], [4.8, -2.2]], "y": [[3.6, 3.9], [4.1, 1.7, "cai"], [4.35, 2.6, "sobe"], [4.8, -0.8, "cai"]], "r": [[3.6, 0.0], [4.8, -10.0]]},
			"mar": {"img": "onda", "h": 1.2, "vira": true, "camada": 46, "z": 0.6, "de": 1.7, "x": [[1.7, 0.0], [4.8, 0.0], [5.8, 4.0, "cai"]], "y": [[1.7, -1.0], [2.4, 0.05], [4.8, 0.3], [5.8, 0.5]], "sx": [[1.7, 1.2], [4.8, 3.6]], "treme": {"y": [[0.06, 7.0, 0.0, 9.0]]}}},
		"opp": {"sy": [[2.7, 1.0], [2.78, 0.8], [3.0, 1.0], [3.3, 1.0], [3.38, 0.78], [3.6, 1.0], [4.05, 1.0], [4.13, 0.65], [4.5, 0.9]], "x": [[4.85, 0.0], [5.9, 1.9, "cai"]], "y": [[4.85, 0.0], [5.7, 1.2, "sobe"]], "r": [[4.85, 0.0], [5.9, 6.0]]},
		"eu": [[0.0, "aponta"], [0.9, "levanta"], [2.0, "manda"], [2.9, "ri"], [3.6, "levanta"], [4.6, "empurra"]], "preso": [[0.0, "medo"], [1.7, "abaixa"], [2.7, "tonto"], [4.85, "voa"]],
		"ev": [[0.9, "som", "block", 0.5, 1.1], [0.9, "treme", 0.3], [1.4, "som", "g5_avalanche", 1.5, 1.0], [1.8, "bate", "splash", 0, 2.0], [1.8, "som", "cm_splash", 0.7, 1.3], [1.85, "pop", "TOMA BANHO!", 0], [2.75, "bate", "rock", 2, 1.9], [2.75, "som", "block", 0.7, 1.3], [3.0, "som", "g5_avalanche", 1.7, 0.8], [3.35, "bate", "rock", 2, 2.0], [3.35, "som", "block", 0.6, 1.3], [3.6, "pop", "LÁ VEM O GRANDE!", 2], [4.1, "bate", "rock", 1, 2.5], [4.1, "som", "gr_canhao", 1.1, 1.1], [4.1, "treme", 0.45], [4.6, "voz", "golpe"], [4.85, "bate", "splash", 0, 3.0], [4.85, "som", "cm_splash", 0.6, 1.5], [4.85, "tela", 0.35], [4.85, "treme", 0.55]]},
}
