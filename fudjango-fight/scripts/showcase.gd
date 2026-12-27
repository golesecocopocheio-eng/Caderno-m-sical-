class_name Showcase
extends Node3D
## Cenário 3D de fundo para menus: arena + personagens animados + câmera lenta.

var arena: Arena
var fighters: Array[Fighter] = []
var cam: Camera3D
var fundo: MeshInstance3D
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


## fundo pintado no lugar da arena 3D: a imagem cobre a tela atrás dos lutadores, sem deformar
func setup_pintado(tex: Texture2D) -> void:
	cam = Camera3D.new(); cam.fov = 45; add_child(cam); cam.current = true
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	cam.environment = env
	fundo = MeshInstance3D.new()
	var q := QuadMesh.new(); fundo.mesh = q
	fundo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fundo.position.z = -30.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	fundo.material_override = m
	cam.add_child(fundo)
	get_viewport().size_changed.connect(_ajusta_fundo)
	_ajusta_fundo()


func _ajusta_fundo() -> void:
	var v := get_viewport().get_visible_rect().size
	var tex: Texture2D = (fundo.material_override as StandardMaterial3D).albedo_texture
	var h := 60.0 * tan(deg_to_rad(cam.fov) * 0.5)
	var w := h * v.x / v.y
	var ta := float(tex.get_width()) / tex.get_height()
	(fundo.mesh as QuadMesh).size = Vector2(maxf(w, h * ta), maxf(h, w / ta))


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
