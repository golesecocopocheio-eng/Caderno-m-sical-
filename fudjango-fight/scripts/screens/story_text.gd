extends Node
## Telas de narração da história (toque para avançar).

var args := {}
var lines: Array = []
var idx := 0
var text: Label
var hint: Label
var t := 0.0
var show: Showcase


func _ready() -> void:
	lines = args.get("lines", [])
	show = Showcase.new(); add_child(show)
	show.setup(args.get("theme", "sertao"))
	var chars: Array = args.get("chars", ["fujango"])
	if chars.size() == 1:
		show.add_fighter(chars[0], 0.0, 1, "victory")
		show.cam_target = Vector3(0, 1.3, 0); show.cam_dist = 3.6; show.cam_offset_x = 0.0
	else:
		show.add_fighter(chars[0], -1.2, 1, "intro")
		show.add_fighter(chars[1], 1.2, -1, "victory")
		show.cam_target = Vector3(0, 1.3, 0); show.cam_dist = 5.0
	Sfx.music("music_menu")
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); layer.add_child(root)
	var p := UI.panel(Color(0.1, 0.05, 0.02, 0.86))
	p.anchor_left = 0.06; p.anchor_right = 0.94; p.anchor_top = 0.66; p.anchor_bottom = 0.96
	root.add_child(p)
	var v := VBoxContainer.new(); p.add_child(v)
	if args.has("title"):
		v.add_child(UI.label(args.title, 30, UI.ORANGE, true))
	text = UI.label("", 26); text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(text)
	hint = UI.label("toque para continuar ▶", 18, Color(1, 0.85, 0.5)); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint)
	UI.tap_catcher(root, _avancar)
	var skip := UI.button("Pular", 18, 120)
	skip.position = Vector2(16, 16)
	skip.pressed.connect(_finish)
	root.add_child(skip)
	_show_line()


func _show_line() -> void:
	if idx >= lines.size():
		_finish(); return
	text.text = lines[idx]
	text.visible_ratio = 0.0
	var tw := create_tween()
	tw.tween_property(text, "visible_ratio", 1.0, minf(2.0, lines[idx].length() * 0.025))


func _process(delta: float) -> void:
	t += delta
	hint.modulate.a = 0.5 + sin(t * 4) * 0.5


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		_avancar()


## toque em qualquer lugar da tela (menos no botão Pular) avança o texto
func _avancar() -> void:
	if done:
		return
	Sfx.play("click")
	if text.visible_ratio < 1.0:
		text.visible_ratio = 1.0
	else:
		idx += 1
		_show_line()


var done := false
func _finish() -> void:
	if done: return
	done = true
	var nxt: String = args.get("next", "menu")
	Game.goto(nxt, args.get("next_args", {}))
