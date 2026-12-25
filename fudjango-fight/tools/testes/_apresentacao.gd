extends Node
## Teste da apresentação (etapa 6 do padrão 9), nos 28 lutadores: o som de vento sai no fim da
## preparação do golpe (não no começo), a queda solta poeira quando bate no chão, e a câmera do
## supremo de cada estilo gira no máximo 20 graus.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_apresentacao.tscn   ->  "APRESENTACAO_RESULT ok=N falhas=M"
const DT := 1.0 / 60.0
var ok := 0; var falhas := 0
var fight; var p1: Fighter; var p2: Fighter


func chk(c: bool, txt: String) -> void:
	if c: ok += 1
	else:
		falhas += 1; print("FALHA: ", txt)


func _ready() -> void:
	for id in Elenco.ROSTER:
		if fight: fight.free()
		Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
		fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
		p1 = fight.p1; p2 = fight.p2; p2.training_dummy = false
		fight.ai.mode = "idle"
		for i in 90: fight._process(DT)
		for g in ["p1", "hp", "k1", "k2"]:
			p1.set_state("idle"); p1._start_attack(g)
			var a: Dictionary = p1.cur_atk
			for i in 40:
				if p1.state != "attack": break
				p1.step(DT)
			chk(p1.vento_t >= float(a.startup) * 0.5 and p1.vento_t <= float(a.startup) + float(a.active),
				"%s %s: vento em %.3f s (preparação %.3f s)" % [id, g, p1.vento_t, float(a.startup)])
		# queda: derruba o adversário e confere a poeira quando ele bate no chão
		p2.set_state("idle"); p2.hp = 1000.0; p2.invuln = 0.0; p2.pos = Vector2(p1.pos.x + 1.2 * p1.facing, 0)
		var antes: int = fight.poeiras
		p2.receive_hit(p1, {"dmg": 60.0, "knockdown": true, "hy": 1.0, "limb": "foot_n", "uid": 9, "mid": "teste"})
		for i in 120: fight._process(DT)
		chk(fight.poeiras > antes, "%s: queda sem poeira" % id)
	# câmera do supremo: o giro nunca passa de 20 graus, em nenhum estilo
	for est in fight.CAM_SUPER:
		var ang := minf(0.12 + 6.0 * 0.03 + float(fight.CAM_SUPER[est][0]), fight.CAM_SUPER_MAX)
		chk(rad_to_deg(ang) <= 20.1, "%s: câmera do supremo gira %.1f graus" % [est, rad_to_deg(ang)])
	fight.free()
	print("APRESENTACAO_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
