extends RefCounted
## MATHIAS ARTE VIDA: poderes e supremos de pintor (lista aprovada pelo Sanka em 27/12/2026). Ver scripts/comando_fx.gd.
const AZUL := Color(0.25, 0.55, 1.0)
const AMARELO := Color(1.0, 0.82, 0.2)
const VERMELHO := Color(1.0, 0.28, 0.25)
const VERDE := Color(0.25, 0.85, 0.4)
const ROXO := Color(0.75, 0.35, 1.0)

const CMDS := {
	"ma_balde": {"tipo": "lanca", "cor": [AZUL, AMARELO, VERMELHO], "fx": "splash", "pecas": [["ma_mancha", 0.42]], "gira_mao": 8.0,
		"golpe": {"startup": 0.36, "push": 1.2}, "sons": [[0.06, "whoosh", 0.8, 0.6], [0.36, "whoosh", 1.0, 1.0], [0.38, "cm_splat", 1.1, 0.9]],
		"tiros": [[0.0, {"pshape": "img:ma_mancha", "pmotion": "reto", "pspeed": 7.4, "py": 1.15, "psize": 0.75, "cresce": 0.9, "gira": 4.0, "gelado": true}]]},
	"ma_pincelada": {"tipo": "arma", "cor": [AZUL, VERMELHO, AMARELO], "fx": "paint", "pecas": [["ma_pincel", 1.6]], "balancos": [0.06, 0.4],
		"golpe": {"startup": 0.2, "active": 0.56, "partes": 2.0, "reach": 1.9, "push": 0.9, "speed": 1.4, "sound": "kick"}, "sons": [[0.22, "whoosh", 0.9, 1.0], [0.26, "cm_splat", 1.2, 1.0], [0.56, "whoosh", 1.05, 1.0], [0.6, "cm_splat", 0.95, 1.1]]},
	"ma_aquarela": {"tipo": "desliza", "corpo": "surfa", "cor": [ROXO, AZUL, AMARELO], "fx": "paint", "pecas": [["ma_aquarela", 0.42]], "altura": 0.12, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.15, "hy": 0.8, "push": 3.0, "speed": 9.3, "sound": "kick"}, "sons": [[0.1, "cm_splat", 0.9, 0.9], [0.13, "kv_desliza", 1.0, 1.0]]},
	"ma_moldura": {"tipo": "brota", "cor": [AMARELO, AZUL, VERMELHO], "fx": "paint", "pecas": [["ma_quadrinho", 1.3]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "cm_plim", 0.8, 0.7], [0.5, "block", 0.8, 1.1], [0.52, "cm_splat", 1.2, 0.9]]},
	"ma_retrato": {"tipo": "contra", "cor": [AZUL, AMARELO, VERMELHO], "fx": "paint", "pecas": [["ma_tela", 1.45]], "onde": [0.72, 0.42], "grito": "OBRA-PRIMA!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.6, "push": 3.0, "sound": "punch"}, "sons": [[0.05, "cm_boing", 1.5, 0.6]]},
}

