class_name CombatData
## Dados de combate individuais de cada lutador (CharacterCombatData):
## estilo de luta, multiplicadores dos golpes, variações dos especiais e combo exclusivo.
## Os golpes e animações básicas são compartilhados pela estrutura (esqueleto 2D),
## mas cada estilo muda tempo, alcance e comportamento. A força é igual para todos (tabela Fighter.ATK e
## Fighter.DANO_PODER): nenhum estilo bate mais forte, nem é mais rápido
## ou mais lento para bater e se recuperar (27/12/2026).


const STYLES := {
	"rapido": {
		"label": "Rápido", "desc": "golpes curtos e movimentos ágeis",
		"startup": 1.0, "recovery": 1.0, "push": 0.9, "jump": 1.0, "air_attacks": 1, "parry": 0.14, "armor": false, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 11.0, "psize": 0.8}, "dash": {"speed": 15.0},
			"spin": {"hits": 3}, "sweep": {"startup": 0.12}},
		"combo": {"from": "p2", "btn": "punch", "to": "cp", "name": "Rajada: A-A-A"},
	},
	"pesado": {
		"label": "Pesado", "desc": "golpes de grande impacto que aguentam pancada",
		"startup": 1.0, "recovery": 1.0, "push": 1.35, "jump": 0.94, "air_attacks": 1, "parry": 0.14, "armor": true, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 6.0, "psize": 1.45, "py": 0.9}, "dash": {"speed": 10.0},
			"spin": {"hits": 2}, "sweep": {"reach": 2.45}},
		"combo": {"from": "hp", "btn": "punch_h", "to": "k2", "name": "Demolidor: B-B"},
	},
	"acrobatico": {
		"label": "Acrobático", "desc": "saltos altos, giros e chutes especiais",
		"startup": 1.0, "recovery": 1.0, "push": 1.0, "jump": 1.1, "air_attacks": 2, "parry": 0.14, "armor": false, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 9.0, "psize": 1.0, "py": 1.5}, "dash": {"speed": 13.0, "leap": 5.5},
			"spin": {"hits": 3, "leap": 5.0}, "sweep": {}},
		"combo": {"from": "k2", "btn": "kick", "to": "lk", "name": "Pirueta: Y-X"},
	},
	"tecnico": {
		"label": "Técnico", "desc": "defesa, contra-ataques e combos",
		"startup": 1.0, "recovery": 1.0, "push": 1.0, "jump": 1.0, "air_attacks": 1, "parry": 0.24, "armor": false, "chaos": 0.0,
		"spc": {"projectile": {"pspeed": 8.5, "psize": 0.9, "double": true}, "dash": {},
			"spin": {"hits": 2}, "sweep": {"startup": 0.13}},
		"combo": {"from": "lk", "btn": "kick", "to": "k1", "name": "Contra-golpe: ↓X-X"},
	},
	"imprevisivel": {
		"label": "Imprevisível", "desc": "ataques diferentes e ritmo irregular",
		"startup": 1.0, "recovery": 1.0, "push": 1.1, "jump": 1.02, "air_attacks": 1, "parry": 0.16, "armor": false, "chaos": 0.25,
		"spc": {"projectile": {"pspeed": 8.0, "psize": 1.1, "wobble": true}, "dash": {"speed": 12.0, "leap": 3.0},
			"spin": {"hits": 2}, "sweep": {"reach": 2.4}},
		"combo": {"from": "cp", "btn": "kick_h", "to": "k2", "name": "Surpresa: ↓A-Y"},
	},
}


## AJUSTE de equilíbrio (autorizado pelo Sanka, 27/12/2026): só alcance dos golpes normais (em metros) e
## recarga da energia que se ganha lutando (1.0 = normal; segurar o botão para carregar é igual para todos). Vida, força e velocidade continuam iguais para todos.
const AJUSTE := {
	"leo": {"alcance": -0.35, "recarga": 0.5},
	"kelvin": {"alcance": -0.3, "recarga": 0.5},
	"touro": {"alcance": -0.25, "recarga": 0.65},
	"sanka": {"alcance": -0.25, "recarga": 0.55},
	"nikoloco": {"alcance": -0.2, "recarga": 0.65},
	"evilasio": {"alcance": 0.25, "recarga": 2.5},
	"carneiro": {"alcance": 0.25, "recarga": 2.1},
	"gaston": {"alcance": 0.25, "recarga": 1.8},
	"mathias": {"alcance": 0.25, "recarga": 1.8},
}


static func ajuste(char_id: String, chave: String, padrao: float) -> float:
	return float(AJUSTE.get(char_id, {}).get(chave, padrao))


static func style_id(char_id: String) -> String:
	return Elenco.estilo(char_id)


static func get_for(char_id: String) -> Dictionary:
	return STYLES[style_id(char_id)]


static func mod_attack(cd: Dictionary, base: Dictionary) -> Dictionary:
	var a := base.duplicate()
	var chaos: float = cd.chaos
	var r := 1.0 + (randf_range(-chaos, chaos) if chaos > 0.0 else 0.0)
	a.startup = float(a.startup) * float(cd.startup) * r
	a.recovery = float(a.recovery) * float(cd.recovery)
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
