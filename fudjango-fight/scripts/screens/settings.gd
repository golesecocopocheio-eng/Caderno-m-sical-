extends Node
## Configurações salvas no aparelho.

var args := {}
var diff_btns := []
var confirm_reset := false


func _ready() -> void:
	var show := Showcase.new(); add_child(show)
	show.setup("sertao")
	show.add_fighter("fujango", -2.0, 1, "victory")
	show.cam_target = Vector3(0, 1.2, 0); show.cam_dist = 5.5
	var layer := CanvasLayer.new(); add_child(layer)
	var c := CenterContainer.new(); UI.full_rect(c); layer.add_child(c)
	var p := UI.panel(); c.add_child(p)
	var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(640, 620); p.add_child(sc)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	v.add_child(UI.label("CONFIGURAÇÕES", 44, UI.ORANGE, true))
	v.add_child(UI.label("Dificuldade padrão da IA", 22))
	var h := HBoxContainer.new(); v.add_child(h)
	for i in 3:
		var b := UI.button(Game.DIFF_NAMES[i], 20, 190)
		b.pressed.connect(func(): Game.settings.difficulty = i; _mark(); Game.save_data())
		h.add_child(b); diff_btns.append(b)
	_slider(v, "Volume da música", "music_volume")
	_slider(v, "Volume dos efeitos", "sfx_volume")
	v.add_child(UI.label("Gráficos", 22))
	var gh := HBoxContainer.new(); v.add_child(gh)
	var gnames := [["leve", "Leve"], ["normal", "Normal"], ["ultra", "Ultra"]]
	var gbtns := []
	for g in gnames:
		var b := UI.button(g[1], 20, 190)
		gh.add_child(b); gbtns.append(b)
		b.pressed.connect(func():
			Game.settings.graphics = g[0]; Game.apply_settings(); Game.save_data()
			for i in gbtns.size():
				gbtns[i].modulate = Color.WHITE if gnames[i][0] == Game.settings.graphics else Color(0.6, 0.6, 0.6))
	for i in gbtns.size():
		gbtns[i].modulate = Color.WHITE if gnames[i][0] == Game.settings.get("graphics", "normal") else Color(0.6, 0.6, 0.6)
	var gi := UI.label("Leve: celulares simples. Normal: intermediários. Ultra: pelo mais denso, sombras e efeitos máximos.", 16, Color(1, 0.9, 0.6))
	gi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; gi.custom_minimum_size = Vector2(600, 0)
	v.add_child(gi)
	_toggle(v, "Vibração", "vibration")
	_toggle(v, "Mostrar FPS", "show_fps")
	var off := UI.label("Este jogo funciona 100% offline: nada é baixado, nenhum cadastro, nenhuma internet.", 18, Color(0.6, 1, 0.6))
	off.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; off.custom_minimum_size = Vector2(600, 0)
	v.add_child(off)
	var reset := UI.button("Apagar progresso", 20, 600, Color(0.6, 0.2, 0.2))
	reset.pressed.connect(func():
		if not confirm_reset:
			confirm_reset = true; reset.text = "Toque de novo para confirmar"
		else:
			for k in Game.progress.keys():
				Game.progress[k] = 0 if typeof(Game.progress[k]) != TYPE_BOOL else false
			Game.progress.training_minutes = 0.0
			Game.save_data(); reset.text = "Progresso apagado")
	v.add_child(reset)
	var back := UI.button("Voltar", 24, 600)
	back.pressed.connect(func(): Game.save_data(); Game.goto("menu"))
	v.add_child(back)
	_mark()


func _mark() -> void:
	for i in diff_btns.size():
		diff_btns[i].modulate = Color.WHITE if i == Game.settings.difficulty else Color(0.6, 0.6, 0.6)


func _slider(v: VBoxContainer, label: String, key: String) -> void:
	v.add_child(UI.label(label, 20))
	var s := HSlider.new()
	s.min_value = 0; s.max_value = 1; s.step = 0.05; s.value = Game.settings[key]
	s.custom_minimum_size = Vector2(600, 40)
	s.value_changed.connect(func(x): Game.settings[key] = x; Game.apply_settings())
	s.drag_ended.connect(func(_c): Game.save_data(); Sfx.play("click"))
	v.add_child(s)


func _toggle(v: VBoxContainer, label: String, key: String) -> void:
	var b := CheckButton.new()
	b.text = label
	b.button_pressed = Game.settings[key]
	b.add_theme_font_override("font", UI.BODY_FONT)
	b.add_theme_font_size_override("font_size", 20)
	b.toggled.connect(func(on): Game.settings[key] = on; Game.save_data())
	v.add_child(b)


## voltar (botão do celular ou Esc): guarda as opções e volta ao menu
func voltar() -> void:
	Game.save_data()
	Game.goto("menu")
