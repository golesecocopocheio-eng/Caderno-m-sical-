extends Node
## Teste: tela de narração da história. Toca na tela (dedo) e confere se o texto avança.
## Saída: HIST_RESULT.

var main: Node
var t := 0.0
var passo := 0
var modo := "toque"

func _ready() -> void:
	if "--mouse" in OS.get_cmdline_user_args(): modo = "mouse"
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.show_screen("story_text", {"lines": ["linha um", "linha dois", "linha tres"], "chars": ["fujango"], "next": "menu"})

func _toque() -> void:
	var p := Vector2(640, 300)
	if modo == "mouse":
		for pr in [true, false]:
			var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.position = p; m.global_position = p; m.pressed = pr
			Input.parse_input_event(m)
	else:
		for pr in [true, false]:
			var e := InputEventScreenTouch.new(); e.index = 0; e.position = p; e.pressed = pr
			Input.parse_input_event(e)

func _process(dt: float) -> void:
	t += dt
	if main.current == null or str(main.current.name) != "story_text":
		if passo > 0:
			print("HIST_RESULT ok=", passo == 3, " tela=", main.current.name if main.current else "-", " toques=", passo)
			get_tree().quit()
		return
	if t > 0.8:
		t = 0.0
		var antes: int = main.current.idx
		_toque(); passo += 1
		await get_tree().process_frame
		if passo > 8:
			print("HIST_RESULT ok=false travou idx=", main.current.idx)
			get_tree().quit()
