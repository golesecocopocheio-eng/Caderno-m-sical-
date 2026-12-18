class_name Showcase
extends Node3D
## Cenário 3D de fundo para menus: arena + personagens animados + câmera lenta.

var arena: Arena
var fighters: Array[Fighter] = []
var cam: Camera3D
var t := 0.0
var orbit := true
var cam_target := Vector3(0, 1.2, 0)
var cam_dist := 4.5
var cam_height := 1.6
var cam_offset_x := 0.0


func setup(theme := "sertao") -> void:
	arena = Arena.new(); add_child(arena)
	arena.build(Game.settings.shadows, theme)
	cam = Camera3D.new(); cam.fov = 45; add_child(cam); cam.current = true


func add_fighter(id: String, x: float, facing: int, st := "victory") -> Fighter:
	var f := Fighter.new()
	add_child(f)
	f.setup(id)
	f.pos = Vector2(x, 0)
	f.facing = facing
	f.set_state(st)
	fighters.append(f)
	return f


func clear_fighters() -> void:
	for f in fighters:
		f.queue_free()
	fighters.clear()


func _process(delta: float) -> void:
	t += delta
	for f in fighters:
		f.inp.clear_presses()
		f.step(delta)
	if cam:
		var a := sin(t * 0.15) * 0.35 if orbit else 0.0
		cam.position = cam_target + Vector3(sin(a) * cam_dist + cam_offset_x, cam_height - cam_target.y, cos(a) * cam_dist)
		cam.look_at(cam_target + Vector3(cam_offset_x, 0, 0), Vector3.UP)
