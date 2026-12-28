extends RefCounted
## MACACO MANÉ: poderes e supremos de zoeira (28/12/2026). Ver scripts/comando_fx.gd.
const BANANA := Color(1.0, 0.88, 0.3)
const COCO := Color(0.8, 0.56, 0.34)
const FOLHA := Color(0.45, 0.88, 0.4)
const CIRCO := Color(1.0, 0.34, 0.32)
const BRANCO := Color(1.0, 1.0, 0.9)

const CMDS := {
	"mm_banana": {"tipo": "lanca", "cor": [BANANA, FOLHA, BRANCO], "fx": "star", "pecas": [["mm_banana", 0.34]], "gira_mao": 18.0,
		"golpe": {"startup": 0.3, "push": 2.0}, "sons": [[0.05, "whoosh", 1.7, 0.6], [0.3, "whoosh", 1.35, 1.0], [0.31, "g6_macaco", 1.2, 0.5]],
		"tiros": [[0.0, {"pshape": "img:mm_banana", "pmotion": "boomerang", "pspeed": 8.4, "py": 1.1, "gira": 21.0}]]},
	"mm_cacho": {"tipo": "arma", "cor": [BANANA, FOLHA, COCO], "fx": "star", "pecas": [["mm_cacho", 1.4]], "balancos": [0.06, 0.34],
		"golpe": {"startup": 0.17, "active": 0.5, "partes": 2.0, "reach": 1.85, "push": 0.9, "speed": 1.8, "sound": "kick"}, "sons": [[0.18, "whoosh", 1.2, 1.0], [0.22, "cm_splat", 1.4, 0.9], [0.46, "whoosh", 1.35, 1.0], [0.5, "cm_splat", 1.2, 1.0]]},
	"mm_skate": {"tipo": "desliza", "corpo": "surfa", "cima": 0.13, "cor": [BANANA, BRANCO, FOLHA], "fx": "spark", "pecas": [["mm_skate", 0.34]], "altura": 0.18, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.13, "active": 0.42, "reach": 1.15, "hy": 0.8, "push": 3.0, "speed": 10.0, "sound": "kick"}, "sons": [[0.13, "kv_desliza", 1.4, 1.1], [0.15, "g6_macaco", 1.4, 0.5]]},
	"mm_cocos": {"tipo": "chuva", "cor": [COCO, BRANCO, FOLHA], "fx": "rock", "pecas": [["mm_coco", 0.48], ["mm_coco", 0.42], ["mm_coco", 0.6]], "n": 3, "passo": 0.2, "antes": 0.3, "raio": 0.7,
		"golpe": {"startup": 0.5, "active": 0.45, "partes": 3.0, "push": 0.4, "hitstun": 0.5}, "sons": [[0.2, "whoosh", 0.9, 0.8], [0.5, "g6_domino", 1.0, 1.0], [0.7, "g6_domino", 1.2, 1.0], [0.9, "g6_domino", 0.8, 1.2]]},
	"mm_cipo": {"tipo": "puxa", "fecho": "joelho", "cor": [FOLHA, BANANA, COCO], "fx": "leaf", "pecas": [["ja_corda", 0.16], ["mm_mao", 0.46]], "grito": "VEM, MANÉ!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 1.2, 0.9]], "sons_puxa": [[0.0, "cm_boing", 1.3, 0.9], [0.0, "g6_macaco", 1.0, 0.7]]},
}

