extends RefCounted
## LÉO LOBO: poderes e supremos de lobo e lua (28/12/2026). Ver scripts/comando_fx.gd.
const LUAR := Color(0.7, 0.85, 1.0)
const LOBO := Color(0.4, 0.62, 1.0)
const OLHO := Color(1.0, 0.88, 0.35)

const CMDS := {
	"le_lua": {"tipo": "lanca", "cor": [LUAR, LOBO, OLHO], "fx": "slash", "pecas": [["le_lua", 0.5]], "gira_mao": 14.0,
		"golpe": {"startup": 0.34, "push": 2.0}, "sons": [[0.05, "whoosh", 1.2, 0.6], [0.34, "whoosh", 1.0, 1.0], [0.35, "cm_plim", 0.7, 0.7]],
		"tiros": [[0.0, {"pshape": "img:le_lua", "pmotion": "reto", "pspeed": 10.0, "py": 1.15, "gira": 18.0, "cresce": 0.5}]]},
	"le_garras": {"tipo": "arma", "cor": [LUAR, OLHO, LOBO], "fx": "slash", "pecas": [["le_garra", 1.4]], "balancos": [0.06, 0.34],
		"golpe": {"startup": 0.17, "active": 0.5, "partes": 2.0, "reach": 1.8, "push": 0.8, "speed": 2.0, "sound": "kick"}, "sons": [[0.18, "whoosh", 1.3, 1.0], [0.22, "gr_rasga", 1.4, 0.8], [0.46, "whoosh", 1.5, 1.0], [0.5, "gr_rasga", 1.6, 0.9]]},
	"le_lobo": {"tipo": "desliza", "corpo": "surfa", "cima": 0.34, "cor": [LOBO, LUAR, OLHO], "fx": "slash", "pecas": [["le_lobo", 1.05]], "altura": 0.52, "camada": 44, "custo": 20,
		"golpe": {"startup": 0.14, "active": 0.42, "reach": 1.35, "hy": 0.7, "push": 3.0, "speed": 9.8, "sound": "kick"}, "sons": [[0.08, "g4_uivo", 1.7, 0.7], [0.14, "whoosh", 0.8, 1.0]]},
	"le_boca": {"tipo": "brota", "cor": [LOBO, OLHO, LUAR], "fx": "slash", "pecas": [["le_boca", 0.95]], "antes": 0.24, "joga": true, "jorra": true,
		"golpe": {"startup": 0.52, "active": 0.3, "push": 1.2}, "sons": [[0.28, "ml_grave", 1.4, 0.6], [0.5, "block", 1.1, 1.2], [0.52, "gr_rasga", 1.0, 0.8]]},
	"le_corrente": {"tipo": "puxa", "fecho": "joelho", "cor": [LUAR, OLHO, LOBO], "fx": "slash", "pecas": [["le_corrente", 0.12], ["le_coleira", 0.4]], "grito": "VEM PRA ALCATEIA!",
		"golpe": {"startup": 0.32, "active": 0.08, "recovery": 0.34}, "sons": [[0.18, "bell", 2.2, 0.5], [0.2, "whoosh", 1.1, 0.9]], "sons_puxa": [[0.0, "bell", 1.8, 0.6], [0.0, "sk_rebobina", 1.2, 0.6]]},
}

