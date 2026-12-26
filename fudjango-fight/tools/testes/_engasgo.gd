extends Node
## Mede o engasgo quando um golpe acerta: tempo de cada quadro (com tela de verdade) e quais quadros tiveram pancada.
## Só mede; não muda nada do jogo.
## Uso (precisa de tela; no servidor: xvfb-run):
##   godot --path . --rendering-driver opengl3 tools/testes/_engasgo.tscn -- [--modo=luta|batida] [--luta=ze,fabio]
##        [--segundos=40] [--csv=/tmp/engasgo.csv]
## modo luta: computador x computador com tudo ligado; marca o quadro depois de cada pancada.
## modo batida: treino parado; a cada 40 quadros força uma pancada (fraca, forte, chute, poder, defesa) no mesmo ponto.
## modo partes: cada pedaço do efeito de pancada sozinho (faísca, anel, vento, estrela, garra, som, voz...), 2 vezes.
## Para medir a 1ª vez de verdade, apague antes o cache de desenhos: user://shader_cache (e ~/.cache/mesa_shader_cache).
## Com LP_DEBUG=fs (placa por software llvmpipe) mostra em que quadro cada desenho novo foi preparado (QUADRO/NOVOS).
var main: Node
var fight: Node
var modo := "luta"
var luta := ["ze", "fabio"]
var segundos := 40.0
var csv := ""
var t0 := 0
var ult := 0
var quadros: Array = []        # [ms, pancada(0/1), tipo, n_pancada]
var pancada_agora := ""
var n_pancadas := 0
var tempo := 0.0
var conectado := false
var espera_inicio := 3.0
var batida_i := 0
var batida_q := 0
var custo_script: Array = []   # [tipo, ms] só o código da pancada (sem desenhar)
const BATIDAS := [
	["fraca", {"dmg": 40, "sound": "punch", "limb": "hand_f"}],
	["forte", {"dmg": 90, "sound": "punch", "limb": "hand_f"}],
	["chute", {"dmg": 50, "sound": "kick", "limb": "foot_f"}],
	["poder", {"dmg": 60, "sound": "punch", "limb": "hand_f", "kind": "special"}],
]


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--modo="): modo = a.split("=")[1]
		elif a.begins_with("--luta="): luta = Array(a.split("=")[1].split(","))
		elif a.begins_with("--segundos="): segundos = float(a.split("=")[1])
		elif a.begins_with("--csv="): csv = a.split("=")[1]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	if modo == "batida":
		Game.match_cfg = {"mode": "training", "player": luta[0], "opponent": luta[1], "arena": "sertao", "difficulty": 1}
	else:
		Game.match_cfg = {"mode": "arcade", "player": luta[0], "opponent": luta[1], "arena": "sertao", "difficulty": 1, "autoplay": true}
	main.show_screen("fight")


func _on_struck(_a, _d, result: String, _atk, _p) -> void:
	pancada_agora = result
	n_pancadas += 1


