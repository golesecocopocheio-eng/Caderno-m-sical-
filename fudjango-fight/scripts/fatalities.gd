class_name Fatalities
## Fatality de cada lutador: o golpe final depois da última vitória ("TERMINE!").
## kind: explode (vira poeira de efeito), launch (voa para fora da tela), crush (achatado
## no chão), burn (escurece e se desfaz), vanish (some num redemoinho), baile (o vencedor canta e
## todo mundo dança antes do golpe). fx = efeito visual.
## Nada de sangue: é tudo no estilo desenho animado.
## Cena do golpe final (FatalityFX, 5.10.54): faixas de cinema, câmera própria, carga de energia, câmera lenta
## na pancada e o objeto do lutador (prop = assets/img/fx/<prop>.png). uso: fundo (aparece grande atrás),
## dentro (o adversário é puxado para dentro dele), cai (cai do céu na pancada), pancada (entra voando de lado).
## som = som próprio na pancada; fx2 = efeito extra; garras = quantos riscos de garra; portal = redemoinho de tinta.

const LISTA := {
	# o Sanka senta com o violão e canta (gravação dele): todo mundo dança, e no fim da frase o adversário voa.
	# img = desenho dele (fx/), fala = o que ele diz antes de cantar e intro = quanto ela dura (s), canto = fala cantada, dur = fim da primeira frase da gravação (s), bpm = compasso da dança
	"sanka": {"name": "Boas Vibrações", "kind": "baile", "fx": "note", "img": "sanka_canta", "canto": "vitoria_5", "fala": "boas", "intro": 2.6, "dur": 6.6, "bpm": 95.0},
	"lucas": {"name": "O Farol", "kind": "launch", "fx": "note", "prop": "farol", "uso": "fundo", "som": "violao"},
	"alexandre": {"name": "Saideira Final", "kind": "explode", "fx": "glass", "prop": "al_cerveja", "uso": "fundo", "som": "bottle"},
	"barolo": {"name": "Macarrão Estrangulador", "kind": "vanish", "fx": "pasta", "prop": "ba_panela", "uso": "dentro", "som": "cm_splash", "fx2": "nhoque"},
	"carneiro": {"name": "Chifrada Cósmica", "kind": "launch", "fx": "peace", "prop": "cr_paz", "uso": "fundo", "som": "g7_ovelha"},
	"curumim": {"name": "Grito da Floresta", "kind": "explode", "fx": "leaf"},
	"fujango": {"name": "Sete Vidas, Zero Chance", "kind": "explode", "fx": "slash", "garras": 7, "som": "screech"},
	"gaston": {"name": "Pizza Devoradora", "kind": "explode", "fx": "pasta", "prop": "pizza", "uso": "pancada", "som": "cm_splat", "fx2": "pizza"},
	"kelvin": {"name": "Servido na Taça", "kind": "vanish", "fx": "splash", "prop": "martini", "uso": "dentro", "som": "kv_shake"},
	"milly": {"name": "Último Disco da Noite", "kind": "vanish", "fx": "note", "prop": "vinil", "uso": "dentro", "som": "ml_scratch"},
	"nikoloco": {"name": "Garrafa ao Mar", "kind": "launch", "fx": "glass", "prop": "ni_tubarao", "uso": "fundo", "som": "bottle"},
	"fabio": {"name": "Tsunami Final", "kind": "launch", "fx": "splash", "prop": "onda", "uso": "fundo", "som": "onda"},
	"jacare": {"name": "Rolo da Morte", "kind": "crush", "fx": "splash", "prop": "jc_jacare", "uso": "cai", "som": "cm_splash"},
	"jaguar": {"name": "Coroa Dourada", "kind": "explode", "fx": "slash", "prop": "rugido", "uso": "fundo", "som": "g5_rugido"},
	"javali": {"name": "Estouro Final", "kind": "launch", "fx": "rock"},
	"jurema": {"name": "Dança da Despedida", "kind": "vanish", "fx": "heart", "prop": "ju_sanfona", "uso": "fundo", "som": "g4_sanfona"},
	"leo": {"name": "Uivo da Lua", "kind": "launch", "fx": "star", "prop": "le_luacheia", "uso": "fundo", "som": "g4_uivo"},
	"macaco": {"name": "Chuva de Banana", "kind": "crush", "fx": "star", "prop": "mm_cacho", "uso": "cai", "som": "g6_macaco"},
	"mamacadela": {"name": "Último Passo do Baile", "kind": "vanish", "fx": "note", "prop": "mc_luva", "uso": "pancada", "som": "punch"},
	"mathias": {"name": "Obra Final", "kind": "vanish", "fx": "paint", "prop": "ma_quadro", "uso": "dentro", "som": "cm_plim", "portal": true},
	"onca": {"name": "Garra da Rainha", "kind": "explode", "fx": "slash"},
	"pantera": {"name": "Último Passo", "kind": "vanish", "fx": "star", "prop": "pa_flash", "uso": "fundo", "som": "g5_flash"},
	"puma": {"name": "Fim da Caçada", "kind": "explode", "fx": "slash", "prop": "pu_montanha", "uso": "fundo", "som": "g5_avalanche"},
	"raposa": {"name": "Truque Final", "kind": "vanish", "fx": "fire", "prop": "ra_carta", "uso": "dentro", "som": "g6_carta"},
	"roqueiro": {"name": "Último Acorde", "kind": "explode", "fx": "note", "prop": "pq_guitarra", "uso": "fundo", "som": "g7_guitarra"},
	"tatubala": {"name": "Bala de Canhão", "kind": "launch", "fx": "rock"},
	"evilasio": {"name": "Paredão Final", "kind": "explode", "fx": "note", "prop": "ev_som", "uso": "fundo", "som": "ml_grave"},
	"touro": {"name": "Chifrada Final", "kind": "launch", "fx": "rock", "prop": "to_ferradura", "uso": "fundo", "som": "g7_mugido"},
	"ze": {"name": "Motosserra Final", "kind": "explode", "fx": "spark", "prop": "ze_marreta", "uso": "cai", "som": "g4_martelo"},
}


static func of(id: String) -> Dictionary:
	return LISTA.get(id, {"name": "Golpe Final", "kind": "explode", "fx": "star"})