const CENAS := {
	# BANANEIRA MALUCA: a bananeira atira, ele escorrega na casca e o cacho gigante cai em cima
	"bananeira_maluca": {"dur": 6.0, "dist": 2.8, "txt": "PLANTEI, NASCEU!", "grito": "É ZOEIRA!", "cor": [BANANA, FOLHA, BRANCO], "fx": "star", "som_fim": "g6_macaco", "noite": Color(0.05, 0.08, 0.02), "escuro": 0.6,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.2, 0.66, 1.95, 6.0]], "auxiliar": [0.6, 5.0],
		"objs": {
			"arvore": {"img": "mm_bananeira", "h": 3.6, "camada": 20, "z": -0.4, "x": [[0, 1.7]], "y": [[0.3, -2.2], [1.1, 1.75]], "sy": [[1.1, 1.0], [1.2, 1.08], [1.35, 1.0]], "treme": {"r": [[0.05, 22.0, 1.6, 3.2]]}, "a": [[5.4, 1.0], [5.9, 0.0]]},
			"b1": {"img": "mm_banana", "h": 0.4, "camada": 43, "z": 0.48, "de": 1.7, "ate": 2.0, "x": [[1.7, 1.6], [1.95, 0.0, "reto"]], "y": [[1.7, 2.5], [1.95, 1.5, "reto"]], "r": [[1.7, 0.0], [1.95, -5.0]]},
			"b2": {"img": "mm_banana", "h": 0.4, "camada": 43, "z": 0.48, "de": 1.95, "ate": 2.25, "x": [[1.95, 1.6], [2.2, 0.0, "reto"]], "y": [[1.95, 2.5], [2.2, 1.0, "reto"]], "r": [[1.95, 0.0], [2.2, -5.0]]},
			"b3": {"img": "mm_banana", "h": 0.4, "camada": 43, "z": 0.48, "de": 2.2, "ate": 2.5, "x": [[2.2, 1.6], [2.45, 0.0, "reto"]], "y": [[2.2, 2.5], [2.45, 1.4, "reto"]], "r": [[2.2, 0.0], [2.45, -5.0]]},
			"b4": {"img": "mm_banana", "h": 0.4, "camada": 43, "z": 0.48, "de": 2.45, "ate": 2.75, "x": [[2.45, 1.6], [2.7, 0.0, "reto"]], "y": [[2.45, 2.5], [2.7, 0.9, "reto"]], "r": [[2.45, 0.0], [2.7, -5.0]]},
			"b5": {"img": "mm_banana", "h": 0.5, "camada": 43, "z": 0.48, "de": 2.7, "ate": 3.0, "x": [[2.7, 1.6], [2.95, 0.0, "reto"]], "y": [[2.7, 2.5], [2.95, 1.3, "reto"]], "r": [[2.7, 0.0], [2.95, -5.0]]},
			"casca": {"img": "mm_casca", "h": 0.3, "camada": 26, "z": 0.1, "de": 3.1, "ate": 5.8, "x": [[3.1, -2.4], [3.4, 0.0, "reto"], [3.65, 0.0], [3.9, -1.0, "sobe"]], "y": [[3.1, 1.2], [3.25, 1.6], [3.4, 0.12, "cai"]], "r": [[3.1, 0.0], [3.4, 6.28]]},
			"cacho": {"img": "mm_cacho", "h": 2.7, "camada": 45, "z": 0.52, "de": 4.4, "x": [[0, 0.0]], "y": [[4.4, 6.5], [4.95, 1.3, "cai"], [5.1, 1.55], [5.25, 1.3], [5.5, 1.3], [5.9, 4.0, "sobe"]], "sy": [[4.94, 1.0], [5.0, 0.8], [5.15, 1.0]], "r": [[5.5, 0.0], [5.9, 0.8]]}},
		"opp": {"x": [[3.6, 0.0], [3.85, 0.3], [4.1, 0.0]], "y": [[3.6, 0.0], [3.8, 0.9, "sobe"], [4.1, -0.58, "cai"], [4.95, -0.58], [5.5, -0.5], [5.9, 1.2, "sobe"]], "r": [[3.6, 0.0], [3.8, -1.2], [4.1, -1.571], [4.95, -1.571], [5.5, -1.571], [5.95, -5.0]], "sx": [[4.95, 1.0], [5.0, 0.5], [5.5, 0.5], [5.6, 1.0]]},
		"eu": [[0.0, "aponta"], [1.0, "danca"], [3.0, "manda"], [3.7, "ri"], [4.4, "levanta"], [5.0, "danca"]], "preso": [[0.0, "medo"], [1.95, "tonto"], [3.6, "voa"]],
		"ev": [[0.3, "som", "g6_macaco", 1.0, 1.0], [0.5, "som", "ml_grave", 1.2, 0.9], [1.1, "som", "cm_boing", 0.8, 0.9], [1.4, "pop", "TÁ CARREGADA!", 1], [1.95, "bate", "star", 0, 1.4], [1.95, "som", "cm_splat", 1.3, 1.0], [2.2, "bate", "star", 0, 1.4], [2.2, "som", "cm_splat", 1.45, 1.0], [2.45, "bate", "star", 0, 1.5], [2.45, "som", "cm_splat", 1.2, 1.0], [2.7, "bate", "star", 0, 1.5], [2.7, "som", "cm_splat", 1.4, 1.0], [2.95, "bate", "star", 0, 1.7], [2.95, "som", "cm_splat", 1.1, 1.1], [3.62, "bate", "star", 2, 1.8], [3.62, "som", "cm_boing", 1.2, 1.2], [3.7, "pop", "ESCORREGOU!", 0], [4.1, "som", "block", 0.7, 1.2], [4.1, "treme", 0.3], [4.2, "som", "g6_macaco", 1.2, 1.0], [4.75, "voz", "golpe"],
			[4.95, "bate", "star", 0, 3.2], [4.95, "som", "gr_canhao", 0.9, 1.4], [4.95, "tela", 0.4], [4.95, "treme", 0.75]]},
	# CANHÃO DO MANÉ: o adversário entra no canhão do circo, acende o pavio e voa
	"canhao_mane": {"dur": 6.0, "dist": 3.0, "txt": "RESPEITÁVEL PÚBLICO!", "grito": "HOMEM-BALA!", "cor": [CIRCO, BANANA, BRANCO], "fx": "fire", "som_fim": "crowd", "noite": Color(0.1, 0.02, 0.05), "escuro": 0.64,
		"cam": [[0.0, 0.5, 1.7, 5.5], [1.0, 0.55, 1.85, 5.9]], "auxiliar": [0.6, 5.0],
		"objs": {
			"canhao": {"img": "mm_canhao", "h": 1.25, "vira": true, "camada": 43, "z": 0.45, "de": 0.6, "ate": 5.7, "x": [[0.6, -7.5], [1.2, -1.2, "sobe"], [4.28, -1.2], [4.34, -1.65], [4.7, -1.2]], "y": [[0, 1.05]], "r": [[1.9, 0.0], [2.6, 0.0], [3.1, -0.75], [4.7, -0.75], [5.2, 0.0]], "s": [[2.3, 1.0], [2.42, 1.12], [2.6, 1.0], [4.0, 1.0], [4.25, 0.88], [4.32, 1.2], [4.6, 1.0]], "treme": {"r": [[0.05, 46.0, 3.5, 4.28]]}},
			"roda": {"img": "mm_roda", "h": 0.95, "camada": 44, "z": 0.48, "de": 0.6, "ate": 5.7, "x": [[0.6, -7.5], [1.2, -1.3, "sobe"], [4.28, -1.3], [4.34, -1.6], [4.7, -1.3]], "y": [[0, 0.48]], "r": [[0.6, -12.0], [1.2, 0.0]]},
			"fogo": {"img": "pa_flash", "h": 0.7, "camada": 45, "z": 0.5, "de": 3.3, "ate": 4.28, "x": [[3.3, -2.6], [4.28, -2.15]], "y": [[3.3, 0.75], [4.28, 0.6]], "treme": {"s": [[0.35, 60.0, 0.0, 9.0]], "r": [[0.8, 30.0, 0.0, 9.0]]}}},
		"opp": {"x": [[1.7, 0.0], [2.35, -0.55], [4.28, -0.5], [4.55, 1.2, "reto"], [4.7, 0.4], [5.1, 0.0]], "y": [[1.7, 0.0], [2.0, 1.4, "sobe"], [2.35, 0.3, "cai"], [4.28, 1.0], [4.55, 6.0, "reto"], [4.75, 6.0], [5.1, 0.0, "cai"], [5.2, 0.3], [5.4, -0.5, "cai"]], "r": [[1.7, 0.0], [2.35, 4.71], [4.28, 0.6], [4.6, 0.6], [4.75, 3.14], [5.1, 3.14], [5.4, 1.571]], "s": [[2.0, 1.0], [2.35, 0.5], [4.28, 0.6], [4.6, 1.0]], "vis": [[2.35, 1.0], [2.36, 0.0], [4.27, 0.0], [4.28, 1.0]]},
		"eu": [[0.0, "levanta"], [1.6, "aponta"], [2.5, "danca"], [3.2, "aponta"], [3.7, "abaixa"], [4.4, "ri"]], "preso": [[0.0, "medo"], [1.7, "voa"], [5.1, "tonto"]],
		"ritmo": [[3.3, 4.2, 0.12, "g6_carta", 1.6, 0.35]],
		"ev": [[0.2, "som", "crowd", 1.0, 0.8], [0.7, "som", "gr_moto", 0.8, 0.6], [1.2, "som", "block", 0.7, 1.0], [1.75, "bate", "star", 1, 1.6], [1.75, "som", "cm_boing", 1.0, 1.0], [2.36, "som", "block", 1.0, 1.1], [2.4, "pop", "COUBE CERTINHO!", 1], [3.0, "som", "sk_rebobina", 0.9, 0.7], [3.35, "pop", "ACENDE O PAVIO!", 0], [4.15, "voz", "golpe"], [4.28, "fx", -0.4, 2.1, "fire", 0, 3.2], [4.28, "som", "gr_canhao", 0.8, 1.5], [4.28, "som", "kv_explode", 1.0, 1.1], [4.28, "tela", 0.45], [4.28, "treme", 0.7], [4.5, "som", "g4_foguete", 1.6, 0.6],
			[5.1, "bate", "rock", 1, 3.0], [5.1, "som", "gr_canhao", 1.2, 1.2], [5.1, "treme", 0.6], [5.1, "tela", 0.3]]},
}
