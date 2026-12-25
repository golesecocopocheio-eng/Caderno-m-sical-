extends Node
## Tabela de quadros (etapa 1 do padrão 9): para cada lutador e cada golpe normal, quantos passos de 1/60 s
## duram a preparação, o golpe ativo e a recuperação, e quem fica livre primeiro quando o golpe é defendido.
## Só lê os números do jogo; não muda nada.
## Uso: godot --headless --path . --fixed-fps 60 tools/testes/_quadros.tscn [-- --csv=/tmp/quadros.csv]
const GOLPES := ["p1", "p2", "hp", "k1", "k2", "cp", "lk", "el", "kn", "jp", "jk"]
const NOMES := {"p1": "A soco", "p2": "A soco 2", "hp": "B soco forte", "k1": "X chute", "k2": "Y chute forte",
	"cp": "baixo+A", "lk": "baixo+X", "el": "cotovelada", "kn": "joelhada", "jp": "soco no ar", "jk": "chute no ar"}


func q(s: float) -> int:
	return int(ceil(s * 60.0 - 0.001))


func _ready() -> void:
	var csv := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--csv="): csv = a.split("=")[1]
	var linhas := ["lutador,estilo,golpe,preparacao,ativo,recuperacao,total,dano,defendido"]
	for id in Elenco.ROSTER:
		Game.match_cfg = {"mode": "training", "player": id, "opponent": "fabio" if id != "fabio" else "leo", "arena": "sertao", "difficulty": 1}
		var fight = load("res://scripts/fight.gd").new(); add_child(fight); fight.set_process(false)
		var f: Fighter = fight.p1
		f.cd = f.cd.duplicate(); f.cd.chaos = 0.0
		for g in GOLPES:
			f.set_state("idle"); f._start_attack(g, g.begins_with("j"))
			var a: Dictionary = f.cur_atk
			var pr := q(float(a.startup)); var at := q(float(a.active)); var rc := q(float(a.recovery))
			# defendido: quem bateu ainda tem (resto do ativo + recuperação); quem defendeu fica preso blockstun
			var vant := q(float(a.get("blockstun", 0.2))) - (at - 1 + rc)
			linhas.append("%s,%s,%s,%d,%d,%d,%d,%d,%+d" % [id, Elenco.estilo(id), NOMES[g], pr, at, rc, pr + at + rc, int(round(float(a.dmg))), vant])
		fight.free()
	for l in linhas: print(l)
	if csv != "":
		var fl := FileAccess.open(csv, FileAccess.WRITE); fl.store_string("\n".join(linhas) + "\n"); fl.close()
	print("QUADROS_RESULT linhas=%d" % (linhas.size() - 1)); get_tree().quit()
