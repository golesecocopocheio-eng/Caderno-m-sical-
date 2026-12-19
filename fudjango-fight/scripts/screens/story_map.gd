extends Node
## Mapa de aventura do Modo História: mundos, missões e progresso.

var args := {}
var map: MapDraw
var info_panel: PanelContainer
var info_v: VBoxContainer
var selected := -1
var saga := 0
var tabs: Array = []


func _ready() -> void:
	Sfx.music("music_menu")
	var layer := CanvasLayer.new(); add_child(layer)
	map = MapDraw.new(); map.screen = self
	UI.full_rect(map); layer.add_child(map)
	var top := UI.label(StoryDB.TITLE.to_upper(), 40, UI.ORANGE, true, 12)
	top.position = Vector2(24, 14); layer.add_child(top)
	var back := UI.button("Menu", 20, 140); back.position = Vector2(24, 650)
	back.anchor_top = 1.0; back.anchor_bottom = 1.0; back.offset_top = -70; back.offset_bottom = -16
	back.pressed.connect(func(): Game.goto("menu"))
	layer.add_child(back)
	info_panel = UI.panel(Color(0.1, 0.05, 0.02, 0.92))
	info_panel.anchor_left = 1.0; info_panel.anchor_right = 1.0; info_panel.anchor_top = 0.5; info_panel.anchor_bottom = 0.5
	info_panel.offset_left = -440; info_panel.offset_right = -20; info_panel.offset_top = -230; info_panel.offset_bottom = 230
	info_v = VBoxContainer.new(); info_v.add_theme_constant_override("separation", 10)
	info_panel.add_child(info_v)
	layer.add_child(info_panel)
	for k in StoryDB.SAGAS.size():
		var tb := UI.button(StoryDB.SAGAS[k], 18, 300)
		tb.position = Vector2(24 + k * 316, 70)
		tb.pressed.connect(func(): _open_saga(k))
		layer.add_child(tb); tabs.append(tb)
	var cleared := int(Game.progress.story_chapter_cleared)
	_select(mini(cleared, StoryDB.WORLDS.size() - 1))
	if args.has("just_cleared"):
		var jc := int(args.just_cleared)
		if jc == StoryDB.SAGA1_LAST:
			get_tree().create_timer(0.4).timeout.connect(func(): Game.goto("story_text", {"lines": StoryDB.ENDING, "theme": "sertao", "chars": ["fujango"], "next": "story_map", "title": "FIM DA SAGA 1"}))
		elif jc == StoryDB.WORLDS.size() - 1:
			get_tree().create_timer(0.4).timeout.connect(func(): Game.goto("story_text", {"lines": StoryDB.ENDING2, "theme": "torre", "chars": ["fujango", "gorila"], "next": "story_map", "title": "CAMPEÃO DA LIGA"}))


func _open_saga(k: int) -> void:
	Sfx.play("click")
	for i in StoryDB.WORLDS.size():
		if int(StoryDB.WORLDS[i].saga) == k:
			var cleared := int(Game.progress.story_chapter_cleared)
			var last := i
			for j in StoryDB.WORLDS.size():
				if int(StoryDB.WORLDS[j].saga) == k and j <= cleared: last = j
			_select(last)
			return


