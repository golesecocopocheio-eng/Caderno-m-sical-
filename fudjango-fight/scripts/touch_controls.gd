class_name TouchControls
extends Control
## Controles de toque: direcional de 8 direções + A, B, X, Y, DEF, SP, ULT, TRF (multitoque).
## Botões de poder (28/12/2026, pedido do Sanka): quem tem os 5 poderes de comando (kit "cmds") ganha uma coluna
## com os 5 nomes à esquerda; um toque solta o poder sem precisar fazer ↓↘→ (o movimento continua valendo).
## Botões antigos (SP, ULT, TRF, DEF) mais fáceis no celular (28/12/2026, pedido do Sanka): maiores, área de toque
## maior (vale o botão mais perto do dedo), SP cinza sem energia, aviso "SEM ENERGIA" ao tocar sem barra, nome maior
## embaixo, e deslizar o dedo dos golpes não solta mais SP, ULT ou TRF sem querer.
## Também aceita teclado e controle físico (Bluetooth/USB): no Versus, controle 1 = J1, controle 2 = J2.

signal pause_pressed

var font: Font
var stick_center := Vector2.ZERO
var stick_radius := 105.0
var stick_touch := -1
var stick_vec := Vector2.ZERO
var stick_origin := Vector2.ZERO   # centro atual (onde o dedo encostou)
var buttons := {}          # nome -> {pos, r, label, color}
var btn_touch := {}        # touch index -> nome
var held := {}             # nome -> bool
var pressed_now := {}      # nome -> bool (neste quadro)
var furia_ready := false
var tr_ready := false     # energia para transformar
var tr_active := false    # já transformado
var tr_charging := false  # segurando TRF: carregando o turbo
var sp_ready := true      # energia para o especial que o SP soltaria agora
var falta := {}           # botão tocado sem energia -> tempo do aviso "SEM ENERGIA"
const TOQUE_FOLGA := 1.45 # área de toque dos botões (× raio): vale o botão mais perto do dedo
const DESLIZA := ["a", "b", "x", "y", "def"]   # deslizar o dedo só troca entre estes (não gasta energia sem querer)
var show_furia := true
var pulse := 0.0
var side := -1            # -1 tela toda; 0 metade esquerda (J1); 1 metade direita (J2)
var last_jump_stick := false
# Direcional de andar (28/12/2026, pedido do Sanka: andar para frente e para trás).
const ALCANCE := 0.75      # o direcional fica "todo apertado" com o dedo a 3/4 do raio (antes: o raio inteiro)
const X_ENTRA := 0.28      # frente/trás liga a partir daqui...
const X_SOLTA := 0.15      # ...e só desliga abaixo daqui (o dedo tremendo na borda não vira toque duplo = corrida/recuo sem querer)
const V_MIN := 0.5         # pular/agachar precisa de empurrão claro para cima/baixo
const V_DIAG := 1.25       # e o dedo mais em pé que deitado (até uns 50° do vertical; a diagonal de 45° ainda pula para frente)
var dig_x := 0             # frente/trás digital que está valendo agora (-1, 0, 1)
var moves := {}            # nome do golpe de cada botão para o lutador atual (mostrado embaixo da letra)
var moves_for := ""
const PODERES := ["meia", "volta", "frente", "baixo", "tras"]
var poder_btn := {}        # "p_meia" ... -> {pos, w, h} (só com a tela toda e lutador com kit "cmds")
var poder_nome := {}       # "p_meia" -> nome do poder do lutador atual
var poder_custo := {}      # "p_meia" -> energia que gasta
var poder_de := ""
var energia := 0.0

