class_name FinalBonus
extends RefCounted
## FINAL DE BÔNUS DE CADA LUTADOR (pedido do Sanka, 26/12/2026; plano aprovado em 28/12/2026 com "Pode fazer").
## Quando o jogador vence a fase bônus, entra uma cena curta só do lutador escolhido, com plateia, antes do resultado.
## Vale na história e no arcade (onde houver fase bônus). Um toque depois de 1,5 s pula a cena.
## Ninguém novo é criado: a plateia são os figurantes dos cenários (assets/img/figurantes) e os lutadores usam a
## própria arte, voz e música já aprovadas.
##   sanka   (roda):   a plateia chega e senta em volta; ele senta com o violão (arte sanka_canta, a mesma do fatality
##                     Boas Vibrações) e toca a música dele (gravação dele, vitoria_5: "Menina mulher... acarajé!").
##   lucas   (show):   monta o palco (as luzes acendem uma a uma) e faz o show com o Sanka (violão) e o Porco Aranha,
##                     cantando as gravações dele já aprovadas (A Maré Tá Cheia e Vaca Preta); a plateia pula na frente.
##   mathias (quadro): pinta no cavalete um quadro perfeito da festa, abre um portal e manda o quadro para lá; o lugar
##                     vira um submundo onde tudo fica colorido e ganha vida, na frente de todos.
##   os outros 21 (cena): cena montada por dados em CENAS (o lutador no meio, a plateia em volta, as artes dele já
##                     aprovadas em assets/img/fx e as vozes dele), como na proposta aprovada em 28/12 e pedida em 01/01/2027.

const LISTA := {
	"sanka": {"tipo": "roda", "titulo": "SANKA BRUNELLI", "sub": "A plateia senta para ouvir", "fim": "BOAS VIBRAÇÕES!",
		"arte": "sanka_canta", "altura": 1.5, "canto": "vitoria_5", "bpm": 95.0},
	"lucas": {"tipo": "show", "titulo": "LUCAS CURUMIM", "sub": "Show no palco com o Sanka e o Porco Aranha", "fim": "QUE SHOW!",
		"vozes": [[1.8, "especial"], [6.4, "vaca"]], "dur": 11.5, "bpm": 136.0},
	"mathias": {"tipo": "quadro", "titulo": "MATHIAS ARTE VIDA", "sub": "Um quadro perfeito do que ficou para trás", "fim": "A ARTE GANHOU VIDA!",
		"vozes": [[0.9, "especial"], [7.6, "fatal"]], "dur": 13.0, "bpm": 136.0},
}

