extends RefCounted
## BAROLO PUNK: poderes e supremos de cozinha italiana (lista aprovada pelo Sanka em 27/12/2026). Ver scripts/comando_fx.gd.
const MOLHO := Color(1.0, 0.3, 0.16)
const MASSA := Color(1.0, 0.86, 0.48)
const FOGO := Color(1.0, 0.58, 0.15)
const ACO := Color(0.88, 0.92, 1.0)

const CMDS := {
	"ba_pizza": {"tipo": "lanca", "cor": [MOLHO, MASSA, FOGO], "fx": "pasta", "pecas": [["ba_pizza", 0.62]], "gira_mao": 20.0,
		"golpe": {"startup": 0.32, "push": 2.0}, "sons": [[0.05, "whoosh", 1.6, 0.6], [0.32, "whoosh", 1.1, 1.0]],
		"tiros": [[0.0, {"pshape": "img:ba_pizza", "pmotion": "boomerang", "pspeed": 7.5, "py": 1.1, "gira": 17.0}]]},
	"ba_compressor": {"tipo": "lanca", "cor": [MASSA, Color(0.9, 0.65, 0.35), MOLHO], "fx": "rock", "pecas": [["ba_rolo", 0.5]], "gira_mao": 0.0,
		"golpe": {"startup": 0.46, "push": 3.2, "sound": "kick"}, "sons": [[0.4, "block", 0.5, 1.1], [0.46, "ml_grave", 1.3, 0.9]],
		"tiros": [[0.0, {"pshape": "img:ba_rolo", "pmotion": "rola", "pspeed": 5.6, "py": 0.62, "psize": 1.0, "gira": 0.0, "quica": true}]]},
	"ba_molho": {"tipo": "desliza", "corpo": "deita", "cor": [MOLHO, MASSA, FOGO], "fx": "splash", "pecas": [["ba_molho", 0.4]], "altura": 0.14, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.2, "hy": 0.5, "low": true, "push": 2.6, "speed": 9.4, "sound": "kick"}, "sons": [[0.1, "cm_splat", 1.0, 1.1], [0.15, "kv_desliza", 1.1, 0.9]]},
	"ba_parmesao": {"tipo": "chuva", "cor": [MASSA, Color(1, 1, 0.85), FOGO], "fx": "pasta", "pecas": [["ba_queijo", 0.52], ["ba_queijo", 0.44], ["ba_queijo", 0.6]], "n": 3, "passo": 0.2, "antes": 0.3, "raio": 0.7,
		"golpe": {"startup": 0.5, "active": 0.45, "partes": 3.0, "push": 0.4, "hitstun": 0.5}, "sons": [[0.2, "whoosh", 0.7, 0.8], [0.5, "cm_splat", 1.4, 0.9], [0.7, "cm_splat", 1.6, 0.9], [0.9, "cm_splat", 1.1, 1.1]]},
	"ba_laco": {"tipo": "puxa", "cor": [MASSA, MOLHO, FOGO], "fx": "pasta", "pecas": [["ba_fio", 0.24]], "grito": "VIENI QUA!",
		"golpe": {"startup": 0.3, "active": 0.08, "recovery": 0.34}, "sons": [[0.16, "whoosh", 1.0, 0.9]], "sons_puxa": [[0.0, "cm_splat", 0.8, 1.0], [0.0, "cm_boing", 1.4, 0.7]]},
}

