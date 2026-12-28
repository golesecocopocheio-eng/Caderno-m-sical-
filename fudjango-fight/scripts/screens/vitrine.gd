extends Node
## VER PODERES (tela Personagens, 28/12/2026): o lutador mostra os 5 poderes de comando e os 3 supremos,
## um de cada vez, num treino contra um boneco, com o nome e o comando de cada um na tela.
## Voltar retorna para Personagens no mesmo lutador. Nada aqui muda golpe, dano ou progresso salvo.

var args := {}
var fight: Node
var p1: Fighter
var p2: Fighter
var id := ""
var lista := []          # [comando, nome, supremo?, movimento]  (Fight.lista_poderes)
var i := -1              # item que está passando
var t := 0.0             # tempo no item atual
var espera := 0.6        # pausa antes do próximo
var soltou := false
var terminou := false
var nome_lbl: Label
var cmd_lbl: Label
var conta_lbl: Label
var topo: Control

const BONECO := "leo"
const ANTES := 1.4       # tempo para ler o nome e o comando antes do poder sair
const DIST := {"lanca": 3.0, "arma": 1.6, "desliza": 2.4, "brota": 2.6, "chuva": 2.4, "chao": 2.3, "puxa": 2.8, "contra": 1.3}


func _ready() -> void:
	var ros: Array = CharDB.ROSTER
	var idx := clampi(int(args.get("index", 0)), 0, ros.size() - 1)
	id = String(args.get("char", ros[idx]))
	var vs := BONECO if id != BONECO else "ze"
	Game.match_cfg = {"mode": "training", "player": id, "opponent": vs, "arena": "pier_por_do_sol", "difficulty": 1}
	fight = load("res://scripts/fight.gd").new()
	fight.vitrine = true
	add_child(fight)
	p1 = fight.p1; p2 = fight.p2
	fight.ai.mode = "idle"
	fight.touch.visible = false
	if fight.touch2: fight.touch2.visible = false
	if fight.train_panel: fight.train_panel.visible = false
	lista = fight.lista_poderes(p1)
	_monta_tela()


func _monta_tela() -> void:
	var layer := CanvasLayer.new(); layer.layer = 20; add_child(layer)
	var root := Control.new(); UI.full_rect(root); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(root)
	var col: Color = p1.data.color
	topo = VBoxContainer.new(); topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	topo.anchor_right = 1.0; topo.offset_top = 118; topo.add_theme_constant_override("separation", 0)
	root.add_child(topo)
	conta_lbl = UI.label("", 24, Color(1, 0.85, 0.5)); conta_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome_lbl = UI.label("", 56, col.lightened(0.4), true, 12); nome_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cmd_lbl = UI.label("", 30, Color(0.7, 0.95, 1.0), false, 8); cmd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for l in [conta_lbl, nome_lbl, cmd_lbl]:
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE; topo.add_child(l)
	if lista.is_empty():
		nome_lbl.text = p1.data.name; cmd_lbl.text = "Este lutador não tem poderes de comando"
	# barra de baixo
	var bar := HBoxContainer.new()
	bar.anchor_top = 1.0; bar.anchor_bottom = 1.0; bar.anchor_right = 1.0
	bar.offset_left = 14; bar.offset_top = -84; bar.offset_bottom = -14; bar.offset_right = -14
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 10)
	root.add_child(bar)
	var mk := func(tx: String, w: float, cb: Callable) -> Button:
		var b := UI.button(tx, 22, w); b.custom_minimum_size.y = 64; b.pressed.connect(cb); bar.add_child(b); return b
	mk.call("◀ Lutador", 170, func(): _troca(-1))
	mk.call("Ver de novo", 190, func(): _recomeca())
	mk.call("Lutador ▶", 170, func(): _troca(1))
	mk.call("Voltar", 150, func(): voltar())


func _process(dt: float) -> void:
	if p1 == null or fight.phase != "fight" or terminou:
		return
	p1.inp.clear_presses(); p1.inp.x = 0; p1.inp.down = false
	p2.hp = maxf(p2.hp, Fighter.MAX_HP * 0.35)
	if lista.is_empty():
		return
	t += dt
	if i < 0 or (soltou and _acabou() and t > espera):
		_proximo()
		return
	if not soltou and t > ANTES:
		_solta(lista[i])


