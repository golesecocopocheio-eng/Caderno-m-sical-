class_name CombatData
## Dados de combate individuais de cada lutador (CharacterCombatData):
## estilo de luta, multiplicadores dos golpes, variações dos especiais e combo exclusivo.
## Os golpes e animações básicas são compartilhados pela estrutura (esqueleto 2D),
## mas cada estilo muda tempo, força, alcance e comportamento.

const STYLE_OF := {
	"curumim": "rapido", "gastao": "rapido", "macaco": "rapido", "galoturbo": "rapido", "tatubala": "rapido",
	"gorila": "pesado", "touro": "pesado", "javali": "pesado", "jacare": "pesado", "tatuferro": "pesado", "boto": "pesado", "carneiro": "pesado",
	"fujango": "acrobatico", "pantera": "acrobatico", "puma": "acrobatico", "jaguar": "acrobatico", "onca": "acrobatico", "jurema": "acrobatico", "galoouro": "acrobatico",
	"raposa": "tecnico", "galobravo": "tecnico", "cobra": "tecnico", "naja": "tecnico", "leo": "tecnico", "ze": "tecnico",
	"barolo": "imprevisivel", "roqueiro": "imprevisivel", "ratoneon": "imprevisivel", "mathias": "imprevisivel", "carcara": "imprevisivel",
}

const STYLES := {
	"rapido": {
		"label": "Rápido", "desc": "golpes curtos e movimentos ágeis",
		"startup": 0.85, "recovery": 0.85, "dmg": 0.97, "push": 0.9, "jump": 1.0, "air_attacks": 1, "parry": 0.14, "armor": false, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 11.0, "psize": 0.8, "dmg": 60.0}, "dash": {"speed": 15.0, "dmg": 80.0},
			"spin": {"hits": 3, "dmg": 40.0}, "sweep": {"startup": 0.12, "dmg": 76.0}},
		"combo": {"from": "p2", "btn": "punch", "to": "cp", "name": "Rajada: A-A-A"},
	},
	"pesado": {
		"label": "Pesado", "desc": "golpes fortes, lentos e de grande impacto",
		"startup": 1.2, "recovery": 1.18, "dmg": 0.98, "push": 1.35, "jump": 0.94, "air_attacks": 1, "parry": 0.14, "armor": true, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 6.0, "psize": 1.45, "dmg": 90.0, "py": 0.9}, "dash": {"speed": 10.0, "dmg": 110.0},
			"spin": {"hits": 2, "dmg": 66.0}, "sweep": {"dmg": 104.0, "reach": 2.45}},
		"combo": {"from": "hp", "btn": "punch_h", "to": "k2", "name": "Demolidor: B-B"},
	},
	"acrobatico": {
		"label": "Acrobático", "desc": "saltos altos, giros e chutes especiais",
		"startup": 1.0, "recovery": 0.95, "dmg": 1.0, "push": 1.0, "jump": 1.1, "air_attacks": 2, "parry": 0.14, "armor": false, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 9.0, "psize": 1.0, "py": 1.5}, "dash": {"speed": 13.0, "leap": 5.5},
			"spin": {"hits": 3, "dmg": 44.0, "leap": 5.0}, "sweep": {}},
		"combo": {"from": "k2", "btn": "kick", "to": "lk", "name": "Pirueta: Y-X"},
	},
	"tecnico": {
		"label": "Técnico", "desc": "defesa, contra-ataques e combos",
		"startup": 0.95, "recovery": 0.9, "dmg": 0.98, "push": 1.0, "jump": 1.0, "air_attacks": 1, "parry": 0.24, "armor": false, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 8.5, "psize": 0.9, "double": true, "dmg": 46.0}, "dash": {"dmg": 86.0},
			"spin": {"hits": 2}, "sweep": {"startup": 0.13}},
		"combo": {"from": "lk", "btn": "kick", "to": "k1", "name": "Contra-golpe: ↓X-X"},
	},
	"imprevisivel": {
		"label": "Imprevisível", "desc": "ataques diferentes e ritmo irregular",
		"startup": 1.0, "recovery": 1.0, "dmg": 1.05, "push": 1.1, "jump": 1.02, "air_attacks": 1, "parry": 0.16, "armor": false, "chaos": 0.25,
		"spc": {"projectile": {"pspeed": 8.0, "psize": 1.1, "wobble": true}, "dash": {"speed": 12.0, "leap": 3.0},
			"spin": {"hits": 2}, "sweep": {"reach": 2.4}},
		"combo": {"from": "cp", "btn": "kick_h", "to": "k2", "name": "Surpresa: ↓A-Y"},
	},
}


static func style_id(char_id: String) -> String:
	return STYLE_OF.get(char_id, "tecnico")


static func get_for(char_id: String) -> Dictionary:
	return STYLES[style_id(char_id)]


static func mod_attack(cd: Dictionary, base: Dictionary) -> Dictionary:
	var a := base.duplicate()
	var chaos: float = cd.chaos
	var r := 1.0 + (randf_range(-chaos, chaos) if chaos > 0.0 else 0.0)
	a.startup = float(a.startup) * float(cd.startup) * r
	a.recovery = float(a.recovery) * float(cd.recovery)
	a.dmg = float(a.dmg) * float(cd.dmg) * (1.0 + (randf_range(-chaos, chaos) * 0.8 if chaos > 0.0 else 0.0))
	if a.has("push"): a.push = float(a.push) * float(cd.push)
	return a


static func mod_special(cd: Dictionary, kind: String, base: Dictionary) -> Dictionary:
	var a := base.duplicate()
	var over: Dictionary = cd.spc.get(kind, {})
	for k in over.keys():
		a[k] = over[k]
	if float(cd.chaos) > 0.0 and a.has("startup"):
		a.startup = float(a.startup) * randf_range(0.8, 1.25)
	return a
