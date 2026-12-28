extends Node
## Apresentação 3D dos personagens: estúdio de luz próprio, giro 360° com o dedo,
## zoom (pinça ou botões), câmera de detalhes e demonstração animada dos golpes.
## 5.10.54 (pedido do Sanka em 28/12): fundo com o mundo do lutador, botões neon como o menu,
## faixa de retratos para tocar, entrada animada e informações em abas (História, Estilo, Golpes).

var args := {}
var idx := 0
var f: Fighter
var world: Node3D
var cam: Camera3D
var key: SpotLight3D
var fill: OmniLight3D
var rim: SpotLight3D
var ring_mat: StandardMaterial3D
var env: Environment
var info_panel: PanelContainer
var demo_btn: Button
var plat: MeshInstance3D
var fundo_a: TextureRect           # fundo atual (mundo do lutador)
var fundo_b: TextureRect           # fundo que está saindo (troca suave)
var fundo_tw: Tween
var nome_lb: Label
var titulo_lb: Label
var mundo_lb: Label
var bordao_lb: Label
var voz_id := ""                   # quem está falando: a fala para quando troca de lutador
var conta_lb: Label
var nome_box: VBoxContainer
var abas: Array[Button] = []
var aba := 0                       # 0 história, 1 estilo, 2 golpes
var conteudo: VBoxContainer
var conteudo_sc: ScrollContainer
var faixa: ScrollContainer
var faixa_box: HBoxContainer
var retratos: Array[Button] = []
var zoom_btn: Button
var zoom_i := 0
var clarao: ColorRect
const ZOOMS := ["corpo", "rosto", "roupa", "botas"]
const ZOOM_NOME := {"corpo": "CORPO", "rosto": "ROSTO", "roupa": "ROUPA", "botas": "BOTAS"}
const ABAS := ["HISTÓRIA", "ESTILO", "GOLPES"]
const FUNDO_PADRAO := "res://assets/telas/escolha_fundo.jpg"

var yaw := 0.0
var pitch := 8.0
var dist := 4.3
var target_h := 1.05
var t_yaw := 0.0
var t_pitch := 8.0
var t_dist := 4.3
var t_target_h := 1.05
var idle_t := 0.0
var demo := true
var demo_t := 0.0
var demo_step := 0
var touches := {}
var pinch_d := 0.0
var dragging := false
var char_scale := 1.0

const DEMO := ["guard", "p1", "p2", "hp", "k1", "k2", "lk", "projectile", "sweep", "spin", "dash", "victory"]
const FOCUS := {
	"corpo": [1.02, 6.3, 8.0],
	"rosto": [1.88, 1.35, 4.0],
	"roupa": [1.3, 2.2, 6.0],
	"botas": [0.35, 1.9, 14.0],
}


func _ready() -> void:
	idx = int(args.get("index", 0))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="):   # para testes: abre direto num lutador
			idx = maxi(0, CharDB.ROSTER.find(a.split("=")[1]))
	_build_studio()
	_build_ui()
	_show(idx)
	Sfx.music("music_menu")


