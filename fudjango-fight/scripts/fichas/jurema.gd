extends RefCounted
## JUREMA: poderes e supremos de forró e São João (28/12/2026). Ver scripts/comando_fx.gd.
const VERMELHO := Color(1.0, 0.32, 0.3)
const AMARELO := Color(1.0, 0.84, 0.28)
const AZUL := Color(0.35, 0.72, 1.0)
const VERDE := Color(0.4, 0.88, 0.45)
const AREIA := Color(0.95, 0.76, 0.48)

const CMDS := {
	"ju_sombrinha": {"tipo": "lanca", "cor": [VERMELHO, AMARELO, AZUL], "fx": "star", "pecas": [["ju_sombrinha", 0.55]], "gira_mao": 18.0,
		"golpe": {"startup": 0.32, "push": 2.0}, "sons": [[0.05, "whoosh", 1.6, 0.6], [0.32, "whoosh", 1.25, 1.0]],
		"tiros": [[0.0, {"pshape": "img:ju_sombrinha", "pmotion": "boomerang", "pspeed": 7.8, "py": 1.1, "gira": 20.0}]]},
	"ju_triangulo": {"tipo": "arma", "cor": [AMARELO, AZUL, VERMELHO], "fx": "note", "pecas": [["ju_triangulo", 1.65]], "balancos": [0.06, 0.36],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.95, "push": 0.9, "speed": 1.6, "sound": "kick"}, "sons": [[0.2, "whoosh", 1.4, 0.9], [0.24, "bell", 1.7, 0.9], [0.5, "whoosh", 1.55, 0.9], [0.54, "bell", 2.0, 0.9]]},
	"ju_poeira": {"tipo": "desliza", "corpo": "surfa", "cima": 0.08, "cor": [AREIA, AMARELO, VERMELHO], "fx": "wind", "pecas": [["ju_poeira", 0.55]], "altura": 0.24, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.15, "hy": 0.8, "push": 3.0, "speed": 9.8, "sound": "kick"}, "sons": [[0.13, "whoosh", 0.7, 1.1], [0.14, "kv_desliza", 1.3, 0.8]]},
	"ju_cacto": {"tipo": "brota", "cor": [VERDE, VERMELHO, AMARELO], "fx": "star", "pecas": [["ju_cacto", 1.75]], "antes": 0.24, "joga": true, "jorra": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "block", 0.6, 0.6], [0.5, "cm_boing", 1.2, 0.9], [0.52, "kick", 1.2, 0.9]]},
	"ju_ole": {"tipo": "contra", "cor": [VERMELHO, AMARELO, AZUL], "fx": "star", "pecas": [["ju_lenco", 1.0]], "onde": [0.62, 0.46], "grito": "OLÉ!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.55, "push": 3.0, "sound": "kick"}, "sons": [[0.05, "whoosh", 1.1, 0.8]]},
}

