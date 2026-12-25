extends Node
## Queda da conexão no jogo em rede, com dois processos no mesmo computador.
## Quem entrou na sala tem de continuar aberto quando quem criou some.
## Uso (dois terminais):
##   PAPEL=host MODO=fecha godot --headless --path . tools/testes/_wifi_queda.tscn      (MODO: fecha = sai da sala, some = processo morre)
##   PAPEL=guest godot --headless --path . tools/testes/_wifi_queda.tscn                ->  "WIFI_RESULT ok avisos=1"
var avisos := 0


func _ready() -> void:
	await get_tree().process_frame
	Net.peer_left.connect(func(): avisos += 1)
	if OS.get_environment("PAPEL") == "host":
		Net.host("teste")
		Net.peer_joined.connect(func(_c):
			await get_tree().create_timer(1.0).timeout
			if OS.get_environment("MODO") == "some": OS.kill(OS.get_process_id())
			Net.stop()
			await get_tree().create_timer(1.0).timeout
			get_tree().quit())
		await get_tree().create_timer(20.0).timeout
		get_tree().quit()
		return
	await get_tree().create_timer(1.0).timeout
	Net.join("127.0.0.1")
	var t := 0.0
	while avisos == 0 and t < 40.0:
		await get_tree().create_timer(0.1).timeout; t += 0.1
	await get_tree().create_timer(1.0).timeout
	# ainda dá para criar outra sala depois da queda
	var sala := Net.host("de novo")
	print("WIFI_RESULT %s avisos=%d sala_nova=%s" % ["ok" if avisos == 1 and sala else "FALHA", avisos, sala])
	Net.stop(); get_tree().quit()
