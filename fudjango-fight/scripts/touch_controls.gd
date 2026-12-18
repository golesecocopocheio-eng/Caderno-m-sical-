class_name TouchControls
extends Control
## Controles de toque: direcional virtual + botões grandes (multitoque).
## Também aceita teclado/controle para testes.

signal pause_pressed

var font: Font
var stick_center := Vector2.ZERO
var stick_radius := 105.0
var stick_touch := -1
var stick_vec := Vector2.ZERO
var buttons := {}          # nome -> {pos, r, label, color}
var btn_touch := {}        # touch index -> nome
var held := {}             # nome -> bool
var pressed_now := {}      # nome -> bool (neste quadro)
var furia_ready := false
var show_furia := true
var pulse := 0.0
var side := -1            # -1 tela toda; 0 metade esquerda (J1); 1 metade direita (J2)
var last_jump_stick := false

const BTN_DEF := {
	"soco": {"label": "SOCO", "color": Color(0.95, 0.3, 0.2)},
	"chute": {"label": "CHUTE", "color": Color(0.98, 0.65, 0.15)},
	"defesa": {"label": "DEFESA", "color": Color(0.25, 0.55, 0.95)},
	"pulo": {"label": "PULO", "color": Color(0.3, 0.8, 0.4)},
	"especial": {"label": "ESPECIAL", "color": Color(0.75, 0.35, 0.95)},
	"furia": {"label": "FÚRIA!", "color": Color(1.0, 0.45, 0.05)},
	"pause": {"label": "II", "color": Color(0.2, 0.2, 0.2)},
}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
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
	var r := 62.0 * k
	var bx := s.x - 70 * k
	var by := s.y - 75 * k
	buttons = {
		"chute": {"pos": Vector2(bx - r * 0.2, by - r * 0.1), "r": r},
		"soco": {"pos": Vector2(bx - r * 2.35, by + r * 0.1), "r": r},
		"defesa": {"pos": Vector2(bx - r * 4.4, by + r * 0.35), "r": r * 0.9},
		"pulo": {"pos": Vector2(bx - r * 0.55, by - r * 2.2), "r": r * 0.9},
		"especial": {"pos": Vector2(bx - r * 2.65, by - r * 2.0), "r": r * 0.95},
		"furia": {"pos": Vector2(bx - r * 1.4, by - r * 4.0), "r": r * 0.95},
		"pause": {"pos": Vector2(s.x * 0.5, 128 * k), "r": 30 * k},
	}
	queue_redraw()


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
	buttons = {
		"defesa": {"pos": Vector2(bx0, row1), "r": r},
		"soco": {"pos": Vector2(bx0 + step, row1), "r": r},
		"chute": {"pos": Vector2(bx0 + step * 2, row1), "r": r},
		"pulo": {"pos": Vector2(bx0 + step * 0.5, row2), "r": r * 0.95},
		"especial": {"pos": Vector2(bx0 + step * 1.5, row2), "r": r * 0.95},
		"furia": {"pos": Vector2(bx0 + step, row3), "r": r * 0.9},
	}
	if side == 0:
		buttons["pause"] = {"pos": Vector2(s.x * 0.5, 128 * k), "r": 30 * k}
	queue_redraw()


func _mine(p: Vector2) -> bool:
	if side < 0:
		return true
	var hw := size.x * 0.5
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


func _key_held(n: String) -> bool:
	if side == 1:
		match n:
			"soco": return Input.is_key_pressed(KEY_KP_1)
			"chute": return Input.is_key_pressed(KEY_KP_2)
			"defesa": return Input.is_key_pressed(KEY_KP_3)
			"pulo": return Input.is_key_pressed(KEY_KP_8)
			"especial": return Input.is_key_pressed(KEY_KP_4)
			"furia": return Input.is_key_pressed(KEY_KP_5)
		return false
	match n:
		"soco": return Input.is_key_pressed(KEY_J)
		"chute": return Input.is_key_pressed(KEY_K)
		"defesa": return Input.is_key_pressed(KEY_L)
		"pulo": return Input.is_key_pressed(KEY_SPACE)
		"especial": return Input.is_key_pressed(KEY_I)
		"furia": return Input.is_key_pressed(KEY_O)
	return false


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if side == 1:
			var m2 := {KEY_KP_1: "soco", KEY_KP_2: "chute", KEY_KP_3: "defesa", KEY_KP_8: "pulo", KEY_UP: "pulo", KEY_KP_4: "especial", KEY_KP_5: "furia"}
			if m2.has(e.keycode): pressed_now[m2[e.keycode]] = true
			return
		var map := {KEY_J: "soco", KEY_K: "chute", KEY_L: "defesa", KEY_SPACE: "pulo", KEY_I: "especial", KEY_O: "furia", KEY_W: "pulo", KEY_UP: "pulo"}
		if map.has(e.keycode):
			pressed_now[map[e.keycode]] = true
		if e.keycode == KEY_ESCAPE or e.keycode == KEY_P:
			emit_signal("pause_pressed")


