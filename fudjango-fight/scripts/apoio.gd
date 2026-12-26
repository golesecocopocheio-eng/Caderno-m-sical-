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
## Cena própria (no KIT): Sanka (Milly, no Super Disco), Lucas Curumim (Sanka, no Farol) e Barolo (Alexandre, bate junto).
## Todos os outros usam PARCEIROS abaixo: o parceiro entra no super, bate junto com os golpes dele e fecha com o
## efeito do supremo dele. O dano é o mesmo de sempre (é só visual).

## parceiro ideal de cada lutador (pedido do Sanka, 26/12/2026). Mais de um = muda de uma luta para outra.
const PARCEIROS := {
	"milly": ["sanka"],                    # música: a DJ e o violão
	"alexandre": ["barolo", "mathias"],    # pedidas pelo Sanka
	"mathias": ["alexandre", "gaston"],    # pedidas pelo Sanka
	"gaston": ["mathias"],                 # pedida pelo Sanka
	"nikoloco": ["barolo"],                # pedida pelo Sanka
	"evilasio": ["fabio", "lucas"],        # pedidas pelo Sanka
	"fabio": ["evilasio"],                 # pedida pelo Sanka
	"kelvin": ["sanka"],                   # o barman e o dono do Clandestino
	"ze": ["jurema"],                      # festa no sertão
	"jurema": ["ze"],
	"leo": ["raposa"],                     # na história ele é o guarda-costas dela
	"raposa": ["leo"],
	"jaguar": ["onca"],                    # rei e rainha da selva
	"onca": ["jaguar"],
	"pantera": ["puma"],                   # as duas caçadoras
	"puma": ["pantera"],
	"javali": ["touro"],                   # estouro da manada e da boiada
	"touro": ["javali"],
	"jacare": ["tatubala"],                # os dois cascudos
	"tatubala": ["jacare"],
	"carneiro": ["roqueiro"],              # reggae e rock
	"roqueiro": ["carneiro"],
	"macaco": ["evilasio"],                # zoeira e resenha
	"fujango": ["nikoloco"],               # o gato pirata e o pirata do barco
}
const ESCALA_JUNTO := 0.62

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
	if k.is_empty():
		return {}
	if not k.has("apoio"):
		if golpe != "super_junto" or not PARCEIROS.has(id):
			return {}
		return {"quem": PARCEIROS[id][0], "quens": PARCEIROS[id], "golpe": golpe, "cena": "bate_junto", "escala": ESCALA_JUNTO}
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
	if ap.model and is_instance_valid(ap.model.chao_prop):   # a caixa de som do Evilásio não vem com a miniatura
		ap.model.chao_prop.queue_free(); ap.model.chao_prop = null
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