func _build_studio() -> void:
	world = Node3D.new(); add_child(world)
	env = Environment.new()
	# o fundo é a imagem do mundo do lutador, desenhada atrás do 3D (camada -1)
	env.background_mode = Environment.BG_CANVAS
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.45, 0.4)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = Game.settings.get("graphics", "normal") != "leve"
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.1
	var we := WorldEnvironment.new(); we.environment = env; world.add_child(we)
	# plataforma giratória com anel de luz (menor, para caber inteira na tela)
	plat = MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 0.95; cm.bottom_radius = 1.03; cm.height = 0.12; cm.radial_segments = 48
	var plm := StandardMaterial3D.new(); plm.albedo_color = Color(0.10, 0.07, 0.12); plm.roughness = 0.25; plm.metallic = 0.6
	plat.mesh = cm; plat.material_override = plm; plat.position.y = 0.06
	world.add_child(plat)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 0.98; tm.outer_radius = 1.03; tm.rings = 64
	ring_mat = StandardMaterial3D.new(); ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = UI.ORANGE
	ring.mesh = tm; ring.material_override = ring_mat; ring.position.y = 0.12
	plat.add_child(ring); ring.position.y = 0.06
	# luz de estúdio: principal (quente), preenchimento (fria) e recorte (cor do personagem)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 30, 0); sun.light_energy = 1.3; sun.light_color = Color(1.0, 0.92, 0.82)
	sun.shadow_enabled = Game.settings.get("graphics", "normal") != "leve"
	world.add_child(sun)
	key = SpotLight3D.new()
	key.position = Vector3(1.5, 4.2, 2.0); key.light_energy = 2.0; key.spot_range = 12; key.spot_angle = 30
	key.light_color = Color(1.0, 0.85, 0.65)
	world.add_child(key); key.look_at_from_position(key.position, Vector3(0, 0.5, 0), Vector3.UP)
	fill = OmniLight3D.new()
	fill.position = Vector3(-3.0, 1.6, 2.2); fill.light_energy = 1.4; fill.omni_range = 9; fill.light_color = Color(0.6, 0.75, 1.0)
	world.add_child(fill)
	rim = SpotLight3D.new()
	rim.position = Vector3(-1.2, 2.8, -2.8); rim.light_energy = 4.0; rim.spot_range = 10; rim.spot_angle = 35
	world.add_child(rim); rim.look_at_from_position(rim.position, Vector3(0, 1.2, 0), Vector3.UP)
	cam = Camera3D.new(); cam.fov = 38; world.add_child(cam); cam.current = true
	cam.h_offset = 0.8
	# fundo: duas imagens para trocar de mundo com suavidade, e um véu escuro por cima
	var atras := CanvasLayer.new(); atras.layer = -1; add_child(atras)
	var base := ColorRect.new(); base.color = Color(0.03, 0.02, 0.05); UI.full_rect(base); atras.add_child(base)
	fundo_b = _nova_fundo(); atras.add_child(fundo_b)
	fundo_a = _nova_fundo(); atras.add_child(fundo_a)
	var veu := TextureRect.new(); UI.full_rect(veu); veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.01, 0.06, 0.25)); g.set_color(1, Color(0.02, 0.01, 0.06, 0.88))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.3, 0.45); gt.fill_to = Vector2(1.1, 1.1); gt.width = 256; gt.height = 256
	veu.texture = gt; veu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; veu.stretch_mode = TextureRect.STRETCH_SCALE
	atras.add_child(veu)


func _nova_fundo() -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# um pouco maior que a tela, para o fundo andar devagar sem mostrar a borda
	t.anchor_right = 1.0; t.anchor_bottom = 1.0
	t.offset_left = -60; t.offset_right = 60; t.offset_top = -20; t.offset_bottom = 20
	t.modulate = Color(0.78, 0.74, 0.82, 0.0)
	return t


## o mundo do lutador: o primeiro mundo da história em que ele é o chefe
static func mundo_de(id: String) -> Dictionary:
	for w in StoryDB.WORLDS:
		if String(w.get("boss", "")) == id:
			var arena := String(w.get("arena", ""))
			var path := "res://assets/mundos/%s_far.jpg" % arena
			if not ResourceLoader.exists(path):
				path = "res://assets/mundos/%s_far.png" % arena
			if ResourceLoader.exists(path):
				return {"nome": String(w.get("name", "")), "img": path}
	return {"nome": "", "img": FUNDO_PADRAO}