## os outros 21 (pedido do Sanka em 01/01/2027: "Fazer os outros 21"). Cada um usa só as artes e vozes dele.
## heroi: centro | sobe | voa | corre | desfila | nada      palco: tablado | mesa | balcao | lago | barco
## plateia: roda | frente | sentada | mesa | pares          props: {img, modo, n, tam, t0}
##   modos: chao (em volta, no chão), frente (na frente dele), atras (grande atrás), ceu (sobe no céu), chuva (cai do céu),
##          joga (ele joga para a plateia), roda (gira em volta), sob (ele sobe em cima), cabeca (carrega na cabeça),
##          kite (no alto, preso nele), mesa (em cima da mesa), onda (passa varrendo), flash (flashes de foto, sem arte)
const CENAS := {
	"ze": {"titulo": "ZÉ CARPINTEIRO", "sub": "Constrói um palco com o que sobrou", "fim": "OBRA PRONTA!",
		"heroi": "sobe", "palco": "tablado", "plateia": "roda", "cor": Color(0.85, 0.6, 0.3), "fx": "star",
		"props": [{"img": "ze_tabua", "modo": "chao", "n": 4, "tam": 0.9}, {"img": "ze_marreta", "modo": "frente", "tam": 0.7, "t0": 0.4}],
		"sfx": [[0.6, "g4_martelo"], [0.95, "g4_martelo"], [1.3, "g4_martelo"], [1.65, "g4_martelo"]]},
	"gaston": {"titulo": "GASTON CARA DE RATO", "sub": "Pizza gigante para todo mundo", "fim": "DALE, DALE!",
		"heroi": "centro", "plateia": "roda", "cor": Color(1.0, 0.7, 0.2), "fx": "pasta",
		"props": [{"img": "pizza", "modo": "frente", "tam": 0.95, "t0": 0.8}, {"img": "ga_queijo", "modo": "chuva", "n": 8, "tam": 0.5, "t0": 2.5}]},
	"leo": {"titulo": "LÉO LOBO", "sub": "Uiva para a lua, e a plateia uiva junto", "fim": "AUUUUU!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.7, 0.8, 1.0), "fx": "star", "noite": true,
		"props": [{"img": "le_luacheia", "modo": "ceu", "tam": 2.6, "t0": 0.5}],
		"sfx": [[3.0, "g4_uivo"], [6.2, "g4_uivo"]]},
	"barolo": {"titulo": "BAROLO PUNK", "sub": "Mesa comprida com macarronada para todos", "fim": "MAGARI!",
		"heroi": "centro", "palco": "mesa", "plateia": "mesa", "cor": Color(1.0, 0.55, 0.25), "fx": "pasta",
		"props": [{"img": "ba_panela", "modo": "frente", "tam": 0.6, "t0": 0.5}, {"img": "nhoque", "modo": "mesa", "n": 5, "tam": 0.32, "t0": 2.0},
			{"img": "ba_pizza", "modo": "mesa", "n": 3, "tam": 0.3, "t0": 2.6}]},
	"jaguar": {"titulo": "JAGUAR BRAVO", "sub": "A mata cresce e vira trono", "fim": "REI DA MATA!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.3, 0.85, 0.35), "fx": "leaf",
		"props": [{"img": "ja_tronco", "modo": "atras", "tam": 2.2, "t0": 1.5}, {"img": "ja_planta", "modo": "chao", "n": 6, "tam": 1.0, "t0": 0.6}]},
	"pantera": {"titulo": "LINDA PANTERA", "sub": "Desfile entre as luzes", "fim": "QUE DIVA!",
		"heroi": "desfila", "plateia": "frente", "cor": Color(0.95, 0.4, 0.8), "fx": "star",
		"props": [{"img": "", "modo": "flash", "t0": 1.0}, {"img": "pa_camera", "modo": "chao", "n": 2, "tam": 0.5, "t0": 0.5}]},
	"fabio": {"titulo": "FÁBIO MIRABELLI", "sub": "Uma onda leva tudo, e ele voa de kite", "fim": "O OCEANO OBEDECE!",
		"heroi": "voa", "plateia": "roda", "cor": Color(0.3, 0.75, 1.0), "fx": "splash",
		"props": [{"img": "onda", "modo": "onda", "tam": 2.6, "t0": 0.8}, {"img": "fa_kite", "modo": "kite", "tam": 1.4, "t0": 2.2}],
		"sfx": [[0.8, "onda"], [2.4, "whoosh"]]},
	"kelvin": {"titulo": "KELVIN SANTANA", "sub": "Drinques no balcão para a plateia", "fim": "SAÚDE!",
		"heroi": "centro", "palco": "balcao", "plateia": "frente", "cor": Color(1.0, 0.8, 0.3), "fx": "splash",
		"props": [{"img": "kv_coqueteleira", "modo": "frente", "tam": 0.6, "t0": 0.6}, {"img": "martini", "modo": "joga", "n": 6, "tam": 0.4, "t0": 2.4}],
		"sfx": [[1.2, "bottle"], [2.4, "cm_vidro"]]},
	"nikoloco": {"titulo": "NIKOLOCO", "sub": "Barco pirata com as peças, e a turma a bordo", "fim": "TODOS A BORDO!",
		"heroi": "sobe", "palco": "barco", "plateia": "roda", "cor": Color(0.9, 0.75, 0.4), "fx": "splash",
		"props": [{"img": "ni_barril", "modo": "chao", "n": 3, "tam": 0.6, "t0": 0.5}]},
	"milly": {"titulo": "MILLY DJ MILAGROS", "sub": "A mesa de DJ vira baile", "fim": "QUE BAILE!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.9, 0.3, 1.0), "fx": "note",
		"props": [{"img": "ml_mesa", "modo": "frente", "tam": 0.9, "t0": 0.6}, {"img": "vinil", "modo": "roda", "n": 4, "tam": 0.45, "t0": 1.6},
			{"img": "ml_globo", "modo": "ceu", "tam": 1.0, "t0": 1.0}],
		"sfx": [[1.4, "scratch"]]},
	"mamacadela": {"titulo": "MAMA CONDESSA", "sub": "Brazilian boxe com a plateia", "fim": "SOU UMA DAMA!",
		"heroi": "centro", "plateia": "roda", "cor": Color(1.0, 0.35, 0.35), "fx": "star",
		"props": [{"img": "mc_ringue", "modo": "atras", "tam": 1.8, "t0": 0.5}, {"img": "mc_luva", "modo": "joga", "n": 5, "tam": 0.4, "t0": 2.4}],
		"vozes": [[0.8, "resposta"], [6.0, "vitoria"]], "sfx": [[2.6, "punch"], [3.2, "punch"]]},
	"evilasio": {"titulo": "EVILÁSIO PAKADELAO", "sub": "Caixa de som ligada e roda de capoeira", "fim": "EVILAZINHO!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.95, 0.8, 0.2), "fx": "note", "musica": "music_capoeira",
		"props": [{"img": "evilasio_caixa", "modo": "frente", "tam": 0.6, "t0": 0.5}, {"img": "ev_berimbau", "modo": "chao", "n": 2, "tam": 1.0, "t0": 1.0}]},
	"jacare": {"titulo": "JACARÉ ZÉ", "sub": "Um lago se abre e ele nada", "fim": "QUE MERGULHO!",
		"heroi": "nada", "palco": "lago", "plateia": "roda", "cor": Color(0.3, 0.8, 0.6), "fx": "splash",
		"props": [{"img": "jc_jacare", "modo": "chao", "n": 1, "tam": 0.7, "t0": 2.0}], "sfx": [[1.2, "cm_splash"], [4.0, "cm_splash"]]},
	"macaco": {"titulo": "MACACO MANÉ", "sub": "Banana para a plateia, e todo mundo ri", "fim": "KKKKKK!",
		"heroi": "centro", "plateia": "roda", "cor": Color(1.0, 0.85, 0.2), "fx": "star",
		"props": [{"img": "mm_cacho", "modo": "frente", "tam": 0.8, "t0": 0.5}, {"img": "mm_banana", "modo": "joga", "n": 7, "tam": 0.35, "t0": 1.8}],
		"sfx": [[1.8, "g6_macaco"], [5.0, "g6_macaco"]]},
	"puma": {"titulo": "PUMA FURIOSA", "sub": "Um raio de luz em volta da arena", "fim": "RÁPIDA DEMAIS!",
		"heroi": "corre", "plateia": "frente", "cor": Color(0.5, 0.85, 1.0), "fx": "wind", "props": [], "sfx": [[1.0, "whoosh"], [3.0, "whoosh"], [5.0, "whoosh"]]},
	"raposa": {"titulo": "RAPOSA ASTUTA", "sub": "Faz tudo sumir num truque", "fim": "TA-DÁ!",
		"heroi": "centro", "plateia": "roda", "cor": Color(1.0, 0.55, 0.2), "fx": "star", "some": 5.2,
		"props": [{"img": "ra_carta", "modo": "roda", "n": 6, "tam": 0.4, "t0": 1.0}, {"img": "ra_surpresa", "modo": "chao", "n": 2, "tam": 1.0, "t0": 0.5}],
		"sfx": [[1.0, "g6_carta"], [5.2, "cm_plim"]]},
	"carneiro": {"titulo": "CARNEIRO ROOTS", "sub": "Uma onda de paz e a plateia medita", "fim": "PAZ!",
		"heroi": "centro", "plateia": "sentada", "cor": Color(0.6, 1.0, 0.6), "fx": "peace",
		"props": [{"img": "cr_paz", "modo": "ceu", "tam": 1.6, "t0": 1.0}, {"img": "cr_cogumelo", "modo": "chao", "n": 4, "tam": 0.6, "t0": 0.6}]},
	"touro": {"titulo": "TOURO BRAVO", "sub": "Carrega tudo nas costas, como no rodeio", "fim": "ARRETADO!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.9, 0.5, 0.2), "fx": "rock",
		"props": [{"img": "to_feno", "modo": "cabeca", "tam": 0.9, "t0": 1.0}, {"img": "to_porteira", "modo": "chao", "n": 2, "tam": 1.3, "t0": 0.5},
			{"img": "to_ferradura", "modo": "chuva", "n": 6, "tam": 0.3, "t0": 3.0}], "sfx": [[1.0, "g7_mugido"]]},
	"jurema": {"titulo": "JUREMA", "sub": "Forró, e a plateia dança em pares", "fim": "ARRASTA-PÉ!",
		"heroi": "centro", "plateia": "pares", "cor": Color(1.0, 0.6, 0.2), "fx": "heart",
		"props": [{"img": "ju_bandeiras", "modo": "ceu", "tam": 0.9, "t0": 0.5}, {"img": "ju_sanfona", "modo": "frente", "tam": 0.7, "t0": 0.8}],
		"sfx": [[1.0, "g4_sanfona"], [4.5, "g4_sanfona"]]},
	"roqueiro": {"titulo": "PORCO ARANHA", "sub": "Show de rock em cima da caixa de som", "fim": "ROCK!",
		"heroi": "sobe", "plateia": "frente", "cor": Color(0.85, 0.25, 0.3), "fx": "note",
		"props": [{"img": "pq_amp", "modo": "sob", "tam": 0.75, "t0": 0.3}, {"img": "pq_teia", "modo": "ceu", "tam": 1.6, "t0": 1.5}],
		"sfx": [[1.2, "g7_guitarra"], [4.0, "g7_guitarra"]]},
	"alexandre": {"titulo": "ALEXANDRE", "sub": "Brinde com todo mundo", "fim": "CHAAAAT!",
		"heroi": "centro", "plateia": "roda", "cor": Color(1.0, 0.85, 0.3), "fx": "glass",
		"props": [{"img": "al_mesa", "modo": "frente", "tam": 0.75, "t0": 0.5}, {"img": "al_caneca", "modo": "joga", "n": 6, "tam": 0.35, "t0": 2.0}],
		"sfx": [[5.0, "chatgpt"]]},
}
## na praia dos cocos não tem o palco nem o cavalete da festa: o Lucas e o Mathias usam uma cena com as artes deles
const CENAS_PRAIA := {
	"lucas": {"titulo": "LUCAS CURUMIM", "sub": "Roda de música na praia", "fim": "QUE SHOW!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.3, 0.75, 1.0), "fx": "note",
		"props": [{"img": "lu_fogueira", "modo": "frente", "tam": 0.7, "t0": 0.5}, {"img": "peixe_1", "modo": "roda", "n": 3, "tam": 0.35, "t0": 1.6}],
		"vozes": [[1.8, "especial"], [6.4, "vaca"]], "dur": 11.5},
	"mathias": {"titulo": "MATHIAS ARTE VIDA", "sub": "Um quadro perfeito da praia", "fim": "A ARTE GANHOU VIDA!",
		"heroi": "centro", "plateia": "roda", "cor": Color(0.9, 0.4, 1.0), "fx": "paint",
		"props": [{"img": "ma_quadrinho", "modo": "atras", "tam": 1.9, "t0": 0.8}, {"img": "ma_mancha", "modo": "chuva", "n": 8, "tam": 0.4, "t0": 3.0}],
		"vozes": [[0.9, "especial"], [7.6, "fatal"]], "dur": 11.5},
}
const HEROI := Vector3(0.0, 0.0, 0.6)
const LUGARES_FRENTE := [[-2.6, 1.6], [-3.4, 0.8], [-4.2, 1.8], [2.6, 1.6], [3.4, 0.8], [4.2, 1.8], [-3.0, -0.4], [3.0, -0.4], [-3.9, -1.2], [3.9, -1.2]]
const LUGARES_MESA := [[-1.8, -1.5], [-0.9, -1.5], [0.0, -1.5], [0.9, -1.5], [1.8, -1.5]]
const PARES := [[-3.0, 0.6], [3.0, 0.6], [-2.2, -1.4], [2.2, -1.4], [0.0, -2.1]]

