extends Node
## Tela de abertura.

var args := {}
var show: Showcase
var blink: Label
var t := 0.0
var ready_to_go := false


func _ready() -> void:
	show = Showcase.new(); add_child(show)
	show.setup("sertao")
	var f := show.add_fighter("fujango", 0.0, 1, "victory")
	show.cam_target = Vector3(0, 1.35, 0); show.cam_dist = 3.2; show.cam_height = 1.5; show.cam_offset_x = 0.9
	var layer := CanvasLayer.new(); add_child(layer)
	var root := Control.new(); UI.full_rect(root); layer.add_child(root)
	var grad := ColorRect.new(); grad.color = Color(0.1, 0.04, 0.0, 0.35); UI.full_rect(grad); root.add_child(grad)
	var v := VBoxContainer.new()
	v.anchor_left = 0.42; v.anchor_right = 1.0; v.anchor_top = 0.12; v.anchor_bottom = 0.9
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(v)
	var t1 := UI.label("FUDJANGO", 120, UI.ORANGE, true, 22); t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t2 := UI.label("FIGHT 3D", 84, UI.RED, true, 20); t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var t3 := UI.label("O DESAFIO DOS GUERREIROS", 34, UI.CREAM, false, 10); t3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t1); v.add_child(t2); v.add_child(t3)
	var sp := Control.new(); sp.custom_minimum_size = Vector2(0, 60); v.add_child(sp)
	blink = UI.label("TOQUE PARA COMEÇAR", 36, Color(1, 0.9, 0.5), false, 10); blink.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(blink)
	Sfx.music("music_menu")
	get_tree().create_timer(0.6).timeout.connect(func(): ready_to_go = true; Sfx.play("meow"))


func _process(delta: float) -> void:
	t += delta
	blink.modulate.a = 0.5 + sin(t * 4.0) * 0.5


func _input(e: InputEvent) -> void:
	if not ready_to_go:
		return
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed) or (e is InputEventMouseButton and e.pressed):
		ready_to_go = false
		Sfx.play("click")
		Game.goto("menu" if Game.progress.get("trailer_seen", false) else "trailer")
