extends Node
## Teste da Etapa 3 (áudio): toca músicas e falas em horários fixos; tools/testes/etapa3_mede.py mede a gravação.
## MODO=musicas | falas | abaixa | mistura
const T := 1.0 / 30.0
func espera(s: float) -> void:
	for i in int(round(s / T)): await get_tree().process_frame
func _ready() -> void:
	seed(1)
	await get_tree().process_frame
	Sfx.set_volumes(0.7, 0.9)
	match OS.get_environment("MODO"):
		"musicas":
			for m in Sfx.MUSIC:
				Sfx.music(m); await espera(18.0)
		"falas":
			for id in Elenco.ROSTER:
				for t in ["especial", "ult", "vitoria", "provoca"]:
					Sfx.voice(id, t, 1.0, true); await espera(5.0)
		"abaixa", "mistura":
			Sfx.music("music_eua"); await espera(6.0)
			if OS.get_environment("MODO") == "abaixa":
				AudioServer.set_bus_mute(AudioServer.get_bus_index("Vozes"), true)   # só a música, para medir
			for k in 4:
				Sfx.voice("evilasio", "provoca", 1.0, true); await espera(6.0)
	get_tree().quit()