const BTN_DEF := {
	"a": {"label": "A", "sub": "soco", "color": Color(0.95, 0.3, 0.2)},
	"b": {"label": "B", "sub": "soco forte", "color": Color(0.75, 0.12, 0.12)},
	"x": {"label": "X", "sub": "chute", "color": Color(0.98, 0.65, 0.15)},
	"y": {"label": "Y", "sub": "chute forte", "color": Color(0.85, 0.45, 0.05)},
	"def": {"label": "DEF", "sub": "defesa", "color": Color(0.25, 0.55, 0.95)},
	"sp": {"label": "SP", "sub": "especial", "color": Color(0.75, 0.35, 0.95)},
	"ult": {"label": "ULT", "sub": "supremo", "color": Color(1.0, 0.45, 0.05)},
	"tr": {"label": "TRF", "sub": "transformar", "color": Color(0.2, 0.75, 0.55)},
	"pause": {"label": "II", "sub": "", "color": Color(0.2, 0.2, 0.2)},
}
# controle físico: botão -> nome
const JOY_MAP := {JOY_BUTTON_A: "a", JOY_BUTTON_B: "b", JOY_BUTTON_X: "x", JOY_BUTTON_Y: "y",
	JOY_BUTTON_LEFT_SHOULDER: "def", JOY_BUTTON_RIGHT_SHOULDER: "sp",
	JOY_BUTTON_RIGHT_STICK: "tr", JOY_BUTTON_BACK: "tr", JOY_BUTTON_LEFT_STICK: "tr"}
var joy_ult_prev := false
var so_ritmo := false      # Festa da Banda: só A, B (soco), X, Y (chute) e a pausa aparecem


func _ready() -> void:
	# ocupa a tela inteira (anchors E offsets); sem isso o tamanho fica 0 e o direcional não pega o dedo
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var s := size
	if s.x < 10:
		s = get_viewport_rect().size
	var k := clampf(s.y / 720.0, 0.75, 1.6)
	stick_radius = 105.0 * k
	stick_center = Vector2(60 + stick_radius * 1.25, s.y - 55 - stick_radius * 1.1)
	if side >= 0:
		_layout_half(s, k)
		return
	var r := 54.0 * k
	var cx := s.x - 70 * k - r * 2.3
	var cy := s.y - 55 * k - r * 2.3
	var g := r * 2.2
	buttons = {
		"a": {"pos": Vector2(cx, cy + g * 0.8), "r": r},
		"b": {"pos": Vector2(cx + g, cy), "r": r},
		"x": {"pos": Vector2(cx - g, cy), "r": r},
		"y": {"pos": Vector2(cx, cy - g * 0.8), "r": r},
		"def": {"pos": Vector2(cx - g * 2.05, cy + g * 0.75), "r": r},
		"sp": {"pos": Vector2(cx - g * 2.05, cy - g * 0.6), "r": r},
		"ult": {"pos": Vector2(cx + g * 0.95, cy - g * 1.35), "r": r},
		"tr": {"pos": Vector2(cx - g * 0.95, cy - g * 1.45), "r": r * 0.92},
		"pause": {"pos": Vector2(s.x * 0.5, 128 * k), "r": 30 * k},
	}
	# coluna dos botões de poder: à esquerda, acima do direcional
	poder_btn = {}
	var ph := 46.0 * k; var pw := 176.0 * k; var topo := stick_center.y - stick_radius * 1.12 - (ph + 8 * k) * 5
	topo = maxf(topo, 150.0 * k)
	var passo := minf(ph + 8 * k, (stick_center.y - stick_radius * 1.12 - topo) / 5.0)
	for j in PODERES.size():
		poder_btn["p_" + PODERES[j]] = {"pos": Vector2(18 * k + pw * 0.5, topo + passo * j + ph * 0.5), "w": pw, "h": minf(ph, passo - 4 * k)}
	queue_redraw()


## nomes dos 5 poderes do lutador nos botões (chamado a cada quadro pela luta; só refaz quando muda)
func set_poderes(f) -> void:
	var cm: Dictionary = f.kit.get("cmds", {})
	if absf(f.energy - energia) >= 1.0: energia = f.energy; queue_redraw()
	var chave := String(f.char_id) + ("" if cm.is_empty() else "+")
	if chave == poder_de: return
	poder_de = chave; poder_nome = {}; poder_custo = {}
	for b in PODERES:
		if cm.has(b):
			var kd := String(cm[b])
			poder_nome["p_" + b] = String(f.kit.get("spc", {}).get(kd, {}).get("name", kd))
			poder_custo["p_" + b] = CharDB.custo(kd)
	queue_redraw()


