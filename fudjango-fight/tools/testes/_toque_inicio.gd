extends Node
## Teste: abre o jogo pela tela inicial e toca na tela como um dedo de celular.
## Confere se sai da tela inicial e chega no menu.  Saída: TOQUE_RESULT.

var main: Node
var t := 0.0
var passo := 0
var log := []

func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)

func _toque(pos := Vector2(640, 400)) -> void:
	var e := InputEventScreenTouch.new(); e.index = 0; e.position = pos; e.pressed = true
	Input.parse_input_event(e)
	var s := InputEventScreenTouch.new(); s.index = 0; s.position = pos; s.pressed = false
	Input.parse_input_event(s)

func _process(dt: float) -> void:
	t += dt
	var nome: String = str(main.current.name) if main.current else "-"
	if passo == 0 and t > 2.0:
		log.append("antes do toque: " + nome); _toque(); passo = 1; t = 0.0
	elif passo == 1 and t > 1.5:
		log.append("depois do 1o toque: " + nome); passo = 3
	elif passo == 3:
		for l in log: print(l)
		print("TOQUE_RESULT tela_final=", nome, " ok=", nome == "menu")
		get_tree().quit()
