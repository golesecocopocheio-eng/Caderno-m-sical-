extends RefCounted
## ALEXANDRE: poderes e supremos de boteco e do grito "CHATGPT!" (lista aprovada pelo Sanka em 27/12/2026). Ver scripts/comando_fx.gd.
const OURO := Color(1.0, 0.8, 0.28)
const ESPUMA := Color(1.0, 0.97, 0.88)
const CHAT := Color(0.35, 0.9, 0.7)
const ROLHA := Color(0.95, 0.35, 0.25)

const CMDS := {
	"al_tampinha": {"tipo": "lanca", "cor": [OURO, ROLHA, ESPUMA], "fx": "coin", "pecas": [["al_tampinha", 0.26]], "gira_mao": 14.0,
		"golpe": {"startup": 0.28, "active": 0.28, "recovery": 0.24, "partes": 3.0, "push": 0.8, "hitstun": 0.42}, "sons": [[0.28, "cm_plim", 1.5, 0.7], [0.4, "cm_plim", 1.7, 0.7], [0.52, "cm_plim", 1.9, 0.8]],
		"tiros": [[0.0, {"pshape": "img:al_tampinha", "pmotion": "reto", "pspeed": 13.0, "py": 1.3, "gira": 22.0}], [0.12, {"pshape": "img:al_tampinha", "pmotion": "reto", "pspeed": 13.0, "py": 1.05, "gira": 22.0}], [0.24, {"pshape": "img:al_tampinha", "pmotion": "reto", "pspeed": 13.5, "py": 1.18, "psize": 1.3, "gira": 22.0}]]},
	"al_rodada": {"tipo": "arma", "cor": [OURO, ESPUMA, ROLHA], "fx": "glass", "pecas": [["al_cerveja", 0.72], ["garrafa_verde", 0.7]], "ponta": "cima", "balancos": [0.06, 0.38],
		"golpe": {"startup": 0.18, "active": 0.52, "partes": 2.0, "reach": 1.55, "push": 0.8, "speed": 1.9, "sound": "bottle"}, "sons": [[0.2, "whoosh", 1.2, 0.9], [0.26, "cm_vidro", 1.3, 0.8], [0.52, "whoosh", 1.4, 0.9], [0.58, "cm_vidro", 1.0, 1.0]]},
	"al_barrigada": {"tipo": "desliza", "corpo": "barriga", "cor": [OURO, ESPUMA, ROLHA], "fx": "star", "pecas": [], "custo": 20,
		"golpe": {"startup": 0.2, "active": 0.32, "reach": 1.05, "hy": 0.95, "push": 4.4, "kb": 1.6, "speed": 9.6, "sound": "kick"}, "sons": [[0.2, "whoosh", 0.6, 1.0], [0.24, "cm_boing", 1.0, 1.2]]},
	"al_brinde": {"tipo": "chao", "cor": [ESPUMA, OURO, ESPUMA], "fx": "splash", "pecas": [["al_caneca", 0.95]],
		"golpe": {"startup": 0.44, "active": 0.1, "recovery": 0.34, "reach": 3.2, "hy": 0.2, "low": true, "push": 2.0, "sound": "thunder"}, "sons": [[0.1, "bottle", 0.8, 0.7], [0.44, "ml_grave", 1.2, 1.1], [0.45, "cm_splash", 1.0, 1.2], [0.45, "cm_vidro", 0.8, 0.7]]},
	"al_resposta": {"tipo": "contra", "cor": [CHAT, OURO, ESPUMA], "fx": "star", "pecas": [["al_balao3", 0.42]], "grito": "RESPOSTA PRONTA!",
		"golpe": {"startup": 0.08, "active": 0.55, "recovery": 0.36, "reach": 1.5, "push": 3.0, "sound": "punch"}, "sons": [[0.05, "cm_plim", 1.0, 0.8]]},
}

