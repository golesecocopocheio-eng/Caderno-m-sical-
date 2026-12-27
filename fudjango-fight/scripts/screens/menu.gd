extends Node
## Menu principal: as opções na tela toda, por cima da paisagem viva (praia no pôr do sol).
## 5.10.36, pedido do Sanka em 27/12: sem o gato, sem fundo marrom, visual moderno.

var args := {}
var confirma: ColorRect
var paisagem: Paisagem


func _ready() -> void:
	Sfx.music("music_menu")
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); layer.add_child(root)
	paisagem = Paisagem.new(); root.add_child(paisagem)
	var logo := TextureRect.new(); logo.name = "Logo"; logo.texture = load("res://assets/img/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.anchor_left = 0.5; logo.anchor_right = 0.5
	logo.offset_left = -290; logo.offset_right = 290; logo.offset_top = -2; logo.offset_bottom = 288
	logo.pivot_offset = Vector2(290, 145)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(logo)
	var laranja := Color(1.0, 0.62, 0.08); var vermelho := Color(0.98, 0.14, 0.22)
	var rosa := Color(1.0, 0.20, 0.62); var roxo := Color(0.52, 0.20, 0.98)
	var ciano := Color(0.10, 0.86, 0.98); var azul := Color(0.12, 0.34, 0.98)
	# nome, ícone, cores, destaque, ação
	var items := [
		["JOGAR", "jogar", laranja, vermelho, true, func(): _quick("quick")],
		["MODO HISTÓRIA", "historia", rosa, roxo, true, func(): _story()],
		["ARCADE", "arcade", ciano, azul, true, func(): _arcade()],
		["JOGAR COM AMIGO\n(Wi-Fi)", "wifi", Color(0.25, 1.0, 0.65), ciano, false, func(): Game.goto("online")],
		["TORNEIO", "torneio", Color(1.0, 0.80, 0.20), Color(0.80, 0.16, 0.85), false, func(): _tournament()],
		["TREINAMENTO", "treino", Color(1.0, 0.45, 0.45), rosa, false, func(): _quick("training")],
		["PERSONAGENS", "lutadores", rosa, roxo, false, func(): Game.goto("characters")],
		["TRAILER", "trailer", Color(0.72, 0.45, 1.0), azul, false, func(): Game.goto("trailer")],
		["CONFIGURAÇÕES", "config", ciano, azul, false, func(): Game.goto("settings")],
	]
	if OS.has_feature("web"):
		# no navegador não dá para abrir sala no Wi-Fi: esconde a opção
		items = items.filter(func(it): return not String(it[0]).begins_with("JOGAR COM AMIGO"))
	# 3 colunas de botões grandes na metade de baixo; o céu, o farol e o sol ficam livres em cima
	var grade := GridContainer.new(); grade.name = "Opcoes"
	grade.columns = 3
	grade.anchor_left = 0.04; grade.anchor_right = 0.96; grade.anchor_top = 0.415; grade.anchor_bottom = 0.965
	grade.add_theme_constant_override("h_separation", 12)
	grade.add_theme_constant_override("v_separation", 18)
	root.add_child(grade)
	for i in items.size():
		var it: Array = items[i]
		var b := BotaoNeon.novo(it[0], it[1], it[2], it[3], it[4], 44 if it[4] else (30 if String(it[0]).contains("\n") else 36))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(300, 100)
		b.pressed.connect(it[5])
		grade.add_child(b)
	_placar(root)
	if pode_sair():
		_botao_sair(root)
	# o logo chega com um tranco e depois respira
	logo.scale = Vector2.ONE * 1.5; logo.modulate.a = 0.0
	var tw := logo.create_tween()
	tw.tween_property(logo, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(logo, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		var r := logo.create_tween().set_loops()
		r.tween_property(logo, "scale", Vector2.ONE * 1.025, 1.6).set_trans(Tween.TRANS_SINE)
		r.tween_property(logo, "scale", Vector2.ONE, 1.6).set_trans(Tween.TRANS_SINE))


## vitórias, mundos e aviso de jogo offline, no canto de cima
func _placar(root: Control) -> void:
	var v := VBoxContainer.new(); v.name = "Placar"
	v.anchor_left = 1.0; v.anchor_right = 1.0
	v.offset_left = -330; v.offset_right = -24; v.offset_top = 14
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(v)
	var mundos := int(Game.progress.story_chapter_cleared) + int(Game.progress.get("saga3_cleared", 0))
	for l in [["VITÓRIAS  %d" % Game.progress.total_wins, Color.WHITE], ["MUNDOS  %d/%d" % [mundos, StoryDB.WORLDS.size()], Color.WHITE], ["● Jogo offline", Color(0.55, 1.0, 0.75)]]:
		var x := UI.label(l[0], 24, l[1], false, 8)
		x.add_theme_font_override("font", BotaoNeon.FONTE)
		x.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.25, 0.85))
		x.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_child(x)


## No navegador e no iPhone o jogo não pode se fechar sozinho: lá o botão não aparece.
static func pode_sair() -> bool:
	return not (OS.has_feature("web") or OS.has_feature("ios"))


## 5.10.35: botão SAIR no canto de cima, com confirmação (um toque sem querer não fecha o jogo)
func _botao_sair(root: Control) -> void:
	var b := BotaoNeon.novo("SAIR", "", Color(1.0, 0.25, 0.35), Color(0.75, 0.1, 0.5), false, 28)
	b.name = "Sair"
	b.position = Vector2(24, 18); b.size = Vector2(150, 62)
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
