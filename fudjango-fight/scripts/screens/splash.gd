extends Node
## Tela de abertura em estilo arcade: o título entra com impacto, os cenários dos países se revezam
## e os lutadores entram um por um. Toque para começar.

const STAGES := [["china", "CHINA ANTIGA"], ["japao", "JAPÃO FEUDAL"], ["brasil", "BRASIL COLONIAL"],
	["eua", "VELHO OESTE"], ["canada", "CANADÁ SELVAGEM"], ["alemanha", "ALEMANHA MEDIEVAL"]]
const FEATURED := ["fujango", "barolo", "curumim", "leo", "mathias", "roqueiro", "jurema", "galobravo", "gorila", "touro"]
const SLOT := 4.2   # segundos por cenário

var args := {}
var t := 0.0
var ready_to_go := false
var saiu := false
var t0_ms := 0
var root: Control
var bg_a: Control      # cenário atual (fundo + meio)
var bg_b: Control      # próximo cenário (aparece por cima)
var fighter: TextureRect
var fname: Label
var fplace: Label
var title_box: Control
var flash: ColorRect
var blink: Label
var slot_i := -1
var shake := 0.0


func _ready() -> void:
	var layer := CanvasLayer.new(); add_child(layer)
	root = Control.new(); UI.full_rect(root); layer.add_child(root)
	var black := ColorRect.new(); black.color = Color.BLACK; UI.full_rect(black); root.add_child(black)
	bg_a = _stage_layer(STAGES[0][0]); root.add_child(bg_a)
	bg_b = _stage_layer(STAGES[1][0]); bg_b.modulate.a = 0.0; root.add_child(bg_b)
	# faixa escura embaixo para o texto
	var shade := ColorRect.new(); shade.color = Color(0, 0, 0, 0.0); UI.full_rect(shade); root.add_child(shade)
	var grad := TextureRect.new(); UI.full_rect(grad); grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gt := GradientTexture2D.new(); var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0)); g.set_color(1, Color(0, 0, 0, 0.75))
	gt.gradient = g; gt.fill_from = Vector2(0, 0.45); gt.fill_to = Vector2(0, 1)
	grad.texture = gt; grad.stretch_mode = TextureRect.STRETCH_SCALE; root.add_child(grad)
	# lutador em destaque (lado direito)
	fighter = TextureRect.new()
	fighter.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; fighter.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fighter.anchor_left = 0.52; fighter.anchor_right = 1.0; fighter.anchor_top = 0.06; fighter.anchor_bottom = 1.0
	root.add_child(fighter)
	fname = UI.label("", 54, UI.CREAM, true, 14); fplace = UI.label("", 26, Color(1, 0.85, 0.4), false, 8)
	for l in [fname, fplace]:
		l.anchor_left = 0.52; l.anchor_right = 0.98; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		root.add_child(l)
	fname.anchor_top = 0.80; fplace.anchor_top = 0.895
	# título (lado esquerdo)
	title_box = Control.new(); title_box.anchor_left = 0.02; title_box.anchor_right = 0.58; title_box.anchor_top = 0.08; title_box.anchor_bottom = 0.62
	root.add_child(title_box)
	var v := VBoxContainer.new(); UI.full_rect(v); v.alignment = BoxContainer.ALIGNMENT_CENTER; title_box.add_child(v)
	var t1 := UI.label("FUDJANGO", 124, UI.ORANGE, true, 24)
	var t2 := UI.label("FIGHT", 104, UI.RED, true, 22)
	var t3 := UI.label("O DESAFIO DOS GUERREIROS", 32, UI.CREAM, false, 10)
	for l in [t1, t2, t3]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	blink = UI.label("TOQUE PARA COMEÇAR", 40, Color(1, 0.92, 0.5), true, 12)
	blink.anchor_left = 0.02; blink.anchor_right = 0.58; blink.anchor_top = 0.76; blink.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(blink)
	var ver := UI.label("v" + str(ProjectSettings.get_setting("application/config/version")), 18, Color(1, 1, 1, 0.5), false, 4)
	ver.anchor_left = 0.01; ver.anchor_top = 0.95; root.add_child(ver)
	flash = ColorRect.new(); flash.color = Color(1, 0.95, 0.8, 0.0); UI.full_rect(flash); flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(flash)
	# entrada do título: começa gigante e "bate" na tela
	title_box.pivot_offset = Vector2(500, 260)
	title_box.scale = Vector2(3.2, 3.2); title_box.modulate.a = 0.0
	blink.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_interval(0.25)
	tw.tween_property(title_box, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(title_box, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): flash.color.a = 0.9; shake = 0.45; Sfx.play("punch", 0.7); Sfx.play("bell", 1.0, 0.6))
	tw.tween_property(flash, "color:a", 0.0, 0.4)
	tw.tween_property(blink, "modulate:a", 1.0, 0.3)
	Sfx.music("music_title")
	_next_slot()
	UI.tap_catcher(root, _comecar)
	t0_ms = Time.get_ticks_msec()