const CENAS := {
	# CHATGPT RESPONDE: ele pergunta, a resposta chega antes do golpe, e o adversário erra tudo
	"chat_responde": {"dur": 6.0, "dist": 1.75, "txt": "CHAT! CHATGPT!", "grito": "RESPONDIDO!", "cor": [CHAT, OURO, Color(0.75, 0.9, 1.0)], "fx": "neon", "som_fim": "cm_plim", "noite": Color(0.01, 0.08, 0.09), "escuro": 0.66,
		"cam": [[0.0, 0.5, 1.85, 5.3]], "auxiliar": [2.6, 5.2],
		"objs": {
			"p1": {"img": "al_balao1", "h": 0.66, "ref": "eu", "de": 0.75, "ate": 2.35, "x": [[0, -0.75]], "y": [[0.75, 2.1], [0.95, 2.35]], "s": [[0.75, 0.1], [0.93, 1.12], [1.03, 1.0]]},
			"r1": {"img": "al_balao2", "h": 0.66, "ref": "eu", "de": 1.15, "ate": 1.7, "x": [[0, 0.95]], "y": [[1.15, 2.25], [1.33, 2.5]], "s": [[1.15, 0.1], [1.33, 1.12], [1.43, 1.0]]},
			"p2": {"img": "al_balao3", "h": 0.66, "ref": "eu", "de": 3.15, "ate": 5.3, "x": [[0, -0.75]], "y": [[3.15, 2.1], [3.35, 2.35]], "s": [[3.15, 0.1], [3.33, 1.12], [3.43, 1.0]]},
			"r2": {"img": "al_balao4", "h": 0.72, "ref": "eu", "de": 3.55, "ate": 5.8, "x": [[0, 0.95]], "y": [[3.55, 2.25], [3.75, 2.55]], "s": [[3.55, 0.1], [3.73, 1.12], [3.83, 1.0], [4.6, 1.0], [5.3, 1.15]]}},
		"opp": {"x": [[1.5, 0.0], [1.85, -0.35], [2.2, 0.0], [2.45, -0.3], [2.8, 0.0], [4.3, 0.0], [5.4, 0.5]], "y": [[5.2, 0.0], [5.9, 0.5]], "r": [[5.2, 0.0], [6.0, 0.7]]},
		"eu": [[0.0, "levanta"], [0.5, "ri"], [1.6, "abaixa"], [1.98, "manda"], [2.3, "abaixa"], [2.62, "manda"], [3.0, "ri"], [4.1, "bate"], [5.3, "empurra"]], "preso": [[0.0, "medo"], [1.5, "soca"], [2.9, "tonto"], [5.2, "voa"]],
		"ev": [[0.05, "som", "chatgpt", 1.0, 1.0], [0.75, "som", "cm_plim", 0.9, 0.8], [1.15, "som", "cm_plim", 1.3, 1.0], [1.7, "som", "whoosh", 1.2, 1.0], [1.72, "pop", "ERROU!", 2], [2.0, "bate", "neon", 0, 1.6], [2.4, "som", "whoosh", 1.3, 1.0], [2.42, "pop", "ERROU DE NOVO!", 2], [2.65, "bate", "neon", 0, 1.8],
			[3.15, "som", "cm_plim", 0.9, 0.8], [3.55, "som", "cm_plim", 1.4, 1.0], [4.15, "bate", "star", 1, 1.6], [4.49, "bate", "neon", 0, 1.7], [4.83, "bate", "star", 1, 1.8], [5.17, "bate", "neon", 0, 2.0], [5.4, "bate", "star", 1, 2.4], [5.4, "som", "chatgpt", 1.15, 0.9], [5.42, "tela", 0.35], [5.45, "treme", 0.5]]},
	# MESA DE BAR: senta, brinda, a conta chega voando e a mesa vira em cima dele
	"mesa_bar": {"dur": 6.0, "dist": 2.3, "txt": "SENTA AÍ, CAMPEÃO!", "grito": "PAGA A CONTA!", "cor": [OURO, ESPUMA, ROLHA], "fx": "glass", "som_fim": "cm_vidro", "noite": Color(0.1, 0.05, 0.02), "escuro": 0.58,
		"cam": [[0.0, 0.5, 1.45, 4.9], [4.4, 0.6, 1.5, 4.9]], "auxiliar": [0.8, 4.2],
		"objs": {
			"mesa": {"img": "al_mesa", "h": 0.95, "camada": 41, "z": 0.45, "x": [[0, -0.95], [4.55, -0.95], [4.95, -0.1, "cai"]], "y": [[0.2, 5.0], [0.55, 0.47, "cai"], [4.45, 0.47], [4.75, 1.7, "sobe"], [5.05, 0.75, "cai"]], "r": [[4.45, 0.0], [5.0, 2.6]], "treme": {"y": [[0.02, 40.0, 1.6, 1.9]]}},
			"g1": {"img": "al_cerveja", "h": 0.62, "camada": 42, "z": 0.5, "de": 0.9, "ate": 2.72, "x": [[0, -1.3], [2.4, -1.3], [2.7, 0.0]], "y": [[0.9, 4.0], [1.15, 1.22, "cai"], [2.4, 1.22], [2.55, 1.9], [2.7, 1.2]], "r": [[2.4, 0.0], [2.7, 7.0]]},
			"g2": {"img": "garrafa_verde", "h": 0.62, "camada": 42, "z": 0.5, "de": 1.05, "ate": 3.12, "x": [[0, -1.05], [2.8, -1.05], [3.1, 0.0]], "y": [[1.05, 4.0], [1.3, 1.22, "cai"], [2.8, 1.22], [2.95, 1.9], [3.1, 1.3]], "r": [[2.8, 0.0], [3.1, 7.0]]},
			"g3": {"img": "garrafa_fernet", "h": 0.62, "camada": 42, "z": 0.5, "de": 1.2, "ate": 3.52, "x": [[0, -0.8], [3.2, -0.8], [3.5, 0.0]], "y": [[1.2, 4.0], [1.45, 1.22, "cai"], [3.2, 1.22], [3.35, 1.9], [3.5, 1.1]], "r": [[3.2, 0.0], [3.5, 7.0]]},
			"g4": {"img": "al_cerveja", "h": 0.62, "camada": 42, "z": 0.5, "de": 1.35, "ate": 3.92, "x": [[0, -0.55], [3.6, -0.55], [3.9, 0.0]], "y": [[1.35, 4.0], [1.6, 1.22, "cai"], [3.6, 1.22], [3.75, 1.9], [3.9, 1.35]], "r": [[3.6, 0.0], [3.9, 7.0]]},
			"caneca": {"img": "al_caneca", "h": 0.8, "camada": 43, "z": 0.55, "de": 1.7, "ate": 4.32, "x": [[1.7, -1.7], [2.1, -0.95], [4.0, -0.95], [4.3, 0.0]], "y": [[1.7, 1.7], [2.1, 1.35], [4.0, 1.35], [4.15, 2.3], [4.3, 1.45]], "r": [[4.0, 0.0], [4.3, 5.0]]}},
		"opp": {"y": [[4.7, 0.0], [5.0, 0.0]], "sy": [[4.95, 1.0], [5.08, 0.6], [5.6, 0.75]], "sx": [[4.95, 1.0], [5.08, 1.25], [5.6, 1.1]]},
		"eu": [[0.0, "aponta"], [0.7, "ri"], [1.7, "bebe"], [2.3, "bate"], [4.3, "empurra"], [5.0, "levanta"]], "preso": [[0.0, "medo"], [0.6, "senta"], [2.7, "tonto"], [4.6, "medo"], [5.0, "abaixa"]],
		"ev": [[0.55, "som", "block", 0.6, 1.1], [0.55, "treme", 0.25], [1.15, "som", "bottle", 1.0, 0.7], [1.3, "som", "bottle", 1.15, 0.7], [1.45, "som", "bottle", 0.9, 0.7], [1.6, "som", "bottle", 1.25, 0.7], [1.75, "pop", "UM BRINDE!", 1], [1.8, "som", "cm_plim", 1.1, 0.9],
			[2.7, "bate", "glass", 0, 1.5], [2.7, "som", "cm_vidro", 1.2, 0.9], [3.1, "bate", "glass", 1, 1.6], [3.1, "som", "cm_vidro", 1.35, 0.9], [3.5, "bate", "glass", 2, 1.7], [3.5, "som", "cm_vidro", 1.1, 0.9], [3.9, "bate", "glass", 0, 1.8], [3.9, "som", "cm_vidro", 1.4, 0.9], [4.3, "bate", "splash", 1, 2.2], [4.3, "som", "cm_splash", 1.0, 1.1],
			[4.45, "voz", "golpe"], [4.5, "pop", "VIROU A MESA!", 2], [4.5, "som", "whoosh", 0.6, 1.1], [5.05, "bate", "rock", 0, 2.6], [5.05, "som", "block", 0.5, 1.4], [5.06, "treme", 0.6], [5.08, "tela", 0.35]]},
}
