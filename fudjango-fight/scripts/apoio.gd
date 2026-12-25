class_name Apoio
extends RefCounted
## PERSONAGENS DE APOIO
## Cada lutador pode ter um parceiro exclusivo que entra sozinho numa cena curta durante um golpe dele
## (sem botão extra). O parceiro é o próprio lutador do jogo, com a mesma arte, o mesmo esqueleto e as
## mesmas animações, só que menor (miniatura). Se a arte do parceiro mudar, a miniatura muda junto.
##
## Onde configurar: no KIT do lutador (scripts/lutadores/<id>.gd), chave "apoio":
##   "apoio": {"quem": "milly", "golpe": "super", "cena": "dj_vinil", "escala": 0.45}
##     quem   = id do parceiro (um lutador do elenco)
##     golpe  = golpe que chama o parceiro ("super" = o parceiro faz a cena no lugar do super; "super_junto" = entra no meio do super)
##     cena   = qual participação (CENAS abaixo)
##     escala = tamanho da miniatura (1.0 = tamanho normal)
## Hoje têm apoio: Sanka (Milly, no Super Disco), Lucas Curumim (Sanka, no Farol) e Barolo (Alexandre, bate junto).
## Os outros lutadores não têm.

## cenas de participação que o jogo sabe fazer
const CENAS := {
	# SUPER DISCO DA DESTRUIÇÃO: o adversário vira um disco de vinil, o parceiro aparece miniatura e
	# faz o remix (o disco gira, acelera e solta ondas), golpe final de DJ, o disco explode e o
	# adversário volta e leva o dano do super. A luta desenha tudo em fight.gd (captura "remix").
	"dj_vinil": {"cap": "remix", "dur": 3.0},
	# BATE JUNTO: o super do lutador continua o mesmo; o parceiro entra do outro lado do adversário, bate
	# junto e fecha com a garrafada (visual, em fight.gd: _junto_*). Usa "golpe": "super_junto".
	"bate_junto": {},
	# O FAROL (Lucas Curumim): o farol sobe atrás dos dois, o parceiro entra em tamanho normal ao lado do Lucas
	# e toca violão enquanto ele canta; no fim a luz do farol fecha no adversário e explode.
	# A luta desenha tudo em fight.gd (captura "farol"). dist = distância entre o Lucas e o adversário
	"farol": {"cap": "farol", "dur": 5.6, "dist": 1.75},
}


## parceiro de apoio do lutador `id` para o golpe `golpe` ({} se não tiver)
static func de(id: String, golpe: String) -> Dictionary:
	var k := ClanSuperPowerSystem.kit(id)
	if k.is_empty() or not k.has("apoio"):
		return {}
	var a: Dictionary = k.apoio
	if String(a.get("golpe", "")) != golpe or not CENAS.has(String(a.get("cena", ""))):
		return {}
	if not Elenco.ROSTER.has(String(a.get("quem", ""))):
		return {}
	return a


## dados da cena (duração, captura usada)
static func cena(a: Dictionary) -> Dictionary:
	return CENAS.get(String(a.get("cena", "")), {})


## cria a miniatura do parceiro (só visual: não luta, não recebe golpe, não usa controle)
static func criar(quem: String, escala: float, pai: Node) -> Fighter:
	var ap := Fighter.new()
	ap.name = "apoio_" + quem
	pai.add_child(ap)
	ap.setup(quem)
	ap.scale = Vector3.ONE * escala
	ap.set_state("idle")
	return ap


## anima a miniatura parada num lugar (x no chão), olhando para `facing`
static func animar(ap: Fighter, x: float, z: float, facing: int, dt: float) -> void:
	if not is_instance_valid(ap):
		return
	ap.pos = Vector2(x, 0.0)
	ap.facing = facing
	ap.anim_t += dt
	ap.state_t += dt
	ap.position = Vector3(x, 0.0, z)
	ap._animate(dt)
