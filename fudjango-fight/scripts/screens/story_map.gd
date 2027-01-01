extends Node
## Mapa do Modo História RPG: 6 mundos com 6 fases cada, dificuldade fase a fase e a história do lutador escolhido.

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
	var back := UI.button("◀ Menu", 22, 140); back.position = Vector2(24, 650)
	back.anchor_top = 1.0; back.anchor_bottom = 1.0; back.offset_top = -70; back.offset_bottom = -16
	back.pressed.connect(func(): Game.goto("menu"))
	layer.add_child(back)
	info_panel = UI.panel(Color(0.1, 0.05, 0.02, 0.92))
	info_panel.anchor_left = 1.0; info_panel.anchor_right = 1.0; info_panel.anchor_top = 0.5; info_panel.anchor_bottom = 0.5
	info_panel.offset_left = -440; info_panel.offset_right = -20; info_panel.offset_top = -230; info_panel.offset_bottom = 230
	info_v = VBoxContainer.new(); info_v.add_theme_constant_override("separation", 10)
	info_panel.add_child(info_v)
	layer.add_child(info_panel)
	# lutador livre: o jogador escolhe com quem joga a história
	var who := UI.button("Lutador: %s (trocar)" % CharDB.get_char(StoryDB.player_id()).name, 18, 300)
	who.anchor_top = 1.0; who.anchor_bottom = 1.0; who.offset_left = 180; who.offset_right = 520
	who.offset_top = -70; who.offset_bottom = -16
	who.pressed.connect(func(): Game.goto("select", {"mode": "story"}))
	layer.add_child(who)
	for k in StoryDB.SAGAS.size():
		var tb := UI.button("%d. %s" % [k + 1, ["Mata", "Costa", "Picos", "Areias", "Cidade", "Fogo"][k]], 16, 124)
		tb.position = Vector2(24 + k * 134, 70)
		tb.pressed.connect(func(): _open_saga(k))
		layer.add_child(tb); tabs.append(tb)
	var k0 := StoryDB.mundo_atual()
	if args.has("saga"): k0 = int(args.saga)
	if args.has("just_cleared"):
		# acabou um mundo: o mapa já abre no próximo
		var jc := int(args.just_cleared)
		k0 = StoryDB.saga_of(mini(jc + 1, StoryDB.WORLDS.size() - 1))
	_select(StoryDB.current_of(k0))


func _open_saga(k: int) -> void:
	Sfx.play("click")
	_select(StoryDB.current_of(k))


func _select(i: int) -> void:
	selected = i
	saga = int(StoryDB.WORLDS[i].saga)
	for k in tabs.size():
		tabs[k].modulate = Color(1, 1, 1) if k == saga else Color(0.6, 0.6, 0.6)
	map.queue_redraw()
	for c in info_v.get_children():
		c.queue_free()
	var w: Dictionary = StoryDB.WORLDS[i]
	var locked := StoryDB.is_locked(i)
	var done := StoryDB.is_done(i)
	var breve := StoryDB.em_breve(i)
	info_v.add_child(UI.label("FASE %d de 36 - %s" % [i + 1, String(StoryDB.SAGAS[saga]).to_upper()], 17, Color(1, 0.85, 0.5)))
	info_v.add_child(UI.label(w.name, 34 if w.name.length() < 22 else 26, UI.ORANGE, true))
	if breve:
		info_v.add_child(UI.label("Chefe: em criação", 20))
	else:
		var boss := CharDB.get_char(StoryDB.oponente(i))
		var papel := "Chefe" if (String(w.mission) == "boss" or i >= StoryDB.PENULTIMO) else "Adversário"
		info_v.add_child(UI.label("%s: %s, %s" % [papel, boss.name, boss.title], 20))
	var mission := UI.label("Missão: " + StoryDB.missao(i), 20, Color(0.6, 1, 0.6) if done else UI.CREAM)
	mission.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; mission.custom_minimum_size = Vector2(380, 0)
	info_v.add_child(mission)
	var est := StoryDB.estrelas(i)
	info_v.add_child(UI.label("Dificuldade: nível %d  %s" % [int(w.nivel), "★".repeat(est) + "☆".repeat(5 - est)], 18, Color(1, 0.85, 0.3)))
	if StoryDB.bonus_after(i):
		info_v.add_child(UI.label("Depois desta luta: FASE BÔNUS (%s)" % StoryDB.bonus_nome(StoryDB.bonus_tipo(i)), 17, Color(1, 0.85, 0.3)))
	var status := "BLOQUEADO: vença a luta anterior" if locked else ("✔ MISSÃO CUMPRIDA" if done else "Disponível!")
	if breve: status = "EM BREVE: o chefão ainda vai ser criado"
	var st_l := UI.label(status, 20, Color(0.7, 0.7, 0.7) if locked else UI.ORANGE)
	st_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; st_l.custom_minimum_size = Vector2(380, 0)
	info_v.add_child(st_l)
	_wrap_info()
	if not locked:
		var b := UI.button("JOGAR MISSÃO" if not done else "JOGAR DE NOVO", 24, 380, UI.RED)
		b.pressed.connect(func(): _play(i))
		info_v.add_child(b)
	var pl := StoryDB.player_id()
	var hb := UI.button("Ver a história do lutador", 18, 380)
	hb.pressed.connect(func(): _cena(Roteiro.prologo(pl), StoryDB.TITLE, Roteiro.fundo_prologo(pl)))
	info_v.add_child(hb)
	if StoryDB.is_done(StoryDB.CHEFAO_FASE):
		var e := UI.button("Ver o final", 18, 380)
		e.pressed.connect(func(): _cena(Roteiro.final(pl), "FINAL", StoryDB.WORLDS[StoryDB.CHEFAO_FASE].arena))
		info_v.add_child(e)


