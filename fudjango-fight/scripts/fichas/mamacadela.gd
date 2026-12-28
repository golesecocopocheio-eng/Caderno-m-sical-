extends RefCounted
## MAMA CONDESSA: poderes e supremos de dança, boxe e som de rua (28/12/2026). Ver scripts/comando_fx.gd.
const ROXO := Color(0.85, 0.35, 1.0)
const OURO := Color(1.0, 0.82, 0.3)
const CIANO := Color(0.4, 0.88, 1.0)
const ROSA := Color(1.0, 0.4, 0.75)

const CMDS := {
	"mc_luvas": {"tipo": "lanca", "cor": [ROXO, OURO, ROSA], "fx": "star", "pecas": [["mc_luva", 0.36]], "gira_mao": 0.0,
		"golpe": {"startup": 0.28, "active": 0.3, "recovery": 0.24, "partes": 3.0, "push": 0.8, "hitstun": 0.42, "sound": "punch"}, "sons": [[0.28, "whoosh", 1.3, 0.8], [0.41, "whoosh", 1.45, 0.8], [0.54, "whoosh", 1.1, 1.0]],
		"tiros": [[0.0, {"pshape": "img:mc_luva", "pmotion": "reto", "pspeed": 11.5, "py": 1.35, "gira": 0.0}], [0.13, {"pshape": "img:mc_luva", "pmotion": "reto", "pspeed": 11.5, "py": 1.0, "gira": 0.0}], [0.26, {"pshape": "img:mc_luva", "pmotion": "reto", "pspeed": 12.0, "py": 1.2, "psize": 1.45, "gira": 0.0}]]},
	"mc_corrente": {"tipo": "arma", "cor": [OURO, ROXO, CIANO], "fx": "coin", "pecas": [["mc_corrente", 1.65]], "balancos": [0.06, 0.36],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.5, "sound": "kick"}, "sons": [[0.2, "whoosh", 1.4, 0.9], [0.24, "bell", 1.8, 0.6], [0.5, "whoosh", 1.55, 0.9], [0.54, "bell", 2.1, 0.7]]},
	"mc_passinho": {"tipo": "desliza", "corpo": "surfa", "cor": [ROSA, CIANO, OURO], "fx": "note", "pecas": [["mc_piso", 0.34]], "altura": 0.06, "camada": 26, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.15, "hy": 0.8, "push": 3.0, "speed": 9.4, "sound": "kick"}, "sons": [[0.13, "kv_desliza", 1.25, 1.0], [0.14, "beat", 1.2, 0.9], [0.34, "beat", 1.4, 0.9]]},
	"mc_grave": {"tipo": "brota", "cor": [ROXO, CIANO, OURO], "fx": "ring", "pecas": [["mc_caixa", 1.25]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "beat", 0.7, 0.8], [0.5, "ml_grave", 0.9, 1.3]]},
	"mc_fone": {"tipo": "puxa", "fecho": "joelho", "cor": [ROXO, OURO, CIANO], "fx": "note", "pecas": [["mc_cabo", 0.08], ["mc_fone", 0.5]], "grito": "VEM DANÇAR!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 1.3, 0.9]], "sons_puxa": [[0.0, "scratch", 1.0, 0.9], [0.0, "beat", 1.0, 0.8]]},
}

