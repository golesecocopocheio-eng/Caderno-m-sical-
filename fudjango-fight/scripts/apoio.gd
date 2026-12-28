class_name Apoio
extends RefCounted
## DUPLAS DE APOIO (pedido do Sanka, 26/12/2026)
## 27/12/2026 (pedido do Sanka): o jogador ESCOLHE o auxiliar (Fighter.parceiro_id); DUPLAS é só a sugestão e a dupla
## do computador. O auxiliar também socorre (meia barra, uma vez por luta) e participa do fatality (fight.gd).
## Cada lutador tem UM parceiro por luta, sem sorteio. O parceiro entra sozinho (sem botão extra) quando o
## lutador solta um golpe especial ou o supremo, luta junto e sai. É o próprio lutador do jogo, com a mesma arte,
## o mesmo esqueleto e as mesmas animações, só que menor. É só visual: não causa nem recebe dano.
## Regras (a luta cuida, em fight.gd, _junto_*):
##   - um apoio de cada vez na arena; se o parceiro for o adversário da luta, só a entrada do apoio é cancelada
##   - especial: ele corre para o lado do dono e bate junto; supremo: entra do outro lado do adversário e
##     acompanha as 7 pancadas
##   - quem tem supremo com dançarinos (kit ult "grupo": Mama Cadela) só chama o parceiro no especial
##   - Sanka e Lucas têm cena própria no supremo (CENAS abaixo, chave "apoio" no KIT deles)

## a dupla oficial de cada lutador
const DUPLAS := {
	"sanka": "lucas", "lucas": "sanka", "barolo": "alexandre", "kelvin": "milly", "alexandre": "barolo",
	"mathias": "alexandre", "gaston": "mathias", "nikoloco": "barolo", "fujango": "nikoloco",
	"evilasio": "fabio", "fabio": "evilasio", "macaco": "evilasio",
	"carneiro": "roqueiro", "roqueiro": "carneiro", "ze": "jurema", "jurema": "ze",
	"leo": "raposa", "raposa": "leo", "pantera": "puma", "puma": "pantera",
	# Onça, Javali e Tatu Bala saíram do jogo (26/12/2026): quem fazia dupla com eles ganhou outro parceiro
	"jaguar": "pantera", "touro": "jacare", "jacare": "touro",
	"mamacadela": "sanka",   # e ela entra num dos golpes dele (POR_GOLPE)
	"milly": "leo",   # pedido do Sanka (26/12/2026)
}
## 27/12/2026 (pedido do Sanka): a Milly e a Mama Condessa não entram mais fixas com o Sanka; entra o auxiliar escolhido.
## A única dupla fixa que ficou é Lucas Curumim + Sanka no Farol (supremo e fatality do Lucas): FAROL_COM
const POR_GOLPE := {}
const FAROL_COM := {"lucas": "sanka"}
const ESCALA_JUNTO := 0.62


## parceiro fixo do lutador ("" = não tem ou está fora do elenco)
static func parceiro(id: String, golpe := "") -> String:
	var q := String(POR_GOLPE.get(id, {}).get(golpe, DUPLAS.get(id, "")))
	return q if Elenco.ROSTER.has(q) and q != id else ""


## sugestão para quem ainda não escolheu: a dupla oficial (ou o primeiro livre da lista)
static func sugestao(id: String) -> String:
	return resolve(id, "", "")


## auxiliar guardado para este lutador (cada lutador lembra o dele)
static func escolhido(id: String) -> String:
	return resolve(id, "", String((Game.progress.get("duplas", {}) as Dictionary).get(id, "")))


static func guarda(id: String, quem: String) -> void:
	var d: Dictionary = (Game.progress.get("duplas", {}) as Dictionary).duplicate()
	d[id] = quem
	Game.progress.duplas = d


## quem entra de auxiliar: o pedido, se puder; senão a dupla oficial; senão o primeiro livre. Nunca o próprio
## lutador, o adversário, `evita` (auxiliar do outro lado) nem o chefão.
static func resolve(id: String, adversario: String, pedido: String, evita := "") -> String:
	for q in [pedido, String(DUPLAS.get(id, ""))] + CharDB.ESCOLHA:
		if q in CharDB.ESCOLHA and not (q in [id, adversario, evita]):
			return q
	return ""


## cena do supremo deste lutador, com quem entra nela em "quem" ({} se ninguém entra ou se não há cena)
static func cena_de(f: Fighter) -> Dictionary:
	if not is_instance_valid(f): return {}
	var a := de(f.char_id, "super", f.super_var)
	if a.is_empty(): return {}
	var q := no_farol(f) if String(a.cena) == "farol" else parceiro_na_luta(f)
	if q == "": return {}
	a.quem = q
	return a


## O Farol junta sempre o Lucas e o Sanka, mesmo com outro auxiliar escolhido ("" se o Sanka for o adversário)
static func no_farol(f: Fighter) -> String:
	var q := String(FAROL_COM.get(f.char_id, ""))
	return "" if q == "" or f.opponent == null or f.sem_apoio or f.opponent.char_id == q else q


## parceiro nesta luta: "" se ele for o próprio adversário (não repete personagem na arena)
static func parceiro_na_luta(f: Fighter, golpe := "") -> String:
	if not is_instance_valid(f) or f.opponent == null or f.sem_apoio: return ""
	if f.parceiro_id != "": return f.parceiro_id
	var q := parceiro(f.char_id, golpe)
	return "" if q == f.opponent.char_id else q