func _process(dt: float) -> void:
	var agora := Time.get_ticks_usec()
	var ms := (agora - ult) / 1000.0 if ult > 0 else 0.0
	ult = agora
	if not conectado:
		fight = main.current if main.current and main.current.has_method("_on_struck") else null
		if fight and fight.p1 and fight.p2:
			fight.p1.struck.connect(_on_struck); fight.p2.struck.connect(_on_struck)
			conectado = true
		return
	tempo += dt
	if tempo < espera_inicio:
		pancada_agora = ""
		return
	# o quadro medido agora inclui o desenho do quadro anterior (onde a pancada apareceu)
	_texturas_novas(ms)
	if OS.has_environment("LP_DEBUG"):
		printerr("QUADRO %d %.0f %s" % [quadros.size(), ms, pancada_agora])
		var novos: Array = []
		_nos_novos(fight, novos)
		if novos.size() > 0: printerr("NOVOS %d %s" % [quadros.size(), ", ".join(novos)])
	var proc := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var tex := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6
	var bufm := Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1e6
	var obj := Performance.get_monitor(Performance.OBJECT_COUNT)
	var st := "%s/%s|%s/%s" % [fight.p1.state, fight.p1.cur_name, fight.p2.state, fight.p2.cur_name]
	quadros.append([ms, 1 if pancada_agora != "" else 0, pancada_agora, n_pancadas, proc, tex, bufm, obj, st])
	pancada_agora = ""
	if modo == "partes":
		batida_q += 1
		fight.p1.pos.x = -0.7; fight.p2.pos.x = 0.7
		if batida_q % 30 == 0:
			var k := batida_i % PARTES.size()
			if batida_i >= PARTES.size() * 2:
				_fim(); return
			var c0 := Time.get_ticks_usec()
			_parte(PARTES[k])
			custo_script.append([PARTES[k], (Time.get_ticks_usec() - c0) / 1000.0])
			pancada_agora = PARTES[k] + ("#1" if batida_i < PARTES.size() else "#2")
			batida_i += 1
		return
	if modo == "batida":
		batida_q += 1
		fight.p1.pos.x = -0.7; fight.p2.pos.x = 0.7
		if batida_q % 40 == 0:
			var b: Array = BATIDAS[batida_i % BATIDAS.size()] if batida_i % 5 != 4 else ["defesa", {"dmg": 40}]
			batida_i += 1
			var res := "block" if b[0] == "defesa" else "hit"
			var c0 := Time.get_ticks_usec()
			fight._on_struck(fight.p1, fight.p2, res, b[1], Vector3(0.0, 1.2, 0.3))
			custo_script.append([String(b[0]), (Time.get_ticks_usec() - c0) / 1000.0])
			pancada_agora = String(b[0])   # marca a pancada no quadro seguinte
	if tempo >= espera_inicio + segundos:
		_fim()


const PARTES := ["spark", "anel", "vento", "estrela", "garra", "flash_tela", "som", "voz", "pisca", "aviso", "combo", "pancada"]


func _parte(n: String) -> void:
	var p := Vector3(0.0, 1.2, 0.3)
	match n:
		"spark": fight._spark(p, Color(1, 0.85, 0.3), 1.0)
		"anel": fight._power_burst(p, Color(1.0, 0.95, 0.8), "ring", 0.55, 1)
		"vento": fight._power_burst(p, Color(1, 1, 1, 0.8), "wind", 0.7, 1)
		"estrela": fight._power_burst(p, Color(1, 0.4, 0.8), "star", 0.8, 1)
		"garra": fight._claw_marks(p, 1, 1, false)
		"flash_tela": fight._screen_flash(0.18)
		"som": Sfx.play("punch")
		"voz": Sfx.voice(fight.p1.char_id, "golpe", 0.9)
		"pisca": fight.p2.model.set_flash(0.08, Color(1, 1, 1))
		"aviso": fight._popup("CONTRA-ATAQUE!", Color(0.4, 1.0, 0.5))
		"combo": fight.combo_label.text = "%d GOLPES!" % 3
		"pancada": fight._on_struck(fight.p1, fight.p2, "hit", {"dmg": 40, "sound": "punch", "limb": "hand_f"}, p)


var arquivos: Array = []      # todos os recursos do jogo ainda não carregados
var tex_iniciado := false


func _lista(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".png") or f.ends_with(".ogg") or f.ends_with(".wav") or f.ends_with(".tres") or f.ends_with(".gdshader"):
			arquivos.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_lista(dir.path_join(d))


