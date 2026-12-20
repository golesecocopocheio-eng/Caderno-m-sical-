extends Node
## Trailer de abertura feito com o próprio jogo (câmera, lutadores e cenário reais).
## Toque na tela para pular.

var t := 0.0
var cam: Camera3D
var cap: Label
var sub: Label
var title: Label
var title2: Label
var flash: ColorRect
var fighters := {}
var done := false
var shown := -1
var t0_ms := 0

const LINEUP := ["curumim", "jurema", "gorila", "fujango", "galobravo", "roqueiro", "pantera"]
# [início, texto, subtítulo]
const CAPTIONS := [
	[0.6, "No coração do sertão encantado...", ""],
	[3.4, "o Sino Sagrado foi roubado.", "RATO NEON"],
	[6.4, "28 guerreiros entram na luta.", ""],
	[10.0, "", "FUDJANGO"],
	[11.2, "", "JUREMA"],
	[12.4, "", "GORILA DO MORRO"],
	[13.6, "", "PORCO ARANHA"],
]


func _ready() -> void:
	var ar := Arena.new(); add_child(ar); ar.build(Game.settings.shadows, "noite", "")
	var villain := _fighter("ratoneon", Vector3(-9.0, 0, -1.5), 1)
	villain.set_state("victory")
	for i in LINEUP.size():
		var f := _fighter(LINEUP[i], Vector3(-4.5 + i * 1.5, 0, 0), 1 if i < 3 else -1)
		f.set_state("idle")
	cam = Camera3D.new(); cam.fov = 42; add_child(cam); cam.current = true
	var layer := CanvasLayer.new(); add_child(layer)
	var bars := []
	for y in [0, 1]:
		var b := ColorRect.new(); b.color = Color.BLACK; b.size = Vector2(4000, 90)
		b.position = Vector2(-100, 0 if y == 0 else get_viewport().get_visible_rect().size.y - 90)
		layer.add_child(b)
	cap = UI.label("", 40, UI.CREAM, true, 8); cap.position = Vector2(80, 108); layer.add_child(cap)
	sub = UI.label("", 76, UI.ORANGE, true, 14); layer.add_child(sub)
	title = UI.label("FUDJANGO FIGHT 3D", 110, UI.ORANGE, true, 18); title.modulate.a = 0; layer.add_child(title)
	title2 = UI.label("O DESAFIO DOS GUERREIROS", 44, UI.CREAM, true, 8); title2.modulate.a = 0; layer.add_child(title2)
	flash = ColorRect.new(); flash.color = Color(1, 1, 1, 0); UI.full_rect(flash); flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(flash)
	var skip := UI.label("toque para pular", 22, Color(1, 1, 1, 0.6)); skip.position = Vector2(get_viewport().get_visible_rect().size.x - 230, get_viewport().get_visible_rect().size.y - 60)
	layer.add_child(skip)
	Sfx.play("music_menu", 1.0, 0.7)
	UI.tap_catcher(layer, _pular)
	t0_ms = Time.get_ticks_msec()


func _fighter(id: String, p: Vector3, face: int) -> Fighter:
	var f := Fighter.new(); add_child(f); f.setup(id)
	f.pos = Vector2(p.x, 0); f.facing = face
	f.position.z = p.z
	fighters[id] = f
	return f


func _input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed):
		_pular()


## pula o trailer: conta o tempo de relógio (não o tempo do filme, que anda devagar em celular lento)
func _pular() -> void:
	if Time.get_ticks_msec() - t0_ms > 400:
		_finish()


func _finish() -> void:
	if done: return
	done = true
	Game.progress["trailer_seen"] = true
	Game.save_data()
	Game.goto("menu")


func _process(delta: float) -> void:
	var dt := minf(delta, 1.0 / 25.0)
	if "--sim_trailer" in OS.get_cmdline_user_args(): dt = 1.0 / 30.0
	t += dt
	for f in fighters.values():
		f.step(dt)
		if f.char_id != "ratoneon":
			f.facing = 1 if f.pos.x < 0 else -1
	_camera()
	_texts()
	if t > 18.0:
		_finish()


func _cam_to(pos: Vector3, look: Vector3) -> void:
	cam.position = pos; cam.look_at(look, Vector3.UP)


func _head(id: String) -> Vector3:
	var f: Fighter = fighters[id]
	return Vector3(f.pos.x, f.model.sprite_h * 0.8 if f.model.is_sprite else 1.6, f.position.z)


func _camera() -> void:
	if t < 3.2:
		# grande plano do arraial à noite, aproximando
		var u := t / 3.2
		_cam_to(Vector3(lerpf(-6.0, 2.0, u), lerpf(5.5, 3.0, u), lerpf(13.0, 9.0, u)), Vector3(0, 2.0, -6))
	elif t < 6.2:
		# o vilão
		var u := (t - 3.2) / 3.0
		var h := _head("ratoneon")
		_cam_to(h + Vector3(lerpf(1.6, 1.0, u), -0.1, lerpf(2.4, 1.7, u)), h + Vector3(0, -0.15, 0))
	elif t < 9.8:
		# travelling pela fila de lutadores
		var u := (t - 6.2) / 3.6
		var x := lerpf(-5.5, 5.5, u)
		_cam_to(Vector3(x, 1.4, 3.6), Vector3(x + 0.6, 1.1, 0))
	elif t < 14.8:
		var order := ["fujango", "jurema", "gorila", "roqueiro"]
		var k := clampi(int((t - 10.0) / 1.2), 0, 3)
		var u := fmod(t - 10.0, 1.2) / 1.2
		var h := _head(order[k])
		var f: Fighter = fighters[order[k]]
		if f.state != "victory": f.set_state("victory")
		_cam_to(h + Vector3(-0.3 * f.facing + u * 0.2, 0.05, 1.5 - u * 0.2), h)
	else:
		# todos juntos com o título
		var u := clampf((t - 14.8) / 2.0, 0, 1)
		_cam_to(Vector3(0, lerpf(1.2, 2.0, u), lerpf(5.0, 8.5, u)), Vector3(0, 1.4, 0))


func _texts() -> void:
	var idx := -1
	for i in CAPTIONS.size():
		if t >= float(CAPTIONS[i][0]): idx = i
	if t >= 14.8: idx = 99
	if idx != shown:
		shown = idx
		if idx >= 0 and idx < CAPTIONS.size():
			cap.text = CAPTIONS[idx][1]
			sub.text = CAPTIONS[idx][2]
			var vp := get_viewport().get_visible_rect().size
			sub.position = Vector2(80, vp.y - 230)
			Sfx.play("whoosh", 0.8, 0.5)
		elif idx == 99:
			cap.text = ""; sub.text = ""
			flash.color.a = 0.9
			Sfx.play("thunder", 1.0, 0.8)
			for f in fighters.values(): f.set_state("victory")
	if idx == 99:
		var vp := get_viewport().get_visible_rect().size
		var u := clampf((t - 14.8) / 0.8, 0, 1)
		title.modulate.a = u; title2.modulate.a = clampf(u * 1.5 - 0.5, 0, 1)
		title.position = Vector2(vp.x * 0.5 - title.size.x * 0.5, vp.y * 0.18)
		title2.position = Vector2(vp.x * 0.5 - title2.size.x * 0.5, vp.y * 0.18 + 120)
	flash.color.a = maxf(flash.color.a - 0.04, 0.0)
