extends Control
## Jogar com amigo pelo Wi-Fi (cada um no seu celular, sem internet).
## Um cria a sala e recebe um código; o outro digita o código ou toca na sala da lista.

var args := {}
var me := Elenco.PADRAO
var status: Label
var aux := ""               # auxiliar escolhido
var escolhendo_aux := false # o toque nos rostos troca o auxiliar (e não o lutador)
var b_lut: Button
var b_aux: Button
var code_lbl: Label
var rooms_box: VBoxContainer
var code_edit: LineEdit
var portrait_btns := {}
var found := {}
var join_t := -1.0
var mode := ""   # "", "host", "join"
var right: VBoxContainer
var share_row: HBoxContainer
var versao_ruim := false   # o aviso de versões diferentes fica na tela quando a conexão cai logo depois

## página de cada versão: o fluxo fudjango-apk.yml publica com este mesmo nome
const APK_LINK := "https://github.com/golesecocopocheio-eng/Caderno-m-sical-/releases/download/fudjango-v%s/FudjangoFight3D-v%s.apk"

const ARENAS := Arena.ALL


func _ready() -> void:
	UI.full_rect(self)
	me = String(Game.match_cfg.get("player", Elenco.PADRAO))
	if not (me in CharDB.ESCOLHA):   # o Fudjango é o chefão: fora do Wi-Fi também
		me = Elenco.PADRAO; Game.match_cfg.player = me
	var bg := ColorRect.new(); bg.color = Color(0.1, 0.05, 0.12); UI.full_rect(bg); add_child(bg)
	var m := MarginContainer.new(); UI.full_rect(m)
	for k in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + k, 28)
	add_child(m)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 30); m.add_child(h)
	var left := VBoxContainer.new(); left.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(left)
	left.add_child(UI.label("JOGAR COM AMIGO (Wi-Fi)", 40, UI.ORANGE, true))
	left.add_child(UI.label("Os dois celulares no mesmo Wi-Fi (ou um roteando para o outro). Não precisa de internet.", 18, UI.CREAM))
	aux = Apoio.escolhido(me); Game.match_cfg.partner = aux
	var abas := HBoxContainer.new(); abas.add_theme_constant_override("separation", 8); left.add_child(abas)
	b_lut = UI.wood_button("", 18); b_aux = UI.wood_button("", 18)
	for b in [b_lut, b_aux]:
		b.custom_minimum_size = Vector2(285, 54); b.clip_text = true; abas.add_child(b)
	b_lut.pressed.connect(func(): escolhendo_aux = false; _mark())
	b_aux.pressed.connect(func(): escolhendo_aux = true; _mark())
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; left.add_child(sc)
	var g := GridContainer.new(); g.columns = 8; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6)
	sc.add_child(g)
	for id in CharDB.ESCOLHA:
		var b := Button.new(); b.custom_minimum_size = Vector2(66, 66)
		var tr := TextureRect.new(); tr.texture = load("res://assets/img/portrait_%s.png" % id)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT); tr.offset_left = 3; tr.offset_top = 3; tr.offset_right = -3; tr.offset_bottom = -3
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(tr)
		b.pressed.connect(func(): _toca_rosto(id))
		g.add_child(b); portrait_btns[id] = b
	_mark()
	right = VBoxContainer.new(); right.custom_minimum_size = Vector2(470, 0); right.add_theme_constant_override("separation", 12)
	h.add_child(right)
	var b1 := UI.button("CRIAR SALA", 26, 460); b1.pressed.connect(_create); right.add_child(b1)
	var b2 := UI.button("ENTRAR NA SALA", 26, 460); b2.pressed.connect(_join_mode); right.add_child(b2)
	status = UI.label("", 20, Color(0.8, 0.95, 1.0)); status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size = Vector2(460, 0); right.add_child(status)
	code_lbl = UI.label("", 64, UI.ORANGE, true, 10); right.add_child(code_lbl)
	# convite para mandar ao amigo (link do jogo + código da sala)
	share_row = HBoxContainer.new(); share_row.add_theme_constant_override("separation", 10); share_row.visible = false
	right.add_child(share_row)
	var bz := UI.button("WHATSAPP", 22, 225, Color(0.15, 0.75, 0.35)); bz.pressed.connect(_share_whatsapp); share_row.add_child(bz)
	var bc := UI.button("COPIAR CONVITE", 22, 225); bc.pressed.connect(_copy_invite); share_row.add_child(bc)
	rooms_box = VBoxContainer.new(); right.add_child(rooms_box)
	var row := HBoxContainer.new(); right.add_child(row)
	code_edit = LineEdit.new(); code_edit.placeholder_text = "código (ex.: 43.17)"; code_edit.custom_minimum_size = Vector2(185, 56)
	code_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	code_edit.add_theme_font_size_override("font_size", 28); code_edit.visible = false
	row.add_child(code_edit)
	var paste := UI.button("Colar", 22, 120); paste.visible = false; paste.name = "paste"
	paste.pressed.connect(func():
		var cd := _code_in(DisplayServer.clipboard_get())
		if cd != "":
			code_edit.text = cd; _connect(Net.ip_from_code(cd))
		else:
			status.text = "Não achei código copiado. Copie o convite que o amigo mandou e toque em Colar.")
	row.add_child(paste)
	var go := UI.button("Entrar", 24, 150); go.visible = false; go.name = "go"
	go.pressed.connect(func(): _connect(Net.ip_from_code(code_edit.text)))
	row.add_child(go)
	var back := UI.button("Voltar", 22, 200); back.pressed.connect(func(): Net.stop(); Game.goto("menu")); right.add_child(back)
	Net.peer_joined.connect(_on_peer_joined)
	Net.joined_ok.connect(func(): status.text = "Conectado! Esperando quem criou a sala começar..."; join_t = -1.0)
	Net.join_failed.connect(_fail)
	Net.start_match.connect(_on_start)
	Net.room_found.connect(_on_room)
	Net.peer_left.connect(func(): if not versao_ruim: status.text = "O amigo saiu da sala.")
	Net.version_mismatch.connect(func(): versao_ruim = true; status.text = "Versões diferentes do jogo! Atualizem os dois celulares para a mesma versão e tentem de novo.")
	# testes automáticos da tela de sala
	for a in OS.get_cmdline_user_args():
		if a == "--lobbyhost":
			_create.call_deferred()
		if a.begins_with("--lobbyjoin="):
			var cd := a.split("=")[1]
			(func():
				_join_mode(); code_edit.text = cd; _connect(Net.ip_from_code(cd))).call_deferred()
	if Net.local_ip() == "":
		status.text = "Sem Wi-Fi: conecte os dois celulares no mesmo Wi-Fi, ou ligue o roteador (ponto de acesso) de um deles e conecte o outro nele."


