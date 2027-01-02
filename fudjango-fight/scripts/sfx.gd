extends Node
## Sons e músicas embutidos no APK (sem downloads).

const SOUNDS := ["punch", "kick", "block", "whoosh", "special", "ko", "bell", "click",
	"thunder", "crowd", "meow", "screech", "jingle_win", "jingle_lose", "alexandre", "chatgpt", "bottle", "scratch", "freeze", "beat", "onda", "violao", "rugido",
	"kv_shake", "kv_fogo", "kv_desliza", "kv_cubo", "kv_explode",
	"sk_corda", "sk_acorde", "sk_tambor", "sk_rebobina", "sk_rec", "sk_torto",
	"ml_grave", "ml_sobe", "ml_drop", "ml_scratch", "ml_agulha",
	"cm_apito", "cm_splash", "cm_splat", "cm_boing", "cm_plim", "cm_vidro",
	"gr_moto", "gr_guincho", "gr_canhao", "gr_rasga",
	"g3_buzina", "g3_sino", "g3_baleia",
	"g4_uivo", "g4_martelo", "g4_sanfona", "g4_foguete",
	"g5_rugido", "g5_flash", "g5_avalanche",
	"g6_macaco", "g6_carta", "g6_domino",
	"g7_guitarra", "g7_ovelha", "g7_mugido", "g7_prato",
	"passaro_a", "passaro_b", "passaro_c", "gaivota_a", "gaivota_b"]
const MUSIC := ["music_title", "music_menu", "music_fight", "music_china", "music_japao", "music_brasil", "music_eua", "music_canada", "music_alemanha", "music_capoeira",
	"music_egito", "music_india", "music_mexico", "music_jamaica",
	"music_maldivas", "music_grecia", "music_tailandia", "music_bali", "music_taiti", "music_fiji", "music_seychelles", "music_cuba", "music_marrocos", "music_peru", "music_australia", "music_africa_sul", "music_italia", "music_portugal", "music_filipinas", "music_vietna", "music_costa_rica"]

## Ajuste de cada música (dB) para todas soarem no mesmo nível (-12,5 LUFS). Os arquivos não mudam.
const MUSIC_DB := {"music_title": 0.8, "music_menu": 0.2, "music_fight": 0.4, "music_china": -1.7, "music_japao": -2.4,
	"music_brasil": 0.0, "music_eua": -3.4, "music_canada": -3.3, "music_alemanha": -3.3, "music_capoeira": 7.0,
	"music_egito": -0.1, "music_india": 0.1, "music_mexico": -2.2, "music_jamaica": -1.4,
	"music_maldivas": 1.6, "music_grecia": -1.2, "music_tailandia": -0.5, "music_bali": -0.1, "music_taiti": -0.1, "music_fiji": -0.6, "music_seychelles": 0.9, "music_cuba": -1.4, "music_marrocos": 1.5, "music_peru": -2.3, "music_australia": -1.6, "music_africa_sul": -1.1, "music_italia": -0.1, "music_portugal": 0.0, "music_filipinas": 2.7, "music_vietna": -2.3, "music_costa_rica": -0.5}
## Sons que são fala (gritos gravados do Alexandre): entram no mesmo nível das vozes.
const FALA_DB := {"chatgpt": 5.0, "alexandre": 0.4}
## Quanto a música e os efeitos abaixam (dB) enquanto alguém fala: fala inteira e grito curto de golpe.
const ABAIXA_MUSICA := {"fala": -8.0, "grito": -3.0}
const ABAIXA_EFEITOS := {"fala": -5.0, "grito": 0.0}
var bus_musica := 0
var bus_efeitos := 0
var falando := {}          # tocador -> "fala" ou "grito"
var streams := {}
var players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var current_music := ""
var music_vol := 0.7
var sfx_vol := 0.9
var next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Musica", "Efeitos", "Vozes"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	bus_musica = AudioServer.get_bus_index("Musica")
	bus_efeitos = AudioServer.get_bus_index("Efeitos")
	if not OS.has_feature("web"):
		# segura os picos quando muitos sons tocam juntos, para não chiar no alto-falante
		var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -0.5
		AudioServer.add_bus_effect(0, lim)
	for s in SOUNDS:
		var st = load("res://assets/audio/%s.wav" % s)
		if st:
			streams[s] = st
	# músicas em OGG (menores no APK), sempre em loop
	for m in MUSIC:
		var path := "res://assets/audio/%s.ogg" % m
		if ResourceLoader.exists(path):
			var o: AudioStreamOggVorbis = load(path)
			o.loop = true
			streams[m] = o
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		players.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Musica"
	add_child(music_player)
	ambiente_player = AudioStreamPlayer.new()
	ambiente_player.bus = "Efeitos"
	add_child(ambiente_player)


func _process(dt: float) -> void:
	# a música (e um pouco os efeitos) abaixa rápido quando alguém fala e volta devagar
	var alvo_m := 0.0; var alvo_e := 0.0
	for p in falando.keys():
		if not p.playing:
			falando.erase(p)
			continue
		alvo_m = minf(alvo_m, ABAIXA_MUSICA[falando[p]])
		alvo_e = minf(alvo_e, ABAIXA_EFEITOS[falando[p]])
	_vai(bus_musica, alvo_m, dt)
	_vai(bus_efeitos, alvo_e, dt)


func _vai(bus: int, alvo: float, dt: float) -> void:
	var v := AudioServer.get_bus_volume_db(bus)
	if v != alvo:
		AudioServer.set_bus_volume_db(bus, move_toward(v, alvo, (90.0 if alvo < v else 14.0) * dt))


func _music_db() -> float:
	return linear_to_db(max(music_vol, 0.0001)) - 6.0 + float(MUSIC_DB.get(current_music, 0.0))