const CENAS := {
	# FORNO A LENHA: molho, queijo e forno. O adversário entra cru e sai no ponto
	"forno_lenha": {"dur": 6.0, "dist": 2.7, "txt": "FORNO A LENHA!", "grito": "AL DENTE!", "cor": [FOGO, MOLHO, MASSA], "fx": "fire", "som_fim": "kv_fogo", "noite": Color(0.12, 0.03, 0.01), "escuro": 0.6,
		"cam": [[0.0, 0.62, 1.65, 5.3], [2.5, 0.9, 1.65, 5.3]], "auxiliar": [0.7, 2.6],
		"objs": {
			"forno": {"img": "ba_forno", "h": 3.1, "x": [[0, 1.5]], "y": [[0.0, 5.6], [0.4, 1.5, "cai"]], "z": -0.45, "camada": 22, "sx": [[3.0, 1.0], [3.2, 1.08], [3.4, 1.0]], "treme": {"x": [[0.05, 60.0, 3.3, 5.0]], "sy": [[0.03, 21.0, 3.3, 5.0]]}},
			"pizza": {"img": "ba_pizza", "h": 1.9, "camada": 21, "de": 0.7, "ate": 3.1, "x": [[0.7, 0.0], [2.5, 0.0], [3.0, 1.4, "cai"]], "y": [[0.7, 4.0], [1.0, 0.95, "cai"], [2.5, 0.95], [3.0, 1.15]], "s": [[2.5, 1.0], [3.05, 0.5]], "r": [[1.0, 0.0], [2.5, 3.0], [3.0, 7.0]], "z": -0.2},
			"queijo1": {"img": "ba_queijo", "h": 0.5, "de": 1.7, "ate": 2.5, "x": [[1.7, -0.3]], "y": [[1.7, 4.2], [1.95, 1.6, "cai"], [2.5, 0.3]], "r": [[1.7, 0.0], [2.5, 6.0]]},
			"queijo2": {"img": "ba_queijo", "h": 0.45, "de": 1.95, "ate": 2.6, "x": [[1.9, 0.3]], "y": [[1.95, 4.2], [2.2, 1.5, "cai"], [2.6, 0.3]], "r": [[1.9, 0.0], [2.6, -6.0]]},
			"molho": {"img": "ba_molho", "h": 0.62, "de": 1.3, "ate": 2.6, "y": [[1.3, 3.6], [1.5, 1.55, "cai"], [2.6, 0.9]], "a": [[2.2, 1.0], [2.6, 0.0]]},
			"fogo": {"img": "kv_onda_fogo", "h": 2.0, "camada": 40, "de": 3.1, "ate": 5.9, "x": [[0, 1.45]], "y": [[0, 1.05]], "sx": [[0, 0.72]], "s": [[3.1, 0.2], [3.6, 0.9], [5.0, 1.15], [5.4, 1.8]], "a": [[3.1, 0.9]], "treme": {"sy": [[0.14, 31.0, 0.0, 9.0]], "sx": [[0.06, 23.0, 0.0, 9.0]]}}},
		"opp": {"x": [[2.5, 0.0], [3.0, 1.4, "cai"], [5.1, 1.4], [5.6, 0.2, "sobe"]], "y": [[2.4, 0.0], [2.5, 0.1], [3.0, 0.55], [5.1, 0.55], [5.6, 0.5]], "s": [[2.5, 1.0], [3.0, 0.5], [5.1, 0.5], [5.6, 1.0]], "r": [[2.5, 0.0], [3.0, 1.4], [5.1, 1.4], [5.6, 6.28]], "vis": [[3.05, 1.0], [3.06, 0.0], [5.09, 0.0], [5.1, 1.0]]},
		"eu": [[0.0, "aponta"], [0.9, "bate"], [2.4, "empurra"], [3.2, "ri"], [4.9, "manda"]], "preso": [[0.0, "medo"], [1.0, "tonto"], [2.5, "voa"]],
		"ritmo": [[3.3, 5.0, 0.28, "kv_fogo", 1.4, 0.5]],
		"ev": [[0.4, "som", "block", 0.5, 1.2], [0.4, "treme", 0.4], [1.0, "bate", "pasta", 2, 1.6], [1.0, "som", "cm_splat", 0.9, 1.0], [1.05, "pop", "ABRE A MASSA!", 2], [1.5, "bate", "splash", 1, 1.8], [1.5, "som", "cm_splat", 1.2, 1.2], [1.95, "bate", "pasta", 2, 1.4], [2.2, "bate", "pasta", 2, 1.5],
			[2.45, "voz", "golpe"], [2.5, "som", "whoosh", 0.7, 1.1], [3.05, "bate", "fire", 0, 2.4], [3.05, "som", "kv_fogo", 0.8, 1.4], [3.1, "pop", "PRO FORNO!", 0], [3.1, "tela", 0.3], [3.9, "fx", 1.45, 1.5, "fire", 0, 1.8], [4.4, "fx", 1.45, 1.6, "fire", 1, 2.0], [4.8, "som", "cm_plim", 0.8, 1.3], [4.85, "pop", "PLIM! TÁ PRONTO!", 2], [5.1, "fx", 1.3, 1.2, "fire", 0, 2.8], [5.1, "treme", 0.5], [5.12, "som", "kv_explode", 1.1, 1.0]]},
	# PANELA DE PRESSÃO: cai em cima dele, fecha, apita e explode
	"panela_pressao": {"dur": 5.7, "dist": 2.6, "txt": "PANELA DE PRESSÃO!", "grito": "MAGARI!", "cor": [ACO, MOLHO, FOGO], "fx": "splash", "noite": Color(0.09, 0.03, 0.05), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.6, 5.1], [2.2, 0.62, 1.55, 4.4], [4.9, 0.55, 1.8, 5.4]], "auxiliar": [0.6, 4.2],
		"objs": {
			"panela": {"img": "ba_panela", "h": 1.75, "camada": 41, "z": 0.45, "y": [[0.35, 6.0], [0.7, 1.0, "cai"], [5.0, 1.0], [5.3, 1.05]], "sx": [[0.7, 1.0], [0.78, 1.14], [0.95, 1.0], [2.4, 1.0], [5.2, 1.22]], "sy": [[0.7, 1.0], [0.78, 0.88], [0.95, 1.0], [2.4, 1.0], [5.2, 1.1]], "treme": {"r": [[0.03, 40.0, 1.9, 3.2], [0.07, 52.0, 3.2, 5.6]], "x": [[0.03, 61.0, 3.2, 5.6]]}},
			"tampa": {"img": "ba_tampa", "h": 0.8, "camada": 43, "z": 0.48, "y": [[1.3, 6.0], [1.65, 2.05, "cai"], [5.2, 2.12], [5.45, 6.5, "sobe"]], "r": [[5.2, 0.0], [5.5, 5.0]], "treme": {"y": [[0.03, 47.0, 2.2, 3.4], [0.07, 58.0, 3.4, 5.2]], "r": [[0.03, 41.0, 3.2, 5.2]]}},
			"fogo": {"img": "kv_onda_fogo", "h": 0.8, "camada": 40, "z": 0.4, "de": 1.8, "y": [[0, 0.25]], "s": [[1.8, 0.2], [2.4, 0.9], [5.2, 1.5]], "treme": {"sy": [[0.16, 29.0, 0.0, 9.0]]}},
			"macarrao": {"img": "ba_fio", "h": 0.3, "camada": 40, "z": 0.42, "de": 0.95, "ate": 1.75, "y": [[0.95, 4.0], [1.35, 1.9, "cai"], [1.7, 1.0]], "r": [[0.95, 0.4], [1.7, 2.4]]}},
		"opp": {"y": [[0.6, 0.0], [0.75, 0.25], [1.6, 0.3], [5.3, 0.6]], "s": [[0.6, 1.0], [0.8, 0.85]], "vis": [[1.68, 1.0], [1.69, 0.0], [5.24, 0.0], [5.25, 1.0]], "r": [[5.2, 0.0], [5.7, 3.0]]},
		"eu": [[0.0, "aponta"], [0.8, "manda"], [1.7, "mexe"], [3.4, "ri"], [4.7, "medo"], [5.2, "levanta"]], "preso": [[0.0, "medo"], [0.7, "voa"]],
		"ritmo": [[2.2, 3.3, 0.36, "cm_splash", 1.8, 0.4], [3.3, 5.2, 0.18, "block", 1.5, 0.45]],
		"ev": [[0.7, "bate", "ring", 0, 2.2], [0.7, "som", "bell", 0.5, 1.0], [0.7, "treme", 0.45], [1.35, "bate", "pasta", 2, 1.4], [1.65, "som", "block", 0.7, 1.3], [1.66, "treme", 0.35], [1.7, "pop", "FECHOU!", 0], [2.4, "fx", 0.0, 2.1, "splash", 0, 1.2], [3.0, "fx", 0.3, 2.2, "splash", 0, 1.3],
			[3.3, "som", "cm_apito", 1.0, 0.9], [3.35, "pop", "PIIIIIII!", 1], [3.6, "fx", 0.35, 2.5, "splash", 0, 1.6], [4.0, "fx", -0.2, 2.4, "splash", 0, 1.6], [4.3, "som", "cm_apito", 1.25, 1.1], [4.4, "fx", 0.35, 2.6, "splash", 0, 1.9], [4.7, "voz", "golpe"], [4.8, "pop", "VAI EXPLODIR!", 2], [5.2, "tela", 0.5], [5.2, "som", "kv_explode", 0.9, 1.5], [5.22, "bate", "fire", 2, 2.8], [5.22, "treme", 0.7], [5.24, "fx", 0.0, 1.8, "splash", 1, 3.0]]},
}