func _mark() -> void:
	for id in portrait_btns.keys():
		portrait_btns[id].modulate = Color(1, 1, 1) if id == (aux if escolhendo_aux else me) else Color(0.6, 0.6, 0.6)
	b_lut.text = "LUTADOR: " + CharDB.get_char(me).name
	b_aux.text = "AUXILIAR: " + CharDB.get_char(aux).name
	b_lut.modulate = Color(0.65, 0.65, 0.65) if escolhendo_aux else Color.WHITE
	b_aux.modulate = Color.WHITE if escolhendo_aux else Color(0.65, 0.65, 0.65)


func _toca_rosto(id: String) -> void:
	Sfx.play("click")
	if escolhendo_aux:
		if id == me: return
		aux = id
		Apoio.guarda(me, aux); Game.save_data()
	else:
		me = id; aux = Apoio.escolhido(me)
	Game.match_cfg.player = me; Game.match_cfg.partner = aux
	_mark()


func _create() -> void:
	Sfx.play("click")
	var ip := Net.local_ip()
	if ip == "":
		status.text = "Sem Wi-Fi: conecte-se a um Wi-Fi ou ligue o roteador do celular."
		return
	if not Net.host(CharDB.get_char(me).name):
		status.text = "Não consegui criar a sala. Tente de novo."
		return
	mode = "host"; versao_ruim = false
	code_lbl.text = Net.code_for(ip)
	status.text = "Sala criada! Mande o convite para o amigo (WhatsApp ou copiar). Ele toca em ENTRAR NA SALA e usa este código:"
	_hide_join()
	share_row.visible = true


## o convite leva sempre a versão instalada neste celular: com versões diferentes a sala não conecta
static func link_do_jogo() -> String:
	var v := String(ProjectSettings.get_setting("application/config/version"))
	return APK_LINK % [v, v]


