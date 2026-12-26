class_name UI
## Ajudantes de interface com a identidade visual do jogo
## (couro, laranja do sol do sertão, vermelho do lenço do Fudjango).

const TITLE_FONT := preload("res://assets/fonts/Rye-Regular.ttf")
const BODY_FONT := preload("res://assets/fonts/LilitaOne-Regular.ttf")
const ORANGE := Color(1.0, 0.62, 0.12)
const RED := Color(0.85, 0.1, 0.06)
const LEATHER := Color(0.32, 0.17, 0.07)
const CREAM := Color(1.0, 0.94, 0.8)
## menor letra dos menus: abaixo disso fica difícil de ler no celular
const MIN_LETRA := 22


static func label(text: String, size := 28, color := CREAM, title := false, outline := 8) -> Label:
	size = maxi(size, MIN_LETRA)
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", TITLE_FONT if title else BODY_FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.01))
	l.add_theme_constant_override("outline_size", outline)
	return l


static func box_style(bg: Color, border: Color, radius := 18, bw := 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22; sb.content_margin_right = 22
	sb.content_margin_top = 10; sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	return sb


static func button(text: String, size := 30, min_w := 340.0, accent := ORANGE) -> Button:
	size = maxi(size, MIN_LETRA)
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, size * 1.9)
	b.add_theme_font_override("font", BODY_FONT)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.5))
	b.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.01))
	b.add_theme_constant_override("outline_size", 6)
	b.add_theme_stylebox_override("normal", box_style(Color(LEATHER, 0.92), accent))
	b.add_theme_stylebox_override("hover", box_style(Color(0.45, 0.24, 0.1, 0.95), Color(1, 0.85, 0.3)))
	b.add_theme_stylebox_override("pressed", box_style(Color(0.6, 0.3, 0.08, 0.95), Color(1, 0.95, 0.5)))
	b.add_theme_stylebox_override("focus", box_style(Color(LEATHER, 0.92), Color(1, 0.85, 0.3)))
	b.add_theme_stylebox_override("disabled", box_style(Color(0.2, 0.15, 0.1, 0.7), Color(0.4, 0.35, 0.3)))
	b.pressed.connect(func(): Sfx.play("click"))
	return b


static func panel(bg := Color(0.12, 0.06, 0.02, 0.88), border := ORANGE) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box_style(bg, border, 22, 4))
	return p


## Área invisível do tamanho da tela que responde a um toque em qualquer lugar.
## Usada nas telas de "toque para continuar": funciona com dedo, mouse e caneta.
static func tap_catcher(parent: Node, cb: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	var vazio := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(st, vazio)
	full_rect(b)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


## botão "◀ Voltar" fixo no canto de cima, à direita: sempre à vista, mesmo com a lista rolada
static func back_button(parent: Node, cb: Callable, text := "◀ Voltar") -> Button:
	var b := button(text, 26, 200)
	b.anchor_left = 1.0; b.anchor_right = 1.0
	b.offset_left = -236; b.offset_right = -16; b.offset_top = 16; b.offset_bottom = 82
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


## botão com moldura de madeira ou ouro (assets/telas/, gerado por tools/make_telas.py)
static func tex_style(tex: Texture2D, borda := 34, fora := 14.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.set_texture_margin_all(borda)
	sb.set_expand_margin_all(fora)   # a sombra e o brilho ficam para fora do botão
	sb.set_content_margin_all(4)
	return sb


static func wood_button(text: String, size := 26, ouro := false) -> Button:
	var b := button(text, size, 0)
	var normal := tex_style(preload("res://assets/telas/botao_ouro.png") if ouro else preload("res://assets/telas/botao.png"))
	var toque := tex_style(preload("res://assets/telas/botao_toque.png"))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", normal if ouro else toque)
	b.add_theme_stylebox_override("pressed", toque)
	return b


## imagem que ocupa o retângulo sem deformar e sem pegar toque
static func image(tex: Texture2D, modo := TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = modo
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func full_rect(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0; c.offset_top = 0; c.offset_right = 0; c.offset_bottom = 0
