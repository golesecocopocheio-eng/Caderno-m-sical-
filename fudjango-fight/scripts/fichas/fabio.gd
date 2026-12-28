extends RefCounted
## FÁBIO MIRABELLI: poderes e supremos de vento e mar (28/12/2026). Ver scripts/comando_fx.gd.
const MAR := Color(0.3, 0.72, 1.0)
const ESPUMA := Color(0.88, 0.97, 1.0)
const SOL := Color(1.0, 0.85, 0.3)

const CMDS := {
	"fa_tromba": {"tipo": "lanca", "cor": [MAR, ESPUMA, SOL], "fx": "splash", "pecas": [["fa_tromba", 0.5]], "gira_mao": 0.0,
		"golpe": {"startup": 0.44, "push": 2.4}, "sons": [[0.1, "whoosh", 0.6, 0.8], [0.44, "onda", 1.3, 0.9], [0.46, "whoosh", 0.7, 1.0]],
		"tiros": [[0.0, {"pshape": "img:fa_tromba", "pmotion": "rola", "pspeed": 6.0, "py": 0.86, "gira": 0.0, "cresce": 0.3}]]},
	"fa_prancha": {"tipo": "arma", "cor": [MAR, SOL, ESPUMA], "fx": "splash", "pecas": [["fa_prancha", 1.6]], "ponta": "cima", "balancos": [0.06, 0.4],
		"golpe": {"startup": 0.2, "active": 0.56, "partes": 2.0, "reach": 1.9, "push": 0.9, "speed": 1.4, "sound": "kick"}, "sons": [[0.22, "whoosh", 0.8, 1.0], [0.26, "block", 0.9, 1.0], [0.56, "whoosh", 0.95, 1.0], [0.6, "block", 0.75, 1.1]]},
	"fa_jet": {"tipo": "desliza", "corpo": "surfa", "cima": 0.16, "cor": [ESPUMA, MAR, SOL], "fx": "splash", "pecas": [["fa_jet", 0.85]], "altura": 0.36, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.14, "active": 0.42, "reach": 1.3, "hy": 0.7, "push": 3.0, "speed": 9.4, "sound": "kick"}, "sons": [[0.08, "gr_moto", 1.5, 0.9], [0.14, "cm_splash", 1.0, 0.9]]},
	"fa_geiser": {"tipo": "brota", "cor": [MAR, ESPUMA, SOL], "fx": "splash", "jorra": true, "pecas": [["fa_geiser", 2.5]], "antes": 0.24, "joga": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "cm_splash", 0.6, 0.6], [0.5, "cm_splash", 0.9, 1.4]]},
	"fa_linha": {"tipo": "puxa", "fecho": "joelho", "cor": [SOL, MAR, ESPUMA], "fx": "wind", "pecas": [["fa_linha", 0.07], ["fa_barra", 0.6]], "grito": "PEGOU VENTO!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "whoosh", 1.5, 0.9]], "sons_puxa": [[0.0, "sk_rebobina", 1.6, 0.7], [0.0, "whoosh", 0.8, 0.9]]},
}