const CENAS := {
	# NOITE DE SÃO JOÃO: bandeirinha, fogueira, balão e o adversário amarrado no foguete
	"sao_joao": {"dur": 6.1, "dist": 2.7, "txt": "ANARRIÊ!", "grito": "VIVA SÃO JOÃO!", "cor": [AMARELO, VERMELHO, AZUL, VERDE], "fx": "fire", "som_fim": "g4_sanfona", "noite": Color(0.04, 0.03, 0.14), "escuro": 0.72,
		"cam": [[0.0, 0.5, 1.7, 5.4], [3.9, 0.62, 2.1, 6.2]], "auxiliar": [0.7, 4.8],
		"objs": {
			"band": {"img": "ju_bandeiras", "h": 1.15, "camada": 22, "z": -0.4, "x": [[0, -1.3]], "y": [[0.2, 6.0], [0.7, 2.75, "cai"]], "treme": {"y": [[0.03, 5.0, 0.7, 9.0]]}},
			"fogo": {"img": "lu_fogueira", "h": 1.2, "camada": 26, "z": 0.12, "x": [[0, -1.35]], "y": [[0, 0.56]], "s": [[0.5, 0.0], [0.8, 1.0]], "treme": {"sy": [[0.07, 23.0, 0.0, 9.0]], "sx": [[0.04, 17.0, 0.0, 9.0]]}},
			"b1": {"img": "ju_balao", "h": 0.8, "camada": 23, "z": -0.35, "de": 1.0, "x": [[1.0, 1.5], [6.0, 2.1]], "y": [[1.0, 0.3], [6.0, 4.6, "reto"]], "treme": {"r": [[0.1, 3.0, 0.0, 9.0]]}},
			"b2": {"img": "ju_balao", "h": 0.6, "camada": 23, "z": -0.38, "de": 1.5, "x": [[1.5, -2.4], [6.0, -3.0]], "y": [[1.5, 0.3], [6.0, 4.2, "reto"]], "treme": {"r": [[0.1, 3.4, 0.0, 9.0]]}},
			"foguete": {"img": "ju_foguete", "h": 2.3, "camada": 24, "z": -0.1, "de": 2.6, "ate": 5.15, "x": [[2.6, 3.5], [3.0, 0.05, "sobe"]], "y": [[2.6, 1.2], [3.0, 1.15], [4.1, 1.15], [4.3, 1.0], [5.1, 4.2, "cai"]], "r": [[2.6, 1.0], [3.0, 0.0]], "treme": {"x": [[0.04, 55.0, 3.5, 4.4]], "sy": [[0.03, 40.0, 3.5, 5.1]]}}},
		"opp": {"y": [[4.1, 0.0], [4.3, -0.05], [5.1, 3.0, "cai"], [5.2, 3.0], [6.0, 1.0, "cai"]], "r": [[5.1, 0.0], [6.0, 5.0]], "treme": {"x": [[0.04, 55.0, 3.5, 4.4]], "y": [[0.09, 19.0, 1.0, 2.6]]}},
		"eu": [[0.0, "levanta"], [0.9, "danca"], [2.7, "aponta"], [3.4, "ri"], [4.2, "levanta"], [5.2, "danca"]], "preso": [[0.0, "medo"], [1.0, "danca"], [2.7, "medo"], [5.1, "voa"]],
		"ritmo": [[0.8, 4.0, 0.36, "sk_tambor", 1.1, 0.8]],
		"ev": [[0.5, "som", "kv_fogo", 1.0, 0.8], [0.8, "som", "g4_sanfona", 1.0, 1.0], [1.3, "pop", "OLHA A COBRA!", 1], [1.52, "bate", "note", 0, 1.4], [2.1, "bate", "note", 1, 1.4], [2.0, "som", "g4_sanfona", 1.12, 0.9], [2.3, "pop", "É MENTIRA!", 0], [3.05, "bate", "star", 2, 1.8], [3.05, "som", "block", 0.9, 1.0], [3.1, "pop", "AMARRA BEM!", 0], [3.5, "som", "kv_fogo", 1.5, 0.9], [4.05, "som", "g4_foguete", 1.0, 1.2], [4.1, "bate", "fire", 0, 1.8], [4.15, "voz", "golpe"], [4.3, "treme", 0.35],
			[5.12, "bate", "fire", 1, 3.0], [5.12, "som", "kv_explode", 1.1, 1.4], [5.12, "tela", 0.45], [5.14, "fx", -1.2, 3.6, "star", 0, 2.8], [5.24, "fx", 1.2, 3.3, "star", 2, 2.8], [5.36, "fx", 0.0, 4.0, "star", 3, 3.0], [5.5, "fx", -0.6, 2.8, "star", 1, 2.4]]},
	# SANFONA GIGANTE: abre, fecha e aperta no compasso, e o último acorde estoura
	"sanfona_gigante": {"dur": 5.9, "dist": 2.9, "txt": "PUXA O FOLE!", "grito": "ARRASTA-PÉ!", "cor": [VERMELHO, AMARELO, AZUL], "fx": "note", "som_fim": "g4_sanfona", "noite": Color(0.1, 0.03, 0.04), "escuro": 0.64,
		"cam": [[0.0, 0.5, 1.65, 5.4], [1.4, 0.64, 1.55, 5.2]], "auxiliar": [0.7, 4.9],
		"objs": {
			"fole": {"img": "ju_fole", "h": 1.75, "camada": 21, "z": -0.15, "de": 0.9, "y": [[0, 1.05]], "sx": [[0.3, 3.25], [0.9, 1.44], [1.5, 1.44], [1.8, 0.42], [2.05, 1.38], [2.35, 1.38], [2.6, 0.37], [2.85, 1.38], [3.15, 1.38], [3.4, 0.33], [3.65, 1.50], [4.2, 1.81], [4.75, 1.88], [4.95, 0.22], [5.2, 0.22], [5.45, 2.00]], "a": [[5.2, 1.0], [5.6, 0.0]]},
			"e": {"img": "ju_sanfona", "h": 2.1, "vira": true, "camada": 43, "z": 0.3, "de": 0.3, "x": [[0.3, -2.88], [0.9, -1.43], [1.5, -1.43], [1.8, -0.62], [2.05, -1.38], [2.35, -1.38], [2.6, -0.58], [2.85, -1.38], [3.15, -1.38], [3.4, -0.54], [3.65, -1.48], [4.2, -1.73], [4.75, -1.78], [4.95, -0.46], [5.2, -0.46], [5.45, -1.88]], "y": [[0, 1.05]], "treme": {"r": [[0.04, 30.0, 4.2, 4.8]]}},
			"d": {"img": "ju_sanfona", "h": 2.1, "vira": false, "camada": 43, "z": 0.3, "de": 0.3, "x": [[0.3, 2.88], [0.9, 1.43], [1.5, 1.43], [1.8, 0.62], [2.05, 1.38], [2.35, 1.38], [2.6, 0.58], [2.85, 1.38], [3.15, 1.38], [3.4, 0.54], [3.65, 1.48], [4.2, 1.73], [4.75, 1.78], [4.95, 0.46], [5.2, 0.46], [5.45, 1.88]], "y": [[0, 1.05]], "treme": {"r": [[0.04, 30.0, 4.2, 4.8]]}}},
		"opp": {"sx": [[0.3, 1.00], [0.9, 1.00], [1.5, 1.00], [1.8, 0.59], [2.05, 1.00], [2.35, 1.00], [2.6, 0.53], [2.85, 1.00], [3.15, 1.00], [3.4, 0.48], [3.65, 1.00], [4.2, 1.00], [4.75, 1.00], [4.95, 0.37], [5.2, 0.37], [5.45, 1.00]], "sy": [[1.5, 1.0], [1.8, 1.12], [2.05, 1.0], [2.35, 1.0], [2.6, 1.14], [2.85, 1.0], [3.15, 1.0], [3.4, 1.16], [3.65, 1.0], [4.75, 1.0], [4.95, 1.22], [5.2, 1.22], [5.35, 1.0]], "y": [[5.2, 0.0], [5.7, 1.6, "sobe"]], "r": [[5.2, 0.0], [5.85, 4.5]]},
		"eu": [[0.0, "aponta"], [0.9, "puxa"], [1.6, "empurra"], [2.0, "puxa"], [2.4, "empurra"], [2.8, "puxa"], [3.2, "empurra"], [3.6, "danca"], [4.75, "empurra"], [5.2, "danca"]], "preso": [[0.0, "medo"], [1.8, "tonto"], [5.2, "voa"]],
		"ritmo": [[1.4, 4.8, 0.36, "sk_tambor", 1.1, 0.8]],
		"ev": [[0.9, "som", "g4_sanfona", 0.8, 0.9], [1.8, "bate", "note", 0, 1.7], [1.8, "som", "g4_sanfona", 1.0, 1.1], [1.85, "pop", "XOTE!", 1], [2.6, "bate", "note", 1, 1.9], [2.6, "som", "g4_sanfona", 1.12, 1.1], [2.65, "pop", "BAIÃO!", 2], [3.4, "bate", "note", 2, 2.1], [3.4, "som", "g4_sanfona", 1.26, 1.1], [3.45, "pop", "XAXADO!", 1], [4.2, "som", "g4_sanfona", 0.7, 1.0], [4.3, "pop", "SEGURA O FOLE!", 0], [4.75, "voz", "golpe"], [4.95, "bate", "star", 0, 2.8], [4.95, "som", "gr_canhao", 1.1, 1.1], [4.95, "treme", 0.6], [5.2, "tela", 0.4], [5.2, "bate", "note", 1, 3.0], [5.2, "som", "cm_boing", 0.6, 1.2]]},
}