## o golpe terminou: lutador de volta ao normal, sem cena de supremo nem objeto do poder na tela
func _acabou() -> bool:
	if t < ANTES + 1.6: return false   # o poder à distância ainda está voando
	if t > 11.0: return true   # segurança: nunca fica parado
	var livre: bool = p1.state in ["idle", "walk"] and not p1.cinematic and not p2.cinematic and not fight.cm_props.has(p1)
	if not livre:
		espera = t + 0.7
	return livre


func _proximo() -> void:
	i += 1
	if i >= lista.size():
		_fim(); return
	var it: Array = lista[i]
	t = 0.0; soltou = false; espera = 0.0
	_zera(it)
	var sup: bool = it[2]
	var n_pod := lista.filter(func(x): return not x[2]).size()
	var n_sup := lista.size() - n_pod
	conta_lbl.text = ("SUPREMO %d de %d" % [i - n_pod + 1, n_sup]) if sup else ("PODER %d de %d" % [i + 1, n_pod])
	nome_lbl.text = String(it[1]).to_upper()
	cmd_lbl.text = String(it[0])
	cmd_lbl.add_theme_color_override("font_color", Color(1.0, 0.7, 0.35) if sup else Color(0.7, 0.95, 1.0))
	nome_lbl.pivot_offset = Vector2(get_viewport().get_visible_rect().size.x * 0.5, 30)
	nome_lbl.scale = Vector2.ONE * 1.25; nome_lbl.modulate.a = 0.0; topo.modulate.a = 1.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(nome_lbl, "scale", Vector2.ONE, 0.3); tw.parallel().tween_property(nome_lbl, "modulate:a", 1.0, 0.2)
	Sfx.play("whoosh", 1.2 if sup else 1.4, 0.4)


## põe os dois na distância certa para o poder, com vida e energia cheias
func _zera(it: Array) -> void:
	for pr in fight.projectiles: pr.node.queue_free()
	fight.projectiles.clear()
	var d := 1.6
	if not it[2]:
		var kd := String(p1.kit.cmds[it[3]])
		if ComandoFX.tem(kd): d = float(DIST.get(String(ComandoFX.CMDS[kd].tipo), 2.2))
		else: d = 2.2
	for f in [p1, p2]:
		f.inp.clear_presses(); f.inp.x = 0; f.inp.down = false; f.inp.block = false
		f.set_state("idle"); f.vel = Vector2.ZERO; f.hp = Fighter.MAX_HP
	p1.energy = 100.0; p2.energy = 0.0
	var x := -d * 0.5 - 0.3
	p1.pos = Vector2(x, 0); p2.pos = Vector2(x + d, 0); p1.facing = 1; p2.facing = -1


func _solta(it: Array) -> void:
	soltou = true
	# na hora do golpe o próprio jogo escreve o nome dele: a legenda daqui sai de cena
	var tw := create_tween(); tw.tween_property(topo, "modulate:a", 0.0, 0.2)
	p1.energy = 100.0
	if it[2]:
		# supremo: ULT parado, → + ULT ou ← + ULT
		p1.inp.x = 0 if String(it[3]) == "" else (p1.facing if String(it[3]) == "frente" else -p1.facing)
		p1.inp.super_ = true
	else:
		p1.inp.poder = String(it[3]); p1.inp.special = true


func _fim() -> void:
	terminou = true
	conta_lbl.text = ""
	topo.modulate.a = 1.0
	nome_lbl.text = "É ISSO AÍ!"
	cmd_lbl.text = "Toque em Ver de novo ou escolha outro lutador"
	p1.set_state("victory")


func _recomeca() -> void:
	i = -1; t = 0.0; terminou = false
	if fight.phase != "fight": return
	for f in [p1, p2]: f.set_state("idle")


func _troca(passo: int) -> void:
	var ros: Array = CharDB.ROSTER
	var n := (ros.find(id) + passo + ros.size()) % ros.size()
	Game.goto("poderes", {"index": n})


func voltar() -> void:
	Game.goto("characters", {"index": maxi(0, CharDB.ROSTER.find(id))})
