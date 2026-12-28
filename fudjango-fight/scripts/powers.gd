class_name Powers
## Poder (projétil) exclusivo de cada lutador: forma, cor e trajetória próprias.
## motion: straight (reto), arc (arremessado em curva), boomerang (vai e volta),
##         ground (rasteiro pelo chão), spread (3 de uma vez), wave (ondulando), beam (raio rápido)



static func get_for(id: String) -> Dictionary:
	var p := Elenco.poder(id)
	return p if not p.is_empty() else {"shape": "orb", "color": Color(1, 1, 1), "motion": "straight"}


static func _mat(c: Color, e := 1.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = e
	return m


static func _add(parent: Node3D, mesh: Mesh, m: Material, pos := Vector3.ZERO, rot := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m
	mi.position = pos; mi.rotation_degrees = rot; mi.scale = sc
	parent.add_child(mi)
	return mi


static func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = 12; s.rings = 6
	return s


## imagem de um poder (assets/img/fx/<nome>.png) virada para a câmera, com a altura em metros
static func sprite(nome: String, altura: float) -> Sprite3D:
	var sp := Sprite3D.new()
	var tex: Texture2D = load("res://assets/img/fx/%s.png" % nome)
	sp.texture = tex
	sp.pixel_size = altura / float(maxi(tex.get_height(), 1))
	sp.shaded = false
	sp.double_sided = true
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return sp


const IMG_SIZE := {"pizza": 0.75, "vinil": 1.0, "garrafa_fernet": 0.62, "garrafa_gelo": 0.62, "garrafa_verde": 0.6, "garrafa_prisao": 1.2, "martini": 0.6, "campari": 0.5, "kv_cubo": 0.36, "kv_onda_fogo": 1.35, "sk_corda": 1.45, "sk_onda": 1.6, "sk_loop": 0.9, "ml_agulha": 0.42, "lu_tarrafa": 1.3, "ba_pizza": 0.85, "ba_rolo": 1.3, "al_tampinha": 0.3, "pd_ze_p": 0.42, "pd_jaguar_p": 0.45, "pd_pantera_p": 0.42, "pd_fabio_p": 0.4, "pd_nikoloco_p": 0.3, "pd_evilasio_p": 0.4, "ma_mancha": 0.8, "ga_queijo": 0.72, "ni_bala": 0.55, "mc_luva": 0.45, "ev_coroa": 0.6, "fa_tromba": 1.7, "ze_prego": 0.18, "ju_sombrinha": 0.85, "le_lua": 0.75, "ja_abacaxi": 0.75, "pa_bambole": 0.95, "pu_flecha": 0.24, "ra_carta": 0.5, "jc_lama": 0.75, "mm_banana": 0.5, "to_ferradura": 0.65, "cr_novelo": 0.7, "pq_palheta": 0.4}


static func build(shape: String, c: Color, facing: int) -> Node3D:
	## monta o visual do poder (malhas simples, leves para celular)
	var n := Node3D.new()
	if shape.begins_with("img:"):
		var nome := shape.substr(4)
		var sp := sprite(nome, float(IMG_SIZE.get(nome, 0.6)))
		sp.flip_h = facing < 0
		n.add_child(sp)
		return n
	if shape == "rugido":
		# VACA PRETA (Lucas): o rugido é desenhado em fight.gd; aqui só a área do golpe
		return n
	if shape == "mare":
		# A MARÉ TÁ CHEIA (Lucas): onda grande com a rede e os peixes pulando na frente.
		# O nó fica a 1 m do chão; "vira" tem o lado, "p0".."p3" são os peixes (animados em fight.gd)
		var vira := Node3D.new(); vira.name = "vira"; vira.scale.x = float(facing); n.add_child(vira)
		var on := sprite("onda", 2.5); on.position = Vector3(-0.15, 0.22, 0.0); vira.add_child(on)
		var rd := sprite("rede", 0.95); rd.name = "rede"; rd.position = Vector3(0.35, 0.15, 0.06); vira.add_child(rd)
		for k in 4:
			var px := sprite("peixe_%d" % (1 + k % 2), 0.2 + 0.03 * (k % 3)); px.name = "p%d" % k
			vira.add_child(px)
		return n
	var m := _mat(c)
	var fz := float(facing)
	match shape:
		"slashes":
			# cortes de energia na diagonal: três garras de luz inclinadas
			for k in 3:
				var bl := BoxMesh.new(); bl.size = Vector3(0.07, 0.75 - absf(k - 1) * 0.15, 0.03)
				_add(n, bl, _mat(c, 2.6), Vector3((k - 1) * 0.14 * fz, (k - 1) * 0.03, 0), Vector3(0, 0, -38 * fz))
				_add(n, _sphere(0.05), _mat(Color(1, 1, 0.9), 3.0), Vector3((k - 1) * 0.14 * fz + 0.22 * fz, 0.28, 0))
		"paw":
			_add(n, _sphere(0.26), m)
			for k in 4:
				_add(n, _sphere(0.1), m, Vector3(0.24 * fz, 0.28 - k * 0.19, 0))
		"cheese":
			var p := PrismMesh.new(); p.size = Vector3(0.5, 0.4, 0.3)
			_add(n, p, m, Vector3.ZERO, Vector3(0, 0, -90 * fz))
			for k in 3:
				_add(n, _sphere(0.05), _mat(c.darkened(0.4), 0.4), Vector3((k - 1) * 0.12, 0.02, 0.16))
		"paint":
			_add(n, _sphere(0.18), m)
			_add(n, _sphere(0.09), m, Vector3(-0.18 * fz, 0.05, 0))
		"bolt":
			for k in 3:
				var b := BoxMesh.new(); b.size = Vector3(0.35, 0.07, 0.07)
				_add(n, b, m, Vector3(-k * 0.22 * fz, (0.08 if k % 2 == 0 else -0.08), 0), Vector3(0, 0, (25 if k % 2 == 0 else -25)))
		"ring", "roar", "sound":
			for k in 3:
				var t := TorusMesh.new(); t.inner_radius = 0.16 + k * 0.09; t.outer_radius = 0.2 + k * 0.09
				var mm := _mat(c, 1.8); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mm.albedo_color.a = 0.85 - k * 0.22
				_add(n, t, mm, Vector3(-k * 0.16 * fz, 0, 0), Vector3(0, 0, 90))
		"note":
			_add(n, _sphere(0.13), m, Vector3(0, -0.12, 0), Vector3.ZERO, Vector3(1.3, 1, 1))
			var st := BoxMesh.new(); st.size = Vector3(0.04, 0.4, 0.04)
			_add(n, st, m, Vector3(0.12, 0.08, 0))
			var fl := BoxMesh.new(); fl.size = Vector3(0.18, 0.05, 0.04)
			_add(n, fl, m, Vector3(0.2, 0.26, 0), Vector3(0, 0, -30))
		"laser", "orb":
			if shape == "laser":
				var cy := CylinderMesh.new(); cy.top_radius = 0.07; cy.bottom_radius = 0.07; cy.height = 1.3
				_add(n, cy, _mat(c, 3.0), Vector3.ZERO, Vector3(0, 0, 90))
				_add(n, _sphere(0.14), _mat(Color.WHITE, 3.0), Vector3(0.6 * fz, 0, 0))
			else:
				_add(n, _sphere(0.24), _mat(c, 2.2))
				_add(n, _sphere(0.13), _mat(Color(1, 1, 0.9), 3.0))
		"claw":
			for k in 3:
				var b := BoxMesh.new(); b.size = Vector3(0.06, 0.55, 0.04)
				_add(n, b, _mat(c, 2.4), Vector3((k - 1) * 0.12, 0, 0), Vector3(0, 0, -20 * fz))
		"heart":
			_add(n, _sphere(0.14), m, Vector3(-0.09, 0.06, 0))
			_add(n, _sphere(0.14), m, Vector3(0.09, 0.06, 0))
			var pr := PrismMesh.new(); pr.size = Vector3(0.36, 0.28, 0.2)
			_add(n, pr, m, Vector3(0, -0.12, 0), Vector3(0, 0, 180))
		"rock":
			var bx := BoxMesh.new(); bx.size = Vector3(0.45, 0.4, 0.4)
			_add(n, bx, _mat(c, 0.3), Vector3.ZERO, Vector3(20, 30, 15))
			for k in 3:
				_add(n, _sphere(0.12), _mat(c.lightened(0.2), 0.3), Vector3(-(0.3 + k * 0.2) * fz, -0.2, 0))
		"venom":
			_add(n, _sphere(0.17), _mat(c, 2.0), Vector3.ZERO, Vector3.ZERO, Vector3(1.3, 0.9, 0.9))
			_add(n, _sphere(0.08), _mat(c, 2.0), Vector3(-0.22 * fz, 0.04, 0))
		"bubble":
			var mm := _mat(c, 1.2); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mm.albedo_color.a = 0.55
			_add(n, _sphere(0.3), mm)
			_add(n, _sphere(0.08), _mat(Color.WHITE, 2.0), Vector3(0.1, 0.12, 0.2))
		"fire":
			for k in 3:
				_add(n, _sphere(0.25 - k * 0.06), _mat([Color(1, 0.3, 0.05), Color(1, 0.6, 0.1), Color(1, 0.95, 0.5)][k], 2.5), Vector3(-k * 0.08 * fz, 0, 0.01 * k))
		"star":
			for k in 5:
				var b := BoxMesh.new(); b.size = Vector3(0.08, 0.32, 0.05)
				_add(n, b, m, Vector3.ZERO, Vector3(0, 0, k * 36.0))
		"lasso":
			var t := TorusMesh.new(); t.inner_radius = 0.26; t.outer_radius = 0.31
			_add(n, t, _mat(c, 0.6), Vector3.ZERO, Vector3(90, 0, 0))
		"wave":
			var mm := _mat(c, 1.0); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mm.albedo_color.a = 0.75
			var cy := CylinderMesh.new(); cy.top_radius = 0.0; cy.bottom_radius = 0.4; cy.height = 0.6
			_add(n, cy, mm, Vector3(0, 0.05, 0), Vector3(0, 0, -25 * fz), Vector3(1.6, 1, 0.6))
		"banana":
			var t := TorusMesh.new(); t.inner_radius = 0.18; t.outer_radius = 0.28
			_add(n, t, _mat(c, 1.0), Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 1, 0.5))
		"foxfire":
			_add(n, _sphere(0.2), _mat(c, 2.6))
			var cy := CylinderMesh.new(); cy.top_radius = 0.0; cy.bottom_radius = 0.16; cy.height = 0.35
			_add(n, cy, _mat(c.lightened(0.3), 2.6), Vector3(-0.18 * fz, 0.1, 0), Vector3(0, 0, 70 * fz))
		"peace":
			var t := TorusMesh.new(); t.inner_radius = 0.22; t.outer_radius = 0.28
			_add(n, t, _mat(c, 1.8))
			var b := BoxMesh.new(); b.size = Vector3(0.05, 0.48, 0.05)
			_add(n, b, _mat(Color(1, 0.9, 0.2), 1.8))
			for sgn in [-1.0, 1.0]:
				var b2 := BoxMesh.new(); b2.size = Vector3(0.05, 0.25, 0.05)
				_add(n, b2, _mat(Color(1, 0.2, 0.2), 1.8), Vector3(sgn * 0.09, -0.12, 0), Vector3(0, 0, sgn * 45))
		"ball":
			_add(n, _sphere(0.3), _mat(c, 0.5))
			for k in 4:
				var t := TorusMesh.new(); t.inner_radius = 0.29; t.outer_radius = 0.32
				_add(n, t, _mat(c.darkened(0.35), 0.3), Vector3.ZERO, Vector3(0, k * 45.0, 90))
		"hypno":
			# som hipnótico: espiral + anéis de som
			for k in 3:
				var t := TorusMesh.new(); t.inner_radius = 0.14 + k * 0.1; t.outer_radius = 0.18 + k * 0.1
				var mm := _mat(c if k % 2 == 0 else Color(1, 1, 1), 2.0); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mm.albedo_color.a = 0.9 - k * 0.2
				_add(n, t, mm, Vector3(-k * 0.12 * fz, 0, 0), Vector3(0, 0, 90))
			for k in 8:
				var a := k * 0.8
				_add(n, _sphere(0.035), _mat(c, 2.5), Vector3(0, cos(a) * k * 0.025, sin(a) * k * 0.025))
		"spaghetti", "spaghetti_nhoque":
			# bola de espaguete enrolado com molho de tomate e almôndega
			var pasta := _mat(c, 0.9)
			for k in 7:
				var t := TorusMesh.new(); t.inner_radius = 0.2 - k * 0.012; t.outer_radius = 0.225 - k * 0.012
				t.rings = 16; t.ring_segments = 6
				_add(n, t, pasta, Vector3.ZERO, Vector3(k * 26.0, k * 51.0, k * 17.0))
			for k in 4:
				var st := CylinderMesh.new(); st.top_radius = 0.012; st.bottom_radius = 0.012; st.height = 0.35
				_add(n, st, pasta, Vector3(-(0.22 + k * 0.03) * fz, (k - 1.5) * 0.07, 0), Vector3(0, 0, 75 + k * 8))
			var sauce := _mat(Color(0.85, 0.12, 0.05), 1.2)
			_add(n, _sphere(0.11), sauce, Vector3(0.02, 0.16, 0.06), Vector3.ZERO, Vector3(1.5, 0.6, 1.3))
			_add(n, _sphere(0.08), _mat(Color(0.45, 0.22, 0.12), 0.4), Vector3(0.04, 0.24, 0.05))
			_add(n, _sphere(0.03), _mat(Color(0.2, 0.7, 0.2), 0.8), Vector3(0.08, 0.3, 0.07))
			if shape == "spaghetti_nhoque":
				# nhoques do Barolo rodando em volta da bola e três seguindo atrás
				for k in 9:
					var a := k * TAU / 6.0
					var nh := sprite("nhoque", 0.21 if k < 6 else 0.17 - (k - 6) * 0.02)
					nh.billboard = BaseMaterial3D.BILLBOARD_ENABLED
					nh.position = Vector3(cos(a * 2.0) * 0.12, cos(a) * 0.27, sin(a) * 0.27) if k < 6 else Vector3(-(0.36 + (k - 6) * 0.17) * fz, (k % 2) * 0.1 - 0.05, 0.05)
					n.add_child(nh)
		"jato":
			# jato de fernet com cola: gotas escuras esticadas com espuma clara na ponta
			var liq := _mat(Color(0.32, 0.13, 0.04), 0.7)
			for k in 6:
				_add(n, _sphere(0.13 - k * 0.012), liq, Vector3(-k * 0.17 * fz, sin(k * 1.7) * 0.04, 0), Vector3.ZERO, Vector3(1.8, 0.8, 0.8))
			for k in 4:
				_add(n, _sphere(0.06), _mat(Color(0.95, 0.85, 0.65), 1.0), Vector3((0.12 - k * 0.07) * fz, 0.07 * (k % 2), 0.05))
		"coin":
			var cy := CylinderMesh.new(); cy.top_radius = 0.16; cy.bottom_radius = 0.16; cy.height = 0.04
			_add(n, cy, _mat(c, 1.4), Vector3.ZERO, Vector3(90, 0, 0))
		_:
			_add(n, _sphere(0.25), m)
	return n