const FIG_TEMA := "brasil"     # folha de figurantes usada na plateia
const CHEGA := 2.2             # a plateia chega andando e senta (s)
const CANTO_EM := 2.4          # o canto começa (s)
const APLAUSO := 2.6           # aplausos no fim (s)
const ASSENTO := 0.42          # altura do banquinho
const CORTE := 0.56            # sentado: só a parte de cima do desenho (cabeça até o quadril)
## roda do Sanka: lugares da plateia em volta do cantor: [x, z]; o cantor fica no meio, na frente
const LUGARES := [[-3.3, 0.7], [3.3, 0.7], [-3.0, -0.5], [3.0, -0.5], [-2.3, -1.5], [2.3, -1.5],
	[-1.2, -2.1], [1.2, -2.1], [0.0, -2.3], [-3.9, -1.3], [3.9, -1.3]]
const CANTOR := Vector3(0.0, 0.0, 0.7)
## show do Lucas: plateia em pé dos dois lados, na frente do palco (sem tapar o meio)
const LUGARES_SHOW := [[-2.6, -1.2], [-3.5, -1.9], [-4.3, -1.1], [-3.0, -2.7], [-1.9, -2.2],
	[2.6, -1.2], [3.5, -1.9], [4.3, -1.1], [3.0, -2.7], [2.5, -2.2]]
const PALCO_SHOW := {"sanka": -1.7, "lucas": 0.3, "roqueiro": 2.3}   # x no palco; os outros da banda descem
## quadro do Mathias: onde o portal abre e quem assiste quando tudo ganha vida
const PORTAL := Vector3(-1.9, 2.0, -2.6)
const LUGARES_VIDA := [[-3.4, -0.6], [-1.9, -1.4], [1.9, -1.4], [3.4, -0.6], [-4.4, -1.8], [4.4, -1.8], [-0.9, -2.4], [0.9, -2.4]]
const PINTOR_VIDA := Vector2(0.0, 0.9)   # no submundo o Mathias fica no meio, na frente de todos
const CORES := [Color(1.0, 0.3, 0.4), Color(1.0, 0.75, 0.15), Color(0.3, 0.9, 0.45), Color(0.25, 0.6, 1.0), Color(0.75, 0.35, 1.0)]

var f                      # a luta (fight.gd)
var festa                  # a festa (festa.gd): palco, banda, cavalete e luzes
var id := ""
var tipo := ""
var d: Dictionary = {}
var raiz: Node3D
var t := 0.0
var dur := 14.0
var arte: Sprite3D
var luz: SpotLight3D
var plateia: Array = []    # {"sp", "x", "z", "x0", "pessoa", "sentou", "fase", "alt", "atraso"}
var atlas := {}            # [pessoa, pose, sentado] -> AtlasTexture
var tex_fig: Texture2D
var dica: Label
var cantou := false
var aplaudiu := false
var solto := false         # o dedo que venceu a luta já saiu da tela (para o toque de pular ser novo)
var pulou := false
var nota := 0.0
var acabou := false
var falou: Array = []      # vozes que já tocaram
var soou: Array = []       # efeitos de som que já tocaram
# show
var astro: Fighter         # o Lucas no palco
var palco_aceso := 0
# quadro
var pintor: Fighter        # o Mathias no cavalete
var quadro_mat: StandardMaterial3D
var quadro_no: Node3D      # tela + moldura (voa para o portal)
var vp: SubViewport        # a tela mostra a festa pintada (câmera olhando o palco)
var portal: MeshInstance3D
var portal_mat: StandardMaterial3D
var pingos := 0.0
var vida := false          # o submundo colorido já começou
var petalas: Array = []    # {"sp", "v", "gira"}
var env_antes := {}
# cena (os outros 21)
var heroi: Fighter
var heroi_y := 0.0
var objs: Array = []       # {"sp", "modo", "t0", "x", "y", "z", "tam", "fase", "k"}
var palco_no: Node3D
var flash_t := 0.0
var sumiu := false


static func tem(quem: String) -> bool:
	return LISTA.has(quem) or CENAS.has(quem)


func _init(luta, quem: String, lugar := "festa") -> void:
	f = luta
	id = quem
	d = LISTA.get(quem, {})
	if lugar == "praia" and CENAS_PRAIA.has(quem):
		d = {}
	if d.is_empty() and (CENAS.has(quem) or CENAS_PRAIA.has(quem)):
		d = (CENAS_PRAIA[quem] if CENAS_PRAIA.has(quem) and lugar == "praia" else CENAS[quem]).duplicate(true); d["tipo"] = "cena"
		if not d.has("vozes"): d["vozes"] = [[0.8, "especial"], [5.6, "vitoria"]]
		if not d.has("dur"): d["dur"] = 10.5
		if not d.has("bpm"): d["bpm"] = 136.0
	tipo = String(d.get("tipo", "roda"))


## monta a cena: esconde os lutadores e monta o final do lutador
func comeca(pai: Node3D, fe = null) -> void:
	festa = fe
	raiz = Node3D.new(); raiz.name = "final_" + id; pai.add_child(raiz)
	f.p1.visible = false
	f.p2.visible = false
	f.hud.visible = false
	f.touch.visible = false
	Sfx.music("")
	Sfx.play("whoosh", 0.9, 0.6)
	f._screen_flash(0.3)
	f._announce(String(d.titulo), String(d.sub), UI.ORANGE)
	tex_fig = load("res://assets/img/figurantes/%s.png" % FIG_TEMA)
	match tipo:
		"show": _monta_show()
		"quadro": _monta_quadro()
		"cena": _monta_cena()
		_: _monta_roda()
	# dica de pular
	dica = UI.label("Toque para pular", 22, Color(1, 1, 1, 0.75))
	dica.anchor_left = 0.5; dica.anchor_right = 0.5; dica.anchor_top = 1.0; dica.anchor_bottom = 1.0
	dica.offset_left = -140; dica.offset_right = 140; dica.offset_top = -56; dica.offset_bottom = -20
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica.visible = false
	f.layer.add_child(dica)


func _leve() -> bool:
	return Game.settings.get("graphics", "normal") == "leve"


func _duracao_canto() -> float:
	var p := "res://assets/audio/voz/%s_%s.ogg" % [id, String(d.get("canto", ""))]
	if ResourceLoader.exists(p):
		var s: AudioStream = load(p)
		if s: return s.get_length()
	return 10.0


func _luz(pos: Vector3, rot: Vector3, cor: Color, ang := 34.0) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.position = pos; l.rotation_degrees = rot
	l.light_color = cor; l.light_energy = 0.0
	l.spot_range = 11.0; l.spot_angle = ang; l.shadow_enabled = false
	raiz.add_child(l)
	return l


# ================================================================ figurantes da plateia
func _pessoa(x: float, z: float, x0: float, k: int, rng: RandomNumberGenerator) -> Dictionary:
	var sp := Sprite3D.new()
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sp.centered = false
	raiz.add_child(sp)
	var p := {"sp": sp, "x": x, "z": z, "x0": x0, "pessoa": k % 6, "sentou": false,
		"fase": rng.randf() * TAU, "alt": rng.randf_range(1.62, 1.8), "atraso": rng.randf_range(0.0, 0.5)}
	plateia.append(p)
	_pose(p, 3, false)
	sp.position = Vector3(x0, 0.0, z)
	return p


func _atlas(pessoa: int, pose: int, sentado: bool) -> AtlasTexture:
	var k := [pessoa, pose, sentado]
	if atlas.has(k): return atlas[k]
	var cw := float(tex_fig.get_width()) / 5.0
	var ch := float(tex_fig.get_height()) / 6.0
	var at := AtlasTexture.new(); at.atlas = tex_fig
	at.region = Rect2(pose * cw, pessoa * ch, cw, ch * (CORTE if sentado else 1.0))
	atlas[k] = at
	return at