func _input(e: InputEvent) -> void:
	if not visible:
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
			if nb != "" and nb != btn_touch[e.index] and nb != "pause":
				held[btn_touch[e.index]] = false
				btn_touch[e.index] = nb
				held[nb] = true
				pressed_now[nb] = true
				queue_redraw()


func _button_at(p: Vector2) -> String:
	var best := ""
	var bd := 1e9
	for n in buttons.keys():
		if n == "furia" and not (furia_ready and show_furia):
			continue
		var b = buttons[n]
		var d: float = p.distance_to(b.pos)
		if d < b.r * 1.15 and d < bd:
			bd = d; best = n
	return best


func _touch_down(idx: int, p: Vector2) -> void:
	if not _mine(p):
		return
	var b := _button_at(p)
	if b == "pause":
		emit_signal("pause_pressed")
		return
	if b != "":
		btn_touch[idx] = b
		held[b] = true
		pressed_now[b] = true
		Game.vibrate(15)
		queue_redraw()
		return
	var stick_zone := p.x < size.x * 0.45
	if side == 0: stick_zone = p.x < stick_center.x + stick_radius * 1.4
	elif side == 1: stick_zone = p.x > stick_center.x - stick_radius * 1.4
	if stick_zone and stick_touch == -1:
		stick_touch = idx
		_stick_move(p)


func _touch_up(idx: int) -> void:
	if idx == stick_touch:
		stick_touch = -1
		stick_vec = Vector2.ZERO
		queue_redraw()
	if btn_touch.has(idx):
		held[btn_touch[idx]] = false
		btn_touch.erase(idx)
		queue_redraw()


func _stick_move(p: Vector2) -> void:
	var d := p - stick_center
	var v := d / stick_radius
	if v.length() > 1.0:
		v = v.normalized()
	stick_vec = v
	queue_redraw()


func _process(delta: float) -> void:
	pulse += delta
	if furia_ready:
		queue_redraw()


func _draw() -> void:
	# direcional
	draw_circle(stick_center, stick_radius, Color(0, 0, 0, 0.28))
	draw_arc(stick_center, stick_radius, 0, TAU, 48, Color(1, 1, 1, 0.45), 3.0, true)
	for i in 4:
		var a := i * PI / 2.0
		var dirv := Vector2(cos(a), sin(a))
		var tip := stick_center + dirv * stick_radius * 0.82
		var side := dirv.orthogonal() * 12.0
		draw_colored_polygon(PackedVector2Array([tip, tip - dirv * 20 + side, tip - dirv * 20 - side]), Color(1, 1, 1, 0.5))
	var knob := stick_center + stick_vec * stick_radius * 0.6
	draw_circle(knob, stick_radius * 0.42, Color(1, 1, 1, 0.35))
	draw_arc(knob, stick_radius * 0.42, 0, TAU, 32, Color(1, 1, 1, 0.7), 3.0, true)
	# botões
	for n in buttons.keys():
		if n == "furia" and not (furia_ready and show_furia):
			continue
		var b = buttons[n]
		var d = BTN_DEF[n]
		var on: bool = held.get(n, false)
		var col: Color = d.color
		var r: float = b.r
		if n == "furia":
			r *= 1.0 + sin(pulse * 8.0) * 0.08
			draw_circle(b.pos, r * 1.3, Color(1, 0.6, 0.1, 0.25 + sin(pulse * 8.0) * 0.1))
		draw_circle(b.pos, r, Color(col.r, col.g, col.b, 0.85 if on else 0.55))
		draw_arc(b.pos, r, 0, TAU, 40, Color(1, 1, 1, 0.8), 3.0, true)
		var fs := int(r * (0.36 if n != "pause" else 0.6))
		if String(d.label).length() > 6:
			fs = int(r * 0.3)
		var txt: String = d.label
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		draw_string_outline(font, b.pos + Vector2(-tw * 0.5, fs * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.7))
		draw_string(font, b.pos + Vector2(-tw * 0.5, fs * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
