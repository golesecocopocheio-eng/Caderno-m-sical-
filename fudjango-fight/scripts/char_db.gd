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
	# >>> poderes novos de todos (GERADO por tools/poderes_todos.py)
	"pd_ze_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_ze_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_ze_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_ze_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_ze_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_gaston_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_gaston_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_gaston_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_gaston_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_gaston_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_leo_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_leo_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_leo_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_leo_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_leo_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_jaguar_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_jaguar_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_jaguar_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_jaguar_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_jaguar_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_pantera_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_pantera_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_pantera_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_pantera_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_pantera_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_fabio_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_fabio_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_fabio_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_fabio_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_fabio_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_nikoloco_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_nikoloco_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_nikoloco_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_nikoloco_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_nikoloco_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_mamacadela_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_mamacadela_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_mamacadela_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_mamacadela_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_mamacadela_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_evilasio_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_evilasio_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_evilasio_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_evilasio_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_evilasio_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_jacare_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_jacare_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_jacare_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_jacare_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_jacare_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_macaco_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_macaco_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_macaco_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_macaco_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_macaco_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_puma_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_puma_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_puma_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_puma_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_puma_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_raposa_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_raposa_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_raposa_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_raposa_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_raposa_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_carneiro_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_carneiro_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_carneiro_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_carneiro_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_carneiro_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_touro_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_touro_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_touro_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_touro_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_touro_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_jurema_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_jurema_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_jurema_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_jurema_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_jurema_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_roqueiro_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_roqueiro_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_roqueiro_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_roqueiro_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_roqueiro_tras": {"cmd": "←→ + SP", "cost": 25},
	"pd_mathias_meia": {"cmd": "↓↘→ + SP", "cost": 25},
	"pd_mathias_volta": {"cmd": "↓↙← + SP", "cost": 25},
	"pd_mathias_frente": {"cmd": "→→ + SP", "cost": 20},
	"pd_mathias_baixo": {"cmd": "↓↓ + SP", "cost": 25},
	"pd_mathias_tras": {"cmd": "←→ + SP", "cost": 25},
	# <<< poderes novos de todos
}

static func custo(kind: String) -> int:
	return int(SPECIAL_INFO[kind].cost) if SPECIAL_INFO.has(kind) else ComandoFX.custo(kind)


const SPECIAL_ORDER := ["projectile", "spin", "sweep", "dash", "super"]


static func get_char(id: String) -> Dictionary:
	return Elenco.info(id)
