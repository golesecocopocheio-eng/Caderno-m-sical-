class_name FinalBonus
extends RefCounted
## FINAL DE BÔNUS DE CADA LUTADOR (pedido do Sanka, 26/12/2026; plano aprovado em 28/12/2026 com "Pode fazer").
## Quando o jogador vence a fase bônus, entra uma cena curta só do lutador escolhido, com plateia, antes do resultado.
## Vale na história e no arcade (onde houver fase bônus). Um toque depois de 1,5 s pula a cena.
## Ninguém novo é criado: a plateia são os figurantes dos cenários (assets/img/figurantes) e o lutador usa a
## própria arte, voz e música já aprovadas.
##   sanka: a plateia chega e senta em volta; ele senta com o violão (arte sanka_canta, a mesma do fatality
##          Boas Vibrações) e toca a música dele (gravação dele, vitoria_5: "Menina mulher... acarajé!").
## Próximos (proposta aprovada): lucas (palco com Sanka e Porco Aranha), mathias (quadro e portal) e os outros 21.

const LISTA := {
	"sanka": {"titulo": "SANKA BRUNELLI", "sub": "A plateia senta para ouvir", "fim": "BOAS VIBRAÇÕES!",
		"arte": "sanka_canta", "altura": 1.5, "canto": "vitoria_5", "bpm": 95.0},
}

const FIG_TEMA := "brasil"     # folha de figurantes usada na plateia
const CHEGA := 2.2             # a plateia chega andando e senta (s)
const CANTO_EM := 2.4          # o canto começa (s)
const APLAUSO := 2.6           # aplausos no fim (s)
const ASSENTO := 0.42          # altura do banquinho
const CORTE := 0.56            # sentado: só a parte de cima do desenho (cabeça até o quadril)
## lugares da plateia em volta do cantor: [x, z]; o cantor fica no meio, na frente
const LUGARES := [[-3.3, 0.7], [3.3, 0.7], [-3.0, -0.5], [3.0, -0.5], [-2.3, -1.5], [2.3, -1.5],
	[-1.2, -2.1], [1.2, -2.1], [0.0, -2.3], [-3.9, -1.3], [3.9, -1.3]]
const CANTOR := Vector3(0.0, 0.0, 0.7)

var f                      # a luta (fight.gd)
var id := ""
var d: Dictionary = {}
var raiz: Node3D
var t := 0.0
var dur := 14.0
var arte: Sprite3D
var luz: SpotLight3D
var plateia: Array = []    # {"sp", "x", "z", "x0", "pessoa", "sentou", "fase"}
var atlas := {}            # [pessoa, pose, sentado] -> AtlasTexture
var tex_fig: Texture2D
var dica: Label
var cantou := false
var aplaudiu := false
var solto := false         # o dedo que venceu a luta já saiu da tela (para o toque de pular ser novo)
var pulou := false
var nota := 0.0
var acabou := false


static func tem(quem: String) -> bool:
	return LISTA.has(quem)


func _init(luta, quem: String) -> void:
	f = luta
	id = quem
	d = LISTA.get(quem, {})


## monta a cena: esconde os lutadores, põe o cantor sentado e a plateia chegando dos lados
func comeca(pai: Node3D) -> void:
	raiz = Node3D.new(); raiz.name = "final_" + id; pai.add_child(raiz)
	f.p1.visible = false
	f.p2.visible = false
	f.hud.visible = false
	f.touch.visible = false
	Sfx.music("")
	Sfx.play("whoosh", 0.9, 0.6)
	f._screen_flash(0.3)
	f._announce(String(d.titulo), String(d.sub), UI.ORANGE)
	# luz quente em cima do cantor
	luz = SpotLight3D.new()
	luz.position = CANTOR + Vector3(0, 5.0, 2.2)
	luz.rotation_degrees = Vector3(-66, 0, 0)
	luz.light_color = Color(1.0, 0.78, 0.45); luz.light_energy = 0.0
	luz.spot_range = 10.0; luz.spot_angle = 34.0; luz.shadow_enabled = false
	raiz.add_child(luz)
	# o cantor sentado (arte aprovada)
	arte = Powers.sprite(String(d.arte), float(d.altura))
	arte.position = CANTOR + Vector3(0, float(d.altura) * 0.5, 0)
	arte.modulate.a = 0.0
	raiz.add_child(arte)
	# tapete na frente dele
	var a: Arena = f.arena
	var tapete := CylinderMesh.new(); tapete.top_radius = 1.25; tapete.bottom_radius = 1.25; tapete.height = 0.02
	a.add(tapete, a.mat(Color(0.55, 0.12, 0.1), 0.9), CANTOR + Vector3(0, 0.01, 0), Vector3.ZERO, Vector3(1.0, 1.0, 0.7), raiz)
	_plateia()
	dur = CANTO_EM + _duracao_canto() + APLAUSO
	# dica de pular
	dica = UI.label("Toque para pular", 22, Color(1, 1, 1, 0.75))
	dica.anchor_left = 0.5; dica.anchor_right = 0.5; dica.anchor_top = 1.0; dica.anchor_bottom = 1.0
	dica.offset_left = -140; dica.offset_right = 140; dica.offset_top = -56; dica.offset_bottom = -20
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica.visible = false
	f.layer.add_child(dica)