## troca a pose do figurante (0 parado, 1 acena, 2 vibra, 3 e 4 andando); sentado mostra só a parte de cima
func _pose(p: Dictionary, pose: int, sentado: bool) -> void:
	var sp: Sprite3D = p.sp
	sp.texture = _atlas(int(p.pessoa), pose, sentado)
	var ch := float(tex_fig.get_height()) / 6.0
	sp.pixel_size = float(p.alt) / ch
	sp.offset = Vector2(-float(tex_fig.get_width()) / 10.0, 0.0)


## a plateia chega andando até o lugar; devolve true quando a pessoa já chegou
func _chegando(p: Dictionary, desde: float) -> bool:
	var sp: Sprite3D = p.sp
	var ch := clampf((t - desde - float(p.atraso)) / CHEGA, 0.0, 1.0)
	if ch >= 1.0:
		return true
	var x := lerpf(float(p.x0), float(p.x), ch)
	var passo := fmod(t * 3.2 + float(p.fase), 1.0) < 0.5
	_pose(p, 3 if passo else 4, false)
	sp.flip_h = float(p.x) - float(p.x0) < 0.0
	sp.position = Vector3(x, absf(sin(t * 10.0 + float(p.fase))) * 0.04, float(p.z))
	return false


## em pé, vibrando no ritmo (show e submundo)
func _vibra(p: Dictionary, bt: float) -> void:
	var sp: Sprite3D = p.sp
	if not p.sentou:
		p.sentou = true
		sp.flip_h = float(p.x) > 0.0
	var pula := int(bt + float(p.fase)) % 2 == 0
	_pose(p, 2 if pula else 1, false)
	sp.rotation.z = sin(bt * PI + float(p.fase)) * 0.06
	sp.position = Vector3(float(p.x), absf(sin(bt * PI + float(p.fase))) * 0.16, float(p.z))


# ================================================================ SANKA: roda sentada
func _monta_roda() -> void:
	luz = _luz(CANTOR + Vector3(0, 5.0, 2.2), Vector3(-66, 0, 0), Color(1.0, 0.78, 0.45))
	# o cantor sentado (arte aprovada)
	arte = Powers.sprite(String(d.arte), float(d.altura))
	arte.position = CANTOR + Vector3(0, float(d.altura) * 0.5, 0)
	arte.modulate.a = 0.0
	raiz.add_child(arte)
	# tapete na frente dele
	var a: Arena = f.arena
	var tapete := CylinderMesh.new(); tapete.top_radius = 1.25; tapete.bottom_radius = 1.25; tapete.height = 0.02
	a.add(tapete, a.mat(Color(0.55, 0.12, 0.1), 0.9), CANTOR + Vector3(0, 0.01, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.7), raiz)
	var n: int = 7 if _leve() else LUGARES.size()
	var madeira := a.mat(Color(0.42, 0.26, 0.13), 0.8)
	var rng := RandomNumberGenerator.new(); rng.seed = 28
	for k in n:
		var x := float(LUGARES[k][0]); var z := float(LUGARES[k][1])
		# banquinho (fica na frente do corte do desenho: parece sentado)
		var bq := BoxMesh.new(); bq.size = Vector3(0.62, ASSENTO, 0.36)
		a.add(bq, madeira, Vector3(x, ASSENTO * 0.5, z + 0.12), Vector3.ZERO, Vector3.ONE, raiz)
		var lado := -1.0 if x < 0.0 else 1.0
		_pessoa(x, z, lado * rng.randf_range(7.5, 9.5), k, rng)
	dur = CANTO_EM + _duracao_canto() + APLAUSO


func _tick_roda(dt: float) -> void:
	var bpm := float(d.bpm)
	var bt := maxf(t - CANTO_EM, 0.0) * bpm / 60.0
	# o cantor aparece sentando
	var ap := clampf(t / 0.6, 0.0, 1.0)
	arte.modulate.a = ap
	var pulso := absf(sin(bt * PI)) if cantou else 0.0
	var h := float(d.altura)
	arte.position = CANTOR + Vector3(0, h * 0.5 + (1.0 - ap) * 0.25 - 0.015 * pulso, 0)
	arte.scale = Vector3(1.0 + 0.015 * pulso, 1.0 - 0.02 * pulso, 1.0)
	arte.rotation.z = sin(bt * PI * 0.5) * 0.03 if cantou else 0.0
	luz.light_energy = minf(t / 1.2, 1.0) * 4.0
	# a plateia chega andando e senta
	for p in plateia:
		var sp: Sprite3D = p.sp
		if not _chegando(p, 0.0):
			continue
		if not p.sentou:
			p.sentou = true
			sp.flip_h = float(p.x) > 0.0   # vira para o cantor
		var pose := 0
		if aplaudiu:
			pose = 2 if int(t * 4.0 + float(p.fase)) % 2 == 0 else 1
		elif cantou and fmod(bt * 0.25 + float(p.fase), 4.0) < 0.5:
			pose = 1   # de vez em quando alguém acena no ritmo
		_pose(p, pose, true)
		sp.rotation.z = sin(bt * PI * 0.5 + float(p.fase)) * 0.05 if cantou else 0.0
		var y := ASSENTO - 0.12 + (absf(sin(t * 8.0 + float(p.fase))) * 0.06 if aplaudiu else 0.0)
		sp.position = Vector3(float(p.x), y, float(p.z))
	# o canto (gravação dele, aprovada para a vitória)
	if not cantou and t >= CANTO_EM:
		cantou = true
		f.announcer.text = ""; f.sub_announcer.text = ""
		Sfx.voice(id, String(d.canto), 1.0, true)
	if cantou and not aplaudiu:
		nota -= dt
		if nota <= 0.0:
			nota = 60.0 / bpm
			var cores := [Color(0.95, 0.25, 0.2), Color(1.0, 0.85, 0.2), Color(0.3, 0.85, 0.35)]
			f._power_burst(CANTOR + Vector3(0.35, 1.05, 0.3), cores[int(bt) % 3], "note", 1.0, 1)


# ================================================================ LUCAS: show no palco
func _monta_show() -> void:
	dur = float(d.dur)
	if festa == null:
		return
	# a banda arruma o palco: Sanka e Porco Aranha ficam, os outros descem (escondidos)
	for b in festa.banda:
		var ap: Fighter = b.ap
		var q := String(ap.char_id)
		if PALCO_SHOW.has(q):
			b.x = float(PALCO_SHOW[q]); b.olha = 1
		else:
			ap.visible = false
	astro = Apoio.criar(id, 0.88, raiz)
	astro.name = "show_" + id
	astro.set_state("victory")
	festa.luz_baixa = 1.0       # palco apagado: as luzes acendem uma a uma
	luz = _luz(Vector3(float(PALCO_SHOW[id]), 5.6, Festa.PALCO_Z + 3.0), Vector3(-62, 0, 0), Color(1.0, 0.85, 0.6), 24.0)
	var n: int = 6 if _leve() else LUGARES_SHOW.size()
	var rng := RandomNumberGenerator.new(); rng.seed = 36
	for k in n:
		var x := float(LUGARES_SHOW[k][0])
		_pessoa(x, float(LUGARES_SHOW[k][1]), signf(x) * rng.randf_range(8.0, 10.0), k + 2, rng)