const CENAS := {
	# LOBO GIGANTE: o espírito do lobo aparece, abocanha, sacode, joga para cima e morde de novo
	"lobo_gigante": {"dur": 6.0, "dist": 2.9, "txt": "AUUUUUU!", "grito": "INSTINTO DE LOBO!", "cor": [LOBO, LUAR, OLHO], "fx": "slash", "som_fim": "g4_uivo", "noite": Color(0.02, 0.04, 0.14), "escuro": 0.7,
		"cam": [[0.0, 0.5, 1.7, 5.4], [1.4, 0.6, 1.9, 5.8]], "auxiliar": [0.6, 5.0],
		"objs": {
			"lua": {"img": "le_luacheia", "h": 1.7, "camada": 20, "z": -0.6, "x": [[0, 0.9]], "y": [[0.2, 5.5], [1.0, 2.95]]},
			"cabeca": {"img": "le_cabeca", "h": 2.3, "vira": true, "camada": 44, "z": 0.5, "de": 0.9, "x": [[0.9, -3.2], [1.6, -2.6], [2.1, -2.7], [2.4, -0.85, "cai"], [3.7, -0.85], [4.6, -1.0], [4.9, -0.85, "cai"], [5.2, -1.6], [5.9, -3.0]], "y": [[0.9, 0.6], [1.6, 1.95], [2.4, 1.75], [3.7, 1.75], [3.9, 1.5], [4.6, 1.6], [4.9, 1.85]], "s": [[0.9, 0.4], [1.6, 1.0]], "a": [[0.9, 0.0], [1.5, 0.95], [5.3, 0.95], [5.8, 0.0]], "r": [[1.6, -0.12], [2.1, -0.3], [2.4, 0.0], [3.7, 0.0], [3.9, -0.45], [4.6, -0.35], [4.9, 0.0]], "treme": {"r": [[0.16, 22.0, 2.55, 3.65]], "x": [[0.12, 22.0, 2.55, 3.65]]}},
			"queixo": {"img": "le_queixo", "h": 0.62, "vira": true, "camada": 43, "z": 0.48, "de": 0.9, "x": [[0.9, -2.5], [1.6, -1.9], [2.1, -2.1], [2.4, -0.13, "cai"], [3.7, -0.13], [4.6, -0.3], [4.9, -0.13, "cai"], [5.2, -0.9], [5.9, -2.3]], "y": [[0.9, 0.1], [1.6, 1.1], [2.1, 0.75], [2.4, 0.98, "cai"], [3.7, 0.98], [3.9, 0.55], [4.6, 0.6], [4.9, 1.08, "cai"], [5.1, 0.8]], "s": [[0.9, 0.4], [1.6, 1.0]], "a": [[0.9, 0.0], [1.5, 0.95], [5.3, 0.95], [5.8, 0.0]], "r": [[1.6, 0.1], [2.1, 0.5], [2.4, 0.0, "cai"], [3.7, 0.0], [3.9, 0.4], [4.6, 0.4], [4.9, 0.0, "cai"]], "treme": {"r": [[0.16, 22.0, 2.55, 3.65]], "x": [[0.12, 22.0, 2.55, 3.65]]}}},
		"opp": {"y": [[2.35, 0.0], [2.45, 0.35], [3.7, 0.35], [4.2, 2.3, "sobe"], [4.85, 0.4, "cai"], [5.0, 0.4], [5.7, 1.7, "sobe"]], "r": [[2.35, 0.0], [2.5, 1.5], [3.7, 1.5], [4.85, 7.8], [5.0, 7.8], [5.9, 12.0]], "x": [[5.0, 0.0], [5.8, 0.9]], "treme": {"x": [[0.16, 22.0, 2.55, 3.65]], "r": [[0.25, 22.0, 2.55, 3.65]]}},
		"eu": [[0.0, "levanta"], [1.7, "aponta"], [2.3, "manda"], [2.9, "mexe"], [3.7, "levanta"], [4.7, "manda"], [5.1, "ri"]], "preso": [[0.0, "medo"], [2.4, "voa"]],
		"ev": [[0.2, "som", "g4_uivo", 0.9, 1.1], [1.6, "pop", "ELE ACORDOU!", 2], [1.7, "som", "ml_grave", 0.7, 1.1], [2.4, "bate", "slash", 2, 2.3], [2.4, "som", "block", 0.8, 1.3], [2.42, "pop", "NHAC!", 0], [2.4, "treme", 0.4], [2.8, "bate", "slash", 0, 1.5], [3.15, "bate", "slash", 1, 1.5], [3.5, "bate", "slash", 2, 1.7], [3.72, "som", "whoosh", 0.8, 1.0], [3.8, "pop", "LÁ VAI!", 1], [4.7, "voz", "golpe"], [4.9, "bate", "slash", 2, 3.0], [4.9, "som", "gr_canhao", 1.0, 1.2], [4.9, "som", "gr_rasga", 0.8, 1.1], [4.9, "tela", 0.4], [4.9, "treme", 0.65]]},
	# LUA NO CHÃO: ele chama a lua, ela cai em cima, passa rolando e ele chuta para longe
	"lua_chao": {"dur": 5.9, "dist": 2.9, "txt": "CHAMA A LUA!", "grito": "GOL DE LUA!", "cor": [LUAR, OLHO, LOBO], "fx": "star", "som_fim": "g4_uivo", "noite": Color(0.03, 0.04, 0.16), "escuro": 0.7,
		"cam": [[0.0, 0.5, 1.75, 5.6], [1.2, 0.6, 1.9, 6.0]], "auxiliar": [0.6, 5.0],
		"objs": {
			"lua": {"img": "le_luacheia", "h": 2.7, "camada": 43, "z": 0.45, "de": 0.3, "x": [[0.3, 1.6], [1.6, 0.6], [2.2, 0.0, "cai"], [2.6, 0.0], [3.1, 1.3], [3.6, -1.2], [4.0, -1.45], [4.65, -1.45], [4.95, 0.2, "cai"], [5.8, 6.0, "reto"]], "y": [[0.3, 6.0], [1.6, 4.2], [2.2, 1.2, "cai"], [2.3, 1.5], [2.45, 1.2], [4.95, 1.2], [5.8, 3.4]], "r": [[2.6, 0.0], [3.1, 1.2], [3.6, -0.7], [4.65, -0.9], [5.8, 10.0]], "s": [[0.3, 0.45], [1.6, 0.7], [2.2, 1.0]], "sy": [[2.15, 1.0], [2.24, 0.82], [2.4, 1.0], [4.6, 1.0], [4.68, 1.05]], "treme": {"y": [[0.03, 30.0, 4.0, 4.6]]}}},
		"opp": {"sy": [[2.15, 1.0], [2.24, 0.35], [3.9, 0.35], [4.15, 1.0]], "sx": [[2.15, 1.0], [2.24, 1.35], [3.9, 1.35], [4.15, 1.0]], "x": [[4.93, 0.0], [5.8, 3.4, "reto"]], "y": [[4.93, 0.0], [5.8, 1.9]], "r": [[4.93, 0.0], [5.8, 6.5]]},
		"eu": [[0.0, "levanta"], [1.8, "manda"], [2.5, "ri"], [3.0, "mexe"], [3.9, "aponta"], [4.6, "empurra"]], "preso": [[0.0, "medo"], [2.24, "tonto"], [4.9, "voa"]],
		"ev": [[0.15, "som", "g4_uivo", 1.0, 1.1], [1.2, "pop", "OLHA PRA CIMA!", 1], [1.7, "som", "whoosh", 0.4, 1.2], [2.2, "bate", "rock", 0, 3.0], [2.2, "som", "gr_canhao", 0.7, 1.3], [2.2, "tela", 0.35], [2.2, "treme", 0.7], [2.9, "bate", "rock", 2, 1.7], [2.9, "som", "ml_grave", 1.0, 1.0], [3.0, "pop", "PASSOU POR CIMA!", 2], [3.4, "bate", "rock", 0, 1.8], [3.4, "som", "ml_grave", 1.1, 1.0], [4.1, "som", "cm_boing", 1.0, 0.8], [4.5, "voz", "golpe"], [4.7, "fx", -2.4, 1.0, "slash", 1, 2.4], [4.7, "som", "kick", 0.6, 1.4], [4.95, "bate", "star", 1, 3.0], [4.95, "som", "gr_canhao", 1.0, 1.3], [4.95, "tela", 0.4], [4.95, "treme", 0.65]]},
}