## camada de cenário: fundo pintado + construções, um pouco maior que a tela para a câmera passear
func _stage_layer(id: String) -> Control:
	var c := Control.new(); UI.full_rect(c); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part in ["far", "mid"]:
		var path := "res://assets/arenas/%s_%s.png" % [id, part]
		if not ResourceLoader.exists(path):
			continue
		var tr := TextureRect.new(); tr.texture = load(path)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if part == "far":
			tr.anchor_left = -0.12; tr.anchor_right = 1.12; tr.anchor_top = -0.1; tr.anchor_bottom = 1.0
		else:
			tr.anchor_left = -0.2; tr.anchor_right = 1.2; tr.anchor_top = 0.38; tr.anchor_bottom = 1.02
		tr.set_meta("part", part)
		c.add_child(tr)
	return c


func _next_slot() -> void:
	slot_i += 1
	var st: Array = STAGES[slot_i % STAGES.size()]
	if slot_i > 0:
		# troca de cenário com dissolver
		var old := bg_a
		bg_a = bg_b
		var tw := create_tween()
		tw.tween_property(bg_a, "modulate:a", 1.0, 0.7)
		tw.tween_callback(func():
			old.queue_free()
			bg_b = _stage_layer(STAGES[(slot_i + 1) % STAGES.size()][0]); bg_b.modulate.a = 0.0
			root.add_child(bg_b); root.move_child(bg_b, 2))
	# lutador entra deslizando
	var id: String = FEATURED[slot_i % FEATURED.size()]
	var ci: Dictionary = CharDB.get_char(id)
	var sp := "res://assets/sprites/%s.png" % id
	if ResourceLoader.exists(sp):
		fighter.texture = load(sp)
		fighter.flip_h = int(ci.get("face", 1)) == 1   # sempre olhando para o título
	fname.text = String(ci.get("name", id)).to_upper()
	fplace.text = "LUTA NO " + st[1] if not st[1].begins_with("CHINA") and not st[1].begins_with("ALEMANHA") else "LUTA NA " + st[1]
	fighter.modulate.a = 0.0; fname.modulate.a = 0.0; fplace.modulate.a = 0.0
	_slide(260.0)
	var tw2 := create_tween()
	tw2.tween_interval(0.35)
	tw2.tween_property(fighter, "modulate:a", 1.0, 0.2)
	tw2.parallel().tween_method(_slide, 260.0, 0.0, 0.35).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw2.tween_property(fname, "modulate:a", 1.0, 0.2)
	tw2.tween_property(fplace, "modulate:a", 1.0, 0.2)
	tw2.tween_interval(SLOT - 1.5)
	tw2.tween_property(fighter, "modulate:a", 0.0, 0.25)
	tw2.parallel().tween_property(fname, "modulate:a", 0.0, 0.25)
	tw2.parallel().tween_property(fplace, "modulate:a", 0.0, 0.25)
	tw2.tween_callback(_next_slot)


## desliza o lutador sem perder a âncora do lado direito
func _slide(dx: float) -> void:
	fighter.offset_left = dx; fighter.offset_right = dx


func _process(delta: float) -> void:
	t += delta
	blink.scale = Vector2.ONE * (1.0 + 0.04 * sin(t * 5.0))
	blink.pivot_offset = blink.size * 0.5
	if ready_to_go:
		blink.modulate.a = 0.6 + 0.4 * sin(t * 5.0)
	# câmera passeando devagar pelo cenário (camadas em velocidades diferentes)
	var local := fmod(t, SLOT) / SLOT
	for layer in [bg_a, bg_b]:
		if not is_instance_valid(layer):
			continue
		for tr in layer.get_children():
			var k := 70.0 if tr.get_meta("part", "") == "mid" else 30.0
			tr.position.x = -k * local + k * 0.5
	if shake > 0.0:
		shake = maxf(shake - delta, 0.0)
		root.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 18.0 * shake
	else:
		root.position = Vector2.ZERO


func _input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed) or (e is InputEventMouseButton and e.pressed):
		_comecar()


## toque em qualquer lugar (vale depois de meio segundo de relógio de verdade,
## mesmo que o celular esteja lento carregando as imagens)
func _comecar() -> void:
	if saiu or Time.get_ticks_msec() - t0_ms < 500:
		return
	saiu = true
	ready_to_go = true
	Sfx.play("click")
	Game.goto("menu" if Game.progress.get("trailer_seen", false) else "trailer")
