class_name CharDB
## Acesso à ficha dos lutadores (os dados ficam em scripts/lutadores/<id>.gd) e comandos dos especiais.

const ROSTER := Elenco.ROSTER
const OPPONENTS := Elenco.OPPONENTS

const SPECIAL_INFO := {
	"projectile": {"cmd": "↓↘→ + SP (ou SP parado)", "cost": 20},
	"dash": {"cmd": "→→ + SP (ou → + SP)", "cost": 20},
	"spin": {"cmd": "↓↙← + SP (ou ← + SP)", "cost": 25},
	"sweep": {"cmd": "↓ + SP", "cost": 25},
	"super": {"cmd": "ULT (barra cheia)", "cost": 100},
	"burst": {"cmd": "SP parado (ou ↓↘→ + SP)", "cost": 30},
}

const SPECIAL_ORDER := ["projectile", "spin", "sweep", "dash", "super"]


static func get_char(id: String) -> Dictionary:
	return Elenco.info(id)
