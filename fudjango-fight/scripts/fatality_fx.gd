extends Node
class_name FatalityFX
## Cena do FATALITY (5.10.54; com emoção na 5.10.70): o golpe final é uma cena de cinema, igual para todos em tempo
## e força, cada um com o seu objeto, som e efeito (Fatalities.LISTA).
##   1. OLHAR: corte para o adversário, sem forças: ele vê o que vem, treme e respira curto; o coração acelera;
##   2. CARGA: corte para o vencedor: enche o peito, abaixa e prende a força até tremer, e diz a frase dele;
##   3. GOLPE: avança com tudo; quadro de impacto em preto e branco, pausa e câmera lenta; o corpo sente a pancada;
##   4. FINAL do tipo dele (explode / launch / crush / vanish), com o objeto do lutador;
##   5. FÔLEGO e GRITO: silêncio, ele respira cansado, olha, e solta o grito da vitória: "FATALITY!".
## Nada de sangue: efeitos mágicos e de desenho animado. O rosto não muda: a emoção é do corpo, da câmera e do som.
## O Sanka (baile) segue com a cena dele.

const OLHAR := 1.25        # o adversário vê o golpe chegando (s)
const LONGE := 1.75        # distância entre os dois antes do golpe
const REACAO := 0.34       # a pancada sentida, antes do fim próprio de cada um (s de jogo, parte em câmera lenta)
const BATIDAS := [0.05, 0.62, 1.12, 1.55, 1.92, 2.2]   # coração acelerando
const PREPARO := 1.05      # carga de energia antes do golpe (s)
const ATE_PANCADA := 0.32  # do começo do golpe até a pancada (s)
const LENTA := 0.3         # velocidade da câmera lenta na pancada
const LENTA_DURA := 0.5    # quanto dura a câmera lenta (s de relógio de verdade)
const FAIXA := 0.11        # altura de cada faixa preta (fração da tela)
## redemoinho de tinta do portal do Mathias (cores do arco-íris girando para o centro)
const PORTAL_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
void fragment() {
	vec2 p = UV - vec2(0.5);
	float r = length(p) * 2.0;
	float a = atan(p.y, p.x) / 6.2832 + r * 1.6 - TIME * 1.4;
	vec3 c = 0.5 + 0.5 * cos(6.2832 * (vec3(0.0, 0.33, 0.67) + a * 3.0));
	c = mix(vec3(1.0), c, smoothstep(0.0, 0.35, r));
	ALBEDO = c;
	ALPHA = (1.0 - smoothstep(0.82, 1.0, r)) * 0.95;
}
"""

var fight: Node            # a luta (fight.gd)
var w: Fighter             # vencedor
var l: Fighter             # adversário
var F: Dictionary          # ficha do fatality
var col := Color.WHITE
var t := 0.0               # tempo da cena (s de jogo)
var etapa := "olhar"       # olhar -> carga -> golpe -> final -> folego -> grito -> fim
var prop: Sprite3D
var portal: MeshInstance3D
var faixas: Array[ColorRect] = []
var acabou := false
var w_idx := 0
var t_carga := 0.0
var t_golpe := 0.0
var alto := 0.0            # até onde a câmera já subiu acompanhando o voo


static func tem_cena(id: String) -> bool:
	return String(Fatalities.of(id).kind) != "baile"


func comeca(fi: Node, vencedor: Fighter, perdedor: Fighter, idx: int) -> void:
	fight = fi; w = vencedor; l = perdedor; w_idx = idx
	F = Fatalities.of(w.char_id)
	col = ClanSuperPowerSystem.color(w.char_id)
	_faixas_entram()
	fight.touch.visible = false   # os botões não cobrem a cena
	if fight.touch2: fight.touch2.visible = false
	fight.hud.visible = false      # barras de vida e contador saem durante a cena (voltam no fim)
	fight.combo_label.visible = false   # o contador de golpes não aparece por cima da cena
	fight._announce("", "", UI.ORANGE)
	w.set_state("idle"); l.set_state("idle")
	Sfx.play("em_grave", 0.8, 0.9); Sfx.play("em_ar", 1.25, 0.8)
	_tela(0.55, 0.75)
	for b in BATIDAS:
		_depois(b, func(): if fight.emo_tela: fight.emo_tela.bate_coracao(1.0))
	_corta()
	_depois(OLHAR, _carga)


func _tela(cinza: float, bordas: float) -> void:
	if fight.emo_tela: fight.emo_tela.clima(cinza, bordas)


## corte seco de cinema: a câmera já começa no lugar novo
func _corta() -> void:
	var c := camera()
	if not c.is_empty(): fight.cam_pos = c[0]; fight.cam_look = c[1]


func _carga() -> void:
	if not is_instance_valid(w) or not is_instance_valid(l): return
	etapa = "carga"; t_carga = t
	_corta(); _tela(0.15, 0.6)
	# o nome do golpe final aparece já na carga
	fight._popup(String(F.name).to_upper(), col.lightened(0.35), PREPARO + 0.3)
	Sfx.voice(w.char_id, "fatal")
	Sfx.play("special", 0.55, 0.9); Sfx.play("thunder", 0.6, 0.7)
	if F.get("uso", "") == "fundo":
		_prop_fundo()
	# anéis de energia sobem do chão, na cor do lutador
	for i in 4:
		_depois(i * 0.26, func():
			if not is_instance_valid(w): return
			fight._power_burst(Vector3(w.pos.x, 0.08 + i * 0.35, 0.3), col, "ring", 1.4 + i * 0.25, w.facing)
			if i % 2 == 0: fight._power_burst(Vector3(w.pos.x, 0.5, -0.3), col, String(F.fx), 0.7, w.facing)
			if w.model: w.model.set_flash(0.18, col.lightened(0.4))
			Sfx.play("whoosh", 0.7 + i * 0.12, 0.6))
	if F.get("uso", "") == "cai":
		_depois(PREPARO + ATE_PANCADA - 0.42, _prop_cai)
	elif F.get("uso", "") == "pancada":
		_depois(PREPARO + ATE_PANCADA - 0.22, _prop_pancada)
	_depois(PREPARO, _golpe)


## o tempo da cena anda junto com o jogo (a câmera lenta também deixa a cena lenta)
func _depois(seg: float, fn: Callable) -> void:
	get_tree().create_timer(seg).timeout.connect(func():
		if not acabou and is_instance_valid(fight) and fight.is_inside_tree(): fn.call())


func _process(dt: float) -> void:
	t += dt
	if acabou or not is_instance_valid(w) or not is_instance_valid(l) or w.model == null or l.model == null: return
	match etapa:
		"olhar": l.model.sente("medo")
		"carga": l.model.sente("medo"); w.model.sente("raiva")
		"golpe": l.model.sente("medo")
		"final": l.model.sente("dor")
		"folego": w.model.sente("folego")
		"grito":
			w.model.sente("grito")
			if not fight.dupla_fim.is_empty() and is_instance_valid(fight.dupla_fim.ap): fight.dupla_fim.ap.model.sente("grito")


# ---------------------------------------------------------------- faixas de cinema
func _faixas_entram() -> void:
	var lay: CanvasLayer = fight.layer
	var vp: Vector2 = fight.get_viewport().get_visible_rect().size
	var h := vp.y * FAIXA
	for cima in [true, false]:
		var r := ColorRect.new()
		r.color = Color(0, 0, 0, 1)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.anchor_left = 0.0; r.anchor_right = 1.0
		if cima:
			r.anchor_top = 0.0; r.anchor_bottom = 0.0; r.offset_top = -h; r.offset_bottom = 0.0
		else:
			r.anchor_top = 1.0; r.anchor_bottom = 1.0; r.offset_top = 0.0; r.offset_bottom = h
		lay.add_child(r)
		lay.move_child(r, fight.flash_rect.get_index())   # embaixo do clarão e dos letreiros
		faixas.append(r)
		var tw := create_tween()
		if cima:
			tw.tween_property(r, "offset_top", 0.0, 0.3); tw.parallel().tween_property(r, "offset_bottom", h, 0.3)
		else:
			tw.tween_property(r, "offset_top", -h, 0.3); tw.parallel().tween_property(r, "offset_bottom", 0.0, 0.3)


func _faixas_saem() -> void:
	for r in faixas:
		if not is_instance_valid(r): continue
		var tw := r.create_tween()
		tw.tween_property(r, "modulate:a", 0.0, 0.35)
		tw.tween_callback(r.queue_free)
	faixas.clear()


# ---------------------------------------------------------------- objeto do lutador (prop)
func _novo_prop(altura: float) -> Sprite3D:
	var nome := String(F.get("prop", ""))
	if nome == "" or not ResourceLoader.exists("res://assets/img/fx/%s.png" % nome):
		return null
	var sp: Sprite3D = Powers.sprite(nome, altura)
	sp.flip_h = w.facing < 0
	fight.add_child(sp)
	prop = sp
	return sp


## atrás do adversário, grande, sobe do chão e brilha (lua, farol, onda, caixa de som...)
func _prop_fundo() -> void:
	var sp := _novo_prop(2.7)
	if sp == null: return
	sp.position = Vector3(l.pos.x + w.facing * 0.6, 0.2, -1.3)
	sp.modulate = Color(1, 1, 1, 0)
	sp.scale = Vector3.ONE * 0.6
	var tw := sp.create_tween()
	tw.tween_property(sp, "modulate:a", 0.95, 0.5)
	tw.parallel().tween_property(sp, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sp, "position:y", 1.45, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## cai do céu bem em cima do adversário na hora da pancada (marreta, jacaré, cacho de banana)
func _prop_cai() -> void:
	var sp := _novo_prop(1.25)
	if sp == null: return
	sp.position = Vector3(l.pos.x, 6.0, 0.45)
	var tw := sp.create_tween()
	tw.tween_property(sp, "position:y", 1.7, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(sp, "position:y", 2.1, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(sp, "position:y", 1.6, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


## entra voando do lado do vencedor e acerta (pizza gigante, luva de boxe)
func _prop_pancada() -> void:
	var sp := _novo_prop(1.0)
	if sp == null: return
	sp.position = Vector3(w.pos.x - w.facing * 2.5, 1.2, 0.5)
	var tw := sp.create_tween()
	tw.tween_property(sp, "position:x", l.pos.x - w.facing * 0.15, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(sp, "rotation:z", -w.facing * 0.6, 0.22)
	tw.tween_property(sp, "position:x", l.pos.x - w.facing * 0.55, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## aparece ao lado do adversário e o puxa para dentro (panela, taça, disco, carta, quadro do Mathias)
func _prop_dentro() -> Sprite3D:
	var sp := _novo_prop(1.7)
	if sp == null: return null
	sp.position = Vector3(l.pos.x + w.facing * 1.05, 0.95, 0.4)
	sp.scale = Vector3.ONE * 0.05
	var tw := sp.create_tween()
	tw.tween_property(sp, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if F.get("portal", false):
		# o quadro do Mathias vira um portal: redemoinho de tinta colorida dentro da moldura
		var dm := QuadMesh.new(); dm.size = Vector2(1.1, 1.1)
		var sh := Shader.new()
		sh.code = PORTAL_SHADER
		var mat := ShaderMaterial.new(); mat.shader = sh
		portal = MeshInstance3D.new(); portal.mesh = dm; portal.material_override = mat
		portal.position = sp.position + Vector3(0, 0.0, -0.05)
		portal.scale = Vector3.ONE * 0.05
		fight.add_child(portal)
		var tp := portal.create_tween()
		tp.tween_property(portal, "scale", Vector3.ONE, 0.35)
	return sp


# ---------------------------------------------------------------- o golpe
func _golpe() -> void:
	if not is_instance_valid(w) or not is_instance_valid(l): return
	etapa = "golpe"; t_golpe = t
	_corta(); _tela(0.0, 0.45)
	w._start_attack("hp")
	Sfx.play("special", 0.6); Sfx.play("whoosh", 0.8)
	# avança com o corpo todo, deixando rastro, e chega na hora da pancada
	create_tween().tween_method(func(v: float): if is_instance_valid(w): w.pos.x = v, w.pos.x, l.pos.x - w.facing * 1.0, ATE_PANCADA * 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 4:
		_depois(0.05 + i * 0.055, func(): if is_instance_valid(w) and w.model: w.model._spawn_ghost(col, 0.25))
	_depois(ATE_PANCADA, _pancada)


func _pancada() -> void:
	if not is_instance_valid(w) or not is_instance_valid(l): return
	etapa = "final"
	var mid := Vector3(l.pos.x, 1.0, 0.3)
	# câmera lenta: o relógio volta sozinho, mesmo se a luta sair da tela
	Engine.time_scale = LENTA
	get_tree().create_timer(LENTA_DURA, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
	Sfx.play("ko", 0.8); Sfx.play(String(F.get("som", "punch")), 1.0, 1.0)
	Sfx.play("em_grave", 1.0, 1.0)
	fight.shake = 0.6; fight._screen_flash(0.25); fight.hitstop = 0.14
	if fight.emo_tela: fight.emo_tela.impacto(0.1)
	_tela(0.0, 0.3)
	# 5.10.70: menos efeito na frente, para ver os dois corpos na hora da pancada
	fight._power_burst(mid, col, String(F.fx), 1.7, w.facing)
	fight._power_burst(mid, Color(1, 1, 1), "ring", 2.4, w.facing)
	l.model._dust_puff(20, 1.1)
	create_tween().tween_method(func(v: float): if is_instance_valid(l): l.pos.x = v, l.pos.x, l.pos.x + w.facing * 0.22, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fight._spark(mid, col.lightened(0.4), 2.2)
	if F.has("fx2"):
		fight._power_burst(mid, col, String(F.fx2), 1.8, w.facing)
	var n := int(F.get("garras", 0))
	for i in n:   # o Fudjango: sete riscos de garra, um atrás do outro
		_depois(i * 0.07, func(): fight._claw_marks(mid + Vector3(randf_range(-0.25, 0.25), randf_range(-0.35, 0.35), 0.05), w.facing, 1, i % 2 == 0))
	fight._fatal_dupla_bate(mid)
	var uso := String(F.get("uso", ""))
	if prop and uso in ["cai", "pancada"]:
		# o objeto bate, quica e some
		var tp := prop.create_tween()
		tp.tween_interval(0.35)
		tp.tween_property(prop, "modulate:a", 0.0, 0.4)
		fight._power_burst(Vector3(l.pos.x, 0.1, 0.3), col, "rock", 1.6, 1)
	var alvo: Sprite3D = _prop_dentro() if uso == "dentro" else null
	_depois(REACAO, func(): if is_instance_valid(l) and is_instance_valid(w): _final(alvo))


func _final(alvo: Sprite3D) -> void:
	var m: FighterModel = l.model
	var mid := Vector3(l.pos.x, 1.0, 0.3)
	var tw := create_tween()
	match String(F.kind):
		"explode":
			# fica branco, incha e estoura em brilho na cor do vencedor
			tw.tween_method(func(v: float): m.set_flash(v, Color(1, 1, 1)), 0.2, 1.0, 0.25)
			tw.parallel().tween_property(m, "scale", Vector3(1.15, 1.15, 1.15), 0.25)
			tw.tween_callback(func():
				Sfx.play("kv_explode", 1.0, 0.9); fight.shake = 0.5; fight._screen_flash(0.5)
				for i in 4:
					fight._power_burst(mid + Vector3(randf_range(-0.6, 0.6), randf_range(-0.8, 0.8), 0), col, String(F.fx), 1.8, -w.facing)
				fight._power_burst(mid, Color(1, 0.95, 0.7), "ring", 3.2, w.facing)
				fight._power_burst(mid, Color(1, 1, 1), "star", 2.2, w.facing)
				fight._power_burst(mid + Vector3(0, -0.4, 0), Color(0.75, 0.75, 0.8), "bubble", 2.0, w.facing)   # fumacinha
				m.visible = false)
		"launch":
			# sai girando para o céu e vira uma estrelinha que pisca lá em cima
			Sfx.play("g4_foguete", 1.1, 0.7)
			var xl := l.pos.x
			tw.tween_property(m, "rotation_degrees:z", -900.0 * w.facing, 1.1)
			tw.parallel().tween_method(func(v: float): l.pos = Vector2(xl + w.facing * 1.6 * v / 10.0, v), 0.0, 10.0, 1.1)
			tw.tween_callback(func():
				m.visible = false
				_estrelinha(Vector3(w.pos.x + w.facing * 2.6, 4.2, -1.0)))
		"crush":
			tw.tween_property(m, "scale:y", 0.12, 0.18)
			tw.parallel().tween_property(m, "scale:x", 1.6, 0.18)
			tw.tween_callback(func():
				Sfx.play("cm_boing", 1.0, 0.9)
				fight._power_burst(Vector3(l.pos.x, 0.1, 0.3), col, "rock", 2.2, 1)
				fight._power_burst(Vector3(l.pos.x, 0.15, 0.3), Color(0.8, 0.75, 0.65), "ring", 2.4, 1)
				fight._power_burst(Vector3(l.pos.x, 0.6, 0.3), Color(1, 0.9, 0.3), "star", 1.4, 1))   # estrelinhas de tontura
			tw.tween_property(m, "scale:y", 0.22, 0.12)
			tw.tween_property(m, "scale:y", 0.12, 0.12)
		_:   # vanish: some num redemoinho (para dentro do objeto, quando tem)
			if alvo:
				var dest := alvo.position + Vector3(0, 0.1, -0.02)
				tw.tween_interval(0.2)
				tw.tween_property(m, "scale", Vector3(0.05, 0.05, 0.05), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(m, "rotation_degrees:y", 1080.0, 0.7)
				tw.parallel().tween_method(func(v: float): l.pos = Vector2(lerpf(mid.x, dest.x, v), lerpf(0.0, dest.y - 0.3, v)), 0.0, 1.0, 0.7)
				tw.tween_callback(func():
					m.visible = false
					Sfx.play("cm_plim", 1.0, 1.0)
					fight._power_burst(dest, col, String(F.fx), 1.8, w.facing)
					fight._power_burst(dest, Color(1, 1, 1), "star", 1.5, w.facing)
					var tb := alvo.create_tween()   # o objeto "engole" e balança
					tb.tween_property(alvo, "scale", Vector3(1.18, 0.88, 1.0), 0.1)
					tb.tween_property(alvo, "scale", Vector3(0.94, 1.08, 1.0), 0.1)
					tb.tween_property(alvo, "scale", Vector3.ONE, 0.12))
			else:
				# sobe girando e vai sumindo inteiro na luz (antes esticava e virava um risco fino)
				tw.tween_property(m, "scale", Vector3(0.05, 0.05, 0.05), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(m, "rotation_degrees:z", -540.0 * w.facing, 0.6)
				var ys := l.pos.y
				tw.parallel().tween_method(func(v: float): l.pos.y = lerpf(ys, 1.3, v), 0.0, 1.0, 0.6)
				tw.parallel().tween_callback(func(): fight._power_burst(Vector3(l.pos.x, 0.1, 0.3), col, "ring", 2.4, 1))
				tw.tween_callback(func():
					m.visible = false
					fight._power_burst(mid, col, String(F.fx), 1.6, w.facing))
	tw.tween_callback(func(): etapa = "folego"; _tela(0.25, 0.5); Sfx.play("em_ar", 0.9, 1.0))
	tw.tween_interval(0.9)
	tw.tween_callback(_anuncia)
	tw.tween_interval(2.1)
	tw.tween_callback(_termina)


## a estrelinha clássica de desenho: pisca no céu quando o adversário some lá em cima
func _estrelinha(p: Vector3) -> void:
	if not ResourceLoader.exists("res://assets/img/fx/pa_flash.png"): return
	var sp: Sprite3D = Powers.sprite("pa_flash", 0.7)
	sp.position = p; sp.scale = Vector3.ONE * 0.1
	fight.add_child(sp)
	Sfx.play("cm_plim", 1.4, 0.9)
	var tw := sp.create_tween()
	tw.tween_property(sp, "scale", Vector3.ONE * 1.2, 0.15)
	tw.tween_property(sp, "scale", Vector3.ONE * 0.3, 0.15)
	tw.tween_property(sp, "scale", Vector3.ONE, 0.12)
	tw.tween_property(sp, "modulate:a", 0.0, 0.6)
	tw.tween_callback(sp.queue_free)


func _anuncia() -> void:
	if not is_instance_valid(w): return
	etapa = "grito"; _tela(0.0, 0.3)
	w.set_state("idle")
	Sfx.play("em_grave", 1.1, 0.8)
	fight._fatal_anuncia(w, String(F.name))
	Sfx.play("crowd", 1.0, 1.2)
	if w.model: w.model.set_flash(0.5, col.lightened(0.4))
	for i in 3:
		fight._power_burst(Vector3(w.pos.x + randf_range(-0.4, 0.4), 1.5 + randf() * 0.5, 0.3), col, String(F.fx), 1.2, w.facing)


func _termina() -> void:
	if acabou: return
	acabou = true
	etapa = "fim"
	Engine.time_scale = 1.0
	_faixas_saem(); _tela(0.0, 0.0)
	fight.hud.visible = true
	fight.combo_label.visible = true
	for n in [prop, portal]:
		if n and is_instance_valid(n):
			var tw: Tween = n.create_tween()
			if n is Sprite3D: tw.tween_property(n, "modulate:a", 0.0, 0.3)
			else: tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.3)
			tw.tween_callback(n.queue_free)
	fight._fatal_cena_fim(w_idx)
	queue_free()


func _exit_tree() -> void:
	Engine.time_scale = 1.0   # nunca deixa o jogo lento se a luta for fechada no meio da cena
	if is_instance_valid(fight) and fight.hud:
		fight.hud.visible = true; fight.combo_label.visible = true
	for r in faixas:
		if is_instance_valid(r): r.queue_free()


# ---------------------------------------------------------------- câmera
## [posição, para onde olha, rapidez] de cada momento da cena
func camera() -> Array:
	if not is_instance_valid(w) or not is_instance_valid(l):
		return []
	var hw: float = (w.model.sprite_h * 0.78 if w.model and w.model.is_sprite else 1.55)
	var hl: float = (l.model.sprite_h * 0.78 if l.model and l.model.is_sprite else 1.55)
	var meio := (w.pos.x + l.pos.x) * 0.5
	var mao := Vector3(sin(t * 2.1) * 0.02, sin(t * 2.9 + 1.0) * 0.015, 0)   # câmera na mão, bem de leve
	match etapa:
		"olhar":
			# rosto e ombros do adversário, fechando devagar
			var ko := clampf(t / OLHAR, 0.0, 1.0)
			var cl := Vector3(l.pos.x, hl * 0.93, 0)
			return [cl + Vector3(w.facing * -0.25, -0.02, 2.15 - 0.45 * ko) + mao, cl, 9.0]
		"carga":
			# perto do vencedor, um pouco de baixo, chegando
			var k := clampf((t - t_carga) / PREPARO, 0.0, 1.0)
			var ce := Vector3(w.pos.x, hw * 0.86, 0)
			return [ce + Vector3(w.facing * 0.3, -0.25, 2.7 - 0.55 * k) + mao, ce + Vector3(0, 0.2, 0), 9.0]
		"golpe":
			return [Vector3(meio - w.facing * 0.3, 1.1, 3.9), Vector3(meio, 1.05, 0), 6.0]
		"folego":
			var cf := Vector3(w.pos.x + w.facing * 0.25, hw * 0.72, 0)
			return [cf + Vector3(0, 0.0, 2.9) + mao, cf, 5.0]
		"grito":
			# de baixo para cima: ele fica grande na tela
			var cg := Vector3(w.pos.x + w.facing * 0.45, hw * 0.82, 0)
			return [Vector3(cg.x, 0.6, 3.9) + mao, cg, 4.5]
		_:
			# os dois na tela (o vencedor não fica cortado); sobe junto quando o adversário voa
			alto = maxf(alto, clampf(l.pos.y, 0.0, 5.0))   # abre e sobe, sem perder o vencedor de vista; fica assim até a estrelinha piscar
			if alto > 0.1: meio = w.pos.x + w.facing * 1.3
			var foco := Vector3(lerpf(meio, l.pos.x, 0.25) if alto < 0.1 else meio, (0.8 if String(F.kind) == "crush" else 1.0) + alto * 0.24, 0)
			if prop and is_instance_valid(prop) and String(F.get("uso", "")) == "dentro":
				foco.x = lerpf(meio, prop.position.x, 0.4)
			return [Vector3(foco.x + w.facing * 0.2, 1.2 + alto * 0.2, 4.6 + alto * 0.5), foco, 4.5]
