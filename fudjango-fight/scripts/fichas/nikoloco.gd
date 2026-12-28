extends RefCounted
## NIKOLOCO: poderes e supremos de pirata (lista aprovada pelo Sanka em 27/12/2026). Ver scripts/comando_fx.gd.
const VERDE := Color(0.4, 0.95, 0.45)
const FOGO := Color(1.0, 0.6, 0.2)
const MAR := Color(0.35, 0.8, 1.0)
const ESPUMA := Color(0.88, 0.96, 1.0)
const ROXO := Color(0.8, 0.45, 0.95)

const CMDS := {
	"ni_canhao": {"tipo": "lanca", "cor": [FOGO, ESPUMA, VERDE], "fx": "rock", "pecas": [["ni_bala", 0.36]], "gira_mao": 0.0,
		"golpe": {"startup": 0.42, "push": 3.0, "sound": "kick"}, "sons": [[0.12, "kv_fogo", 1.6, 0.5], [0.42, "gr_canhao", 1.0, 1.1]],
		"tiros": [[0.0, {"pshape": "img:ni_bala", "pmotion": "reto", "pspeed": 11.0, "py": 1.15, "gira": 5.0}]]},
	"ni_chinelada": {"tipo": "arma", "cor": [VERDE, ESPUMA, FOGO], "fx": "star", "pecas": [["ni_chinelo", 1.0]], "ponta": "cima", "balancos": [0.06, 0.36],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.6, "push": 0.8, "speed": 2.0, "sound": "kick"}, "sons": [[0.2, "whoosh", 1.2, 0.9], [0.25, "block", 1.3, 1.1], [0.5, "whoosh", 1.35, 0.9], [0.55, "block", 1.1, 1.2]]},
	"ni_barril": {"tipo": "desliza", "corpo": "surfa", "cima": 0.34, "rola": true, "cor": [Color(0.9, 0.65, 0.35), ESPUMA, VERDE], "fx": "rock", "pecas": [["ni_barril", 0.82]], "altura": 0.41, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.16, "active": 0.42, "reach": 1.15, "hy": 0.7, "push": 3.0, "speed": 9.2, "sound": "kick"}, "sons": [[0.12, "block", 0.6, 0.9], [0.16, "ml_grave", 1.3, 0.9]]},
	"ni_garrafas": {"tipo": "chuva", "cor": [VERDE, ESPUMA, FOGO], "fx": "vidro", "pecas": [["garrafa_fernet", 0.72], ["garrafa_verde", 0.68], ["garrafa_fernet", 0.8]], "n": 3, "passo": 0.2, "antes": 0.3, "raio": 0.7,
		"golpe": {"startup": 0.5, "active": 0.45, "partes": 3.0, "push": 0.4, "hitstun": 0.5, "sound": "bottle"}, "sons": [[0.2, "whoosh", 0.9, 0.8], [0.5, "cm_vidro", 1.2, 0.8], [0.7, "cm_vidro", 1.4, 0.8], [0.9, "cm_vidro", 1.0, 1.0]]},
	"ni_gancho": {"tipo": "puxa", "fecho": "joelho", "cor": [ESPUMA, VERDE, MAR], "fx": "splash", "pecas": [["ni_corda", 0.1], ["ni_gancho", 0.46]], "grito": "VEM CÁ, MARUJO!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 1.1, 0.9]], "sons_puxa": [[0.0, "bell", 1.4, 0.7], [0.0, "sk_rebobina", 1.4, 0.6]]},
}