func _build_ui() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(root)
	clarao = ColorRect.new(); clarao.color = Color(1, 1, 1, 0); UI.full_rect(clarao); clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(clarao)
	var rosa := Color(1.0, 0.20, 0.62); var roxo := Color(0.52, 0.20, 0.98)
	var ciano := Color(0.10, 0.86, 0.98); var azul := Color(0.12, 0.34, 0.98)
	var laranja := Color(1.0, 0.62, 0.08); var vermelho := Color(0.98, 0.14, 0.22)
	# Voltar no alto, como o SAIR do menu
	var voltar := BotaoNeon.novo("◀ VOLTAR", "", Color(1.0, 0.25, 0.35), Color(0.75, 0.1, 0.5), false, 26)
	voltar.name = "Voltar"
	voltar.position = Vector2(20, 16); voltar.size = Vector2(190, 60)
	voltar.pressed.connect(func(): Game.goto("menu"))
	root.add_child(voltar)
	# nome, título e mundo do lutador (entram deslizando)
	nome_box = VBoxContainer.new(); nome_box.name = "Nome"
	nome_box.position = Vector2(26, 84); nome_box.size = Vector2(700, 150)
	nome_box.add_theme_constant_override("separation", -4)
	nome_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(nome_box)
	conta_lb = _letra_neon("", 22, Color(1, 0.85, 0.5)); nome_box.add_child(conta_lb)
	nome_lb = _letra_neon("", 58, Color.WHITE); nome_box.add_child(nome_lb)
	titulo_lb = _letra_neon("", 26, Color.WHITE); nome_box.add_child(titulo_lb)
	mundo_lb = UI.label("", 22, Color(0.8, 0.95, 1.0)); nome_box.add_child(mundo_lb)
	bordao_lb = UI.label("", 24, Color(1.0, 0.92, 0.55)); nome_box.add_child(bordao_lb)
	# painel da direita com abas
	info_panel = PanelContainer.new(); info_panel.name = "Painel"
	var sb := UI.box_style(Color(0.05, 0.02, 0.10, 0.78), Color(1.0, 0.35, 0.75), 16, 3)
	sb.content_margin_left = 14; sb.content_margin_right = 12; sb.content_margin_top = 10; sb.content_margin_bottom = 10
	sb.shadow_color = Color(1.0, 0.2, 0.7, 0.25); sb.shadow_size = 10
	info_panel.add_theme_stylebox_override("panel", sb)
	info_panel.anchor_left = 0.585; info_panel.anchor_right = 1.0; info_panel.anchor_bottom = 1.0
	info_panel.offset_left = 0; info_panel.offset_top = 14; info_panel.offset_right = -14; info_panel.offset_bottom = -212
	root.add_child(info_panel)
	var pv := VBoxContainer.new(); pv.add_theme_constant_override("separation", 8); info_panel.add_child(pv)
	var linha_abas := HBoxContainer.new(); linha_abas.name = "Abas"; linha_abas.add_theme_constant_override("separation", 6)
	pv.add_child(linha_abas)
	for i in ABAS.size():
		var b := Button.new(); b.text = ABAS[i]; b.name = "Aba%d" % i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 52
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", BotaoNeon.FONTE); b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(func(): Sfx.play("click"); _mostra_aba(i))
		linha_abas.add_child(b); abas.append(b)
	conteudo_sc = ScrollContainer.new(); conteudo_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	conteudo_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(conteudo_sc)
	conteudo = VBoxContainer.new(); conteudo.name = "Conteudo"
	conteudo.add_theme_constant_override("separation", 8); conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conteudo_sc.add_child(conteudo)
	# botões da câmera e da demonstração, embaixo do painel
	var bar := HBoxContainer.new(); bar.name = "Botoes"
	bar.anchor_left = 0.585; bar.anchor_right = 1.0; bar.anchor_top = 1.0; bar.anchor_bottom = 1.0
	bar.offset_left = 0; bar.offset_right = -14; bar.offset_top = -200; bar.offset_bottom = -138
	bar.add_theme_constant_override("separation", 8)
	root.add_child(bar)
	var mk := func(t: String, a: Color, b: Color, w: float, cb: Callable) -> Button:
		var n := BotaoNeon.novo(t, "", a, b, false, 34 if t.length() == 1 else 22)
		n.custom_minimum_size = Vector2(w, 62); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.pressed.connect(cb); bar.add_child(n); return n
	zoom_btn = mk.call("CORPO", ciano, azul, 120, func():
		zoom_i = (zoom_i + 1) % ZOOMS.size(); _focus(ZOOMS[zoom_i]))
	mk.call("+", laranja, vermelho, 60, func(): t_dist = clampf(t_dist * 0.8, 1.0, 6.0); idle_t = 0)
	mk.call("−", laranja, vermelho, 60, func(): t_dist = clampf(t_dist * 1.25, 1.0, 6.0); idle_t = 0)
	demo_btn = mk.call("GOLPES: ON", rosa, roxo, 150, func():
		demo = not demo; demo_btn.text = "GOLPES: ON" if demo else "GOLPES: OFF"
		if not demo: f.set_state("victory"))
	if ResourceLoader.exists("res://scripts/screens/vitrine.gd"):   # tela de demonstração dos poderes (outra tarefa)
		mk.call("VER PODERES", Color(1.0, 0.80, 0.20), Color(0.80, 0.16, 0.85), 150, func(): Game.goto("poderes", {"index": idx}))
	# faixa de retratos dos lutadores, para tocar e escolher
	var fx := HBoxContainer.new(); fx.name = "Faixa"
	fx.anchor_right = 1.0; fx.anchor_top = 1.0; fx.anchor_bottom = 1.0
	fx.offset_left = 14; fx.offset_right = -14; fx.offset_top = -126; fx.offset_bottom = -12
	fx.add_theme_constant_override("separation", 8)
	root.add_child(fx)
	var seta := func(t: String, passo: int) -> void:
		var b := BotaoNeon.novo(t, "", rosa, roxo, false, 28)
		b.name = "Seta%d" % passo
		b.custom_minimum_size = Vector2(70, 0); b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _show((idx + passo + CharDB.ROSTER.size()) % CharDB.ROSTER.size()))
		fx.add_child(b)
	seta.call("◀", -1)
	faixa = ScrollContainer.new(); faixa.name = "Retratos"
	faixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	faixa.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	faixa.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	faixa.scroll_deadzone = 12   # arrastar o dedo rola a faixa sem escolher sem querer
	fx.add_child(faixa)
	faixa_box = HBoxContainer.new(); faixa_box.add_theme_constant_override("separation", 8)
	faixa_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	faixa.add_child(faixa_box)
	for i in CharDB.ROSTER.size():
		var b := _retrato(String(CharDB.ROSTER[i]))
		b.pressed.connect(func():
			if i != idx:
				_show(i))
		faixa_box.add_child(b); retratos.append(b)
	seta.call("▶", 1)


