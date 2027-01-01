extends Node
## Mede memória (RAM e vídeo) passando pela tela inicial, personagens, menu e algumas lutas.
## Saída: MEM linhas e MEM_RESULT com o pico.
var main: Node
var t := 0.0
var passo := 0
var pico_vid := 0.0
var pico_ram := 0.0
var lutas := [["jaguar", "fujango"], ["alexandre", "ze"], ["puma", "milly"], ["kelvin", "nikoloco"], ["gaston", "fabio"], ["fujango", "jaguar"]]

func _ready() -> void:
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)

func _mede(tag: String) -> void:
	var vid := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6
	var ram := Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6
	pico_vid = maxf(pico_vid, vid); pico_ram = maxf(pico_ram, ram)
	print("MEM %-22s video=%6.1f MB  ram=%6.1f MB  objetos=%d" % [tag, vid, ram, Performance.get_monitor(Performance.OBJECT_COUNT)])

func _process(dt: float) -> void:
	t += dt
	if t < 2.5: return
	t = 0.0
	_mede(str(main.current.name) if main.current else "-")
	passo += 1
	if passo == 2:
		main.show_screen("characters")
	elif passo == 4:
		main.show_screen("menu")
	elif passo >= 5 and passo - 5 < lutas.size():
		var l: Array = lutas[passo - 5]
		Game.match_cfg = {"mode": "arcade", "player": l[0], "opponent": l[1], "arena": "sertao", "difficulty": 1, "autoplay": true}
		main.show_screen("fight")
	elif passo >= 5 + lutas.size() + 1:
		print("MEM_RESULT pico_video=%.1f MB pico_ram=%.1f MB" % [pico_vid, pico_ram])
		get_tree().quit()
