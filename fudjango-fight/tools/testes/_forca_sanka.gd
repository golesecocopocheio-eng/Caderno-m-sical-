extends "res://tools/testes/_etapa1.gd"
## Sanka com a mesma força do Gaston: dano de cada golpe e poder, normal e transformado, mais o alcance.
## godot --headless --path . --fixed-fps 60 tools/testes/_forca_sanka.tscn   (FORCA_RESULT)

func dano(btn: String, dir: String, tr: bool, d: float) -> float:
	var soma := 0.0; var n := 12
	for r in n:
		zera(d, 100.0)
		if tr:
			p1.transformed = true; p1.tr_t = 99.0
		p1.supreme = false; p1.energy = 100.0
		p1.inp.x = 1 if dir == "frente" else (-1 if dir == "tras" else 0); p1.inp.down = dir == "baixo"
		p1.inp.set(btn, true)
		for i in 200:
			passo()
			if i == 3: p1.inp.x = 0; p1.inp.down = false
		soma += 100000.0 - p2.hp
		if tr: p1.transformed = false
	return soma / n


func _ready() -> void:
	seed(7); var tab := {}; var alc := {}
	for id in ["gaston", "sanka"]:
		monta(id); tab[id] = {}
		for tr in [false, true]:
			for b in BTN: tab[id][("tr " if tr else "") + NM[b]] = dano(b, "", tr, 1.0)
			for dd in ["", "frente", "tras", "baixo"]: tab[id][("tr " if tr else "") + "SP" + dd] = dano("special", dd, tr, 1.5)
		tab[id]["ULT"] = dano("super", "", false, 1.5)
		for b in BTN:
			var m := 0.0
			for q in 40:
				var x := 0.9 + q * 0.05
				if dano(b, "", false, x) > 0.0: m = x
			alc[id + NM[b]] = m
	var tg := 0.0; var ts := 0.0
	for k in tab.gaston:
		print("FORCA %-14s gaston %6.1f  sanka %6.1f  x%.2f" % [k, tab.gaston[k], tab.sanka[k], tab.sanka[k] / maxf(tab.gaston[k], 0.01)])
		tg += tab.gaston[k]; ts += tab.sanka[k]
	for b in BTN: print("ALCANCE %s gaston %.2f sanka %.2f" % [NM[b], alc["gaston" + NM[b]], alc["sanka" + NM[b]]])
	print("FORCA_RESULT gaston=%.0f sanka=%.0f razao=%.3f" % [tg, ts, ts / tg])
	get_tree().quit()