## bordão escrito do lutador (o mesmo do cartão da apresentação da luta)
static func bordao(id: String) -> String:
	var sc: Script = load("res://scripts/fight.gd")
	var m: Dictionary = sc.get_script_constant_map()
	return String((m.get("BORDOES", {}) as Dictionary).get(id, ""))


func _letra_neon(t: String, tam: int, cor: Color) -> Label:
	var l := UI.label(t, tam, cor)
	l.add_theme_font_override("font", BotaoNeon.FONTE)
	l.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.22, 0.95))
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 3); l.add_theme_constant_override("shadow_offset_y", 4)
	return l


func _retrato(id: String) -> Button:
	var b := Button.new(); b.name = id
	b.custom_minimum_size = Vector2(102, 102)
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	b.tooltip_text = CharDB.get_char(id).name
	var vazio := StyleBoxFlat.new(); vazio.bg_color = Color(0.06, 0.03, 0.10, 0.85)
	vazio.set_corner_radius_all(10)
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, vazio)
	var path := "res://assets/img/portrait_%s.png" % id
	if ResourceLoader.exists(path):
		var tr := UI.image(load(path), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
		tr.name = "Foto"
		tr.position = Vector2(2, 2); tr.size = Vector2(98, 124)   # mostra a parte de cima: a cabeça não corta
		b.add_child(tr)
	else:
		b.text = CharDB.get_char(id).name.substr(0, 3)
	var borda := Panel.new(); borda.name = "Borda"; UI.full_rect(borda); borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(borda)
	b.pressed.connect(func(): Sfx.play("click"))
	return b


func _marca_retratos() -> void:
	var col: Color = CharDB.get_char(CharDB.ROSTER[idx]).color
	for i in retratos.size():
		var b := retratos[i]
		var sel := i == idx
		var sb := StyleBoxFlat.new(); sb.draw_center = false; sb.set_corner_radius_all(10)
		sb.set_border_width_all(5 if sel else 2)
		sb.border_color = col.lightened(0.35) if sel else Color(0.55, 0.35, 0.75, 0.8)
		if sel:
			sb.shadow_color = Color(col.r, col.g, col.b, 0.6); sb.shadow_size = 8
		(b.get_node("Borda") as Panel).add_theme_stylebox_override("panel", sb)
		b.modulate = Color.WHITE if sel else Color(0.72, 0.72, 0.78)
	# rola a faixa para deixar o escolhido no meio
	await get_tree().process_frame
	if not is_instance_valid(faixa):
		return
	var alvo := retratos[idx].position.x + retratos[idx].size.x * 0.5 - faixa.size.x * 0.5
	var maxs := maxf(0.0, faixa_box.size.x - faixa.size.x)
	var tw := faixa.create_tween()
	tw.tween_property(faixa, "scroll_horizontal", int(clampf(alvo, 0.0, maxs)), 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _mostra_aba(i: int) -> void:
	aba = i
	for k in abas.size():
		var sel := k == aba
		var sb := StyleBoxFlat.new(); sb.set_corner_radius_all(10)
		sb.bg_color = Color(1.0, 0.25, 0.65, 0.9) if sel else Color(0.15, 0.06, 0.25, 0.85)
		sb.border_color = Color(1.0, 0.75, 0.95) if sel else Color(0.55, 0.30, 0.85)
		sb.set_border_width_all(2)
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			abas[k].add_theme_stylebox_override(st, sb)
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			abas[k].add_theme_color_override(c, Color.WHITE if sel else Color(0.85, 0.78, 0.95))
	for c in conteudo.get_children():
		c.queue_free()
	var id: String = CharDB.ROSTER[idx]
	var d := CharDB.get_char(id)
	var col: Color = d.color
	var txt := func(t: String, tam: int, cor: Color) -> void:
		var l := UI.label(t, tam, cor); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(380, 0); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		conteudo.add_child(l)
	match aba:
		0:
			txt.call(d.bio, 27, UI.CREAM)
		1:
			txt.call(d.style, 27, UI.CREAM)
			var cdt := CombatData.get_for(id)
			txt.call("Tipo de lutador: %s" % cdt.label, 25, col.lightened(0.5))
			txt.call(String(cdt.desc), 23, Color(0.7, 0.95, 1.0))
		2:
			for mv in ClanSuperPowerSystem.move_list(id):
				txt.call("%s  %s" % [mv[0], mv[1]], 22, UI.CREAM)
	conteudo_sc.scroll_vertical = 0
	conteudo.modulate.a = 0.0
	conteudo.create_tween().tween_property(conteudo, "modulate:a", 1.0, 0.2)


func _show(i: int) -> void:
	idx = i
	var id: String = CharDB.ROSTER[i]
	if f:
		f.queue_free()
	f = Fighter.new(); world.add_child(f); f.setup(id)
	f.pos = Vector2(0, 0.12); f.facing = 1
	f.set_state("victory")
	char_scale = 1.0
	var d := CharDB.get_char(id)
	var col: Color = d.color
	rim.light_color = col.lightened(0.35)
	ring_mat.albedo_color = col.lightened(0.2)
	# a fala de entrada dele (a mesma da apresentação da luta); quem ainda falava se cala
	if voz_id != "" and Sfx.voice_players.has(voz_id):
		(Sfx.voice_players[voz_id] as AudioStreamPlayer).stop()
	voz_id = id
	Sfx.play(d.get("voice", "meow"), 1.0, 0.35)
	create_tween().tween_callback(func():
		if idx == i:
			Sfx.voice(id, "entrada", 1.0, true)).set_delay(0.3)   # o tween some junto com a tela
	demo_step = 0; demo_t = 0
	t_yaw = 0; yaw = -40.0
	zoom_i = 0
	_focus("corpo")
	conta_lb.text = "%d / %d" % [i + 1, CharDB.ROSTER.size()]
	nome_lb.text = String(d.name).to_upper()
	nome_lb.add_theme_color_override("font_outline_color", col.darkened(0.55))
	titulo_lb.text = d.title
	titulo_lb.add_theme_color_override("font_color", col.lightened(0.6))
	var m := mundo_de(id)
	mundo_lb.text = ("Mundo: " + String(m.nome)) if String(m.nome) != "" else ""
	_troca_fundo(String(m.img))
	var b := bordao(id)
	bordao_lb.text = ("“%s”" % b) if b != "" else ""
	_mostra_aba(aba)
	_marca_retratos()
	_entrada()


## entrada: clarão, lutador crescendo na plataforma, nome deslizando e luz forte que acalma
func _entrada() -> void:
	clarao.color.a = 0.35
	var tw := create_tween().set_parallel()
	tw.tween_property(clarao, "color:a", 0.0, 0.35)
	f.scale = Vector3.ONE * 0.8
	tw.tween_property(f, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	key.light_energy = 7.0
	tw.tween_property(key, "light_energy", 2.0, 0.6)
	plat.scale = Vector3.ONE * 1.12
	tw.tween_property(plat, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	nome_box.position.x = -50.0
	tw.tween_property(nome_box, "position:x", 26.0, 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	var k := 0.0
	for l in [conta_lb, nome_lb, titulo_lb, mundo_lb, bordao_lb]:
		l.modulate.a = 0.0
		tw.tween_property(l, "modulate:a", 1.0, 0.25).set_delay(k)
		k += 0.08


func _troca_fundo(path: String) -> void:
	var tex: Texture2D = load(path)
	if fundo_a.texture == tex:
		return
	if fundo_tw:
		fundo_tw.kill()
	# o atual vira o que sai; o novo entra por cima com um leve zoom
	var sai := fundo_a; fundo_a = fundo_b; fundo_b = sai
	fundo_a.texture = tex
	fundo_a.get_parent().move_child(fundo_a, fundo_b.get_index() + 1)
	fundo_a.modulate.a = 0.0
	fundo_a.offset_left = -60; fundo_a.offset_right = 60
	fundo_tw = create_tween()
	fundo_tw.tween_property(fundo_a, "modulate:a", 1.0, 0.45)
	fundo_tw.parallel().tween_property(fundo_b, "modulate:a", 0.0, 0.45)
	# depois o fundo anda bem devagar de um lado para o outro
	fundo_tw.tween_callback(func():
		var r := fundo_a.create_tween().set_loops()
		r.tween_property(fundo_a, "offset_left", -120.0, 9.0).set_trans(Tween.TRANS_SINE)
		r.parallel().tween_property(fundo_a, "offset_right", 0.0, 9.0).set_trans(Tween.TRANS_SINE)
		r.tween_property(fundo_a, "offset_left", 0.0, 9.0).set_trans(Tween.TRANS_SINE)
		r.parallel().tween_property(fundo_a, "offset_right", 120.0, 9.0).set_trans(Tween.TRANS_SINE))


func _focus(nm: String) -> void:
	var p: Array = FOCUS[nm]
	t_target_h = float(p[0]) * (char_scale if nm != "botas" else 1.0)
	t_dist = p[1]; t_pitch = p[2]
	idle_t = 0
	if nm == "rosto":
		t_yaw = 0
	if zoom_btn:
		zoom_btn.text = ZOOM_NOME[nm]
		zoom_i = ZOOMS.find(nm)


func _demo(delta: float) -> void:
	demo_t += delta
	if demo_t < 1.5:
		return
	demo_t = 0
	demo_step = (demo_step + 1) % DEMO.size()
	var mv: String = DEMO[demo_step]
	f.pos = Vector2(0, 0.12); f.vel = Vector2.ZERO
	f.energy = 100
	match mv:
		"guard": f.set_state("idle")
		"victory": f.set_state("victory")
		"p1", "p2", "hp", "k1", "k2", "lk": f._start_attack(mv)
		_: f._start_special(mv)


func _exit_tree() -> void:
	if voz_id != "" and Sfx.voice_players.has(voz_id):
		(Sfx.voice_players[voz_id] as AudioStreamPlayer).stop()


func _process(delta: float) -> void:
	if f:
		f.inp.clear_presses()
		if demo:
			_demo(delta)
		f.step(delta)
		f.pos.x = 0; f.pos.y = maxf(f.pos.y, 0.12)
		f.position = Vector3(0, f.pos.y, 0)
		if not f.model.is_sprite:
			f.model.rotation_degrees.y = f.spin_angle
	idle_t += delta
	var flat: bool = f != null and f.model.is_sprite
	if flat:
		t_yaw = 0.0
	elif idle_t > 3.0 and not dragging:
		t_yaw += delta * 14.0
	yaw = lerpf(yaw, t_yaw, 1.0 - exp(-6.0 * delta))
	pitch = lerpf(pitch, t_pitch, 1.0 - exp(-6.0 * delta))
	dist = lerpf(dist, t_dist, 1.0 - exp(-5.0 * delta))
	target_h = lerpf(target_h, t_target_h, 1.0 - exp(-5.0 * delta))
	var y := deg_to_rad(yaw); var p := deg_to_rad(pitch)
	var tgt := Vector3(0, target_h, 0)
	cam.position = tgt + Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p)) * dist
	cam.look_at(tgt, Vector3.UP)
	cam.h_offset = 0.62 * clampf(dist / 5.0, 0.2, 1.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			touches[e.index] = e.position
		else:
			touches.erase(e.index)
		dragging = touches.size() > 0
		pinch_d = _pinch()
		idle_t = 0
	elif e is InputEventScreenDrag:
		touches[e.index] = e.position
		if touches.size() >= 2:
			var d := _pinch()
			if pinch_d > 0 and d > 0:
				t_dist = clampf(t_dist * pinch_d / d, 1.0, 6.0)
			pinch_d = d
		else:
			t_yaw -= e.relative.x * 0.35
			t_pitch = clampf(t_pitch + e.relative.y * 0.15, -5.0, 40.0)
		idle_t = 0
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: t_dist = clampf(t_dist * 0.9, 1.0, 6.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: t_dist = clampf(t_dist * 1.1, 1.0, 6.0)


func _pinch() -> float:
	if touches.size() < 2:
		return 0.0
	var k := touches.keys()
	return (touches[k[0]] as Vector2).distance_to(touches[k[1]])