const CENAS := {
	# POLVO GIGANTE: o mar sobe, o polvo aparece atrás, os tentáculos batem, agarram e jogam no chão
	"polvo_gigante": {"dur": 6.2, "dist": 2.8, "txt": "ACORDA, MONSTRO!", "grito": "AO FUNDO DO MAR!", "cor": [ROXO, MAR, ESPUMA], "fx": "splash", "som_fim": "cm_splash", "noite": Color(0.03, 0.05, 0.16), "escuro": 0.68,
		"cam": [[0.0, 0.5, 1.65, 5.3], [1.4, 0.68, 1.75, 5.5]], "auxiliar": [0.7, 5.2],
		"objs": {
			"polvo": {"img": "ni_polvo", "h": 2.5, "camada": 21, "z": -0.45, "de": 0.7, "x": [[0, 0.75]], "y": [[0.7, -1.4], [1.5, 1.55, "sobe"], [5.6, 1.5], [6.2, 1.2]], "treme": {"y": [[0.07, 4.0, 1.5, 9.0]], "sx": [[0.03, 5.0, 1.5, 9.0]], "r": [[0.05, 30.0, 4.4, 5.3]]}},
			"mar": {"img": "onda", "h": 1.1, "vira": true, "camada": 44, "z": 0.6, "x": [[0, 0.7]], "y": [[0.2, -1.0], [1.0, 0.12], [5.6, 0.12], [6.2, -0.4]], "sx": [[0, 4.2]], "treme": {"y": [[0.06, 5.0, 0.0, 9.0]], "x": [[0.2, 2.2, 0.0, 9.0]]}},
			"t1": {"img": "ni_tentaculo", "h": 2.5, "vira": true, "camada": 42, "z": 0.48, "de": 1.4, "x": [[1.7, -1.25], [2.05, -0.75], [2.4, -1.25], [5.4, -1.35]], "y": [[1.4, -1.4], [1.7, 1.15, "sobe"], [2.05, 0.8], [2.4, 1.15], [5.5, 1.1], [6.1, -1.4]], "r": [[1.7, -0.35], [2.05, 0.75, "cai"], [2.4, -0.3]], "treme": {"r": [[0.08, 6.0, 2.4, 9.0]]}},
			"t2": {"img": "ni_tentaculo", "h": 2.6, "vira": false, "camada": 43, "z": 0.5, "de": 1.7, "x": [[2.3, 1.45], [2.65, 0.85], [3.0, 1.45], [5.4, 1.6]], "y": [[1.7, -1.4], [2.1, 1.15, "sobe"], [2.65, 0.8], [3.0, 1.15], [5.5, 1.1], [6.1, -1.4]], "r": [[2.3, 0.35], [2.65, -0.75, "cai"], [3.0, 0.3]], "treme": {"r": [[0.08, 5.0, 3.0, 9.0]]}},
			"t3": {"img": "ni_tentaculo", "h": 2.9, "vira": true, "camada": 41, "z": 0.45, "de": 3.0, "x": [[3.0, -0.2], [4.9, -0.2], [5.15, 0.0]], "y": [[3.0, -1.6], [3.35, 0.35], [3.5, 0.35], [4.1, 1.5], [4.9, 1.5], [5.15, 0.1, "cai"], [6.1, -1.6]], "treme": {"x": [[0.16, 11.0, 4.1, 4.9]], "r": [[0.14, 11.0, 4.1, 4.9]]}}},
		"opp": {"x": [[2.05, 0.0], [2.25, 0.3], [2.65, 0.3], [2.9, 0.0]], "y": [[3.4, 0.0], [4.1, 1.35], [4.9, 1.45], [5.15, 0.0, "cai"], [5.3, 0.25], [5.5, 0.0]], "r": [[3.4, 0.0], [4.1, 0.25], [4.9, 0.2], [5.15, 1.5], [6.0, 1.5]], "sy": [[5.12, 1.0], [5.2, 0.75], [5.4, 1.0]], "treme": {"x": [[0.3, 11.0, 4.1, 4.9]], "r": [[0.3, 11.0, 4.1, 4.9]]}},
		"eu": [[0.0, "levanta"], [1.5, "aponta"], [2.3, "ri"], [3.3, "levanta"], [4.9, "manda"]], "preso": [[0.0, "medo"], [2.05, "tonto"], [3.4, "voa"], [5.15, "tonto"]],
		"ev": [[0.1, "som", "onda", 0.7, 1.2], [0.75, "fx", 0.75, 0.3, "splash", 1, 2.4], [0.8, "som", "cm_splash", 0.6, 1.2], [1.5, "pop", "É O POLVO!", 0], [1.5, "som", "ml_grave", 0.6, 1.2], [1.45, "fx", -1.2, 0.3, "splash", 2, 1.5], [1.75, "fx", 1.4, 0.3, "splash", 2, 1.5], [2.05, "bate", "splash", 0, 2.0], [2.05, "som", "cm_splat", 0.8, 1.1], [2.65, "bate", "splash", 1, 2.2], [2.65, "som", "cm_splat", 0.7, 1.1],
			[3.05, "fx", -0.2, 0.3, "splash", 2, 1.8], [3.4, "bate", "splash", 0, 1.6], [3.5, "pop", "AGARROU!", 0], [4.15, "bate", "star", 2, 1.5], [4.45, "bate", "star", 0, 1.5], [4.75, "bate", "star", 1, 1.6], [4.85, "voz", "golpe"], [5.15, "bate", "splash", 1, 3.0], [5.15, "som", "gr_canhao", 0.8, 1.2], [5.16, "som", "cm_splash", 0.8, 1.4], [5.15, "tela", 0.4], [5.15, "treme", 0.65]]},
	# PRANCHA DO CAPITÃO: o adversário anda na prancha, cai no mar e o tubarão devolve
	"prancha_capitao": {"dur": 6.2, "dist": 2.6, "txt": "PRA PRANCHA!", "grito": "HOMEM AO MAR!", "cor": [MAR, ESPUMA, FOGO], "fx": "splash", "som_fim": "cm_splash", "noite": Color(0.03, 0.09, 0.2), "escuro": 0.64,
		"cam": [[0.0, 0.5, 1.7, 5.3], [1.5, 0.8, 1.7, 5.5]], "auxiliar": [0.7, 5.2],
		"objs": {
			"tabua": {"img": "ni_tabua", "h": 0.3, "vira": true, "camada": 26, "z": 0.15, "ate": 5.9, "x": [[0.3, -5.0], [0.7, 0.2, "sobe"]], "y": [[0.3, 0.7], [0.7, 0.95]], "sx": [[0, 1.15]], "treme": {"r": [[0.03, 7.0, 1.2, 3.3], [0.06, 34.0, 3.3, 3.7]]}},
			"barril": {"img": "ni_barril", "h": 0.95, "camada": 25, "z": 0.05, "ate": 5.9, "x": [[0.2, -5.0], [0.6, -0.95, "sobe"]], "y": [[0, 0.42]], "r": [[0.2, -8.0], [0.6, 0.0]]},
			"mar": {"img": "onda", "h": 1.0, "vira": true, "camada": 45, "z": 0.6, "x": [[0, 2.0]], "y": [[0.3, -1.0], [1.1, 0.05], [5.7, 0.05], [6.2, -0.5]], "sx": [[0, 3.4]], "treme": {"y": [[0.06, 5.0, 0.0, 9.0]], "x": [[0.2, 2.2, 0.0, 9.0]]}},
			"barbatana": {"img": "ni_barbatana", "h": 0.55, "vira": false, "camada": 44, "z": 0.58, "de": 1.3, "ate": 3.75, "x": [[1.3, 4.6], [2.0, 1.4], [2.6, 2.9], [3.2, 1.5], [3.7, 2.0]], "y": [[1.3, 0.2], [1.6, 0.55], [3.5, 0.6], [3.75, 0.0]], "treme": {"y": [[0.04, 9.0, 0.0, 9.0]]}},
			"tubarao": {"img": "ni_tubarao", "h": 2.3, "vira": true, "camada": 43, "z": 0.52, "de": 3.75, "ate": 5.9, "x": [[0, 1.75]], "y": [[3.75, -1.3], [4.05, 1.35, "sobe"], [4.25, 1.2], [5.05, 1.15], [5.6, -1.4, "cai"]], "s": [[4.05, 1.0], [4.12, 1.12], [4.3, 1.0], [4.95, 1.0], [5.05, 1.15]], "treme": {"r": [[0.16, 24.0, 4.2, 5.0]], "x": [[0.08, 24.0, 4.2, 5.0]]}}},
		"opp": {"x": [[1.1, 0.0], [2.0, 0.5], [2.3, 0.45], [3.2, 1.2], [3.6, 1.3], [4.05, 1.75], [5.05, 1.75], [5.9, 0.6, "sobe"]], "y": [[0.65, 0.0], [0.95, 1.08, "sobe"], [3.45, 1.08], [3.65, 1.6, "sobe"], [4.05, 1.3, "cai"], [5.05, 1.6], [5.4, 2.2, "sobe"], [5.9, 0.9, "cai"]], "r": [[3.4, 0.0], [4.0, 1.6], [5.05, 1.6], [5.9, -4.5]], "s": [[3.8, 1.0], [4.05, 0.7], [5.05, 0.7], [5.4, 1.0]], "vis": [[4.05, 1.0], [4.06, 0.0], [5.04, 0.0], [5.05, 1.0]], "treme": {"y": [[0.04, 12.0, 1.1, 3.2]]}},
		"eu": [[0.0, "aponta"], [1.2, "soca"], [2.4, "ri"], [2.9, "empurra"], [3.7, "ri"], [5.0, "levanta"]], "preso": [[0.0, "medo"], [0.7, "voa"], [1.1, "tonto"], [2.2, "medo"], [3.45, "voa"]],
		"ritmo": [[1.3, 3.4, 0.4, "ml_grave", 1.2, 0.5]],
		"ev": [[0.6, "som", "block", 0.6, 1.1], [0.7, "som", "onda", 0.9, 1.0], [0.95, "bate", "star", 2, 1.4], [1.3, "pop", "ANDA, MARUJO!", 2], [1.75, "bate", "star", 2, 1.3], [2.4, "som", "gr_guincho", 0.5, 0.5], [2.95, "pop", "MAIS UM PASSO...", 1], [3.4, "bate", "star", 2, 1.8], [3.45, "som", "cm_boing", 0.9, 1.1], [3.75, "fx", 1.75, 0.4, "splash", 0, 2.4], [3.75, "som", "cm_splash", 0.9, 1.3], [4.05, "bate", "splash", 0, 2.4], [4.05, "som", "block", 0.9, 1.4], [4.06, "treme", 0.45], [4.1, "pop", "NHAC!", 0],
			[4.35, "som", "block", 1.2, 1.0], [4.4, "fx", 1.75, 1.7, "splash", 1, 1.7], [4.65, "som", "block", 1.0, 1.0], [4.7, "fx", 1.75, 1.7, "splash", 0, 1.8], [4.95, "voz", "golpe"], [5.05, "som", "cm_boing", 0.6, 1.2], [5.05, "bate", "splash", 1, 2.6], [5.06, "pop", "ECA!", 2], [5.05, "tela", 0.35], [5.05, "treme", 0.5]]},
}