## cenas de participação que o jogo sabe fazer
const CENAS := {
	# SUPER DISCO DA DESTRUIÇÃO: o adversário vira um disco de vinil, o parceiro aparece miniatura e
	# faz o remix (o disco gira, acelera e solta ondas), golpe final de DJ, o disco explode e o
	# adversário volta e leva o dano do super. A luta desenha tudo em fight.gd (captura "remix").
	"dj_vinil": {"cap": "remix", "dur": 3.0},
	# O FAROL (Lucas Curumim): o farol sobe atrás dos dois, o parceiro entra em tamanho normal ao lado do Lucas
	# e toca violão enquanto ele canta; no fim a luz do farol fecha no adversário e explode.
	# A luta desenha tudo em fight.gd (captura "farol"). dist = distância entre o Lucas e o adversário
	"farol": {"cap": "farol", "dur": 5.6, "dist": 1.75},
	# COQUETELEIRA GIGANTE (Kelvin, pedido do Sanka em 27/12/2026): bebe a garrafa inteira, quebra na cabeça do
	# adversário, fica fortão, prende ele na coqueteleira gigante, espreme até caber na mão, gira, bate e serve na
	# taça de martini. O parceiro mixa enquanto ele bate o drinque. A luta desenha em fight.gd (captura "drinque").
	"drinque_gigante": {"cap": "drinque", "dur": 8.2, "dist": 1.4},
	# os outros dois supremos do Kelvin (scripts/barman_fx.gd): O Último Drink da Casa (garrafas voando, sequência de
	# drinks e explosão de coquetel) e Super Coqueteleira Humana (comprime, sacode no peito, congela, solta e explode)
	"ultimo_drink": {"cap": "udrink", "dur": BarmanFX.UD_FIM, "dist": 2.5},
	"coqueteleira_humana": {"cap": "chumana", "dur": BarmanFX.CH_FIM, "dist": 2.3},
	# os outros dois supremos do Sanka (scripts/sanka_fx.gd): Gravando! (grava o poder do adversário no pedal e devolve
	# nele) e Banda de Um Homem Só (batida, violão e canto em camadas até o refrão)
	"gravando": {"cap": "grava", "dur": SankaFX.GR_FIM, "dist": 2.9},
	"banda": {"cap": "banda", "dur": SankaFX.BA_FIM, "dist": 2.7},
	# os supremos novos da Milly (scripts/milly_fx.gd): Pista de Dança e Drop Final
	"pista": {"cap": "pista", "dur": MillyFX.PI_FIM, "dist": 2.6},
	"drop": {"cap": "drop", "dur": MillyFX.DR_FIM, "dist": 2.8},
	# os dois supremos novos dos outros 18 lutadores (scripts/todos_fx.gd): sequência de golpes e objeto gigante
	"pd_seq": {"cap": "pd_seq", "dur": TodosFX.SQ_FIM, "dist": 2.6},
	"pd_cai": {"cap": "pd_cai", "dur": TodosFX.CA_FIM, "dist": 2.8},
}


## cena própria do parceiro no golpe `golpe` ({} se não tiver). Quem é o parceiro vem sempre de DUPLAS.
## `v`: direção apertada com o ULT ("frente", "tras" ou ""), para quem tem mais de um supremo (kit "ults": Kelvin)
static func de(id: String, golpe: String, v := "") -> Dictionary:
	var a: Dictionary = ClanSuperPowerSystem.kit(id).get("apoio", {})
	# supremo normal sem cena própria (Milly) e cenas só com direção
	var un: Dictionary = ClanSuperPowerSystem.kit(id).get("ults", {}).get(v, {})
	if golpe == "super" and a.is_empty() and un.has("cena") and parceiro(id) != "":
		return {"golpe": "super", "cena": un.cena, "escala": 0.5, "quem": parceiro(id)}
	if a.is_empty() or String(a.get("golpe", "")) != golpe or cena(a).is_empty() or parceiro(id) == "":
		return {}
	a = a.duplicate(); a["quem"] = parceiro(id)
	var u: Dictionary = ClanSuperPowerSystem.kit(id).get("ults", {}).get(v, {})
	if u.has("cena"): a["cena"] = u.cena
	return a


## dados da cena (duração, captura usada)
static func cena(a: Dictionary) -> Dictionary:
	var n := String(a.get("cena", ""))
	return CENAS[n] if CENAS.has(n) else ComandoFX.cena_info(n)


## cria a miniatura do parceiro (só visual: não luta, não recebe golpe, não usa controle)
static func criar(quem: String, escala: float, pai: Node) -> Fighter:
	var ap := Fighter.new()
	ap.name = "apoio_" + quem
	pai.add_child(ap)
	ap.setup(quem)
	if ap.model and is_instance_valid(ap.model.chao_prop):   # a caixa de som do Evilásio não vem com a miniatura
		ap.model.chao_prop.queue_free(); ap.model.chao_prop = null
	ap.scale = Vector3.ONE * escala
	ap.set_state("idle")
	return ap


## anima a miniatura parada num lugar (x no chão), olhando para `facing`
static func animar(ap: Fighter, x: float, z: float, facing: int, dt: float, y := 0.0) -> void:
	if not is_instance_valid(ap):
		return
	ap.pos = Vector2(x, y)
	ap.facing = facing
	ap.anim_t += dt
	ap.state_t += dt
	ap.position = Vector3(x, y, z)
	ap._animate(dt)