func _poder_ativo() -> bool:
	return side < 0 and not poder_nome.is_empty()


func _layout_half(s: Vector2, k: float) -> void:
	# Versus: cada jogador usa uma metade da tela (celular deitado)
	var hw := s.x * 0.5
	stick_radius = 78.0 * k
	var r := 44.0 * k
	var sy := s.y - 40 * k - stick_radius
	var dirx := 1.0 if side == 0 else -1.0
	var ox := 0.0 if side == 0 else s.x
	stick_center = Vector2(ox + dirx * (30 * k + stick_radius), sy)
	var bx0 := ox + dirx * (30 * k + stick_radius * 2.0 + r * 1.6)
	var row1 := s.y - 30 * k - r
	var row2 := row1 - r * 2.25
	var row3 := row2 - r * 2.1
	var step := dirx * r * 2.2
	var cx := bx0 + step * 1.15
	var cy := row2 + r * 0.2
	var g := r * 2.3
	buttons = {
		"a": {"pos": Vector2(cx, cy + g * 0.8), "r": r},
		"b": {"pos": Vector2(cx + dirx * g, cy), "r": r},
		"x": {"pos": Vector2(cx - dirx * g, cy), "r": r},
		"y": {"pos": Vector2(cx, cy - g * 0.8), "r": r},
		"def": {"pos": Vector2(cx + dirx * g * 1.2, cy + g * 0.95), "r": r * 0.82},
		"sp": {"pos": Vector2(cx - dirx * g * 1.25, cy - g * 1.05), "r": r * 0.82},
		"ult": {"pos": Vector2(cx + dirx * g * 1.25, cy - g * 1.05), "r": r * 0.82},
		"tr": {"pos": Vector2(cx, cy - g * 1.75), "r": r * 0.72},
	}
	if side == 0:
		buttons["pause"] = {"pos": Vector2(s.x * 0.5, 128 * k), "r": 30 * k}
	queue_redraw()


## Largura real da área dos controles (a tela, se o Control ainda não tiver tamanho).
func _w() -> float:
	return size.x if size.x > 10 else get_viewport_rect().size.x


func _mine(p: Vector2) -> bool:
	if side < 0:
		return true
	var hw := _w() * 0.5
	return p.x < hw if side == 0 else p.x >= hw


func begin_frame() -> void:
	# chamado pela luta depois de ler as entradas
	pressed_now.clear()


func is_held(n: String) -> bool:
	return held.get(n, false) or _key_held(n)


func was_pressed(n: String) -> bool:
	return pressed_now.get(n, false)


func direction() -> Vector2:
	var v := stick_vec
	var dev := _joy_dev()
	var jv := Vector2(Input.get_joy_axis(dev, JOY_AXIS_LEFT_X), Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y))
	if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_LEFT): jv.x = -1
	if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_RIGHT): jv.x = 1
	if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_UP): jv.y = -1
	if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_DOWN): jv.y = 1
	if jv.length() > 0.4:
		v = jv
	var kx := 0.0; var ky := 0.0
	if side == 1:
		if Input.is_key_pressed(KEY_LEFT): kx -= 1
		if Input.is_key_pressed(KEY_RIGHT): kx += 1
		if Input.is_key_pressed(KEY_UP): ky -= 1
		if Input.is_key_pressed(KEY_DOWN): ky += 1
		if kx != 0 or ky != 0: v = Vector2(kx, ky)
		return v
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): kx -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): kx += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): ky -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): ky += 1
	if kx != 0 or ky != 0:
		v = Vector2(kx, ky)
	return v