func set_volumes(music: float, sfx: float) -> void:
	music_vol = music
	sfx_vol = sfx
	if music_player:
		music_player.volume_db = _music_db()


func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if not streams.has(name) or sfx_vol <= 0.01:
		return
	var p := players[next]
	next = (next + 1) % players.size()
	p.stream = streams[name]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.volume_db = linear_to_db(max(sfx_vol * vol, 0.0001)) + float(FALA_DB.get(name, 0.0))
	falando.erase(p)
	p.bus = "Vozes" if FALA_DB.has(name) else "Efeitos"
	p.play()
	if FALA_DB.has(name):
		falando[p] = "fala"


## Som do cenário (pássaros, gaivotas): tocador próprio, para não tomar a vaga dos golpes.
## Um por vez; se ainda estiver tocando, este fica de fora.
var ambiente_player: AudioStreamPlayer
func ambiente(name: String, pitch := 1.0, vol := 0.3) -> void:
	if not streams.has(name) or sfx_vol <= 0.01 or not ambiente_player or ambiente_player.playing:
		return
	ambiente_player.stream = streams[name]
	ambiente_player.pitch_scale = pitch
	ambiente_player.volume_db = linear_to_db(max(sfx_vol * vol, 0.0001))
	ambiente_player.play()


## Voz do lutador (assets/audio/voz/<id>_<tipo>.ogg): especial, ult, golpe, vitoria, fatal.
## Carrega na primeira vez que precisa. Uma voz por vez para cada lutador (não embola).
var voice_players := {}

var voice_tipo := {}   # lutador -> fala que está tocando (para a boca acompanhar)

var voice_vars := {}   # "id_tipo" -> variações que existem (tipo, tipo_2, tipo_3...)


## Fala do lutador. Sorteia entre as variações gravadas (golpe, golpe_2, golpe_3...);
## exact = true toca exatamente aquele arquivo.
## as falas de um tipo (golpe, golpe_2, golpe_3...) que existem para o lutador
func _variantes(id: String, tipo: String) -> Array:
	var vk := id + "_" + tipo
	if not voice_vars.has(vk):
		var lst := [tipo]
		for n in range(2, 6):
			if ResourceLoader.exists("res://assets/audio/voz/%s_%s_%d.ogg" % [id, tipo, n]):
				lst.append("%s_%d" % [tipo, n])
		voice_vars[vk] = lst
	return voice_vars[vk]


func _voz_carregada(id: String, tipo: String) -> String:
	var key := "voz_%s_%s" % [id, tipo]
	if not streams.has(key):
		var path := "res://assets/audio/voz/%s_%s.ogg" % [id, tipo]
		streams[key] = load(path) if ResourceLoader.exists(path) else null
	return key


## Carrega antes da luta as falas que saem no meio dela (antes cada uma era lida do aparelho na hora
## em que saía, e a pancada com grito atrasava). Não toca nada.
func precarrega_vozes(id: String) -> void:
	for tipo in ["golpe", "provoca", "especial", "ult", "fatal", "transforma", "resposta", "apelido", "vitoria"]:
		for t in _variantes(id, tipo):
			_voz_carregada(id, String(t))


func voice(id: String, tipo: String, vol := 1.0, exact := false) -> void:
	if not exact:
		var vs: Array = _variantes(id, tipo)
		tipo = String(vs[randi() % vs.size()])
	var key := _voz_carregada(id, tipo)
	if streams[key] == null or sfx_vol <= 0.01:
		return
	var p: AudioStreamPlayer = voice_players.get(id)
	if p == null:
		p = AudioStreamPlayer.new(); p.bus = "Vozes"; add_child(p); voice_players[id] = p
	if p.playing and tipo.begins_with("golpe"):
		return   # grito curto não corta uma fala maior
	p.stream = streams[key]
	p.pitch_scale = 1.0
	p.volume_db = linear_to_db(max(sfx_vol * vol, 0.0001)) + float(GanhosVoz.DB.get("%s_%s" % [id, tipo], 0.0))
	p.play()
	voice_tipo[id] = tipo
	falando[p] = "grito" if tipo.begins_with("golpe") else "fala"


## Canta logo depois da fala que está tocando. Se outra fala entrar no lugar, não canta.
func canta_depois(id: String, tipo: String) -> void:
	var p: AudioStreamPlayer = voice_players.get(id)
	if tipo == "" or p == null or not p.playing:
		return
	var fala := p.stream
	p.finished.connect(func():
		if p.stream == fala and not p.playing:
			voice(id, tipo, 1.0, true), CONNECT_ONE_SHOT)


## Para o canto do lutador (saiu da luta com a música ainda tocando). Fala comum não é cortada.
func para_canto(id: String) -> void:
	var c: Dictionary = Elenco.info(id).get("canto", {})
	var p: AudioStreamPlayer = voice_players.get(id)
	if c.is_empty() or p == null or not p.playing:
		return
	if String(voice_tipo.get(id, "")) in [c.poder, c.vitoria]:
		p.stop()


## Fala que o lutador está dizendo agora e em que segundo dela está: ["golpe_2", 0.31]; [] = calado.
func fala_agora(id: String) -> Array:
	var p: AudioStreamPlayer = voice_players.get(id)
	if p == null or not p.playing:
		return []
	return [String(voice_tipo.get(id, "")), p.get_playback_position() + minf(AudioServer.get_time_since_last_mix(), 0.05) - AudioServer.get_output_latency()]


func music(name: String) -> void:
	if name == current_music and music_player.playing:
		return
	current_music = name
	if name == "" or not streams.has(name):
		music_player.stop()
		return
	music_player.stream = streams[name]
	music_player.volume_db = _music_db()
	music_player.play()