func _select(i: int) -> void:
	selected = i
	saga = int(StoryDB.WORLDS[i].saga)
	for k in tabs.size():
		tabs[k].modulate = Color(1, 1, 1) if k == saga else Color(0.6, 0.6, 0.6)
	map.queue_redraw()
	for c in info_v.get_children():
		c.queue_free()
	var w: Dictionary = StoryDB.WORLDS[i]
	var cleared := int(Game.progress.story_chapter_cleared)
	var locked := i > cleared
	var boss := CharDB.get_char(w.boss)
	var num := i + 1 if saga == 0 else i - StoryDB.SAGA1_LAST
	info_v.add_child(UI.label("%s - MUNDO %d" % ["SAGA 1" if saga == 0 else "SAGA 2", num], 20, Color(1, 0.85, 0.5)))
	info_v.add_child(UI.label(w.name, 34, UI.ORANGE, true))
	info_v.add_child(UI.label("Chefe: %s, %s" % [boss.name, boss.title], 20))
	var mission := UI.label("Missão: " + w.mission_text, 20, Color(0.6, 1, 0.6) if i < cleared else UI.CREAM)
	mission.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; mission.custom_minimum_size = Vector2(380, 0)
	info_v.add_child(mission)
	info_v.add_child(UI.label("Dificuldade: " + Game.DIFF_NAMES[w.difficulty], 18))
	var status := "BLOQUEADO: vença o mundo anterior" if locked else ("✔ MISSÃO CUMPRIDA" if i < cleared else "Disponível!")
	info_v.add_child(UI.label(status, 20, Color(0.7, 0.7, 0.7) if locked else UI.ORANGE))
	if not locked:
		var b := UI.button("JOGAR MISSÃO" if i >= cleared else "JOGAR DE NOVO", 24, 380, UI.RED)
		b.pressed.connect(func(): _play(i))
		info_v.add_child(b)
	if cleared > StoryDB.SAGA1_LAST and saga == 0:
		var e := UI.button("Ver o final da Saga 1", 20, 380)
		e.pressed.connect(func(): Game.goto("story_text", {"lines": StoryDB.ENDING, "theme": "sertao", "chars": ["fujango"], "next": "story_map", "title": "FIM DA JORNADA"}))
		info_v.add_child(e)
	if cleared >= StoryDB.WORLDS.size() and saga == 1:
		var e2 := UI.button("Ver o final da Liga", 20, 380)
		e2.pressed.connect(func(): Game.goto("story_text", {"lines": StoryDB.ENDING2, "theme": "torre", "chars": ["fujango", "gorila"], "next": "story_map", "title": "CAMPEÃO DA LIGA"}))
		info_v.add_child(e2)


func _play(i: int) -> void:
	var w: Dictionary = StoryDB.WORLDS[i]
	var c := Game.match_cfg
	c.mode = "story"; c.world = i; c.player = "fujango"; c.opponent = w.boss
	c.arena = w.arena; c.difficulty = w.difficulty
	Game.goto("story_text", {"lines": [w.before, "MISSÃO: " + w.mission_text], "theme": w.arena, "chars": ["fujango", w.boss], "next": "fight", "title": w.name})


func world_clicked(i: int) -> void:
	Sfx.play("click")
	_select(i)


