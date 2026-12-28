extends RefCounted
## LUCAS CURUMIM: poderes e supremos de pescador e reggae (lista aprovada pelo Sanka em 27/12/2026). Ver scripts/comando_fx.gd.
const AGUA := Color(0.35, 0.8, 1.0)
const SOL := Color(1.0, 0.82, 0.3)
const VERDE := Color(0.4, 0.92, 0.5)

const CMDS := {
	"lu_tarrafa": {"tipo": "lanca", "cor": [AGUA, SOL, VERDE], "fx": "splash", "pecas": [["lu_tarrafa", 0.55]], "gira_mao": 11.0,
		"golpe": {"startup": 0.4, "push": 1.2}, "sons": [[0.08, "whoosh", 0.8, 0.7], [0.4, "whoosh", 1.1, 1.0], [0.42, "cm_splash", 1.4, 0.6]],
		"tiros": [[0.0, {"pshape": "img:lu_tarrafa", "pmotion": "reto", "pspeed": 7.0, "py": 1.15, "psize": 0.7, "cresce": 1.3, "gira": 5.0, "gelado": true}]]},
	"lu_remada": {"tipo": "arma", "cor": [AGUA, SOL, VERDE], "fx": "splash", "pecas": [["lu_remo", 1.75]], "balancos": [0.06, 0.4],
		"golpe": {"startup": 0.2, "active": 0.56, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.4, "sound": "kick"}, "sons": [[0.24, "whoosh", 0.8, 1.0], [0.26, "cm_splash", 1.2, 0.8], [0.58, "whoosh", 0.95, 1.0], [0.6, "cm_splash", 1.0, 1.0]]},
	"lu_prancha": {"tipo": "desliza", "corpo": "surfa", "cor": [SOL, Color(0.95, 0.8, 0.55), AGUA], "fx": "rock", "pecas": [["lu_prancha", 0.36]], "altura": 0.1, "camada": 40, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.15, "hy": 0.8, "push": 3.0, "speed": 9.2, "sound": "kick"}, "sons": [[0.13, "kv_desliza", 0.8, 1.1]]},
	"lu_peixe": {"tipo": "brota", "cor": [AGUA, Color(0.8, 0.95, 1.0), SOL], "fx": "splash", "pecas": [["lu_peixe", 1.45]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "cm_splash", 0.7, 0.6], [0.5, "cm_splash", 1.1, 1.3]]},
	"lu_anzol": {"tipo": "puxa", "fecho": "", "cor": [AGUA, SOL, VERDE], "fx": "splash", "pecas": [["sk_fita", 0.05], ["lu_anzol", 0.42]], "grito": "FISGOU!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 1.6, 0.9]], "sons_puxa": [[0.0, "sk_rebobina", 1.9, 0.7], [0.0, "cm_splash", 1.5, 0.6]]},
}

