class_name CharDB
## Acesso à ficha dos lutadores (os dados ficam em scripts/lutadores/<id>.gd) e comandos dos especiais.

const ROSTER := Elenco.ROSTER
const OPPONENTS := Elenco.OPPONENTS
## Fudjango é o chefão final (uma vida só, mais forte): só aparece no fim do arcade e do Torneio Mundial.
## Os outros 26 ficam livres para escolher em todos os modos.
const CHEFAO := "fujango"
const ESCOLHA := Elenco.OPPONENTS

const SPECIAL_INFO := {
	"projectile": {"cmd": "↓↘→ + SP (ou SP parado)", "cost": 20},
	"dash": {"cmd": "→→ + SP (ou → + SP)", "cost": 20},
	"spin": {"cmd": "↓↙← + SP (ou ← + SP)", "cost": 25},
	"sweep": {"cmd": "↓ + SP", "cost": 25},
	"super": {"cmd": "ULT (barra cheia)", "cost": 100},
	"burst": {"cmd": "SP parado (ou ↓↘→ + SP)", "cost": 30},
	# poderes de comando próprio do Kelvin (27/12/2026)
	"kv_fogo": {"cmd": "↓↘→ + SP", "cost": 25},
	"kv_tornado": {"cmd": "↓↙← + SP", "cost": 25},
	"kv_escorrega": {"cmd": "→→ + SP", "cost": 20},
	"kv_gelo": {"cmd": "↓↓ + SP", "cost": 25},
	"kv_malabar": {"cmd": "←→ + SP", "cost": 25},
	# poderes de comando do Sanka (27/12/2026)
	"sk_cordas": {"cmd": "↓↘→ + SP", "cost": 25},
	"sk_loop": {"cmd": "↓↙← + SP", "cost": 25},
	"sk_joelhos": {"cmd": "→→ + SP", "cost": 20},
	"sk_fora": {"cmd": "↓↓ + SP", "cost": 25},
	"sk_rebobina": {"cmd": "←→ + SP", "cost": 25},
	# poderes de comando da Milly (27/12/2026)
	"ml_agulha": {"cmd": "↓↘→ + SP", "cost": 25},
	"ml_scratch": {"cmd": "↓↙← + SP", "cost": 25},
	"ml_patins": {"cmd": "→→ + SP", "cost": 20},
	"ml_grave": {"cmd": "↓↓ + SP", "cost": 25},
	"ml_faixa": {"cmd": "←→ + SP", "cost": 25},
}

static func custo(kind: String) -> int:
	return int(SPECIAL_INFO[kind].cost) if SPECIAL_INFO.has(kind) else ComandoFX.custo(kind)


const SPECIAL_ORDER := ["projectile", "spin", "sweep", "dash", "super"]


static func get_char(id: String) -> Dictionary:
	return Elenco.info(id)
