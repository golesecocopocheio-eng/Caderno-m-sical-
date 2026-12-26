extends Node
## Menu principal: vila do sertão pintada (imagem escolhida pelo Sanka) com botões de madeira.

const FUNDO := preload("res://assets/telas/menu_fundo.jpg")
const TITULO := preload("res://assets/telas/titulo.png")
## medidas na imagem original (1492 x 672): os botões ficam no mesmo lugar do desenho
const ARTE := Vector2(1492, 672)
const BOTOES := Rect2(925, 145, 388, 464)
const VISIVEL := Vector2(147, 1342)   # faixa que nunca é cortada em tela menos larga

var args := {}
var root: Control
var fundo: TextureRect
var titulo: TextureRect
var sub: Label
var wins: Label
var btns: Array[Button] = []
var arara: TextureRect
var arara_t := -2.0


func _ready() -> void:
	Sfx.music("music_menu")
	var layer := CanvasLayer.new(); add_child(layer)
	root = Control.new(); UI.full_rect(root); layer.add_child(root)
	fundo = UI.image(FUNDO, TextureRect.STRETCH_SCALE); root.add_child(fundo)
	arara = UI.image(preload("res://assets/img/bichos/arara.png")); root.add_child(arara)
	titulo = UI.image(TITULO); root.add_child(titulo)
	sub = UI.label("O DESAFIO DOS GUERREIROS", 24, UI.CREAM); sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(sub)
	var items := [
		["JOGAR", "jogar", func(): _quick("quick")],
		["MODO HISTÓRIA", "historia", func(): _story()],
		["JOGAR COM AMIGO (Wi-Fi)", "amigo", func(): Game.goto("online")],
		["ARCADE", "arcade", func(): _arcade()],
		["TORNEIO", "torneio", func(): _tournament()],
		["TREINAMENTO", "treino", func(): _quick("training")],
		["PERSONAGENS", "personagens", func(): Game.goto("characters")],
		["TRAILER", "trailer", func(): Game.goto("trailer")],
		["CONFIGURAÇÕES", "config", func(): Game.goto("settings")],
	]
	if OS.has_feature("web"):
		# no navegador não dá para abrir sala no Wi-Fi: esconde a opção
		items = items.filter(func(it): return it[1] != "amigo")
	for it in items:
		var b := UI.wood_button(it[0], 24, btns.is_empty())
		b.pressed.connect(it[2])
		var ic := UI.image(load("res://assets/telas/ic_%s.svg" % it[1]))
		ic.anchor_bottom = 1.0
		ic.offset_left = 10; ic.offset_right = 44; ic.offset_top = 6; ic.offset_bottom = -6
		b.add_child(ic)
		root.add_child(b); btns.append(b)
	wins = UI.label("Vitórias: %d   •   Mundos: %d/%d" % [Game.progress.total_wins, int(Game.progress.story_chapter_cleared) + int(Game.progress.get("saga3_cleared", 0)), StoryDB.WORLDS.size()], 22)
	wins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(wins)
	var off := UI.label("● Jogo offline", 22, Color(0.5, 1, 0.5))
	off.anchor_top = 1.0; off.anchor_bottom = 1.0; off.offset_left = 16; off.offset_top = -40; off.offset_bottom = -8
	root.add_child(off)
	root.resized.connect(_arruma)
	_arruma()


## põe o fundo cobrindo a tela inteira, sem deformar, e tudo o mais no lugar do desenho
func _arruma() -> void:
	var tela := root.size
	if tela.x < 2.0:
		return
	var k := maxf(tela.x / ARTE.x, tela.y / ARTE.y)
	var sobra := ARTE * k - tela
	var fx := VISIVEL.x / (VISIVEL.x + ARTE.x - VISIVEL.y)
	var o := Vector2(-sobra.x * fx, -sobra.y * 0.5)
	fundo.position = o; fundo.size = ARTE * k
	# os botões usam a altura da tela (e não a do desenho) para nunca sair dela
	var ky := tela.y / ARTE.y
	var cx := o.x + BOTOES.get_center().x * k
	var larg := BOTOES.size.x * k
	var passo := BOTOES.size.y * ky / btns.size()
	for i in btns.size():
		btns[i].position = Vector2(cx - larg * 0.5, BOTOES.position.y * ky + passo * i)
		btns[i].size = Vector2(larg, passo - 7.0)
	titulo.size = Vector2(minf(larg * 1.62, (tela.x - cx) * 2.0 - 8.0), 100.0 * ky)
	titulo.position = Vector2(cx - titulo.size.x * 0.5, 23.0 * ky)
	sub.size = Vector2(larg, 30); sub.position = Vector2(cx - larg * 0.5, 111.0 * ky)
	wins.size = Vector2(larg, 30); wins.position = Vector2(cx - larg * 0.5, 616.0 * ky)
	arara.size = Vector2(58, 44) * ky


## uma arara cruza o céu de tempos em tempos
func _process(delta: float) -> void:
	arara_t += delta
	var p := arara_t / 9.0
	arara.visible = p >= 0.0
	if p > 1.0:
		arara_t = -6.0
	var bate := int(arara_t * 7.0) % 2 == 0
	arara.texture = preload("res://assets/img/bichos/arara.png") if bate else preload("res://assets/img/bichos/arara_2.png")
	arara.position = Vector2(lerpf(-70.0, root.size.x * 0.5 - 60.0, p), root.size.y * (0.07 + 0.025 * sin(p * 9.0)))
	arara.modulate.a = clampf((1.0 - p) * 8.0, 0.0, 1.0)


func _quick(mode: String) -> void:
	Game.goto("select", {"mode": mode})


func _story() -> void:
	Game.goto("select", {"mode": "story"})   # lutador livre: escolhe antes de entrar no mapa


func _arcade() -> void:
	Game.goto("select", {"mode": "arcade"})


func _tournament() -> void:
	Game.goto("select", {"mode": "tournament"})