## textos do painel quebram linha dentro da largura (letra maior não corta mais)
func _wrap_info() -> void:
	for c in info_v.get_children():
		if c is Label:
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c.custom_minimum_size.x = 380


func _play(i: int) -> void:
	var w: Dictionary = StoryDB.WORLDS[i]
	var c := Game.match_cfg
	if StoryDB.em_breve(i):
		return
	var pl := StoryDB.player_id()
	var op := StoryDB.oponente(i, pl)
	c.mode = "story"; c.world = i; c.player = pl; c.opponent = op
	c.partner = Apoio.escolhido(pl); c.erase("partner2")
	# dificuldade da fase: só a esperteza da CPU sobe (nível 1 a 36); força e vida iguais para todos
	c.nivel_ia = StoryDB.nivel_ia(i); c.difficulty = clampi(roundi(float(c.nivel_ia)), 0, 2)
	c.arena = w.arena
	Game.goto("cena", {"quadros": Roteiro.quadros(i, "antes", pl) + [["", "MISSÃO: " + StoryDB.missao(i, pl), "impacto"]], "theme": w.arena,
		"me": pl, "boss": op, "next": "fight", "title": w.name, "volta_args": {"saga": w.saga}})


## história do lutador (começo ou final), contada como cena
func _cena(q: Array, titulo: String, mundo: String) -> void:
	Game.goto("cena", {"quadros": q, "theme": mundo, "me": StoryDB.player_id(), "boss": StoryDB.oponente(0), "next": "story_map",
		"next_args": {"saga": saga}, "title": titulo, "fim": "CONTINUAR ▶"})


func world_clicked(i: int) -> void:
	Sfx.play("click")
	_select(i)