## Direção da luta em 8 setas: {x: -1/0/1 (tela), up, down}. Andar tem preferência; pular e agachar só com o dedo claramente
## para cima ou para baixo, para o dedo que escorrega um pouco andando não pular nem agachar sem querer.
func read_dir() -> Dictionary:
	var d := direction()
	var ax := absf(d.x)
	if dig_x != 0 and signf(d.x) == float(dig_x) and ax > X_SOLTA:
		pass   # continua andando para o mesmo lado
	elif ax > X_ENTRA:
		dig_x = 1 if d.x > 0 else -1
	else:
		dig_x = 0
	var vert := d.length() > 0.45 and absf(d.y) > V_MIN and ax < absf(d.y) * V_DIAG
	return {"x": dig_x, "up": vert and d.y < 0, "down": vert and d.y > 0}


func _joy_dev() -> int:
	return 1 if side == 1 else 0


func _key_held(n: String) -> bool:
	var dev := _joy_dev()
	for b in JOY_MAP.keys():
		if JOY_MAP[b] == n and Input.is_joy_button_pressed(dev, b):
			return true
	if n == "ult" and Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_RIGHT) > 0.5:
		return true
	if n == "def" and Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT) > 0.5:
		return true
	var keys := P2_KEYS if side == 1 else P1_KEYS
	for kc in keys.keys():
		if keys[kc] == n and Input.is_key_pressed(kc):
			return true
	return false


# teclado: J1 (J U K I = A B X Y, L defesa, O especial, H supremo) / J2 no teclado numérico
const P1_KEYS := {KEY_SPACE: "jump", KEY_J: "a", KEY_U: "b", KEY_K: "x", KEY_I: "y", KEY_L: "def", KEY_O: "sp", KEY_H: "ult", KEY_T: "tr"}
const P2_KEYS := {KEY_KP_8: "jump", KEY_KP_1: "a", KEY_KP_4: "b", KEY_KP_2: "x", KEY_KP_5: "y", KEY_KP_3: "def", KEY_KP_6: "sp", KEY_KP_9: "ult", KEY_KP_7: "tr"}


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var keys := P2_KEYS if side == 1 else P1_KEYS
		if keys.has(e.keycode):
			pressed_now[keys[e.keycode]] = true
		if side <= 0 and e.keycode == KEY_ESCAPE:
			emit_signal("pause_pressed")


func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventJoypadButton and e.device == _joy_dev():
		if e.pressed:
			if JOY_MAP.has(e.button_index): pressed_now[JOY_MAP[e.button_index]] = true
			if e.button_index == JOY_BUTTON_START and side <= 0: emit_signal("pause_pressed")
		return
	if e is InputEventJoypadMotion and e.device == _joy_dev() and e.axis == JOY_AXIS_TRIGGER_RIGHT:
		var on: bool = e.axis_value > 0.5
		if on and not joy_ult_prev: pressed_now["ult"] = true
		joy_ult_prev = on
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			_touch_down(e.index, e.position)
		else:
			_touch_up(e.index)
	elif e is InputEventScreenDrag:
		if e.index == stick_touch:
			_stick_move(e.position)
		elif btn_touch.has(e.index):
			# deslizar o dedo entre botões
			var nb := _button_at(e.position)
			if nb in DESLIZA and nb != btn_touch[e.index] and String(btn_touch[e.index]) in DESLIZA:
				held[btn_touch[e.index]] = false
				btn_touch[e.index] = nb
				held[nb] = true
				pressed_now[nb] = true
				queue_redraw()


func _button_at(p: Vector2) -> String:
	if _poder_ativo():
		for n in poder_btn:
			var pb: Dictionary = poder_btn[n]
			if absf(p.x - pb.pos.x) < pb.w * 0.5 and absf(p.y - pb.pos.y) < pb.h * 0.5 + 3.0: return n
	var best := ""
	var bd := 1e9
	for n in buttons.keys():
		if n in ["ult", "tr"] and not show_furia:
			continue
		var b = buttons[n]
		var d: float = p.distance_to(b.pos)
		if d < b.r * (1.15 if n == "pause" else TOQUE_FOLGA) and d < bd:
			bd = d; best = n
	return best