func _tick_show(dt: float) -> void:
	if festa == null:
		return
	var bt := maxf(t - 1.4, 0.0) * float(d.bpm) / 60.0
	# monta o palco: as luzes acendem uma a uma, com a batida de cada uma
	var acesas := clampi(int(t / 0.3), 0, festa.luzes.size())
	while palco_aceso < acesas:
		palco_aceso += 1
		Sfx.play("block", 0.9 + palco_aceso * 0.08, 0.7)
	festa.luz_baixa = 1.0 - float(palco_aceso) / float(maxi(festa.luzes.size(), 1))
	luz.light_energy = 0.0 if t < 1.3 else 5.0
	if t >= 1.3 and not cantou:
		cantou = true
		f.announcer.text = ""; f.sub_announcer.text = ""
		festa.tocando = true; festa.relogio = 0.0
		Sfx.music(Festa.MUSICA)
		Sfx.play("violao", 1.0, 0.8); Sfx.play("g7_guitarra", 1.0, 0.7)
		f._screen_flash(0.35)
		for k in 4:
			f._power_burst(Vector3(Festa.PALCO_X + randf_range(-4.0, 4.0), 2.2, Festa.PALCO_Z + 1.0), CORES[k % CORES.size()], "star", 1.4, 1)
	# o astro no meio do palco, pulando no ritmo
	var pulo := absf(sin(bt * PI)) * 0.05 if cantou else 0.0
	Apoio.animar(astro, float(PALCO_SHOW[id]), Festa.PALCO_Z + 0.35, 1, dt, Festa.PALCO_Y + pulo)
	for p in plateia:
		if _chegando(p, 0.2):
			_vibra(p, bt)
	if cantou and not aplaudiu:
		nota -= dt
		if nota <= 0.0:
			nota = 2.0 * 60.0 / float(d.bpm)
			f._power_burst(Vector3(float(PALCO_SHOW[id]) + 0.3, Festa.PALCO_Y + 1.5, Festa.PALCO_Z + 0.6), CORES[int(bt) % CORES.size()], "note", 1.0, 1)
			f.arena.excite(0.3)


# ================================================================ MATHIAS: quadro perfeito, portal e submundo colorido
func _monta_quadro() -> void:
	dur = float(d.dur)
	if festa == null:
		return
	var q: Vector3 = Festa.QUADRO
	pintor = Apoio.criar(id, 0.88, raiz)
	pintor.name = "pintor_" + id
	pintor.set_meta("v0", String(pintor.model.mset.get("v", "flex")))   # comemoração dele, volta no submundo
	pintor.model.mset["v"] = "point"   # braço com o pincel esticado na tela
	pintor.set_state("victory")
	luz = _luz(q + Vector3(0.6, 4.6, 2.4), Vector3(-62, 0, 0), Color(1.0, 0.9, 0.75), 28.0)
	# a tela nova: a festa pintada (uma câmera olha o palco e a tela mostra o que ela vê)
	vp = SubViewport.new()
	vp.size = Vector2i(320, 320)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.world_3d = f.get_viewport().find_world_3d()
	var cam := Camera3D.new(); cam.fov = 48
	vp.add_child(cam)
	raiz.add_child(vp)
	cam.look_at_from_position(Vector3(Festa.PALCO_X, 2.0, 3.2), Vector3(Festa.PALCO_X, 1.0, Festa.PALCO_Z))
	quadro_no = Node3D.new(); quadro_no.position = q + Vector3(0, 1.32, 0.14); raiz.add_child(quadro_no)
	quadro_mat = StandardMaterial3D.new()
	quadro_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quadro_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quadro_mat.albedo_texture = vp.get_texture()
	quadro_mat.albedo_color = Color(1, 1, 1, 0.0)
	var tela := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(0.84, 0.84)
	tela.mesh = qm; tela.material_override = quadro_mat
	quadro_no.add_child(tela)
	# moldura dourada (arte do Mathias, ma_quadro) em volta da tela
	var mold := Powers.sprite("ma_quadro", 1.12)
	mold.position = Vector3(0, 0, 0.01)
	mold.modulate.a = 0.0
	quadro_no.add_child(mold)
	quadro_no.set_meta("moldura", mold)
	# portal (fechado até a hora)
	portal_mat = StandardMaterial3D.new()
	portal_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	portal_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	portal_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.6, 0.85, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1.0, 0.4, 0.85, 1), Color(0.35, 0.3, 1.0, 0.95), Color(0.2, 0.9, 0.9, 0.6), Color(0.2, 0.9, 0.9, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256; gt.height = 256
	portal_mat.albedo_texture = gt
	portal = MeshInstance3D.new(); var pm := QuadMesh.new(); pm.size = Vector2(2.6, 2.6)
	portal.mesh = pm; portal.material_override = portal_mat
	portal.position = PORTAL; portal.scale = Vector3.ONE * 0.01
	raiz.add_child(portal)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var n: int = 5 if _leve() else LUGARES_VIDA.size()
	for k in n:
		var x := float(LUGARES_VIDA[k][0])
		var p := _pessoa(x, float(LUGARES_VIDA[k][1]), x, k + 1, rng)
		p.sp.visible = false   # só aparecem quando tudo ganha vida


func _tick_quadro(dt: float) -> void:
	if festa == null:
		return
	var q: Vector3 = Festa.QUADRO
	if vida:
		Apoio.animar(pintor, PINTOR_VIDA.x, PINTOR_VIDA.y, 1, dt, absf(sin((t - 7.4) * float(d.bpm) / 60.0 * PI)) * 0.05)
	else:
		Apoio.animar(pintor, Festa.MATHIAS_X, q.z - 0.15, 1, dt)
	luz.light_energy = minf(t / 1.0, 1.0) * 4.0
	var mold: Sprite3D = quadro_no.get_meta("moldura")
	# 1) pinta o quadro (0,8 a 4,6 s): a festa aparece na tela aos poucos, com respingos de tinta
	if t < 4.8:
		var k := clampf((t - 0.8) / 3.8, 0.0, 1.0)
		quadro_mat.albedo_color = Color(1, 1, 1, k)
		mold.modulate.a = clampf((t - 3.6) / 0.8, 0.0, 1.0)
		pingos -= dt
		if t > 0.8 and pingos <= 0.0 and k < 1.0:
			pingos = 0.32
			f._power_burst(quadro_no.position + Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3), 0.1), CORES[randi() % CORES.size()], "paint", 0.8, 1)
		if t > 4.5 and f.announcer.text == String(d.titulo):
			f._announce("QUADRO PERFEITO!", "", UI.ORANGE)
	# 2) o portal abre (4,8 a 6,0 s) e o quadro voa para dentro (6,0 a 7,2 s)
	elif t < 7.4:
		if vp and vp.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED   # o quadro fica pronto como está
			f.announcer.text = ""; f.sub_announcer.text = ""
			Sfx.play("special", 1.0, 0.9); Sfx.play("whoosh", 0.7, 0.8)
		var ab := clampf((t - 4.8) / 1.0, 0.0, 1.0)
		portal.scale = Vector3.ONE * maxf(ab, 0.01)
		portal.rotation.z += dt * 2.5
		pingos -= dt
		if pingos <= 0.0:
			pingos = 0.25
			f._power_burst(PORTAL, CORES[randi() % CORES.size()], "ring", 1.6, 1)
		var voa := clampf((t - 6.0) / 1.2, 0.0, 1.0)
		if voa > 0.0:
			var de := q + Vector3(0, 1.32, 0.14)
			var arco := Vector3(0, sin(voa * PI) * 0.6, 0)
			quadro_no.position = de.lerp(PORTAL, voa * voa) + arco
			quadro_no.rotation.z = -voa * TAU
			quadro_no.scale = Vector3.ONE * lerpf(1.0, 0.15, voa)
	# 3) o submundo: tudo fica colorido e ganha vida
	else:
		if not vida:
			_ganha_vida()
		quadro_no.visible = false
		portal.rotation.z += dt * 1.5
		portal.scale = Vector3.ONE * maxf(1.0 - (t - 7.4) / 1.2, 0.01)
		var bt := (t - 7.4) * float(d.bpm) / 60.0
		for p in plateia:
			_vibra(p, bt)
		for e in petalas:
			var sp: Sprite3D = e.sp
			sp.position += Vector3(sin(t * 1.5 + float(e.gira)) * 0.4, -float(e.v), 0) * dt
			sp.rotation.z += dt * float(e.gira)
			if sp.position.y < 0.0:
				sp.position.y = 5.5
		if int(t * 4.0) != int((t - dt) * 4.0):
			f._power_burst(Vector3(randf_range(-4.5, 4.5), randf_range(0.6, 2.6), randf_range(-2.5, 1.5)), CORES[randi() % CORES.size()], "star", 1.0, 1)
		var c := clampf((t - 7.4) / 0.8, 0.0, 1.0)
		var env: Environment = f.arena.env_ref
		if env:
			env.adjustment_saturation = lerpf(float(env_antes.get("sat", 1.0)), 2.1, c)
			env.adjustment_brightness = lerpf(float(env_antes.get("bri", 1.0)), 1.2, c)