const CENAS := {
	# LEVADO PELO VENTO: o kite gigante fisga o adversário, sobe, dá voltas no céu e solta
	"levado_vento": {"dur": 6.0, "dist": 2.7, "txt": "OLHA O VENTO!", "grito": "O OCEANO OBEDECE!", "cor": [MAR, SOL, ESPUMA], "fx": "wind", "som_fim": "cm_splash", "noite": Color(0.03, 0.12, 0.26), "escuro": 0.55,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.8, 0.6, 2.2, 6.4], [4.7, 0.62, 1.7, 5.6]], "auxiliar": [0.7, 5.0],
		"objs": {
			"kite": {"img": "fa_kite", "h": 1.5, "camada": 41, "z": 0.4, "de": 0.3, "ate": 5.6, "x": [[0.3, -6.0], [1.3, 0.0, "sobe"], [2.0, 0.0], [2.5, 0.9], [3.0, -0.6], [3.5, 0.9], [4.0, -0.6], [4.4, 0.2], [5.5, 5.0, "cai"]], "y": [[0.3, 4.2], [1.3, 2.6], [1.8, 2.5], [2.3, 3.6], [4.4, 3.9], [5.5, 5.5]], "r": [[2.0, 0.0], [2.5, 0.5], [3.0, -0.45], [3.5, 0.5], [4.0, -0.45], [4.4, 0.0]], "treme": {"sy": [[0.04, 17.0, 0.0, 9.0]]}},
			"mar": {"img": "onda", "h": 1.2, "vira": true, "camada": 44, "z": 0.6, "x": [[0, 0.3]], "y": [[3.4, -1.2], [4.3, 0.15], [5.6, 0.15], [6.0, -0.4]], "sx": [[0, 3.8]], "treme": {"y": [[0.06, 5.0, 0.0, 9.0]], "x": [[0.2, 2.4, 0.0, 9.0]]}}},
		"opp": {"x": [[2.0, 0.0], [2.5, 0.9], [3.0, -0.6], [3.5, 0.9], [4.0, -0.6], [4.4, 0.2], [4.9, 0.0]], "y": [[1.8, 0.0], [2.3, 1.25], [4.4, 1.5], [4.6, 1.7], [5.0, -0.1, "cai"], [5.2, 0.3], [5.45, 0.0]], "r": [[2.0, 0.0], [2.5, 0.6], [3.0, -0.6], [3.5, 0.6], [4.0, -0.6], [4.4, 0.0], [5.0, 3.3, "cai"], [5.4, 1.5]]},
		"eu": [[0.0, "aponta"], [1.2, "levanta"], [2.2, "puxa"], [4.4, "manda"], [5.0, "ri"]], "preso": [[0.0, "medo"], [1.8, "voa"], [5.0, "tonto"]],
		"ritmo": [[1.8, 4.4, 0.5, "whoosh", 0.8, 0.8]],
		"ev": [[0.4, "som", "whoosh", 0.5, 1.2], [1.5, "bate", "wind", 1, 1.5], [1.55, "pop", "SEGURA NA BARRA!", 1], [2.5, "bate", "wind", 0, 1.6], [3.0, "bate", "wind", 2, 1.6], [3.05, "pop", "MANOBRA!", 0], [3.5, "bate", "wind", 1, 1.7], [4.0, "bate", "wind", 0, 1.8], [4.4, "pop", "SOLTOU!", 1], [4.5, "som", "cm_boing", 0.7, 0.8], [4.8, "voz", "golpe"], [5.0, "bate", "splash", 0, 3.0], [5.0, "som", "cm_splash", 0.7, 1.5], [5.0, "som", "gr_canhao", 1.0, 1.0], [5.01, "fx", -0.8, 0.4, "splash", 2, 2.4], [5.02, "fx", 0.8, 0.4, "splash", 0, 2.4], [5.0, "tela", 0.4], [5.0, "treme", 0.6]]},
	# BALEIA DO OCEANO: a sombra chega, a baleia salta por cima e cai em cheio
	"baleia_oceano": {"dur": 5.9, "dist": 2.8, "txt": "TÁ OUVINDO?", "grito": "SENHOR DAS ONDAS!", "cor": [MAR, ESPUMA, SOL], "fx": "splash", "som_fim": "g3_baleia", "noite": Color(0.02, 0.09, 0.22), "escuro": 0.66,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.6, 0.6, 1.9, 6.1]], "auxiliar": [0.7, 5.0],
		"objs": {
			"mar1": {"img": "onda", "h": 1.2, "vira": true, "camada": 46, "z": 0.65, "x": [[0, 0.4]], "y": [[0.3, -1.2], [1.2, 0.12], [4.2, 0.12], [4.35, 0.7], [4.9, 0.3], [5.8, -0.3]], "sx": [[0, 4.6]], "treme": {"y": [[0.07, 5.0, 0.0, 9.0]], "x": [[0.2, 2.2, 0.0, 9.0]]}},
			"mar2": {"img": "onda", "h": 1.5, "vira": false, "camada": 20, "z": -0.5, "a": [[0, 0.8]], "x": [[0, 0.8]], "y": [[0.3, -1.4], [1.3, 0.25], [4.2, 0.25], [4.4, 1.0], [5.0, 0.4], [5.8, -0.3]], "sx": [[0, 4.4]], "treme": {"y": [[0.08, 4.0, 0.0, 9.0]]}},
			"baleia": {"img": "fa_baleia", "h": 2.7, "vira": true, "camada": 43, "z": 0.48, "de": 2.4, "x": [[2.4, -4.2], [3.4, -1.3, "reto"], [4.25, 0.0, "reto"], [5.8, 0.5]], "y": [[2.4, -2.0], [3.3, 3.0, "sobe"], [3.6, 3.1], [4.25, 0.85, "cai"], [4.5, 0.6], [5.0, 0.5], [5.8, -2.2, "cai"]], "r": [[2.4, -0.95], [3.3, -0.35], [3.7, 0.1], [4.25, 0.45], [4.6, 0.0]], "sy": [[4.22, 1.0], [4.32, 0.8], [4.55, 1.0]]}},
		"opp": {"x": [[1.4, 0.0], [2.0, 0.15], [2.6, -0.1], [3.2, 0.0], [5.2, 0.6]], "sy": [[4.2, 1.0], [4.3, 0.55], [4.8, 0.7], [5.1, 1.0]], "y": [[4.95, 0.0], [5.6, 1.5, "sobe"]], "r": [[4.95, 0.0], [5.8, 5.0]], "vis": [[4.29, 1.0], [4.3, 0.0], [4.94, 0.0], [4.95, 1.0]]},
		"eu": [[0.0, "levanta"], [1.5, "aponta"], [2.4, "levanta"], [4.0, "manda"], [4.8, "ri"]], "preso": [[0.0, "medo"], [4.95, "voa"]],
		"ev": [[0.2, "som", "onda", 0.8, 1.2], [0.9, "som", "g3_baleia", 1.0, 1.1], [1.5, "pop", "OLHA PRA TRÁS!", 2], [1.7, "bate", "splash", 0, 1.4], [2.1, "bate", "splash", 1, 1.5], [2.5, "fx", -4.0, 0.5, "splash", 1, 2.6], [2.5, "som", "cm_splash", 0.7, 1.3], [2.6, "som", "g3_baleia", 1.3, 1.0], [3.0, "pop", "É A BALEIA!", 0], [3.9, "voz", "golpe"], [4.25, "bate", "splash", 0, 3.2], [4.25, "som", "gr_canhao", 0.7, 1.4], [4.26, "som", "cm_splash", 0.6, 1.6], [4.26, "fx", -1.4, 0.6, "splash", 1, 2.8], [4.27, "fx", 1.4, 0.6, "splash", 0, 2.8], [4.25, "tela", 0.5], [4.25, "treme", 0.75],
			[4.95, "bate", "splash", 1, 2.4], [4.95, "som", "cm_boing", 0.7, 1.0], [5.0, "pop", "CAIU NA REDE!", 2]]},
}