const CENAS := {
	# RODA DE REGGAE NA PRAIA: fogueira, atabaques e coqueiral no escuro; ninguém fica parado, e o refrão joga ele longe
	"roda_reggae": {"dur": 6.0, "dist": 2.6, "txt": "RODA DE REGGAE!", "grito": "PAZ E REGGAE!", "cor": [SOL, VERDE, Color(1.0, 0.4, 0.3)], "fx": "note", "som_fim": "sk_acorde", "noite": Color(0.03, 0.04, 0.14), "escuro": 0.72,
		"cam": [[0.0, 0.5, 1.6, 5.2], [4.3, 0.6, 1.55, 4.5]], "auxiliar": [0.9, 4.6],
		"objs": {
			"fogo": {"img": "lu_fogueira", "h": 1.35, "x": [[0, -1.3]], "y": [[0, 0.62]], "z": 0.12, "camada": 26, "s": [[0.1, 0.0], [0.4, 1.0], [4.3, 1.0], [4.8, 1.7]], "treme": {"sy": [[0.07, 23.0, 0.0, 9.0]], "sx": [[0.04, 17.0, 0.0, 9.0]]}},
			"tambor1": {"img": "sk_atabaque", "h": 0.95, "x": [[0, 1.35]], "y": [[0.3, 3.4], [0.6, 0.48, "cai"]], "z": -0.25, "camada": 25, "treme": {"sy": [[0.05, 19.0, 0.8, 5.8]]}},
			"tambor2": {"img": "sk_atabaque", "h": 0.8, "x": [[0, 1.95]], "y": [[0.42, 3.4], [0.72, 0.4, "cai"]], "z": -0.3, "camada": 24, "treme": {"sy": [[0.05, 21.0, 0.8, 5.8]]}},
			"nota1": {"img": "sk_loop", "h": 0.55, "ref": "eu", "de": 1.0, "ate": 5.6, "x": [[1.0, 0.4], [5.6, 0.4]], "y": [[1.0, 2.5]], "r": [[1.0, 0.0], [5.6, 16.0, "reto"]], "z": 0.1},
			"onda": {"img": "sk_onda", "h": 1.8, "ref": "eu", "de": 5.0, "ate": 5.8, "x": [[5.0, 0.8], [5.7, 2.6, "cai"]], "y": [[5.0, 1.3]], "s": [[5.0, 0.3], [5.7, 1.5]]}},
		"opp": {"y": [[4.4, 0.0], [5.0, 0.35], [5.8, 0.55]], "treme": {"y": [[0.09, 19.0, 1.2, 4.4]]}},
		"eu": [[0.0, "aponta"], [0.7, "toca"], [4.9, "manda"]], "preso": [[0.0, "medo"], [1.0, "danca"], [4.4, "voa"]],
		"ritmo": [[0.8, 5.0, 0.32, "sk_tambor", 1.0, 0.85], [0.8, 5.0, 0.64, "sk_acorde", 1.0, 0.55, "note", 0.5, 1.5]],
		"ev": [[0.15, "som", "kv_fogo", 0.9, 0.9], [0.7, "som", "violao", 1.0, 1.0], [1.0, "pop", "TODO MUNDO NA RODA!", 1], [1.76, "bate", "note", 0, 1.4], [2.4, "bate", "note", 1, 1.5], [3.04, "bate", "note", 2, 1.6], [3.68, "bate", "note", 0, 1.8], [4.3, "bate", "fire", 2, 1.8],
			[4.35, "pop", "SOBE O FOGO!", 0], [4.35, "som", "kv_fogo", 0.7, 1.2], [4.4, "tela", 0.3], [4.95, "voz", "golpe"], [5.0, "som", "sk_acorde", 0.8, 1.3], [5.65, "treme", 0.4]]},
	# BARCO DO CURUMIM: o mar sobe, o saveiro vem na onda, pega o adversário, sobe na crista e despenca
	"barco_curumim": {"dur": 5.9, "dist": 2.8, "txt": "OLHA O BARCO!", "grito": "MARÉ CHEIA!", "cor": [AGUA, Color(0.85, 0.96, 1.0), SOL], "fx": "splash", "som_fim": "cm_splash", "noite": Color(0.02, 0.12, 0.24), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.6, 5.2], [2.2, 0.6, 1.9, 5.4], [4.6, 0.6, 1.5, 5.0]], "auxiliar": [0.6, 2.2],
		"objs": {
			"mar1": {"img": "onda", "h": 1.5, "vira": true, "camada": 44, "z": 0.6, "x": [[0.2, -7.0], [2.2, -1.4, "reto"], [5.7, 1.2, "reto"]], "y": [[0.2, -0.6], [1.2, 0.35], [4.6, 0.5], [5.9, 0.2]], "sx": [[0, 2.6]], "treme": {"y": [[0.08, 5.0, 0.0, 6.0]]}},
			"mar2": {"img": "onda", "h": 1.9, "vira": true, "camada": 24, "z": -0.4, "a": [[0, 0.8]], "x": [[0.2, -8.0], [2.4, -0.4, "reto"], [5.7, 2.0, "reto"]], "y": [[0.2, -0.7], [1.4, 0.5], [2.6, 0.7], [3.8, 1.6], [4.6, 0.6]], "sx": [[0, 2.4]], "treme": {"y": [[0.09, 4.0, 0.0, 6.0]]}},
			"barco": {"img": "lu_barco", "h": 2.5, "vira": true, "camada": 25, "z": -0.15, "x": [[0.9, -7.5], [2.2, -0.35, "sobe"], [3.9, 0.35], [4.75, 0.5]], "y": [[0.9, 1.25], [2.2, 1.3], [3.8, 2.05], [4.0, 2.15], [4.65, 1.05, "cai"], [5.2, 1.2]], "r": [[0.9, 0.05], [2.2, -0.08], [3.6, -0.5], [4.0, -0.35], [4.45, 0.75], [4.75, 0.15], [5.2, 0.0]], "a": [[5.3, 1.0], [5.6, 0.0]], "treme": {"r": [[0.05, 6.0, 0.0, 4.0]]}}},
		"opp": {"x": [[2.2, 0.0], [3.9, 0.45], [4.6, 0.55]], "y": [[2.1, 0.0], [2.4, 0.55], [3.8, 1.3], [4.05, 1.5], [4.7, 0.15, "cai"]], "r": [[2.2, 0.0], [2.5, -0.35], [3.9, -0.55], [4.6, 1.3], [5.2, 1.5]]},
		"eu": [[0.0, "aponta"], [0.8, "toca"], [2.1, "levanta"], [4.4, "manda"], [5.0, "toca"]], "preso": [[0.0, "medo"], [2.2, "voa"], [4.7, "tonto"]],
		"ev": [[0.1, "som", "onda", 0.8, 1.2], [1.0, "pop", "TERRA À VISTA!", 2], [1.6, "som", "onda", 1.1, 1.0], [2.2, "bate", "splash", 0, 2.0], [2.25, "pop", "EMBARCOU!", 1], [2.3, "som", "cm_splash", 1.0, 1.2], [3.0, "bate", "splash", 1, 1.5], [3.7, "bate", "splash", 0, 1.6], [3.9, "pop", "SEGURA A ONDA!", 2],
			[4.1, "som", "whoosh", 0.5, 1.1], [4.65, "bate", "splash", 0, 2.6], [4.65, "som", "cm_splash", 0.7, 1.5], [4.66, "fx", -0.8, 0.3, "splash", 1, 2.6], [4.68, "fx", 0.9, 0.3, "splash", 0, 2.6], [4.65, "treme", 0.6], [4.7, "tela", 0.35], [5.2, "som", "violao", 1.0, 1.0]]},
}
