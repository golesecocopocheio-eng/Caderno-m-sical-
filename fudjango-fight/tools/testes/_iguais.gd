extends Node
## ATRIBUTOS IGUAIS (Sanka, 27/12/2026): vida, velocidade de andar (normal e turbo), preparo e recuperação dos golpes
## (estes dois vezes o RITMO de cada lutador, desde a 5.10.53).
## -> "IGUAIS_RESULT ok=N falhas=M"; mostra quem foge do padrão
var ok := 0; var falhas := 0
func chk(c: bool, t: String) -> void:
	if c: ok += 1
	else: falhas += 1; print("FALHA: ", t)
func _ready() -> void:
	seed(3)
	for id in Elenco.ARQ:
		var f := Fighter.new(); add_child(f); f.setup(id); f.reset_round(0)
		f.energy = 0.0; f.gain(10.0); chk(is_equal_approx(f.energy, 10.0 * Fighter.RECARGA), id + " recarga %.1f" % f.energy)
		chk(f.hp == Fighter.MAX_HP, id + " vida %.0f" % f.hp)
		chk(is_equal_approx(f.speed_mul, Fighter.VEL_IGUAL), id + " velocidade %.2f" % f.speed_mul)
		var rit := float(Fighter.RITMO.get(id, 1.0))   # 5.10.53: tempo dos golpes de cada um (Fighter.RITMO)
		for turbo in [false, true]:
			f.transformed = turbo
			for nm in ["p1", "p2", "hp", "k1", "k2", "lk", "cp", "el", "kn"]:
				var st := 0.0; var rc := 0.0
				for i in 60:
					f.state = "idle"; f._start_attack(nm); st += float(f.cur_atk.startup) / 60.0; rc += float(f.cur_atk.recovery) / 60.0
				var a: Dictionary = Fighter.ATK[nm]
				chk(absf(rc / float(a.recovery) - rit) < 0.02, "%s %s%s recuperação x%.2f" % [id, nm, " turbo" if turbo else "", rc / float(a.recovery)])
				chk(absf(st / float(a.startup) - rit * (0.92 if turbo and nm in ["p1", "p2", "hp", "k1", "k2"] else 1.0)) < 0.07, "%s %s%s preparo x%.2f" % [id, nm, " turbo" if turbo else "", st / float(a.startup)])
		f.queue_free()
	print("IGUAIS_RESULT ok=%d falhas=%d" % [ok, falhas]); get_tree().quit()