## lista os arquivos que o jogo carregou desde o quadro anterior (carregados na hora da luta)
func _texturas_novas(ms: float) -> void:
	if not tex_iniciado:
		_lista("res://assets"); _lista("res://shaders"); tex_iniciado = true
	var novas: Array = []
	for i in range(arquivos.size() - 1, -1, -1):
		if ResourceLoader.has_cached(arquivos[i]):
			novas.append(String(arquivos[i]).get_file()); arquivos.remove_at(i)
	if novas.size() > 0 and quadros.size() > 0:
		print("ENGASGO carregou (quadro %d, %.0fms): %s" % [quadros.size(), ms, ", ".join(novas)])


var chaves := {}


func _nos_novos(n: Node, out: Array) -> void:
	if n is GeometryInstance3D and (n as Node3D).is_visible_in_tree():
		var mat: Material = (n as GeometryInstance3D).material_override
		if mat == null and n is MeshInstance3D and (n as MeshInstance3D).mesh and (n as MeshInstance3D).mesh.get_surface_count() > 0:
			mat = (n as MeshInstance3D).get_active_material(0)
		var mk := ""
		if mat is StandardMaterial3D:
			var m := mat as StandardMaterial3D
			mk = "std(tex=%s,tr=%d,sh=%d,bb=%d,cull=%d,em=%s)" % [m.albedo_texture != null, m.transparency, m.shading_mode, m.billboard_mode, m.cull_mode, m.emission_enabled]
		elif mat is ShaderMaterial:
			mk = "shader(%s)" % (mat as ShaderMaterial).shader.resource_path.get_file()
		var k := "%s %s" % [n.get_class(), mk]
		if not chaves.has(k):
			chaves[k] = true
			out.append("%s<%s/%s>" % [k, n.get_parent().name, n.name])
	for c in n.get_children():
		_nos_novos(c, out)


func _fim() -> void:
	var sem: Array = []; var com: Array = []
	var primeiras: Array = []
	var vistos := {}
	for q in quadros:
		if q[1] == 1:
			com.append(q[0])
			if not vistos.has(q[2]):
				vistos[q[2]] = true; primeiras.append("%s=%.1fms" % [q[2], q[0]])
		else:
			sem.append(q[0])
	sem.sort(); com.sort()
	var med := func(a: Array) -> float: return a[a.size() / 2] if a.size() > 0 else 0.0
	var p95 := func(a: Array) -> float: return a[int(a.size() * 0.95)] if a.size() > 0 else 0.0
	var mx := func(a: Array) -> float: return a[a.size() - 1] if a.size() > 0 else 0.0
	var acima := func(a: Array, lim: float) -> int: return a.filter(func(x): return x > lim).size()
	print("ENGASGO quadros sem pancada: %d  mediana=%.1fms  p95=%.1fms  max=%.1fms  >2x mediana=%d" % [sem.size(), med.call(sem), p95.call(sem), mx.call(sem), acima.call(sem, 2.0 * med.call(sem))])
	print("ENGASGO quadros com pancada: %d  mediana=%.1fms  p95=%.1fms  max=%.1fms  >2x mediana=%d" % [com.size(), med.call(com), p95.call(com), mx.call(com), acima.call(com, 2.0 * med.call(sem))])
	if custo_script.size() > 0:
		var cs: Array = custo_script.map(func(x): return "%s=%.2f" % x)
		print("ENGASGO código da pancada (ms): %s" % ", ".join(cs))
	print("ENGASGO primeira de cada tipo: %s" % ", ".join(primeiras))
	if csv != "":
		var f := FileAccess.open(csv, FileAccess.WRITE)
		f.store_line("ms,pancada,tipo,n,proc_ms,tex_mb,buf_mb,objetos,estados")
		for q in quadros: f.store_line("%.2f,%d,%s,%d,%.2f,%.2f,%.2f,%d,%s" % q)
		f.close()
	print("ENGASGO_RESULT modo=%s luta=%s sem_mediana=%.1f com_mediana=%.1f com_p95=%.1f com_max=%.1f" % [modo, ",".join(luta), med.call(sem), med.call(com), p95.call(com), mx.call(com)])
	get_tree().quit()