func _ganha_vida() -> void:
	vida = true
	pintor.model.mset["v"] = String(pintor.get_meta("v0", "flex"))
	pintor.set_state("victory")
	Sfx.play("thunder", 1.4, 0.5); Sfx.play("special", 1.2, 0.9)
	f._screen_flash(0.9)
	f.shake = 0.3
	f._announce(String(d.fim), "", UI.ORANGE)
	festa.tocando = true; festa.relogio = 0.0
	Sfx.music(Festa.MUSICA)
	var env: Environment = f.arena.env_ref
	if env:
		env_antes = {"adj": env.adjustment_enabled, "sat": env.adjustment_saturation, "bri": env.adjustment_brightness}
		env.adjustment_enabled = true
	for k in 4:
		var l := _luz(Vector3(-4.5 + k * 3.0, 5.4, 2.0), Vector3(-60, 0, 0), CORES[k], 36.0)
		l.light_energy = 3.5
	for p in plateia:
		p.sp.visible = true
		f._power_burst(Vector3(float(p.x), 1.0, float(p.z)), CORES[int(p.pessoa) % CORES.size()], "paint", 1.0, 1)
	var flor: Texture2D = load("res://assets/img/figurantes/flor.png")
	var n := 10 if _leve() else 22
	for k in n:
		var sp := Sprite3D.new()
		sp.texture = flor
		sp.pixel_size = 0.35 / float(maxi(flor.get_height(), 1))
		sp.shaded = false; sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.modulate = CORES[k % CORES.size()].lightened(0.2)
		sp.position = Vector3(randf_range(-6.0, 6.0), randf_range(1.5, 5.5), randf_range(-3.0, 2.0))
		raiz.add_child(sp)
		petalas.append({"sp": sp, "v": randf_range(0.5, 1.1), "gira": randf_range(-2.0, 2.0)})
	for k in 3:
		f._power_burst(Vector3(randf_range(-3, 3), 1.6, 0.5), CORES[k], "ring", 2.4, 1)



# ================================================================ OS OUTROS 21: cena montada por dados (CENAS)
func _monta_cena() -> void:
	dur = float(d.dur)
	var a: Arena = f.arena
	var cor: Color = d.get("cor", Color(1, 0.8, 0.4))
	luz = _luz(HEROI + Vector3(0, 5.2, 2.4), Vector3(-64, 0, 0), cor.lerp(Color.WHITE, 0.5), 32.0)
	if festa:
		festa.luz_baixa = 0.5   # o palco da banda fica na penumbra: o destaque é o lutador
	heroi = Apoio.criar(id, 1.0, raiz)
	heroi.name = "final_" + id
	heroi.set_state("victory")
	# palco próprio (montado com peças simples)
	palco_no = Node3D.new(); palco_no.position = HEROI; raiz.add_child(palco_no)
	match String(d.get("palco", "")):
		"tablado":
			heroi_y = 0.35
			var bm := BoxMesh.new(); bm.size = Vector3(2.4, 0.35, 1.6)
			var mi := a.add(bm, a.mat(Color(0.55, 0.36, 0.18), 0.8), Vector3(0, 0.175, 0), Vector3.ZERO, Vector3.ONE, palco_no)
			mi.name = "tablado"; mi.scale = Vector3(1, 0.01, 1)
		"mesa":
			var madeira := a.mat(Color(0.5, 0.3, 0.15), 0.8)
			var tampo := BoxMesh.new(); tampo.size = Vector3(4.8, 0.08, 0.9)
			a.add(tampo, a.mat(Color(0.85, 0.2, 0.2), 0.9), Vector3(0, 0.78, -1.5 - HEROI.z + 0.4), Vector3.ZERO, Vector3.ONE, palco_no)
			for x in [-2.2, 2.2]:
				for z in [-0.3, 0.3]:
					var pe := BoxMesh.new(); pe.size = Vector3(0.08, 0.76, 0.08)
					a.add(pe, madeira, Vector3(x, 0.38, -1.5 - HEROI.z + 0.4 + z), Vector3.ZERO, Vector3.ONE, palco_no)
		"balcao":
			var bm := BoxMesh.new(); bm.size = Vector3(2.6, 0.85, 0.55)
			a.add(bm, a.mat(Color(0.35, 0.18, 0.1), 0.6), Vector3(0, 0.425, 0.75), Vector3.ZERO, Vector3.ONE, palco_no)
			var tp := BoxMesh.new(); tp.size = Vector3(2.7, 0.06, 0.62)
			a.add(tp, a.mat(Color(0.75, 0.6, 0.3), 0.3, 0.3), Vector3(0, 0.88, 0.75), Vector3.ZERO, Vector3.ONE, palco_no)
		"lago":
			var cm := CylinderMesh.new(); cm.top_radius = 1.9; cm.bottom_radius = 1.9; cm.height = 0.02
			var mi := a.add(cm, a.mat(Color(0.15, 0.55, 0.8), 0.1, 0.6), Vector3(0, 0.015, 0), Vector3.ZERO, Vector3.ONE, palco_no)
			mi.name = "lago"; mi.scale = Vector3(0.01, 1, 0.01)
		"barco":
			heroi_y = 0.6
			var casco := a.mat(Color(0.45, 0.26, 0.12), 0.8)
			var bm := BoxMesh.new(); bm.size = Vector3(3.4, 0.6, 1.3)
			a.add(bm, casco, Vector3(0, 0.3, 0), Vector3.ZERO, Vector3.ONE, palco_no)
			for sx in [-1.0, 1.0]:
				var pr := PrismMesh.new(); pr.size = Vector3(0.8, 0.6, 1.3)
				a.add(pr, casco, Vector3(sx * 2.1, 0.3, 0), Vector3(0, 0, -90 * sx), Vector3.ONE, palco_no)
			var mastro := CylinderMesh.new(); mastro.top_radius = 0.05; mastro.bottom_radius = 0.06; mastro.height = 3.0
			a.add(mastro, casco, Vector3(-0.9, 1.9, -0.3), Vector3.ZERO, Vector3.ONE, palco_no)
			var vela := QuadMesh.new(); vela.size = Vector2(1.4, 1.6)
			var vm := a.mat(Color(0.95, 0.93, 0.85), 0.9); vm.cull_mode = BaseMaterial3D.CULL_DISABLED
			a.add(vela, vm, Vector3(-0.2, 2.2, -0.32), Vector3.ZERO, Vector3.ONE, palco_no)
			var band := QuadMesh.new(); band.size = Vector2(0.5, 0.32)
			var bmat := a.mat(Color(0.08, 0.08, 0.08), 0.9); bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			a.add(band, bmat, Vector3(-0.62, 3.2, -0.3), Vector3.ZERO, Vector3.ONE, palco_no)
			palco_no.scale = Vector3(0.01, 0.01, 0.01)
	# artes do lutador (já aprovadas, assets/img/fx)
	var rng := RandomNumberGenerator.new(); rng.seed = hash(id)
	for pr in d.get("props", []):
		var modo := String(pr.modo)
		var n := int(pr.get("n", 1))
		var tam := float(pr.get("tam", 0.6))
		var t0 := float(pr.get("t0", 0.5))
		for k in n:
			var o := {"modo": modo, "t0": t0 + k * 0.12, "tam": tam, "fase": rng.randf() * TAU, "k": k, "n": n, "sp": null}
			if String(pr.img) != "" and ResourceLoader.exists("res://assets/img/fx/%s.png" % String(pr.img)):
				var sp := Powers.sprite(String(pr.img), tam)
				sp.visible = false
				raiz.add_child(sp)
				o.sp = sp
			match modo:
				"chao":
					var lado := -1.0 if k % 2 == 0 else 1.0
					o.x = HEROI.x + lado * rng.randf_range(1.2, 1.9); o.z = HEROI.z + rng.randf_range(-0.8, 0.3); o.y = tam * 0.5
				"frente":
					o.x = HEROI.x + 0.55; o.z = HEROI.z + 0.45; o.y = tam * 0.5
					if String(d.get("palco", "")) == "balcao": o.y = 0.91 + tam * 0.5; o.x = HEROI.x + 0.6; o.z = HEROI.z + 0.75
				"atras":
					o.x = HEROI.x; o.z = HEROI.z - 0.9; o.y = tam * 0.5
				"ceu":
					o.x = HEROI.x + (1.6 if tam < 1.2 else 0.0); o.z = -3.2; o.y = 4.0
				"mesa":
					o.x = -1.8 + 3.6 * (float(k) + 0.5) / float(n) + rng.randf_range(-0.15, 0.15); o.z = -1.5 + 0.4 + 0.15; o.y = 0.82 + tam * 0.5
				"sob":
					o.x = HEROI.x; o.z = HEROI.z + 0.05; o.y = tam * 0.5
					heroi_y = tam * 0.9
				"chuva":
					o.x = rng.randf_range(-4.5, 4.5); o.z = rng.randf_range(-2.0, 1.5); o.y = rng.randf_range(4.0, 8.0)
				_:
					o.x = HEROI.x; o.z = HEROI.z; o.y = 1.0
			objs.append(o)
	# plateia
	var pm := String(d.get("plateia", "roda"))
	var lugares: Array = LUGARES
	if pm == "frente": lugares = LUGARES_FRENTE
	elif pm == "mesa": lugares = LUGARES_MESA
	elif pm == "pares":
		lugares = []
		for pp in PARES:
			lugares.append([float(pp[0]) - 0.32, float(pp[1])]); lugares.append([float(pp[0]) + 0.32, float(pp[1])])
	var n: int = mini(lugares.size(), 7 if _leve() else lugares.size())
	var madeira2 := a.mat(Color(0.42, 0.26, 0.13), 0.8)
	for k in n:
		var x := float(lugares[k][0]); var z := float(lugares[k][1])
		if pm == "sentada":
			var bq := BoxMesh.new(); bq.size = Vector3(0.62, ASSENTO, 0.36)
			a.add(bq, madeira2, Vector3(x, ASSENTO * 0.5, z + 0.12), Vector3.ZERO, Vector3.ONE, raiz)
		var p := _pessoa(x, z, (-1.0 if x < 0.0 else 1.0) * rng.randf_range(7.5, 9.5), k, rng)
		p["par"] = k % 2
	if d.has("musica"):
		Sfx.music(String(d.musica))
	else:
		if festa:
			festa.tocando = true; festa.relogio = 0.0
		Sfx.music(Festa.MUSICA)