func _duracao_canto() -> float:
	var p := "res://assets/audio/voz/%s_%s.ogg" % [id, String(d.canto)]
	if ResourceLoader.exists(p):
		var s: AudioStream = load(p)
		if s: return s.get_length()
	return 10.0


# ================================================================ plateia
func _plateia() -> void:
	tex_fig = load("res://assets/img/figurantes/%s.png" % FIG_TEMA)
	var leve: bool = Game.settings.get("graphics", "normal") == "leve"
	var n: int = 7 if leve else LUGARES.size()
	var a: Arena = f.arena
	var madeira := a.mat(Color(0.42, 0.26, 0.13), 0.8)
	var rng := RandomNumberGenerator.new(); rng.seed = 28
	for k in n:
		var x := float(LUGARES[k][0]); var z := float(LUGARES[k][1])
		# banquinho (fica na frente do corte do desenho: parece sentado)
		var bq := BoxMesh.new(); bq.size = Vector3(0.62, ASSENTO, 0.36)
		a.add(bq, madeira, Vector3(x, ASSENTO * 0.5, z + 0.12), Vector3.ZERO, Vector3.ONE, raiz)
		var sp := Sprite3D.new()
		sp.shaded = false
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sp.centered = false
		var pessoa := k % 6
		var lado := -1.0 if x < 0.0 else 1.0
		var x0 := lado * rng.randf_range(7.5, 9.5)
		plateia.append({"sp": sp, "x": x, "z": z, "x0": x0, "pessoa": pessoa, "sentou": false,
			"fase": rng.randf() * TAU, "alt": rng.randf_range(1.62, 1.8), "atraso": rng.randf_range(0.0, 0.5)})
		raiz.add_child(sp)
		_pose(plateia[-1], 3, false)
		sp.position = Vector3(x0, 0.0, z)


func _atlas(pessoa: int, pose: int, sentado: bool) -> AtlasTexture:
	var k := [pessoa, pose, sentado]
	if atlas.has(k): return atlas[k]
	var cw := float(tex_fig.get_width()) / 5.0
	var ch := float(tex_fig.get_height()) / 6.0
	var at := AtlasTexture.new(); at.atlas = tex_fig
	at.region = Rect2(pose * cw, pessoa * ch, cw, ch * (CORTE if sentado else 1.0))
	atlas[k] = at
	return at


## troca a pose do figurante (0 parado, 1 acena, 2 vibra, 3 e 4 andando); sentado mostra só a parte de cima
func _pose(p: Dictionary, pose: int, sentado: bool) -> void:
	var sp: Sprite3D = p.sp
	sp.texture = _atlas(int(p.pessoa), pose, sentado)
	var ch := float(tex_fig.get_height()) / 6.0
	sp.pixel_size = float(p.alt) / ch
	sp.offset = Vector2(-float(tex_fig.get_width()) / 10.0, 0.0)