class MapDraw extends Control:
	var screen
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _pt(w: Dictionary) -> Vector2:
		var area := Vector2(size.x - 540, size.y - 260)
		return Vector2(80, 150) + Vector2(w.map_pos.x * area.x, w.map_pos.y * area.y)

	func _vis(i: int) -> bool:
		return int(StoryDB.WORLDS[i].saga) == screen.saga

	func _gui_input(e: InputEvent) -> void:
		var pos := Vector2.INF
		if e is InputEventScreenTouch and e.pressed: pos = e.position
		elif e is InputEventMouseButton and e.pressed: pos = e.position
		if pos == Vector2.INF: return
		for i in StoryDB.WORLDS.size():
			if _vis(i) and pos.distance_to(_pt(StoryDB.WORLDS[i])) < 60:
				screen.world_clicked(i)
				return

	func _draw() -> void:
		# mar e céu do mapa
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.13, 0.42, 0.62))
		for k in 40:
			var y := fmod(k * 37.0 + t * 8.0, size.y)
			draw_line(Vector2(fmod(k * 97.0, size.x), y), Vector2(fmod(k * 97.0, size.x) + 30, y), Color(1, 1, 1, 0.12), 2)
		# pergaminho
		draw_rect(Rect2(Vector2(20, 80), Vector2(size.x - 470, size.y - 110)), Color(0.95, 0.85, 0.62, 0.18))
		var cleared := int(Game.progress.story_chapter_cleared)
		var worlds := StoryDB.WORLDS
		for i in worlds.size() - 1:
			if not (_vis(i) and _vis(i + 1)): continue
			var a := _pt(worlds[i]); var b := _pt(worlds[i + 1])
			var n := int(a.distance_to(b) / 22)
			for k in n:
				if k % 2 == 0:
					draw_line(a.lerp(b, float(k) / n), a.lerp(b, float(k + 1) / n), Color(1, 0.95, 0.8, 0.9 if i < cleared else 0.35), 5)
		var big: bool = screen.saga == 0
		var fs: int = 22 if big else 12
		for i in worlds.size():
			if not _vis(i): continue
			var w: Dictionary = worlds[i]
			var p := _pt(w)
			var locked := i > cleared
			var col: Color = w.color if not locked else Color(0.4, 0.4, 0.45)
			var r: float = (52.0 if big else 30.0) + (sin(t * 3.0) * 5.0 if i == screen.selected else 0.0)
			draw_circle(p + Vector2(0, 10), r, Color(0, 0, 0, 0.3))
			draw_circle(p, r, col.darkened(0.25))
			draw_circle(p, r * 0.82, col)
			_icon(w.get("icon", w.id), p, locked)
			if i == screen.selected:
				draw_arc(p, r + 8, 0, TAU, 48, Color(1, 0.9, 0.3), 5, true)
			var f := UI.BODY_FONT
			var nm: String = w.name
			var tw := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string_outline(f, p + Vector2(-tw * 0.5, r + 26), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.1, 0.04, 0.0))
			draw_string(f, p + Vector2(-tw * 0.5, r + 26), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.CREAM)
			if i < cleared:
				draw_string(f, p + Vector2(r * 0.5, -r * 0.6), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 0.85, 0.2))
		# marcador do Fudjango (cabeça laranja, orelhas e olhos verdes)
		var ci := mini(cleared, worlds.size() - 1)
		if not _vis(ci): return
		var cur := _pt(worlds[ci]) + Vector2(0, -(r_of() + 24) + sin(t * 4) * 6)
		var orange := Color(0.93, 0.5, 0.15)
		draw_colored_polygon(PackedVector2Array([cur + Vector2(-24, -8), cur + Vector2(-18, -40), cur + Vector2(-4, -22)]), orange)
		draw_colored_polygon(PackedVector2Array([cur + Vector2(24, -8), cur + Vector2(18, -40), cur + Vector2(4, -22)]), orange)
		draw_circle(cur, 26, orange)
		draw_circle(cur + Vector2(-9, 2), 6, Color(0.6, 0.9, 0.2)); draw_circle(cur + Vector2(9, 2), 6, Color(0.6, 0.9, 0.2))
		draw_rect(Rect2(cur + Vector2(-16, 22), Vector2(32, 8)), Color(0.82, 0.07, 0.05))

	func r_of() -> float:
		return 52.0 if screen.saga == 0 else 30.0

	func _icon(id: String, p: Vector2, locked: bool) -> void:
		var c := Color(1, 1, 1, 0.85) if not locked else Color(0.25, 0.25, 0.28)
		match id:
			"sertao":
				draw_rect(Rect2(p + Vector2(-5, -24), Vector2(10, 40)), c)
				draw_rect(Rect2(p + Vector2(-20, -8), Vector2(10, 6)), c); draw_rect(Rect2(p + Vector2(-20, -20), Vector2(6, 14)), c)
				draw_rect(Rect2(p + Vector2(10, -2), Vector2(10, 6)), c); draw_rect(Rect2(p + Vector2(14, -14), Vector2(6, 14)), c)
			"praia":
				draw_line(p + Vector2(0, 22), p + Vector2(4, -14), c, 5)
				for k in 5: draw_line(p + Vector2(4, -14), p + Vector2(4, -14) + Vector2(cos(k * 0.8 + 3.6), sin(k * 0.8 + 3.6)) * 22, c, 4)
			"submarino":
				draw_circle(p + Vector2(-8, 0), 12, c); draw_colored_polygon(PackedVector2Array([p + Vector2(2, 0), p + Vector2(18, -12), p + Vector2(18, 12)]), c)
				draw_arc(p + Vector2(14, -20), 5, 0, TAU, 12, c, 2)
			"nuvens":
				draw_circle(p + Vector2(-12, 4), 12, c); draw_circle(p + Vector2(4, -4), 16, c); draw_circle(p + Vector2(18, 6), 10, c)
			"torre":
				draw_rect(Rect2(p + Vector2(-10, -16), Vector2(20, 38)), c)
				draw_colored_polygon(PackedVector2Array([p + Vector2(-14, -16), p + Vector2(14, -16), p + Vector2(0, -32)]), c)
				draw_line(p + Vector2(20, -30), p + Vector2(12, -14), Color(1, 0.95, 0.3), 3)