func _tick_cena(dt: float) -> void:
	var bpm := float(d.bpm)
	var bt := t * bpm / 60.0
	var cor: Color = d.get("cor", Color(1, 0.8, 0.4))
	var fx := String(d.get("fx", "star"))
	luz.light_energy = minf(t / 0.8, 1.0) * 4.5
	if t > 2.6 and f.announcer.text == String(d.titulo):
		f.announcer.text = ""; f.sub_announcer.text = ""   # o nome sai da frente para a cena aparecer
	var modo := String(d.get("heroi", "centro"))
	# o palco aparece
	match String(d.get("palco", "")):
		"tablado":
			var mi: MeshInstance3D = palco_no.get_node_or_null("tablado")
			if mi: mi.scale.y = clampf(floor((t - 0.5) / 0.35 + 1.0) * 0.25, 0.01, 1.0)
		"lago":
			var mi: MeshInstance3D = palco_no.get_node_or_null("lago")
			if mi:
				var k := clampf((t - 0.6) / 0.8, 0.01, 1.0)
				mi.scale = Vector3(k, 1, k)
		"barco":
			palco_no.scale = Vector3.ONE * clampf((t - 0.3) / 0.7, 0.01, 1.0)
	# o lutador
	var hx := HEROI.x; var hz := HEROI.z; var hy := heroi_y
	var face := 1
	match modo:
		"sobe":
			hy = heroi_y * clampf((t - 0.5) / 1.2, 0.0, 1.0)
		"voa":
			var sobe := clampf((t - 2.2) / 1.6, 0.0, 1.0)
			hy = sobe * 1.9 + sin(t * 2.0) * 0.08 * sobe
			hx += sin(t * 0.9) * 0.6 * sobe
		"corre":
			if t > 0.8 and t < dur - APLAUSO:
				var ang := (t - 0.8) * 2.4
				hx = sin(ang) * 3.6; hz = -0.6 + cos(ang) * 1.5
				face = 1 if cos(ang) > 0.0 else -1
				if heroi.state != "walk": heroi.set_state("walk")
				if int(t * 12.0) != int((t - dt) * 12.0):
					f._power_burst(Vector3(hx, 0.9, hz), cor, "wind", 0.8, face)
			elif heroi.state != "victory":
				heroi.set_state("victory")
		"desfila":
			if t < 3.6:
				hx = lerpf(-4.5, 0.0, clampf((t - 0.3) / 3.0, 0.0, 1.0))
				if heroi.state != "walk" and t < 3.3: heroi.set_state("walk")
			else:
				if heroi.state != "victory": heroi.set_state("victory")
				if t < 4.6: face = 1 if int((t - 3.6) / 0.15) % 2 == 0 else -1   # pirueta
		"nada":
			var mergulha := clampf((t - 1.0) / 0.6, 0.0, 1.0)
			hy = -0.75 * mergulha + sin(t * 3.0) * 0.05 * mergulha
			if int(t * 3.0) != int((t - dt) * 3.0) and mergulha > 0.5:
				f._power_burst(Vector3(hx + randf_range(-0.6, 0.6), 0.1, hz), Color(0.6, 0.85, 1.0), "splash", 0.7, 1)
	Apoio.animar(heroi, hx, hz, face, dt, hy)
	# as artes
	for o in objs:
		var sp: Sprite3D = o.sp
		var on := t >= float(o.t0)
		if sumiu: on = false
		if sp: sp.visible = on
		if not on:
			continue
		var tt := t - float(o.t0)
		var cresce := clampf(tt / 0.4, 0.01, 1.0)
		match String(o.modo):
			"chao", "frente", "atras", "mesa", "sob":
				if sp:
					sp.scale = Vector3.ONE * cresce
					sp.position = Vector3(o.x, float(o.y) * cresce, o.z)
				if tt < dt * 1.5:
					f._power_burst(Vector3(o.x, float(o.y), float(o.z) + 0.1), cor, fx, 0.7, 1)
			"ceu":
				if sp:
					sp.position = Vector3(o.x, lerpf(2.0, float(o.y), clampf(tt / 2.0, 0.0, 1.0)), o.z)
					sp.rotation.z = sin(t * 0.8) * 0.05
			"chuva":
				if sp:
					o.y = float(o.y) - dt * 2.2
					if float(o.y) < 0.0: o.y = randf_range(5.0, 7.0)
					sp.position = Vector3(o.x, o.y, o.z)
					sp.rotation.z += dt * 2.0
			"joga":
				if sp:
					var ciclo := 1.2
					var fase := fmod(tt + float(o.k) * ciclo / float(o.n), ciclo) / ciclo
					var alvo := Vector3(o.x, 0.6, o.z)
					if fase < 0.05 or not o.has("alvo"):
						var pp: Dictionary = plateia[(int(o.k) + int(tt / ciclo)) % maxi(plateia.size(), 1)] if not plateia.is_empty() else {"x": 3.0, "z": 0.0}
						o["alvo"] = Vector3(float(pp.x), 1.3, float(pp.z))
					alvo = o.alvo
					var de := Vector3(hx + 0.3, hy + 1.4, hz)
					sp.position = de.lerp(alvo, fase) + Vector3(0, sin(fase * PI) * 1.2, 0)
					sp.rotation.z = fase * TAU
			"roda":
				if sp:
					var ang := t * 2.0 + TAU * float(o.k) / float(o.n)
					sp.position = Vector3(hx + cos(ang) * 1.15, hy + 1.2 + sin(ang * 2.0) * 0.15, hz + sin(ang) * 0.5)
			"cabeca":
				if sp:
					sp.scale = Vector3.ONE * cresce
					sp.position = Vector3(hx, hy + 2.05 + absf(sin(bt * PI)) * 0.06, hz + 0.05)
			"kite":
				if sp:
					sp.position = Vector3(hx + 0.4, hy + 2.5, hz - 0.3)
					sp.rotation.z = sin(t * 1.3) * 0.12
			"onda":
				if sp:
					var k := clampf(tt / 1.6, 0.0, 1.0)
					sp.position = Vector3(lerpf(-9.0, 9.0, k), float(o.tam) * 0.5, 1.4)
					sp.visible = k < 1.0
			"flash":
				flash_t -= dt
				if flash_t <= 0.0 and not plateia.is_empty():
					flash_t = 0.22
					var pp: Dictionary = plateia[randi() % plateia.size()]
					f._power_burst(Vector3(float(pp.x), 1.5, float(pp.z) + 0.2), Color(1, 1, 1), "star", 0.6, 1)
	# truque: tudo some num estalo
	if d.has("some") and not sumiu and t >= float(d.some):
		sumiu = true
		f._screen_flash(0.4)
		for o in objs:
			if o.sp:
				f._power_burst((o.sp as Sprite3D).position, cor, "ring", 1.0, 1)
	# plateia
	var pm := String(d.get("plateia", "roda"))
	for p in plateia:
		if not _chegando(p, 0.0):
			continue
		var sp: Sprite3D = p.sp
		if pm in ["sentada", "mesa"]:
			if not p.sentou:
				p.sentou = true
				sp.flip_h = float(p.x) > 0.0
			var pose := 0
			if aplaudiu: pose = 2 if int(t * 4.0 + float(p.fase)) % 2 == 0 else 1
			_pose(p, pose, true)
			sp.rotation.z = sin(bt * PI * 0.25 + float(p.fase)) * 0.04
			sp.position = Vector3(float(p.x), ASSENTO - 0.12 if pm == "sentada" else 0.3, float(p.z))
		elif pm == "pares":
			if not p.sentou:
				p.sentou = true
			var par := 1.0 if int(p.par) == 0 else -1.0
			var cx := float(p.x) + par * 0.32
			var ang := bt * PI * 0.5
			_pose(p, 1 if int(bt) % 2 == 0 else 0, false)
			sp.flip_h = par < 0.0
			sp.position = Vector3(cx - par * cos(ang) * 0.32, absf(sin(bt * PI)) * 0.08, float(p.z) - par * sin(ang) * 0.18)
			sp.rotation.z = sin(bt * PI) * 0.08
		else:
			_vibra(p, bt)
	# brilho no ritmo
	if not aplaudiu:
		nota -= dt
		if nota <= 0.0 and t > 1.0:
			nota = 2.0 * 60.0 / bpm
			f._power_burst(Vector3(hx + randf_range(-0.5, 0.5), hy + 1.6, hz + 0.3), cor, fx, 0.9, 1)
			f.arena.excite(0.25)

