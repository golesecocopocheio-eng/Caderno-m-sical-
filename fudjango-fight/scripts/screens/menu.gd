extends Node
## Menu principal.

var args := {}
var show: Showcase
var confirma: ColorRect


func _ready() -> void:
	show = Showcase.new(); add_child(show)
	show.setup("sertao")
	show.add_fighter("fujango", 0.0, 1, "victory")
	show.cam_target = Vector3(0, 1.2, 0); show.cam_dist = 4.2; show.cam_height = 1.6; show.cam_offset_x = 1.6
	Sfx.music("music_menu")
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); layer.add_child(root)
	var side := ColorRect.new(); side.color = Color(0.08, 0.03, 0.0, 0.55)
	side.anchor_left = 0.5; side.anchor_right = 1.0; side.anchor_bottom = 1.0
	root.add_child(side)
	var v := VBoxContainer.new()
	v.anchor_left = 0.52; v.anchor_right = 0.98; v.anchor_top = 0.03; v.anchor_bottom = 0.98
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 7)
	root.add_child(v)
	var t1 := UI.label("FUDJANGO FIGHT 3D", 54, UI.ORANGE, true, 14); t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t2 := UI.label("O DESAFIO DOS GUERREIROS", 24, UI.CREAM); t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t1); v.add_child(t2)
	var items := [
		["JOGAR", func(): _quick("quick")],
		["MODO HISTÓRIA", func(): _story()],
		["JOGAR COM AMIGO (Wi-Fi)", func(): Game.goto("online")],
		["ARCADE", func(): _arcade()],
		["TORNEIO", func(): _tournament()],
		["TREINAMENTO", func(): _quick("training")],
		["PERSONAGENS", func(): Game.goto("characters")],
		["TRAILER", func(): Game.goto("trailer")],
		["CONFIGURAÇÕES", func(): Game.goto("settings")],
	]
	if OS.has_feature("web"):
		# no navegador não dá para abrir sala no Wi-Fi: esconde a opção
		items = items.filter(func(it): return not String(it[0]).begins_with("JOGAR COM AMIGO"))
	for it in items:
		var b := UI.button(it[0], 24, 420)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(it[1])
		v.add_child(b)
	var wins := UI.label("Vitórias: %d   •   Mundos: %d/%d" % [Game.progress.total_wins, int(Game.progress.story_chapter_cleared) + int(Game.progress.get("saga3_cleared", 0)), StoryDB.WORLDS.size()], 18)
	wins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(wins)
	var off := UI.label("● Jogo offline", 18, Color(0.5, 1, 0.5))
	off.position = Vector2(16, 690); off.anchor_top = 1.0; off.anchor_bottom = 1.0; off.offset_top = -36; off.offset_bottom = -8
	root.add_child(off)
	if pode_sair():
		_botao_sair(root)


## No navegador e no iPhone o jogo não pode se fechar sozinho: lá o botão não aparece.
static func pode_sair() -> bool:
	return not (OS.has_feature("web") or OS.has_feature("ios"))


## 5.10.35: botão SAIR no canto de cima, com confirmação (um toque sem querer não fecha o jogo)
func _botao_sair(root: Control) -> void:
	var b := UI.button("SAIR", 26, 150, UI.RED)
	b.name = "Sair"
	b.position = Vector2(16, 16); b.size = Vector2(150, 62)
	root.add_child(b)
	confirma = ColorRect.new(); confirma.color = Color(0, 0, 0, 0.7); UI.full_rect(confirma)
	confirma.visible = false; root.add_child(confirma)
	var c := CenterContainer.new(); UI.full_rect(c); confirma.add_child(c)
	var p := UI.panel(); c.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 20); p.add_child(v)
	var t := UI.label("Sair do jogo?", 44, UI.ORANGE, true); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var linha := HBoxContainer.new(); linha.add_theme_constant_override("separation", 18); v.add_child(linha)
	var nao := UI.button("Continuar jogando", 28, 300); nao.name = "Ficar"; linha.add_child(nao)
	var sim := UI.button("Sair", 28, 200, UI.RED); sim.name = "Fechar"; linha.add_child(sim)
	b.pressed.connect(func(): confirma.visible = true)
	nao.pressed.connect(func(): confirma.visible = false)
	sim.pressed.connect(func(): get_tree().quit())


## botão voltar do celular: só fecha a pergunta (nunca fecha o jogo sozinho)
func voltar() -> void:
	if confirma: confirma.visible = false


func _quick(mode: String) -> void:
	Game.goto("select", {"mode": mode})


func _story() -> void:
	Game.goto("select", {"mode": "story"})   # lutador livre: escolhe antes de entrar no mapa


func _arcade() -> void:
	Game.goto("select", {"mode": "arcade"})


func _tournament() -> void:
	Game.goto("select", {"mode": "tournament"})