## parte da tela coberta por um painel aberto (treino): ali o dedo rola a lista e não mexe o lutador
var tapado := Rect2()


func _touch_down(idx: int, p: Vector2) -> void:
	if not _mine(p) or (tapado.has_area() and tapado.has_point(p)):
		return
	var b := _button_at(p)
	if b == "pause":
		emit_signal("pause_pressed")
		return
	if b != "":
		btn_touch[idx] = b
		held[b] = true
		pressed_now[b] = true
		if _sem_energia(b):
			falta[b] = 0.6; Game.vibrate(45)   # tremidinha mais longa: avisa que falta energia
		else:
			Game.vibrate(15)
		queue_redraw()
		return
	var stick_zone := p.x < _w() * 0.45
	if side == 0: stick_zone = p.x < stick_center.x + stick_radius * 1.4
	elif side == 1: stick_zone = p.x > stick_center.x - stick_radius * 1.4
	if stick_zone and stick_touch == -1:
		stick_touch = idx
		# o centro do direcional vai para onde o dedo encostou (não anda sozinho para o lado errado)
		# dentro do círculo: vale a seta tocada; fora dele: o direcional nasce embaixo do dedo
		stick_origin = stick_center if p.distance_to(stick_center) <= stick_radius else p
		_stick_move(p)


## o botão tocado não tem energia agora? (TRF sem energia carrega o turbo segurando, então não é falta)
func _sem_energia(b: String) -> bool:
	if b == "sp": return not sp_ready
	if b == "ult": return not furia_ready
	if b.begins_with("p_"): return _poder_ativo() and energia < float(poder_custo.get(b, 25))
	return false


func _touch_up(idx: int) -> void:
	if idx == stick_touch:
		stick_touch = -1
		stick_vec = Vector2.ZERO
		stick_origin = stick_center
		dig_x = 0
		queue_redraw()
	if btn_touch.has(idx):
		held[btn_touch[idx]] = false
		btn_touch.erase(idx)
		queue_redraw()


func _stick_move(p: Vector2) -> void:
	var d := p - stick_origin
	# se o dedo for além do todo apertado, o centro acompanha (como um controle de verdade). Com a folga curta,
	# trocar de frente para trás pede só um arrasto curto do dedo (antes o centro ficava longe e era preciso voltar muito).
	var alc := stick_radius * ALCANCE
	if d.length() > alc:
		stick_origin = p - d.normalized() * alc
		d = p - stick_origin
	var v := d / alc
	if v.length() > 1.0:
		v = v.normalized()
	stick_vec = v
	queue_redraw()


func _process(delta: float) -> void:
	pulse += delta
	for b in falta.keys():
		falta[b] -= delta
		if falta[b] <= 0.0: falta.erase(b)
	if furia_ready or tr_ready or tr_active or not falta.is_empty():
		queue_redraw()


func _draw() -> void:
	if so_ritmo:
		_draw_botoes()
		return
	# direcional
	var sc := stick_origin if stick_touch != -1 else stick_center
	draw_circle(sc, stick_radius, Color(0, 0, 0, 0.28))
	draw_arc(sc, stick_radius, 0, TAU, 48, Color(1, 1, 1, 0.45), 3.0, true)
	for i in 8:
		var a := i * PI / 4.0
		var dirv := Vector2(cos(a), sin(a))
		var tip := sc + dirv * stick_radius * 0.82
		var sz := 12.0 if i % 2 == 0 else 8.0
		var side2 := dirv.orthogonal() * sz
		var tl := 20.0 if i % 2 == 0 else 14.0
		draw_colored_polygon(PackedVector2Array([tip, tip - dirv * tl + side2, tip - dirv * tl - side2]), Color(1, 1, 1, 0.5 if i % 2 == 0 else 0.35))
	var knob := sc + stick_vec * stick_radius * 0.6
	draw_circle(knob, stick_radius * 0.42, Color(1, 1, 1, 0.35))
	draw_arc(knob, stick_radius * 0.42, 0, TAU, 32, Color(1, 1, 1, 0.7), 3.0, true)
	_desenha_poderes()
	_draw_botoes()


