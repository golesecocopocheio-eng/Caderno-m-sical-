extends Node
## Sons e músicas embutidos no APK (sem downloads).

const SOUNDS := ["punch", "kick", "block", "whoosh", "special", "ko", "bell", "click",
	"thunder", "crowd", "meow", "screech", "jingle_win", "jingle_lose", "alexandre", "chatgpt", "bottle", "scratch", "freeze"]
const MUSIC := ["music_title", "music_menu", "music_fight", "music_china", "music_japao", "music_brasil", "music_eua", "music_canada", "music_alemanha", "music_capoeira"]

var streams := {}
var players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var current_music := ""
var music_vol := 0.7
var sfx_vol := 0.9
var next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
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
		add_child(p)
		players.append(p)
	music_player = AudioStreamPlayer.new()
	add_child(music_player)


func set_volumes(music: float, sfx: float) -> void:
	music_vol = music
	sfx_vol = sfx
	if music_player:
		music_player.volume_db = linear_to_db(max(music_vol, 0.0001)) - 6.0


func play(name: String, pitch := 1.0, vol := 1.0) -> void:
	if not streams.has(name) or sfx_vol <= 0.01:
		return
	var p := players[next]
	next = (next + 1) % players.size()
	p.stream = streams[name]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.volume_db = linear_to_db(max(sfx_vol * vol, 0.0001))
	p.play()


## Voz do lutador (assets/audio/voz/<id>_<tipo>.ogg): especial, ult, golpe, vitoria, fatal.
## Carrega na primeira vez que precisa. Uma voz por vez para cada lutador (não embola).
var voice_players := {}

var voice_vars := {}   # "id_tipo" -> variações que existem (tipo, tipo_2, tipo_3...)


## Fala do lutador. Sorteia entre as variações gravadas (golpe, golpe_2, golpe_3...);
## exact = true toca exatamente aquele arquivo.
func voice(id: String, tipo: String, vol := 1.0, exact := false) -> void:
	if not exact:
		var vk := id + "_" + tipo
		if not voice_vars.has(vk):
			var lst := [tipo]
			for n in range(2, 6):
				if ResourceLoader.exists("res://assets/audio/voz/%s_%s_%d.ogg" % [id, tipo, n]):
					lst.append("%s_%d" % [tipo, n])
			voice_vars[vk] = lst
		var vs: Array = voice_vars[vk]
		tipo = String(vs[randi() % vs.size()])
	var key := "voz_%s_%s" % [id, tipo]
	if not streams.has(key):
		var path := "res://assets/audio/voz/%s_%s.ogg" % [id, tipo]
		streams[key] = load(path) if ResourceLoader.exists(path) else null
	if streams[key] == null or sfx_vol <= 0.01:
		return
	var p: AudioStreamPlayer = voice_players.get(id)
	if p == null:
		p = AudioStreamPlayer.new(); add_child(p); voice_players[id] = p
	if p.playing and tipo.begins_with("golpe"):
		return   # grito curto não corta uma fala maior
	p.stream = streams[key]
	p.pitch_scale = 1.0
	p.volume_db = linear_to_db(max(sfx_vol * vol, 0.0001))
	p.play()


func music(name: String) -> void:
	if name == current_music and music_player.playing:
		return
	current_music = name
	if name == "" or not streams.has(name):
		music_player.stop()
		return
	music_player.stream = streams[name]
	music_player.volume_db = linear_to_db(max(music_vol, 0.0001)) - 6.0
	music_player.play()
