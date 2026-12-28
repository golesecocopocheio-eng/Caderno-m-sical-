extends Node
## Gerenciador de telas.

const SCREENS := {
	"splash": "res://scripts/screens/splash.gd",
	"menu": "res://scripts/screens/menu.gd",
	"select": "res://scripts/screens/select.gd",
	"story_map": "res://scripts/screens/story_map.gd",
	"story_text": "res://scripts/screens/story_text.gd",
	"cena": "res://scripts/screens/cena.gd",
	"characters": "res://scripts/screens/gallery.gd",
	"poderes": "res://scripts/screens/vitrine.gd",
	"settings": "res://scripts/screens/settings.gd",
	"fight": "res://scripts/fight.gd",
	"portrait": "res://scripts/screens/portrait.gd",
	"mobtest": "res://scripts/screens/mobtest.gd",
	"trailer": "res://scripts/screens/trailer.gd",
	"online": "res://scripts/screens/online.gd",
	"netauto": "res://scripts/screens/netauto.gd",
}

var current: Node = null
var fade: ColorRect
var fade_layer: CanvasLayer


func _ready() -> void:
	Game.main = self
	fade_layer = CanvasLayer.new(); fade_layer.layer = 100; add_child(fade_layer)
	fade = ColorRect.new(); fade.color = Color(0, 0, 0, 1); UI.full_rect(fade)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade)
	var start := "splash"
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--screen="):
			start = a.split("=")[1]
		if a.begins_with("--story_cleared="):
			Game.progress.story_chapter_cleared = int(a.split("=")[1])
		if a.begins_with("--nethost=") or a.begins_with("--netjoin="):
			# teste automático de rede: --nethost=personagem  /  --netjoin=ip:personagem
			start = "netauto"
		if a.begins_with("--versus="):
			var vp := a.split("=")[1].split(":")
			Game.match_cfg.player = vp[0]; Game.match_cfg.opponent = vp[1]; Game.match_cfg.arena = vp[2]
			Game.match_cfg.mode = "versus"
			start = "fight"
		if a.begins_with("--player="):
			Game.match_cfg.player = a.split("=")[1]
		if a.begins_with("--sim="):
			var parts := a.split("=")[1].split(":")
			Game.match_cfg.opponent = parts[0]
			Game.match_cfg.arena = parts[1]
			Game.match_cfg.difficulty = int(parts[2])
			Game.match_cfg.mode = parts[3] if parts.size() > 3 else "quick"
			Game.match_cfg.world = 0
			Game.match_cfg.sim = true
			start = "fight"
	show_screen(start, {})
	for a in args:
		if a.begins_with("--shot="):
			var parts := a.split("=")[1].split(",")
			_shots(parts)


func _shots(parts: Array) -> void:
	# --shot=prefix,frame1,frame2,...  salva capturas da tela (testes)
	var prefix: String = parts[0]
	var frames: Array = parts.slice(1)
	var n := 0
	for fr in frames:
		while n < int(fr):
			await get_tree().process_frame
			n += 1
		var img := get_viewport().get_texture().get_image()
		img.save_jpg("%s_%04d.jpg" % [prefix, n], 0.85)
	get_tree().quit()


## botão voltar do celular (Android) e tecla Esc: volta uma tela
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		voltar()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		if current and str(current.name) == "fight":
			return   # na luta o Esc já abre e fecha a pausa
		get_viewport().set_input_as_handled()
		voltar()


func voltar() -> void:
	if current == null:
		return
	if current.has_method("voltar"):
		current.voltar()
		return
	match str(current.name):
		"menu", "splash":
			return
		_:
			Game.goto("menu")


func show_screen(name: String, args := {}) -> void:
	get_tree().paused = false
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.18)
	tw.tween_callback(func(): _swap(name, args))
	tw.tween_property(fade, "color:a", 0.0, 0.28)


func _swap(name: String, args: Dictionary) -> void:
	if current:
		current.queue_free()
		current = null
	var scr = load(SCREENS.get(name, SCREENS.menu))
	var node: Node = scr.new()
	node.name = name
	if "args" in node:
		node.args = args
	add_child(node)
	move_child(fade_layer, -1)
	current = node