const CENAS := {
	# NOCAUTE NO RINGUE: o ringue cai em volta, toca o sino, chuva de luvas e o gancho gigante no fim
	"nocaute_ringue": {"dur": 6.0, "dist": 2.6, "txt": "SOBE NO RINGUE!", "grito": "BRAZILIAN BOXE!", "cor": [ROXO, OURO, ROSA], "fx": "star", "som_fim": "g3_sino", "noite": Color(0.06, 0.02, 0.11), "escuro": 0.68,
		"cam": [[0.0, 0.5, 1.65, 5.3], [1.4, 0.62, 1.55, 4.9], [4.4, 0.6, 1.8, 5.4]], "auxiliar": [0.9, 5.0],
		"objs": {
			"tras": {"img": "mc_ringue", "h": 2.0, "camada": 21, "z": -0.5, "x": [[0, -0.4]], "y": [[0.2, 6.0], [0.6, 0.78, "cai"]], "sx": [[0, 1.25]]},
			"l1": {"img": "mc_luva", "h": 0.62, "vira": true, "camada": 44, "z": 0.5, "de": 1.3, "ate": 3.6, "x": [[1.3, -3.0], [1.6, -0.5, "cai"], [1.75, -1.5], [2.1, -0.45, "cai"], [2.25, -1.5], [2.6, -0.45, "cai"], [2.75, -1.5], [3.1, -0.45, "cai"], [3.6, -4.0]], "y": [[0, 1.5]]},
			"l2": {"img": "mc_luva", "h": 0.62, "vira": true, "camada": 45, "z": 0.55, "de": 1.5, "ate": 3.7, "x": [[1.5, -3.0], [1.85, -0.5, "cai"], [2.0, -1.5], [2.35, -0.45, "cai"], [2.5, -1.5], [2.85, -0.45, "cai"], [3.0, -1.5], [3.35, -0.45, "cai"], [3.7, -4.0]], "y": [[0, 0.95]]},
			"gancho": {"img": "mc_luva", "h": 1.7, "vira": true, "camada": 46, "z": 0.58, "de": 4.0, "x": [[4.0, -1.6], [4.7, -1.4], [5.0, -0.3, "cai"], [5.6, -0.2]], "y": [[4.0, -1.0], [4.4, 0.4], [4.7, 0.2], [5.0, 0.8, "cai"], [5.35, 1.25, "sobe"], [5.9, 1.1]], "r": [[4.4, -0.3], [4.7, 0.2], [5.0, -1.2]], "s": [[4.0, 0.6], [4.6, 1.0]], "treme": {"x": [[0.05, 50.0, 4.3, 4.75]]}}},
		"opp": {"x": [[1.6, 0.0], [1.7, 0.15], [1.85, 0.0], [2.1, 0.15], [3.4, 0.1], [4.2, 0.0]], "y": [[4.95, 0.0], [5.5, 1.9, "sobe"]], "r": [[4.98, 0.0], [5.9, 5.5]]},
		"eu": [[0.0, "aponta"], [0.8, "toca"], [1.4, "soca"], [3.6, "ri"], [4.2, "abaixa"], [4.85, "levanta"]], "preso": [[0.0, "medo"], [1.6, "tonto"], [5.0, "voa"]],
		"ritmo": [[1.4, 4.9, 0.32, "beat", 1.0, 0.6]],
		"ev": [[0.6, "som", "block", 0.5, 1.3], [0.6, "treme", 0.45], [0.95, "som", "g3_sino", 1.0, 0.9], [1.0, "pop", "ROUND ÚNICO!", 1], [1.6, "bate", "star", 0, 1.4], [1.85, "bate", "star", 1, 1.4], [2.1, "bate", "star", 2, 1.5], [2.35, "bate", "star", 0, 1.5], [2.6, "bate", "star", 1, 1.6], [2.85, "bate", "star", 2, 1.6], [3.1, "bate", "star", 0, 1.7], [3.35, "bate", "star", 1, 1.8],
			[3.8, "pop", "AGORA VAI!", 1], [4.4, "som", "ml_grave", 1.4, 0.9], [4.85, "voz", "golpe"], [4.99, "bate", "star", 0, 3.0], [4.99, "som", "gr_canhao", 1.1, 1.3], [5.0, "tela", 0.45], [5.0, "treme", 0.65], [5.05, "pop", "GANCHO!", 2]]},
	# TRIO ELÉTRICO: o caminhão de som para atrás dele, o grave balança, e na saída ele leva a batida
	"trio_eletrico": {"dur": 6.2, "dist": 2.7, "txt": "OLHA O TRIO!", "grito": "SOU UMA DAMA!", "cor": [ROSA, CIANO, OURO], "fx": "note", "som_fim": "g3_buzina", "noite": Color(0.05, 0.02, 0.12), "escuro": 0.66,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.6, 0.6, 1.8, 5.7]], "auxiliar": [0.7, 4.8],
		"objs": {
			"trio": {"img": "mc_trio", "h": 3.2, "vira": true, "camada": 21, "z": -0.55, "de": 0.6, "ate": 4.55, "x": [[0.6, -9.5], [1.6, 0.4, "sobe"], [4.0, 0.4], [4.5, 9.0, "cai"]], "y": [[0, 1.5]], "treme": {"y": [[0.05, 19.6, 1.6, 4.0]], "sy": [[0.02, 19.6, 1.6, 4.0]]}},
			"o1": {"img": "sk_onda", "h": 1.5, "camada": 42, "z": 0.45, "de": 1.9, "ate": 3.9, "y": [[0, 1.1]], "s": [[1.9, 0.3], [2.3, 1.3], [2.31, 0.3], [2.7, 1.3], [2.71, 0.3], [3.1, 1.4], [3.11, 0.3], [3.5, 1.5], [3.51, 0.3], [3.9, 1.6]], "a": [[1.9, 1.0], [2.3, 0.0], [2.31, 1.0], [2.7, 0.0], [2.71, 1.0], [3.1, 0.0], [3.11, 1.0], [3.5, 0.0], [3.51, 1.0], [3.9, 0.0]]},
			"volta": {"img": "mc_trio", "h": 3.4, "vira": true, "camada": 44, "z": 0.5, "de": 4.6, "x": [[4.6, -10.5], [5.3, -2.0, "reto"], [6.1, 8.0, "reto"]], "y": [[0, 1.6]], "treme": {"y": [[0.05, 40.0, 4.6, 9.0]]}}},
		"opp": {"y": [[1.9, 0.0], [5.28, 0.0], [5.9, 1.9, "sobe"]], "x": [[5.28, 0.0], [6.1, 1.6]], "r": [[5.28, 0.0], [6.1, 5.8]], "treme": {"y": [[0.12, 19.6, 1.9, 4.0]]}},
		"eu": [[0.0, "levanta"], [1.5, "danca"], [4.1, "ri"], [4.6, "aponta"], [5.2, "danca"]], "preso": [[0.0, "medo"], [1.9, "danca"], [4.1, "tonto"], [4.7, "medo"], [5.28, "voa"]],
		"ritmo": [[1.7, 4.0, 0.32, "beat", 1.0, 1.0, "note", 0.4, 1.9], [1.7, 4.0, 0.64, "ml_grave", 1.0, 0.8]],
		"ev": [[0.6, "som", "gr_moto", 0.6, 1.0], [1.2, "som", "g3_buzina", 1.0, 0.9], [1.65, "pop", "SOLTA O GRAVE!", 1], [2.02, "bate", "note", 0, 1.5], [2.42, "bate", "note", 1, 1.6], [2.82, "bate", "note", 2, 1.7], [3.22, "bate", "note", 0, 1.8], [3.62, "bate", "note", 1, 2.0], [4.0, "som", "gr_moto", 0.8, 1.0], [4.05, "pop", "TCHAU, TRIO!", 0], [4.6, "som", "gr_moto", 0.7, 1.2], [4.8, "som", "g3_buzina", 0.9, 1.1], [4.85, "pop", "VOLTOU!", 2], [5.15, "voz", "golpe"],
			[5.28, "bate", "star", 2, 3.0], [5.28, "som", "gr_canhao", 0.9, 1.2], [5.28, "tela", 0.4], [5.28, "treme", 0.65]]},
}
