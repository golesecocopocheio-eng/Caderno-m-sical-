extends Node
## Teste automático de rede (desenvolvimento): dois jogos conversando pela rede.
## --nethost=personagem   ou   --netjoin=ip:personagem


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nethost="):
			var c := a.split("=")[1]
			Game.match_cfg.player = c
			Net.host("teste")
			print("NET host criado, código ", Net.code_for(Net.local_ip()))
			Net.peer_joined.connect(func(other: String):
				var d := Net.dupla(other)
				var cfg := {"mode": "online", "player": c, "opponent": d[0], "partner": "", "partner2": d[1], "arena": "sertao", "weather": "", "difficulty": 1, "autotest": true}
				Game.match_cfg = cfg
				Net.send_begin(cfg)
				Game.goto("fight"))
		if a.begins_with("--netjoin="):
			var p := a.split("=")[1].split(":")
			Game.match_cfg.player = p[1]
			Net.start_match.connect(func(cfg: Dictionary):
				Game.match_cfg = cfg.duplicate()
				Game.goto("fight"))
			Net.join(p[0])
			print("NET entrando em ", p[0])