func _invite() -> String:
	return ("Bora lutar no FUDJANGO FIGHT! 🥊\n"
		+ "1) Baixe ou atualize o jogo (Android, versão %s, a mesma que a minha):\n%s\n" % [ProjectSettings.get_setting("application/config/version"), link_do_jogo()]
		+ "2) Entre no mesmo Wi-Fi que eu (ou no roteador do meu celular)\n"
		+ "3) Abra o jogo > JOGAR COM AMIGO > ENTRAR NA SALA\n"
		+ "Código da sala: %s" % code_lbl.text)


func _share_whatsapp() -> void:
	Sfx.play("click")
	DisplayServer.clipboard_set(_invite())
	OS.shell_open("https://wa.me/?text=" + _invite().uri_encode())
	status.text = "Convite aberto no WhatsApp (e copiado). Escolha o amigo e envie."


func _copy_invite() -> void:
	Sfx.play("click")
	DisplayServer.clipboard_set(_invite())
	status.text = "Convite copiado! Cole no WhatsApp, SMS ou onde quiser e mande para o amigo."


static func _code_in(t: String) -> String:
	# acha o código da sala num texto colado (ex.: "Código da sala: 43.17")
	var re := RegEx.new()
	re.compile("(?:sala:\\s*)?(\\d{1,3}(?:\\.\\d{1,3}){1,3})\\s*$")
	var m := re.search(t.strip_edges())
	return m.get_string(1) if m else ""


func _join_mode() -> void:
	Sfx.play("click")
	Net.stop()
	mode = "join"
	code_lbl.text = ""
	status.text = "Procurando salas no Wi-Fi... Se não aparecer, digite o código que está no celular do amigo."
	Net.listen_rooms()
	code_edit.visible = true
	right.find_child("go", true, false).visible = true
	right.find_child("paste", true, false).visible = true
	share_row.visible = false
	# se o convite do amigo já está copiado, o código entra sozinho
	var cd := _code_in(DisplayServer.clipboard_get())
	if cd != "":
		code_edit.text = cd
		status.text = "Achei o código %s do convite copiado. Toque em Entrar." % cd


func _hide_join() -> void:
	code_edit.visible = false
	right.find_child("go", true, false).visible = false
	right.find_child("paste", true, false).visible = false
	for c in rooms_box.get_children(): c.queue_free()
	found.clear()


func _on_room(ip: String, info: String) -> void:
	if mode != "join" or found.has(ip): return
	found[ip] = true
	var b := UI.button("Sala de %s" % info, 22, 460)
	b.pressed.connect(func(): _connect(ip))
	rooms_box.add_child(b)


func _connect(ip: String) -> void:
	Sfx.play("click")
	if ip.count(".") != 3:
		status.text = "Código inválido. Digite como aparece no celular do amigo (ex.: 43.17)."
		return
	if not Net.join(ip):
		_fail(); return
	versao_ruim = false
	status.text = "Conectando..."
	join_t = 7.0


func _fail() -> void:
	join_t = -1.0
	Net.stop()
	mode = "join"
	Net.listen_rooms()
	status.text = "Não consegui entrar. Confira se os dois estão no mesmo Wi-Fi e se o código está certo."


func _process(dt: float) -> void:
	if join_t > 0:
		join_t -= dt
		if join_t <= 0 and Net.role == "guest" and multiplayer.get_peers().is_empty():
			_fail()


func _on_peer_joined(char_id: String) -> void:
	# quem criou a sala decide arena e clima e começa a luta
	var d := Net.dupla(char_id)
	char_id = d[0]
	var cfg := {"mode": "online", "player": me, "opponent": char_id, "partner": aux, "partner2": d[1], "arena": ARENAS[randi() % ARENAS.size()],
		"weather": "rain" if randf() < 0.25 else "", "difficulty": 1}
	Game.match_cfg = cfg
	status.text = "%s entrou! Começando..." % CharDB.get_char(char_id).name
	Net.send_begin(cfg)
	await get_tree().create_timer(0.4).timeout
	Game.goto("fight")


func _on_start(cfg: Dictionary) -> void:
	var c := cfg.duplicate()
	Game.match_cfg = c
	Game.goto("fight")


## voltar (botão do celular ou Esc): fecha a sala e volta ao menu
func voltar() -> void:
	Net.stop()
	Game.goto("menu")
