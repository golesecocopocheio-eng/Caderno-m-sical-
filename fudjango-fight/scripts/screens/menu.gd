extends Node
## Menu principal.

var args := {}
var show: Showcase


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
	var wins := UI.label("Vitórias: %d   •   Mundos: %d/%d" % [Game.progress.total_wins, Game.progress.story_chapter_cleared, StoryDB.WORLDS.size()], 18)
	wins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(wins)
	var off := UI.label("● Jogo offline", 18, Color(0.5, 1, 0.5))
	off.position = Vector2(16, 690); off.anchor_top = 1.0; off.anchor_bottom = 1.0; off.offset_top = -36; off.offset_bottom = -8
	root.add_child(off)


func _quick(mode: String) -> void:
	Game.goto("select", {"mode": mode})


func _story() -> void:
	if int(Game.progress.story_chapter_cleared) == 0 and not Game.progress.get("story_intro_seen", false):
		Game.progress.story_intro_seen = true
		Game.save_data()
		Game.goto("story_text", {"lines": StoryDB.INTRO, "theme": "sertao", "chars": ["fujango"], "next": "story_map"})
	else:
		Game.goto("story_map")


func _arcade() -> void:
	var c := Game.match_cfg
	c.mode = "arcade"; c.player = "fujango"
	# sete lutas e, no fim, o chefão: o Gato Negro (Fudjango transformado, com sete vidas)
	var lad := CharDB.OPPONENTS.duplicate(); lad.erase("fujango"); lad.shuffle(); lad = lad.slice(0, 7); lad.append("fujango"); c.ladder = lad
	c.arcade_stage = 0; c.opponent = c.ladder[0]; c.arena = "sertao"; c.arena_seed = 0
	c.difficulty = Game.settings.difficulty
	Game.goto("fight")


func _tournament() -> void:
	var c := Game.match_cfg
	var pool := CharDB.OPPONENTS.duplicate()
	pool.shuffle()
	c.mode = "tournament"; c.player = "fujango"
	c.ladder = pool.slice(0, 3)
	c.arcade_stage = 0; c.opponent = c.ladder[0]
	c.arena_seed = randi() % Arena.WORLD.size()
	c.arena = Arena.WORLD[c.arena_seed]
	c.difficulty = Game.settings.difficulty
	Game.goto("fight")