func _draw_botoes() -> void:
	for n in buttons.keys():
		if n in ["ult", "tr"] and not show_furia:
			continue
		if so_ritmo and not n in ["a", "b", "x", "y", "pause"]:
			continue
		var b = buttons[n]
		var d = BTN_DEF[n]
		var on: bool = held.get(n, false) or _key_held(n)
		var col: Color = d.color
		var r: float = b.r
		if (n == "ult" and not furia_ready) or (n == "sp" and not sp_ready):
			col = Color(0.35, 0.3, 0.3)
		if n == "tr":
			if tr_active:
				col = Color(1.0, 0.85, 0.3)
				draw_arc(b.pos, r * 1.22, -PI * 0.5, -PI * 0.5 + TAU * (0.5 + 0.5 * sin(pulse * 3.0)), 32, Color(1, 0.9, 0.4, 0.8), 4.0, true)
			elif not tr_ready:
				col = Color(0.3, 0.35, 0.33)
			else:
				draw_circle(b.pos, r * 1.25, Color(0.3, 1.0, 0.7, 0.2 + sin(pulse * 6.0) * 0.08))
		if on:
			r *= 0.92   # retorno visual ao apertar
		if n == "ult" and furia_ready:
			r *= 1.0 + sin(pulse * 8.0) * 0.08
			draw_circle(b.pos, r * 1.3, Color(1, 0.6, 0.1, 0.25 + sin(pulse * 8.0) * 0.1))
		draw_circle(b.pos, r, Color(col.r, col.g, col.b, 0.85 if on else 0.55))
		draw_arc(b.pos, r, 0, TAU, 40, Color(1, 1, 1, 0.8), 3.0, true)
		var fs := int(r * (0.62 if String(d.label).length() == 1 else 0.44))
		if n == "pause": fs = int(r * 0.6)
		var txt: String = d.label
		var ty := fs * 0.2 if d.sub != "" else fs * 0.35
		if n in ["a", "b", "x", "y"]:
			# a letra sobe e diminui um pouco para o nome do golpe ficar grande
			fs = int(r * 0.5); ty = -r * 0.36
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		draw_string_outline(font, b.pos + Vector2(-tw * 0.5, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.7))
		draw_string(font, b.pos + Vector2(-tw * 0.5, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		var sub: String = String(moves.get(n, d.sub))
		if so_ritmo and n in ["a", "b", "x", "y"]:
			sub = "SOCO" if n in ["a", "b"] else "CHUTE"
		if n == "tr" and not tr_ready and not tr_active:
			sub = "CARREGANDO..." if tr_charging else "segure: carregar"   # sem energia: ensina a carregar o turbo
		if sub != "":
			_draw_sub(sub, b.pos, r, n in ["sp", "ult", "tr"])
		if falta.has(n): _aviso_falta(b.pos + Vector2(sin(pulse * 60.0) * 4.0, 0), r, falta[n])


## Nome do golpe. Nos botões A, B, X e Y ele ocupa a maior parte do círculo, em até 3 linhas, na maior
## letra que couber; nos botões de poder (SP, ULT, TRF) vai numa etiqueta logo abaixo do botão.
const SUB_MAX := 0.36       # tamanho máximo da letra do nome (× raio do botão)
const SUB_W := 1.9          # largura máxima do nome (× raio)
const SUB_OUT := 0.36       # letra das etiquetas de fora (× raio)


## Melhor quebra de linhas: [linhas, tamanho da letra].
func fit_name(sub: String, r: float, outside: bool) -> Array:
	var maxw := r * (2.6 if outside else SUB_W)
	var top := int(r * (SUB_OUT if outside else SUB_MAX))
	var words := sub.split(" ", false)
	var best: Array = [[sub], 1]
	var cortes := maxi(words.size() - 1, 0)
	for mask in (1 << mini(cortes, 6)):
		var lines := [String(words[0])]
		for k in range(1, words.size()):
			if mask & (1 << (k - 1)): lines.append(String(words[k]))
			else: lines[-1] += " " + words[k]
		if lines.size() > (2 if outside else 3): continue
		var widest := 1.0
		for l in lines:
			widest = maxf(widest, font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
		var fs := mini(top, int(100.0 * maxw / widest))
		if not outside and lines.size() == 3: fs = mini(fs, int(r * 0.31))   # três linhas ainda cabem no círculo
		if fs > int(best[1]) or (fs == int(best[1]) and lines.size() < best[0].size()):
			best = [lines, fs]
	return best


func _draw_sub(sub: String, c: Vector2, r: float, outside: bool) -> void:
	var fit := fit_name(sub, r, outside)
	var lines: Array = fit[0]
	var fs2: int = fit[1]
	var y0 := c.y + r + fs2 * 0.95
	if not outside:
		y0 = c.y + r * 0.27 - (lines.size() - 1) * fs2 * 0.46 + fs2 * 0.35
	for k in lines.size():
		var l: String = lines[k]
		var tw := font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
		var p := Vector2(c.x - tw * 0.5, y0 + k * fs2 * 0.95)
		draw_string_outline(font, p, l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, 5, Color(0, 0, 0, 0.9))
		draw_string(font, p, l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, Color(1, 1, 0.85) if outside else Color.WHITE)


## aviso de toque sem energia: anel vermelho e "SEM ENERGIA" em cima do botão
func _aviso_falta(c: Vector2, r: float, t: float) -> void:
	var a := clampf(t / 0.25, 0.0, 1.0)   # forte no começo, some no fim
	draw_arc(c, r * 1.08, 0, TAU, 40, Color(1, 0.15, 0.1, a), 5.0, true)
	var fs := int(maxf(r * 0.34, 14.0))
	var txt := "SEM ENERGIA"
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := c + Vector2(-tw * 0.5, -r * 1.12)
	draw_string_outline(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, a))
	draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 0.35, 0.3, a))


