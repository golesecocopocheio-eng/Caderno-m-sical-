extends Node
## Mede a coluna e o pescoço de cada lutador (CHARS=leo) em graus, em todos os golpes e poses de pé, e confere o botão
## SAIR do menu. Quem tem POSTURA "pescoco_reto" precisa ficar dentro dos limites. Saída: PESCOCO_RESULT ok=N falhas=M
const CASOS := [["idle", ""], ["walk", ""], ["crouch", ""], ["block", ""], ["jump", ""], ["victory", ""],
	["attack", "p1"], ["attack", "p2"], ["attack", "hp"], ["attack", "lk"], ["attack", "cp"], ["attack", "k1"], ["attack", "k2"],
	["attack", "el"], ["attack", "kn"], ["special", "projectile"], ["special", "dash"], ["special", "spin"], ["special", "sweep"], ["special", "burst"]]
var ok := 0
var falhas := 0

func check(c: bool, t: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("  FALHA ", t)

func _ready() -> void:
	var ids := OS.get_environment("CHARS").split(",") if OS.get_environment("CHARS") != "" else PackedStringArray(["leo"])
	for id in ids:
		var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0); f.facing = 1
		var m = f.model
		var linha := []
		for c in CASOS:
			var atk: Dictionary = (Fighter.ATK if c[0] == "attack" else Fighter.SPC).get(c[1], {}).duplicate()
			if c[0] == "special": atk["kind"] = c[1]
			var dur := 0.9 if atk.is_empty() else float(atk.startup) + float(atk.active) + float(atk.recovery)
			var mt := 0.0; var mc := 0.0
			for i in 30 + int(dur * 60.0):
				var golpe := i >= 30
				f.state = c[0] if golpe else "idle"
				f.vel = Vector2(2.0 if golpe and c[0] == "walk" else 0.0, 0.0)
				f.pos.y = 0.9 if golpe and c[0] == "jump" else 0.0
				f.state_t = (i - 30) / 60.0 if golpe else 0.5
				if c[1] != "" and golpe:
					f.cur_name = c[1]; f.cur_atk = atk
				f.anim_t += 1.0 / 60.0
				f._update_transform(); f._animate(1.0 / 60.0)
				if i < 34: continue
				var h: Vector2 = m.pts.hips; var n: Vector2 = m.pts.neck; var cb: Vector2 = m.pts.head
				var h0: Vector2 = m.rpiv.hip; var n0: Vector2 = m.rpiv.neck
				mt = maxf(mt, absf(rad_to_deg(angle_difference((n0 - h0).angle(), (n - h).angle()))))
				mc = maxf(mc, absf(rad_to_deg(angle_difference(PI / 2.0, (cb - n).angle()))))
			linha.append("%s%s coluna %.0f cabeça %.0f" % [c[0], ":" + c[1] if c[1] != "" else "", mt, mc])
			if m.mset.get("pescoco_reto", false):
				check(mt <= 9.6 and mc <= 2.6, "%s %s %s coluna %.1f cabeça %.1f" % [id, c[0], c[1], mt, mc])
		print(id, " | ", " | ".join(linha))
		f.queue_free()
	var menu = load("res://scripts/screens/menu.gd").new(); add_child(menu)
	await get_tree().process_frame
	var b: Button = menu.find_child("Sair", true, false)
	check(b != null and b.size.x >= 140 and b.size.y >= 60, "botão SAIR no menu")
	b.pressed.emit(); check(menu.confirma.visible, "SAIR pergunta antes")
	menu.voltar(); check(not menu.confirma.visible, "voltar fecha a pergunta")
	b.pressed.emit(); menu.find_child("Ficar", true, false).pressed.emit(); check(not menu.confirma.visible, "Continuar jogando fecha a pergunta")
	check(menu.find_child("Fechar", true, false).pressed.get_connections().size() >= 2, "Sair fecha o jogo")
	print("PESCOCO_RESULT ok=%d falhas=%d" % [ok, falhas])
	get_tree().quit()
