extends Node
func _ready():
	var f = Fighter.new(); add_child(f); f.setup("fujango")
	var o = Fighter.new(); add_child(o); o.setup("leo")
	f.opponent = o; o.opponent = f
	for atk in ["p1", "p2", "hp", "k1", "k2", "lk", "cp"]:
		f.reset_round(0); o.reset_round(5); f.set_state("idle"); o.set_state("idle")
		for i in 10:
			f.inp.clear_presses(); f.step(1.0/30.0)
		f._start_attack(atk)
		var best := 0.0; var besty := 0.0
		for i in 25:
			f.inp.clear_presses(); f.step(1.0/30.0)
			var p: Vector3 = f.limb_world(f.ATK[atk].limb)
			if p != Vector3.INF and p.x - f.pos.x > best:
				best = p.x - f.pos.x; besty = p.y
		print("REACH ", atk, " x=", snappedf(best, 0.01), " y=", snappedf(besty, 0.01))
	var caps = o.hurt_capsules()
	print("OPP caps ", caps.size(), " first ", caps[0])
	get_tree().quit()