## botões de poder: pílulas roxas com o nome do poder (cinza quando falta energia)
func _desenha_poderes() -> void:
	if not _poder_ativo(): return
	for n in poder_btn:
		if not poder_nome.has(n): continue
		var pb: Dictionary = poder_btn[n]
		var on: bool = held.get(n, false)
		var pode := energia >= float(poder_custo.get(n, 25))
		var rc := Rect2(pb.pos - Vector2(pb.w, pb.h) * 0.5 * (0.95 if on else 1.0), Vector2(pb.w, pb.h) * (0.95 if on else 1.0))
		var c: Color = BTN_DEF.sp.color if pode else Color(0.35, 0.3, 0.38)
		var sb := StyleBoxFlat.new(); sb.bg_color = Color(c.r, c.g, c.b, 0.85 if on else 0.55)
		sb.set_corner_radius_all(int(pb.h * 0.5)); sb.border_color = Color(1, 1, 1, 0.8 if pode else 0.35); sb.set_border_width_all(2)
		draw_style_box(sb, rc)
		var fs := int(pb.h * 0.4)
		var nome := String(poder_nome[n])
		var fs2 := fs
		while fs2 > 8 and font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x > pb.w - 14.0: fs2 -= 1
		var p := Vector2(rc.get_center().x - font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x * 0.5, rc.position.y + rc.size.y * 0.5 + fs2 * 0.36)
		draw_string_outline(font, p, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, 4, Color(0, 0, 0, 0.75))
		draw_string(font, p, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, Color(1, 1, 0.85) if pode else Color(0.8, 0.8, 0.8))
		if falta.has(n): draw_style_box(_borda_falta(pb.h, falta[n]), rc)


func _borda_falta(h: float, t: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new(); sb.draw_center = false; sb.set_corner_radius_all(int(h * 0.5))
	sb.border_color = Color(1, 0.15, 0.1, clampf(t / 0.25, 0.0, 1.0)); sb.set_border_width_all(4)
	return sb
