extends Node
## Testes da Etapa 2 nos 27 lutadores: botão fiel ao nome, tamanho das letras e Mixagem/nomes em rede.
## godot --headless --path . --fixed-fps 60 tools/testes/_etapa2.tscn   (com TELA=pasta e tela, salva fotos)
const DT := 1.0 / 60.0
var fight; var p1: Fighter; var p2: Fighter
var ok := {}; var ruim := {}; var falhas := []

func anota(t: String, certo: bool, txt: String) -> void:
	ok[t] = int(ok.get(t, 0)) + (1 if certo else 0); ruim[t] = int(ruim.get(t, 0)) + (0 if certo else 1)
	if not certo: falhas.append("%s: %s" % [t, txt])

func zera(d: float) -> void:
	for f in [p1, p2]:
		f.inp = Fighter.FInput.new(); f.set_state("idle"); f.vel = Vector2.ZERO; f.buffer = ""; f.running = false
		f.cur_atk = {}; f.anim_t += 5.0; f.mix_t = 0.0; f.prev_dir = 0; f.dir_hist = []
	p1.pos = Vector2(-d * 0.5, 0); p2.pos = Vector2(d * 0.5, 0); p1.facing = 1; p2.facing = -1

func passo() -> void:
	p1.step(DT); p2.step(DT); p1.inp.clear_presses(); p2.inp.clear_presses()

func _ready() -> void:
	await get_tree().process_frame
	var pasta := OS.get_environment("TELA")
	var menor := 99.0; var menor_nome := ""
	for id in Elenco.ROSTER:
		if fight: fight.free()
		Game.match_cfg = {"mode": "training", "player": id, "opponent": id, "arena": "japao", "difficulty": 1}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false); fight.sim_mode = true
		p1 = fight.p1; p2 = fight.p2
		var tc: TouchControls = fight.touch
		var nomes: Dictionary = p1.button_names()
		for par in [["punch", "a"], ["punch_h", "b"], ["kick", "x"], ["kick_h", "y"]]:
			for x in [0, 1, -1]:
				zera(4.0); p1.inp.x = x
				for i in 8: passo()
				p1.inp.set(par[0], true); passo()
				anota("botao fiel ao nome", String(p1.cur_atk.get("move_name", "")) == String(nomes[par[1]]), "%s %s dir %d: botao %s golpe %s" % [id, par[1], x, nomes[par[1]], p1.cur_atk.get("move_name", "?")])
			if tc.has_method("fit_name"):
				var f: Array = tc.fit_name(String(nomes[par[1]]), 54.0, false)
				if f[1] < menor: menor = f[1]; menor_nome = "%s: %s" % [id, nomes[par[1]]]
				anota("letra do nome >= 13", f[1] >= 13, "%s %s %s" % [id, nomes[par[1]], f])
		for par in [["punch", "el"], ["kick", "kn"]]:
			zera(1.0); p1.inp.x = 1; passo(); p1.inp.set(par[0], true); passo()
			anota("colado: cotovelada e joelhada", p1.cur_name == par[1], "%s %s" % [id, p1.cur_name])
		# rede: quem criou a sala aplica o controle do convidado
		zera(3.0); p2.mix_t = 3.0; fight.h_held = [1, false, false, false]; fight._apply_remote(p2)
		anota("mixagem inverte o convidado", p2.inp.x == -1, "%s %d" % [id, p2.inp.x])
		p2.mix_t = 0.0; fight._apply_remote(p2)
		anota("sem mixagem nao inverte", p2.inp.x == 1, id)
		# rede: o estado chega ao outro celular
		p2.mix_t = 2.5; p1.mix_t = 0.0
		p1.net_apply(p2.net_pack())
		anota("mixagem chega ao outro celular", absf(p1.mix_t - 2.5) < 0.01, "%s %.2f" % [id, p1.mix_t])
		# rede: nomes nos botões do convidado (tick real do convidado)
		zera(3.0); tc.moves = {}; tc.moves_for = ""; fight.g_inp = Fighter.FInput.new()
		fight._guest_tick(DT)
		var certo := true
		for k in nomes: certo = certo and String(tc.moves.get(k, "")) == String(nomes[k])
		anota("convidado ve os nomes", certo and String(tc.moves.get("sp", "")) != "", "%s %s" % [id, tc.moves])
		if pasta != "":
			fight.hud.visible = true; tc.visible = true; tc.queue_redraw()
			for i in 4: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [pasta, id])
	var a := 0; var b := 0
	for t in ok:
		print("%-34s ok %d  falhas %d" % [t, ok[t], ruim[t]]); a += ok[t]; b += ruim[t]
	for f in falhas.slice(0, 30): print(f)
	print("menor letra: ", menor, " (", menor_nome, ")")
	print("ETAPA2_RESULT ok=%d falhas=%d" % [a, b])
	get_tree().quit()