class MapDraw extends Control:
	var screen
	var t := 0.0
	var rosto: Texture2D
	var rosto_id := ""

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
		var worlds := StoryDB.WORLDS
		for i in worlds.size() - 1:
			if not (_vis(i) and _vis(i + 1)): continue
			var a := _pt(worlds[i]); var b := _pt(worlds[i + 1])
			var n := int(a.distance_to(b) / 22)
			for k in n:
				if k % 2 == 0:
					draw_line(a.lerp(b, float(k) / n), a.lerp(b, float(k + 1) / n), Color(1, 0.95, 0.8, 0.9 if StoryDB.is_done(i) else 0.35), 5)
			if StoryDB.bonus_after(i):
				_bonus_mark(a.lerp(b, 0.5))
		var fs := 17
		for i in worlds.size():
			if not _vis(i): continue
			var w: Dictionary = worlds[i]
			var p := _pt(w)
			var locked := StoryDB.is_locked(i)
			var col: Color = w.color if not locked else Color(0.4, 0.4, 0.45)
			var r: float = r_of() + (sin(t * 3.0) * 5.0 if i == screen.selected else 0.0)
			draw_circle(p + Vector2(0, 10), r, Color(0, 0, 0, 0.3))
			draw_circle(p, r, col.darkened(0.25))
			draw_circle(p, r * 0.82, col)
			_icon(w.get("icon", w.id), p, locked)
			if i == screen.selected:
				draw_arc(p, r + 8, 0, TAU, 48, Color(1, 0.9, 0.3), 5, true)
			var f := UI.BODY_FONT
			var nm: String = w.get("curto", w.name)
			var tw := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string_outline(f, p + Vector2(-tw * 0.5, r + 26), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.1, 0.04, 0.0))
			draw_string(f, p + Vector2(-tw * 0.5, r + 26), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.CREAM)
			if StoryDB.is_done(i):
				draw_string(f, p + Vector2(r * 0.5, -r * 0.6), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 0.85, 0.2))
		# marcador do jogador: o rosto do lutador escolhido (ou a cabeça do Fudjango)
		var ci := StoryDB.current_of(screen.saga)
		if ci < 0 or not _vis(ci) or StoryDB.is_locked(ci): return
		var cur := _pt(worlds[ci]) + Vector2(0, -(r_of() + 24) + sin(t * 4) * 6)
		var pid := StoryDB.player_id()
		if pid != rosto_id:
			rosto_id = pid
			var path := "res://assets/img/portrait_%s.png" % pid
			rosto = load(path) if ResourceLoader.exists(path) else null
		if rosto:
			draw_circle(cur, 31, Color(0.82, 0.07, 0.05))
			draw_texture_rect(rosto, Rect2(cur - Vector2(26, 26), Vector2(52, 52)), false)
			return
		var orange := Color(0.93, 0.5, 0.15)
		draw_colored_polygon(PackedVector2Array([cur + Vector2(-24, -8), cur + Vector2(-18, -40), cur + Vector2(-4, -22)]), orange)
		draw_colored_polygon(PackedVector2Array([cur + Vector2(24, -8), cur + Vector2(18, -40), cur + Vector2(4, -22)]), orange)
		draw_circle(cur, 26, orange)
		draw_circle(cur + Vector2(-9, 2), 6, Color(0.6, 0.9, 0.2)); draw_circle(cur + Vector2(9, 2), 6, Color(0.6, 0.9, 0.2))
		draw_rect(Rect2(cur + Vector2(-16, 22), Vector2(32, 8)), Color(0.82, 0.07, 0.05))

	func r_of() -> float:
		return 44.0

	## marca da fase bônus no caminho: um carrinho com "BÔNUS"
	func _bonus_mark(p: Vector2) -> void:
		var c := Color(0.95, 0.2, 0.15)
		draw_rect(Rect2(p + Vector2(-20, -10), Vector2(40, 12)), c)
		draw_rect(Rect2(p + Vector2(-11, -19), Vector2(22, 10)), c.lightened(0.2))
		draw_circle(p + Vector2(-11, 3), 5, Color(0.1, 0.1, 0.1)); draw_circle(p + Vector2(11, 3), 5, Color(0.1, 0.1, 0.1))
		var f := UI.BODY_FONT
		var tw := f.get_string_size("BÔNUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_string_outline(f, p + Vector2(-tw * 0.5, 24), "BÔNUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(0.1, 0.04, 0.0))
		draw_string(f, p + Vector2(-tw * 0.5, 24), "BÔNUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.9, 0.3))

	func _icon(id: String, p: Vector2, locked: bool) -> void:
		var c := Color(1, 1, 1, 0.85) if not locked else Color(0.25, 0.25, 0.28)
		match id:
			"chefao":
				var f := UI.BODY_FONT
				var tw := f.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
				draw_string(f, p + Vector2(-tw * 0.5, 15), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, c)
			"mata":
				draw_rect(Rect2(p + Vector2(-4, 0), Vector2(8, 22)), c)
				draw_circle(p + Vector2(0, -10), 16, c); draw_circle(p + Vector2(-12, -2), 10, c); draw_circle(p + Vector2(12, -2), 10, c)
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