# ================================================================ cada quadro
## devolve true quando a cena acabou
func tick(dt: float) -> bool:
	if acabou: return true
	t += dt
	match tipo:
		"show": _tick_show(dt)
		"quadro": _tick_quadro(dt)
		"cena": _tick_cena(dt)
		_: _tick_roda(dt)
	# falas e cantos marcados no tempo (gravações já aprovadas do lutador)
	for v in d.get("vozes", []):
		var quando := float(v[0])
		if t >= quando and not falou.has(quando):
			falou.append(quando)
			Sfx.voice(id, String(v[1]), 1.0, true)
	for v in d.get("sfx", []):
		var quando := float(v[0])
		if t >= quando and not soou.has(quando):
			soou.append(quando)
			Sfx.play(String(v[1]), 1.0, 0.9)
	if not aplaudiu and t >= dur - APLAUSO:
		_aplausos()
	# pular: um toque novo depois de 1,5 s
	if dica: dica.visible = t > 1.5 and not aplaudiu
	var toque: bool = Input.is_anything_pressed() and not bool(f.cfg.get("autoplay", false)) and not bool(f.sim_mode)
	if not toque: solto = true
	if t > 1.5 and solto and toque and not pulou:
		pulou = true
		Sfx.para_canto(id)
		var p: AudioStreamPlayer = Sfx.voice_players.get(id)
		if p: p.stop()
		if not aplaudiu: _aplausos()
		t = maxf(t, dur - 0.9)
	if t >= dur:
		acabou = true
	return acabou


func _aplausos() -> void:
	aplaudiu = true
	Sfx.play("crowd", 1.1, 1.0)
	f.arena.excite(1.0)
	if tipo != "quadro" or f.announcer.text == "":
		f._announce(String(d.fim), "", UI.ORANGE)
	var centro := CANTOR
	if tipo == "show" and festa: centro = Vector3(float(PALCO_SHOW[id]), Festa.PALCO_Y + 0.6, Festa.PALCO_Z + 1.0)
	if tipo == "cena": centro = HEROI + Vector3(0, heroi_y, 0)
	for k in 3:
		f._power_burst(centro + Vector3(randf_range(-0.6, 0.6), 1.3 + randf_range(0.0, 0.5), 0.3), Color(1.0, 0.85, 0.2), "star", 1.4, 1)


## tira a cena e devolve os lutadores (o painel de resultado vem logo depois)
func limpa() -> void:
	if f.cfg.get("autoplay", false) or f.sim_mode:
		print("FINAL_RESULT id=%s tipo=%s plateia=%d dur=%.1f cantou=%s aplaudiu=%s pulou=%s vida=%s" % [id, tipo, plateia.size(), dur, cantou, aplaudiu, pulou, vida])
	var env: Environment = f.arena.env_ref
	if env and not env_antes.is_empty():
		env.adjustment_enabled = bool(env_antes.adj)
		env.adjustment_saturation = float(env_antes.sat)
		env.adjustment_brightness = float(env_antes.bri)
	if festa:
		festa.tocando = false
		festa.luz_baixa = 0.0
	if dica: dica.queue_free()
	if raiz: raiz.queue_free()
	f.announcer.text = ""; f.sub_announcer.text = ""
	f.p1.visible = true


## câmera de cada final
func camera() -> Array:
	var k := clampf(t / maxf(dur, 1.0), 0.0, 1.0)
	match tipo:
		"show":
			var px := 0.3
			var pz := -4.2
			if festa: px = Festa.PALCO_X; pz = Festa.PALCO_Z
			return [Vector3(px, 2.0 - 0.1 * k, 3.6 - 0.8 * k), Vector3(px, 1.35, pz), 2.2]
		"quadro":
			if festa == null: return []
			var q: Vector3 = Festa.QUADRO
			if t < 4.8:
				return [q + Vector3(1.0, 1.0, 3.0 - 0.6 * k), q + Vector3(-0.3, 1.15, 0.0), 2.5]
			if t < 7.4:
				return [Vector3(-0.6, 2.2, 5.6), (q + PORTAL) * 0.5 + Vector3(0, 0.2, 0), 2.0]
			return [Vector3(0.0, 1.9, 6.4 - 0.6 * k), Vector3(0.0, 1.1, -1.0), 1.8]
		"cena":
			var m := String(d.get("heroi", "centro"))
			if m == "voa":
				return [Vector3(0.0, 2.2 + 0.6 * k, 7.4), Vector3(0.0, 1.3 + 1.2 * clampf((t - 2.2) / 1.6, 0.0, 1.0), -0.4), 2.0]
			if m == "corre":
				return [Vector3(0.0, 2.6, 8.6), Vector3(0.0, 1.0, -0.8), 2.0]
			return [Vector3(0.0, 1.75 - 0.1 * k, 5.9 - 0.9 * k), Vector3(0.0, 1.05 + heroi_y * 0.6, -0.3), 2.2]
	return [Vector3(0.0, 1.8 - 0.15 * k, 7.6 - 1.6 * k), Vector3(0.0, 0.95, -0.6), 2.2]
