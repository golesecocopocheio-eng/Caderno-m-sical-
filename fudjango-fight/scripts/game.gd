extends Node
## Estado global, configurações e progresso salvos no aparelho (100% offline).

const SAVE_PATH := "user://fujango_save.cfg"
const SAVE_VERSION := 1

const DIFF_NAMES := ["Fácil", "Normal", "Difícil"]

var settings := {
	"difficulty": 1,
	"music_volume": 0.7,
	"sfx_volume": 0.9,
	"shadows": true,
	"show_fps": false,
	"vibration": true,
	"graphics": "normal",   # leve | normal | ultra
}
var progress := {
	"story_chapter_cleared": 0,
	"trailer_seen": false,   # não é mais usado (o trailer antigo saiu na 5.10.67); fica para não mexer no progresso salvo
	"arcade_best": 0,
	"total_wins": 0,
	"total_losses": 0,
	"fujango_ko_count": 0,
	"training_minutes": 0.0,
	"tournaments_won": 0,
	"saga3_cleared": 0,            # Torneio Mundial (Saga 3) tem progresso próprio
	"lutador_escolhido": "leo", # lutador livre na história, arcade e torneio
	"duplas": {},                  # auxiliar escolhido para cada lutador
	"ultimo_lutador": "",          # último lutador da luta rápida, treino e versus
	"bonus_carros": 0,             # carros destruídos nas fases bônus
	"bonus_festas": 0,             # Festas da Banda jogadas (28/12/2026)
	"festa_recorde": 0,            # mais pontos numa Festa da Banda
	"bonus_cocos": 0,              # Chuvas de Cocos jogadas (28/12/2026)
	"cocos_recorde": 0,            # mais pontos numa Chuva de Cocos
}

# Configuração da partida atual (preenchida pelos menus antes de abrir a luta)
var match_cfg := {
	"mode": "quick",        # quick | story | arcade | training
	"player": "fujango",
	"opponent": "ze",
	"arena": "ruinas",
	"difficulty": 1,
	"arcade_stage": 0,
}

var main: Node = null   # referência ao gerenciador de telas


func _ready() -> void:
	load_data()
	apply_settings()


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	# Mescla: valores novos entram com padrão, nada já salvo é perdido em atualizações.
	for k in settings.keys():
		settings[k] = cfg.get_value("settings", k, settings[k])
	for k in progress.keys():
		progress[k] = cfg.get_value("progress", k, progress[k])
	# Preserva também chaves desconhecidas (gravadas por versões futuras)
	if cfg.has_section("progress"):
		for k in cfg.get_section_keys("progress"):
			if not progress.has(k):
				progress[k] = cfg.get_value("progress", k)


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)  # mantém seções que esta versão não conhece
	cfg.set_value("meta", "version", SAVE_VERSION)
	for k in settings.keys():
		cfg.set_value("settings", k, settings[k])
	for k in progress.keys():
		cfg.set_value("progress", k, progress[k])
	cfg.save(SAVE_PATH)


func apply_settings() -> void:
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.set_volumes(settings.music_volume, settings.sfx_volume)
	var q: String = settings.get("graphics", "normal")
	# no celular o "normal" fica leve (sem sombra pesada, sem MSAA, 3D em 85%):
	# mantém 60 quadros, o toque responde na hora e o aparelho não esquenta nem fecha o jogo
	var movel := OS.has_feature("mobile")
	if movel and q == "normal":
		q = "movel"
	settings.shadows = q != "leve" and q != "movel"
	var vp := get_viewport()
	if vp:
		match q:
			"leve":
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.scaling_3d_scale = 0.8
				RenderingServer.directional_shadow_atlas_set_size(1024, true)
			"movel":
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.scaling_3d_scale = 0.85
				RenderingServer.directional_shadow_atlas_set_size(1024, true)
			"normal":
				vp.msaa_3d = Viewport.MSAA_2X
				vp.scaling_3d_scale = 1.0
				RenderingServer.directional_shadow_atlas_set_size(2048, true)
			"ultra":
				vp.msaa_3d = Viewport.MSAA_4X
				vp.scaling_3d_scale = 1.0
				RenderingServer.directional_shadow_atlas_set_size(4096, true)


func fx_scale() -> float:
	match settings.get("graphics", "normal"):
		"leve": return 0.4
		"ultra": return 1.6
	return 1.0


func vibrate(ms: int) -> void:
	if settings.vibration and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)


func goto(screen: String, args := {}) -> void:
	if main:
		main.show_screen(screen, args)