const CENAS := {
	# QUADRO VIVO: a moldura cai em volta do adversário, ele vira pintura, leva pinceladas, gira e a tela rasga ao meio
	"quadro_vivo": {"dur": 6.0, "dist": 2.7, "txt": "FICA PARADO!", "grito": "OBRA-PRIMA!", "cor": [AMARELO, AZUL, VERMELHO, VERDE, ROXO], "fx": "paint", "som_fim": "gr_rasga", "noite": Color(0.07, 0.04, 0.12), "escuro": 0.66,
		"cam": [[0.0, 0.5, 1.65, 5.2], [1.4, 0.7, 1.6, 4.9]], "auxiliar": [0.8, 4.2],
		"objs": {
			"fundo": {"img": "ma_fundo", "h": 2.75, "camada": 22, "z": -0.2, "ate": 5.0, "y": [[0.3, 6.0], [0.7, 1.42, "cai"]], "s": [[0.7, 1.0], [0.78, 1.08], [0.9, 1.0]], "sx": [[3.3, 1.0], [3.45, 0.05], [3.6, 1.0], [3.75, 0.05], [3.9, 1.0]], "treme": {"r": [[0.05, 50.0, 4.3, 5.0]]}},
			"moldura": {"img": "ma_quadro", "h": 2.75, "camada": 43, "z": 0.5, "ate": 5.0, "y": [[0.3, 6.0], [0.7, 1.42, "cai"]], "s": [[0.7, 1.0], [0.78, 1.08], [0.9, 1.0]], "sx": [[3.3, 1.0], [3.45, 0.05], [3.6, 1.0], [3.75, 0.05], [3.9, 1.0]], "treme": {"r": [[0.05, 50.0, 4.3, 5.0]]}},
			"pincel": {"img": "ma_pincel", "h": 1.5, "camada": 45, "z": 0.6, "de": 1.4, "ate": 3.2, "x": [[1.4, -1.2], [1.7, 0.4], [1.9, -0.5], [2.1, 0.5], [2.4, -0.5], [2.6, 0.5], [2.9, -0.4], [3.2, -1.4]], "y": [[1.4, 2.6], [1.7, 2.5], [1.9, 2.1], [2.1, 2.2], [2.4, 1.8], [2.6, 1.9], [2.9, 1.5], [3.2, 3.2]], "r": [[1.4, 0.5], [1.7, -0.5], [1.9, 0.5], [2.1, -0.5], [2.4, 0.5], [2.6, -0.5], [2.9, 0.5]]},
			"m1": {"img": "ma_mancha", "h": 0.6, "camada": 42, "z": 0.45, "de": 1.7, "ate": 5.0, "x": [[0, 0.5]], "y": [[0, 2.1]], "s": [[1.7, 0.2], [1.85, 1.0]], "sx": [[3.3, 1.0], [3.4, 0.0], [3.85, 0.0], [3.9, 1.0]]},
			"m2": {"img": "ma_mancha", "h": 0.45, "camada": 42, "z": 0.45, "de": 2.1, "ate": 5.0, "x": [[0, -0.55]], "y": [[0, 0.8]], "r": [[0, 1.2]], "s": [[2.1, 0.2], [2.25, 1.0]], "sx": [[3.3, 1.0], [3.4, 0.0], [3.85, 0.0], [3.9, 1.0]]},
			"r1": {"img": "ma_meia1", "h": 2.75, "camada": 43, "z": 0.5, "de": 5.0, "x": [[5.0, 0.0], [5.9, -1.5, "sobe"]], "y": [[5.0, 1.42], [5.9, 0.6, "cai"]], "r": [[5.0, 0.0], [5.9, -1.3]]},
			"r2": {"img": "ma_meia2", "h": 2.75, "camada": 43, "z": 0.5, "de": 5.0, "x": [[5.0, 0.0], [5.9, 1.5, "sobe"]], "y": [[5.0, 1.42], [5.9, 0.6, "cai"]], "r": [[5.0, 0.0], [5.9, 1.3]]}},
		"opp": {"y": [[0.6, 0.0], [0.9, 0.5], [5.0, 0.5], [5.9, 0.7]], "s": [[0.6, 1.0], [0.9, 0.8], [5.0, 0.8], [5.3, 1.0]], "sx": [[3.3, 1.0], [3.45, 0.05], [3.6, 1.0], [3.75, 0.05], [3.9, 1.0]], "r": [[5.0, 0.0], [5.9, 1.6]]},
		"eu": [[0.0, "aponta"], [1.3, "mexe"], [3.2, "levanta"], [4.2, "puxa"], [4.9, "manda"]], "preso": [[0.0, "medo"], [0.9, "tonto"], [2.0, "danca"], [3.9, "medo"], [5.0, "voa"]],
		"ev": [[0.7, "som", "block", 0.5, 1.3], [0.7, "treme", 0.45], [0.72, "fx", 0.0, 0.1, "ring", 0, 3.0], [1.0, "pop", "ENQUADRADO!", 0], [1.7, "bate", "paint", 1, 1.6], [1.7, "som", "cm_splat", 1.2, 1.0], [2.1, "bate", "paint", 2, 1.6], [2.1, "som", "cm_splat", 1.0, 1.0], [2.6, "bate", "paint", 3, 1.7], [2.6, "som", "cm_splat", 1.3, 1.0], [2.95, "bate", "paint", 4, 1.8], [2.95, "som", "cm_splat", 0.9, 1.0],
			[3.3, "som", "whoosh", 0.8, 1.0], [3.6, "som", "whoosh", 1.0, 1.0], [4.0, "som", "cm_plim", 0.9, 1.0], [4.1, "pop", "NÃO GOSTEI...", 2], [4.85, "voz", "golpe"], [5.0, "som", "gr_rasga", 1.0, 1.5], [5.0, "tela", 0.4], [5.0, "treme", 0.5], [5.02, "bate", "paint", 2, 2.6]]},
	# EXPLOSÃO DE CORES: o tubo de tinta gigante espreme em cima dele, incha e estoura
	"explosao_cores": {"dur": 5.8, "dist": 2.7, "txt": "OLHA A TINTA!", "grito": "ARTE É VIDA!", "cor": [VERMELHO, AMARELO, VERDE, AZUL, ROXO], "fx": "paint", "som_fim": "cm_splat", "noite": Color(0.06, 0.06, 0.14), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.85, 5.6]], "auxiliar": [0.7, 4.3],
		"objs": {
			"jato": {"img": "ma_jato", "h": 1.6, "camada": 41, "z": 0.44, "de": 1.3, "ate": 4.2, "y": [[0, 1.15]], "sx": [[1.3, 0.1], [1.45, 0.9], [1.9, 0.15], [2.1, 0.15], [2.25, 1.2], [2.7, 0.15], [2.9, 0.15], [3.05, 1.6], [4.2, 1.3]], "sy": [[1.3, 0.4], [1.45, 1.0]], "treme": {"sx": [[0.12, 40.0, 1.3, 4.2]]}},
			"tubo": {"img": "ma_tubo", "h": 2.0, "camada": 44, "z": 0.5, "ate": 4.75, "x": [[0, 0.0]], "y": [[0.2, 6.0], [0.65, 2.65, "cai"], [4.0, 2.65], [4.7, 2.4]], "sx": [[1.2, 1.0], [1.4, 0.68], [1.9, 1.0], [2.2, 0.6], [2.7, 1.0], [3.0, 0.5], [3.9, 0.62], [4.2, 1.1], [4.7, 1.75]], "sy": [[1.2, 1.0], [1.4, 1.1], [1.9, 1.0], [2.2, 1.12], [2.7, 1.0], [3.0, 1.15], [4.2, 1.0], [4.7, 1.15]], "treme": {"r": [[0.05, 55.0, 4.0, 4.8], [0.03, 30.0, 1.3, 4.0]]}},
			"poca": {"img": "ma_aquarela", "h": 0.5, "camada": 45, "z": 0.55, "de": 1.5, "y": [[0, 0.16]], "s": [[1.5, 0.2], [2.4, 1.0], [3.4, 1.6], [5.5, 1.8]]},
			"bola": {"img": "ma_mancha", "h": 2.3, "camada": 42, "z": 0.47, "de": 3.1, "ate": 4.75, "y": [[0, 1.0]], "s": [[3.1, 0.15], [4.0, 0.85], [4.7, 1.2]], "r": [[3.1, 0.0], [4.7, 0.6]], "treme": {"s": [[0.05, 38.0, 3.8, 4.8]]}}},
		"opp": {"y": [[4.7, 0.0], [5.6, 1.1, "sobe"]], "sy": [[1.4, 1.0], [1.5, 0.9], [2.0, 1.0], [2.3, 0.86], [2.8, 1.0], [3.1, 0.82], [4.7, 0.82], [4.8, 1.0]], "vis": [[3.95, 1.0], [3.96, 0.0], [4.72, 0.0], [4.73, 1.0]], "r": [[4.7, 0.0], [5.7, 3.0]]},
		"eu": [[0.0, "aponta"], [1.1, "empurra"], [1.8, "aponta"], [2.0, "empurra"], [2.6, "aponta"], [2.85, "empurra"], [3.9, "medo"], [4.7, "levanta"]], "preso": [[0.0, "medo"], [1.4, "tonto"], [4.7, "voa"]],
		"ev": [[0.65, "som", "cm_boing", 0.8, 0.8], [0.66, "treme", 0.25], [1.4, "bate", "paint", 0, 1.7], [1.4, "som", "cm_splat", 1.0, 1.2], [1.42, "pop", "VERMELHO!", 0], [2.22, "bate", "paint", 1, 1.9], [2.22, "som", "cm_splat", 0.85, 1.2], [2.24, "pop", "AMARELO!", 1], [3.02, "bate", "paint", 3, 2.1], [3.02, "som", "cm_splat", 0.7, 1.3], [3.04, "pop", "TODAS!", 4], [3.35, "bate", "paint", 2, 1.6], [3.7, "bate", "paint", 4, 1.7],
			[4.0, "som", "cm_apito", 0.8, 0.7], [4.05, "pop", "ENTUPIU!", 2], [4.6, "voz", "golpe"], [4.72, "som", "kv_explode", 1.0, 1.4], [4.72, "tela", 0.45], [4.72, "treme", 0.65], [4.73, "bate", "paint", 0, 2.8], [4.75, "fx", -0.8, 1.4, "paint", 1, 2.6], [4.77, "fx", 0.8, 1.6, "paint", 3, 2.6], [4.79, "fx", 0.0, 2.4, "paint", 2, 2.6], [4.81, "fx", 0.3, 0.6, "paint", 4, 2.6]]},
}