# ================================================================ cada quadro
## devolve true quando a cena acabou
func tick(dt: float) -> bool:
	if acabou: return true
	t += dt
	var bpm := float(d.bpm)
	var bt := maxf(t - CANTO_EM, 0.0) * bpm / 60.0
	# o cantor aparece sentando
	var ap := clampf(t / 0.6, 0.0, 1.0)
	arte.modulate.a = ap
	var pulso := absf(sin(bt * PI)) if cantou else 0.0
	var h := float(d.altura)
	arte.position = CANTOR + Vector3(0, h * 0.5 + (1.0 - ap) * 0.25 - 0.015 * pulso, 0)
	arte.scale = Vector3(1.0 + 0.015 * pulso, 1.0 - 0.02 * pulso, 1.0)
	arte.rotation.z = sin(bt * PI * 0.5) * 0.03 if cantou else 0.0
	luz.light_energy = minf(t / 1.2, 1.0) * 4.0
	# a plateia chega andando e senta
	for p in plateia:
		var sp: Sprite3D = p.sp
		var ch := clampf((t - float(p.atraso)) / CHEGA, 0.0, 1.0)
		if ch < 1.0:
			var x := lerpf(float(p.x0), float(p.x), ch)
			var passo := fmod(t * 3.2 + float(p.fase), 1.0) < 0.5
			_pose(p, 3 if passo else 4, false)
			sp.flip_h = float(p.x) - float(p.x0) < 0.0
			sp.position = Vector3(x, absf(sin(t * 10.0 + float(p.fase))) * 0.04, float(p.z))
		else:
			if not p.sentou:
				p.sentou = true
				sp.flip_h = float(p.x) > 0.0   # vira para o cantor
			var pose := 0
			if aplaudiu:
				pose = 2 if int(t * 4.0 + float(p.fase)) % 2 == 0 else 1
			elif cantou and fmod(bt * 0.25 + float(p.fase), 4.0) < 0.5:
				pose = 1   # de vez em quando alguém acena no ritmo
			_pose(p, pose, true)
			var balanco := sin(bt * PI * 0.5 + float(p.fase)) * 0.05 if cantou else 0.0
			sp.rotation.z = balanco
			var y := ASSENTO - 0.12 + (absf(sin(t * 8.0 + float(p.fase))) * 0.06 if aplaudiu else 0.0)
			sp.position = Vector3(float(p.x), y, float(p.z))
	# o canto (gravação dele, aprovada para a vitória)
	if not cantou and t >= CANTO_EM:
		cantou = true
		f.announcer.text = ""; f.sub_announcer.text = ""
		Sfx.voice(id, String(d.canto), 1.0, true)
	if cantou and not aplaudiu:
		nota -= dt
		if nota <= 0.0:
			nota = 60.0 / bpm
			var cores := [Color(0.95, 0.25, 0.2), Color(1.0, 0.85, 0.2), Color(0.3, 0.85, 0.35)]
			f._power_burst(CANTOR + Vector3(0.35, 1.05, 0.3), cores[int(bt) % 3], "note", 1.0, 1)
	if not aplaudiu and t >= dur - APLAUSO:
		_aplausos()
	# pular: um toque novo depois de 1,5 s
	if dica: dica.visible = t > 1.5 and not aplaudiu
	var toque: bool = Input.is_anything_pressed() and not bool(f.cfg.get("autoplay", false)) and not bool(f.sim_mode)
	if not toque: solto = true
	if t > 1.5 and solto and toque and not pulou:
		pulou = true
		Sfx.para_canto(id)
		if not aplaudiu: _aplausos()
		t = maxf(t, dur - 0.9)
	if t >= dur:
		acabou = true
	return acabou


func _aplausos() -> void:
	aplaudiu = true
	Sfx.play("crowd", 1.1, 1.0)
	f.arena.excite(1.0)
	f._announce(String(d.fim), "", UI.ORANGE)
	for k in 3:
		f._power_burst(CANTOR + Vector3(randf_range(-0.6, 0.6), 1.3 + randf_range(0.0, 0.5), 0.3), Color(1.0, 0.85, 0.2), "star", 1.4, 1)


## tira a cena e devolve os lutadores (o painel de resultado vem logo depois)
func limpa() -> void:
	if f.cfg.get("autoplay", false) or f.sim_mode:
		print("FINAL_RESULT id=%s plateia=%d dur=%.1f cantou=%s aplaudiu=%s pulou=%s" % [id, plateia.size(), dur, cantou, aplaudiu, pulou])
	if dica: dica.queue_free()
	if raiz: raiz.queue_free()
	f.announcer.text = ""; f.sub_announcer.text = ""
	f.p1.visible = true


## câmera: de frente para o cantor, fechando devagar
func camera() -> Array:
	var k := clampf(t / maxf(dur, 1.0), 0.0, 1.0)
	return [Vector3(0.0, 1.8 - 0.15 * k, 7.6 - 1.6 * k), Vector3(0.0, 0.95, -0.6), 2.2]
