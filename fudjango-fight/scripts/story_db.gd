class_name StoryDB
## Modo História RPG (pedido do Sanka, 28/12/2026): "O Caminho dos 36 Mundos".
## 6 mundos com 6 fases cada (os 36 cenários realistas). A dificuldade sobe fase a fase (nível 1 a 36):
## só a esperteza da CPU muda; força, vida e velocidade continuam iguais para todos (regra do Sanka).
## Cada lutador escolhido conta a própria história (story_roteiro.gd). O final é do Sanka: fica em branco.
## Campo "saga" = número do mundo (0 a 5), para o mapa e as cenas.

const TITLE := "O Caminho dos 36 Mundos"

const SAGAS := ["Mata Antiga", "Costa dos Ventos", "Picos Gelados", "Areias Vermelhas", "Cidade da Noite", "Terra do Fogo"]
const FASES_POR_MUNDO := 6
const PENULTIMO := 34      # semifinal: Kelvin, o penúltimo chefão (recupera o poder a cada gole)
const CHEFAO_FASE := 35    # chefão final: Fudjango
const BONUS_A_CADA := 4    # fase bônus a cada 4 lutas de um mundo: Festa da Banda e Chuva de Cocos alternando (antes o carro)
const BONUS_ARENA := "cuba"          # bônus antigo do carro (guardado)
const FESTA_ARENA := "beco_neon"     # Festa da Banda: no Bar Clandestino (28/12/2026)
const COCOS_ARENA := "recife_mare"   # Chuva de Cocos: na praia (areia clara e mar), pedido do Sanka 28/12/2026

# mission: tipo de missão avaliada no fim da luta
#   win            -> vencer a luta
#   time:N         -> vencer com N segundos ou menos de luta no total
#   specials:N     -> acertar N golpes especiais e vencer
#   perfect_rounds -> vencer sem perder nenhum round
#   boss           -> vencer o chefe do mundo
# reserva: adversário da fase quando o jogador escolheu o próprio chefe dela
# nivel: 1 a 36, só a esperteza da CPU (StoryDB.nivel_ia)
const WORLDS := [
	{"saga": 0, "id": "f01_ruinas", "icon": "mata", "name": "Ruínas de Pedra Musgosa", "curto": "Ruínas", "arena": "ruinas", "boss": "macaco", "reserva": "raposa", "nivel": 1,
		"map_pos": Vector2(0.06, 0.70), "color": Color(0.3, 0.7, 0.25),
		"mission": "win", "mission_text": "Vencer o Macaco Mané",
		"lugar": "Pedras antigas cobertas de musgo. Alguém joga casca de banana lá de cima."},
	{"saga": 0, "id": "f02_cachoeira", "icon": "mata", "name": "Cachoeira do Véu Negro", "curto": "Cachoeira", "arena": "cachoeira", "boss": "pantera", "reserva": "puma", "nivel": 2,
		"map_pos": Vector2(0.24, 0.32), "color": Color(0.3, 0.7, 0.25),
		"mission": "win", "mission_text": "Vencer a Linda Pantera",
		"lugar": "A água cai como um véu escuro. Na pedra molhada, uma faixa vermelha balança."},
	{"saga": 0, "id": "f03_ponte_cipo", "icon": "mata", "name": "Ponte de Cipó do Abismo", "curto": "Ponte de Cipó", "arena": "ponte_cipo", "boss": "raposa", "reserva": "macaco", "nivel": 3,
		"map_pos": Vector2(0.42, 0.72), "color": Color(0.3, 0.7, 0.25),
		"mission": "specials:1", "mission_text": "Acertar 1 golpe especial e vencer",
		"lugar": "Uma ponte de cipó sobre o abismo. Do outro lado, um sorriso esperto."},
	{"saga": 0, "id": "f04_pantano", "icon": "mata", "name": "Pântano dos Jacarés", "curto": "Pântano", "arena": "pantano", "boss": "jacare", "reserva": "jurema", "nivel": 4,
		"map_pos": Vector2(0.60, 0.34), "color": Color(0.3, 0.7, 0.25),
		"mission": "win", "mission_text": "Vencer o Jacaré Zé",
		"lugar": "Água parada, névoa baixa. Dois olhos sobem devagar na superfície."},
	{"saga": 0, "id": "f05_raizes", "icon": "mata", "name": "Raízes da Árvore Gigante", "curto": "Raízes", "arena": "raizes", "boss": "ze", "reserva": "touro", "nivel": 5,
		"map_pos": Vector2(0.78, 0.72), "color": Color(0.3, 0.7, 0.25),
		"mission": "time:70", "mission_text": "Vencer em até 70 segundos",
		"lugar": "Raízes do tamanho de casas. Ao longe, o barulho de uma motosserra."},
	{"saga": 0, "id": "f06_templo_mata", "icon": "mata", "name": "Templo Engolido pela Mata", "curto": "Templo da Mata", "arena": "templo_mata", "boss": "jaguar", "reserva": "puma", "nivel": 6,
		"map_pos": Vector2(0.95, 0.36), "color": Color(0.3, 0.7, 0.25),
		"mission": "boss", "mission_text": "Vencer o Jaguar Bravo, chefe da Mata Antiga",
		"lugar": "No templo tomado pelas plantas, o rei da mata espera sentado no trono de pedra."},
	{"saga": 1, "id": "f07_praia_negra", "icon": "praia", "name": "Praia das Pedras Negras", "curto": "Praia Negra", "arena": "praia_negra", "boss": "lucas", "reserva": "carneiro", "nivel": 7,
		"map_pos": Vector2(0.06, 0.70), "color": Color(0.3, 0.6, 0.95),
		"mission": "win", "mission_text": "Vencer o Lucas Curumim",
		"lugar": "Areia escura, mar forte. Um violão toca na beira da água."},
	{"saga": 1, "id": "f08_recife_mare", "icon": "praia", "name": "Recife na Maré Baixa", "curto": "Recife", "arena": "recife_mare", "boss": "carneiro", "reserva": "jacare", "nivel": 8,
		"map_pos": Vector2(0.24, 0.32), "color": Color(0.3, 0.6, 0.95),
		"mission": "win", "mission_text": "Vencer o Carneiro Roots",
		"lugar": "A maré baixou e o recife apareceu. Tem reggae tocando num radinho."},
	{"saga": 1, "id": "f09_caverna_mar", "icon": "praia", "name": "Caverna do Mar", "curto": "Caverna do Mar", "arena": "caverna_mar", "boss": "gaston", "reserva": "nikoloco", "nivel": 9,
		"map_pos": Vector2(0.42, 0.72), "color": Color(0.3, 0.6, 0.95),
		"mission": "specials:1", "mission_text": "Acertar 1 golpe especial e vencer",
		"lugar": "Dentro da caverna, o mar ecoa. Cheiro de pizza no ar?"},
	{"saga": 1, "id": "f10_palafitas", "icon": "praia", "name": "Vila de Palafitas", "curto": "Palafitas", "arena": "palafitas", "boss": "milly", "reserva": "mamacadela", "nivel": 10,
		"map_pos": Vector2(0.60, 0.34), "color": Color(0.3, 0.6, 0.95),
		"mission": "time:70", "mission_text": "Vencer em até 70 segundos",
		"lugar": "Casas em cima da água, todas ligadas por pontes. Numa delas, um som alto."},
	{"saga": 1, "id": "f11_pier_por_do_sol", "icon": "praia", "name": "Píer dos Pescadores ao Pôr do Sol", "curto": "Píer", "arena": "pier_por_do_sol", "boss": "nikoloco", "reserva": "gaston", "nivel": 11,
		"map_pos": Vector2(0.78, 0.72), "color": Color(0.3, 0.6, 0.95),
		"mission": "win", "mission_text": "Vencer o Nikoloco",
		"lugar": "O sol se põe no píer. Um barco pirata está amarrado na ponta."},
	{"saga": 1, "id": "f12_farol_ventania", "icon": "praia", "name": "Farol na Ventania", "curto": "Farol", "arena": "farol_ventania", "boss": "fabio", "reserva": "lucas", "nivel": 12,
		"map_pos": Vector2(0.95, 0.36), "color": Color(0.3, 0.6, 0.95),
		"mission": "boss", "mission_text": "Vencer o Fábio Mirabelli, chefe da Costa dos Ventos",
		"lugar": "O vento uiva em volta do farol. Lá no alto, um kite corta o céu."},
	{"saga": 2, "id": "f13_trilha_neblina", "icon": "nuvens", "name": "Trilha da Neblina", "curto": "Trilha da Neblina", "arena": "trilha_neblina", "boss": "puma", "reserva": "jaguar", "nivel": 13,
		"map_pos": Vector2(0.06, 0.70), "color": Color(0.75, 0.9, 1.0),
		"mission": "win", "mission_text": "Vencer a Puma Furiosa",
		"lugar": "Neblina tão grossa que não se vê o próprio pé. Olhos amarelos piscam entre as pedras."},
	{"saga": 2, "id": "f14_mosteiro_nuvens", "icon": "nuvens", "name": "Mosteiro nas Nuvens", "curto": "Mosteiro", "arena": "mosteiro_nuvens", "boss": "leo", "reserva": "raposa", "nivel": 14,
		"map_pos": Vector2(0.24, 0.32), "color": Color(0.75, 0.9, 1.0),
		"mission": "win", "mission_text": "Vencer o Léo Lobo",
		"lugar": "Um mosteiro acima das nuvens. Um uivo faz o sino tremer."},
	{"saga": 2, "id": "f15_lago_congelado", "icon": "nuvens", "name": "Lago Congelado", "curto": "Lago Congelado", "arena": "lago_congelado", "boss": "pantera", "reserva": "milly", "nivel": 15,
		"map_pos": Vector2(0.42, 0.72), "color": Color(0.75, 0.9, 1.0),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"lugar": "O gelo estala a cada passo. Alguém patina rápido demais."},
	{"saga": 2, "id": "f16_geleira_azul", "icon": "nuvens", "name": "Geleira Azul", "curto": "Geleira Azul", "arena": "geleira_azul", "boss": "raposa", "reserva": "pantera", "nivel": 16,
		"map_pos": Vector2(0.60, 0.34), "color": Color(0.75, 0.9, 1.0),
		"mission": "time:65", "mission_text": "Vencer em até 65 segundos",
		"lugar": "Paredes de gelo azul. Pegadas pequenas, de quem já passou por aqui antes."},
	{"saga": 2, "id": "f17_mina", "icon": "nuvens", "name": "Mina Abandonada", "curto": "Mina", "arena": "mina", "boss": "ze", "reserva": "barolo", "nivel": 17,
		"map_pos": Vector2(0.78, 0.72), "color": Color(0.75, 0.9, 1.0),
		"mission": "win", "mission_text": "Vencer o Zé Carpinteiro de novo",
		"lugar": "Trilhos velhos e lanternas apagadas. Lá no fundo, alguém conserta as vigas."},
	{"saga": 2, "id": "f18_ponte_pedra", "icon": "nuvens", "name": "Ponte de Pedra do Vale", "curto": "Ponte de Pedra", "arena": "ponte_pedra", "boss": "barolo", "reserva": "alexandre", "nivel": 18,
		"map_pos": Vector2(0.95, 0.36), "color": Color(0.75, 0.9, 1.0),
		"mission": "boss", "mission_text": "Vencer o Barolo, chefe dos Picos Gelados",
		"lugar": "Uma ponte de pedra no meio do vale. Cheiro de molho de tomate no frio."},
	{"saga": 3, "id": "f19_canion", "icon": "sertao", "name": "Cânion Vermelho", "curto": "Cânion", "arena": "canion", "boss": "sanka", "reserva": "lucas", "nivel": 19,
		"map_pos": Vector2(0.06, 0.70), "color": Color(0.9, 0.45, 0.2),
		"mission": "win", "mission_text": "Vencer o Sanka Brunelli",
		"lugar": "Paredes vermelhas e um eco bonito. Alguém afina um violão."},
	{"saga": 3, "id": "f20_dunas_entardecer", "icon": "sertao", "name": "Dunas ao Entardecer", "curto": "Dunas", "arena": "dunas_entardecer", "boss": "evilasio", "reserva": "alexandre", "nivel": 20,
		"map_pos": Vector2(0.24, 0.32), "color": Color(0.9, 0.45, 0.2),
		"mission": "win", "mission_text": "Vencer o Evilásio",
		"lugar": "Dunas douradas. Uma caixa de som faz a areia tremer."},
	{"saga": 3, "id": "f21_oasis", "icon": "sertao", "name": "Oásis das Palmeiras", "curto": "Oásis", "arena": "oasis", "boss": "jurema", "reserva": "milly", "nivel": 21,
		"map_pos": Vector2(0.42, 0.72), "color": Color(0.9, 0.45, 0.2),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"lugar": "Um oásis com palmeiras e uma sanfona tocando à sombra."},
	{"saga": 3, "id": "f22_salinas", "icon": "sertao", "name": "Salinas Brancas", "curto": "Salinas", "arena": "salinas", "boss": "alexandre", "reserva": "evilasio", "nivel": 22,
		"map_pos": Vector2(0.60, 0.34), "color": Color(0.9, 0.45, 0.2),
		"mission": "time:65", "mission_text": "Vencer em até 65 segundos",
		"lugar": "Sal branco até o horizonte. Um homem de camisa preta levanta uma garrafa."},
	{"saga": 3, "id": "f23_navio_areia", "icon": "sertao", "name": "Navio Encalhado na Areia", "curto": "Navio na Areia", "arena": "navio_areia", "boss": "nikoloco", "reserva": "gaston", "nivel": 23,
		"map_pos": Vector2(0.78, 0.72), "color": Color(0.9, 0.45, 0.2),
		"mission": "win", "mission_text": "Vencer o Nikoloco de novo",
		"lugar": "Um navio velho encalhado no meio da areia. O cantoneiro já está no convés."},
	{"saga": 3, "id": "f24_cidade_barro", "icon": "sertao", "name": "Cidade de Barro", "curto": "Cidade de Barro", "arena": "cidade_barro", "boss": "mamacadela", "reserva": "jurema", "nivel": 24,
		"map_pos": Vector2(0.95, 0.36), "color": Color(0.9, 0.45, 0.2),
		"mission": "boss", "mission_text": "Vencer a Mama Condessa, chefe das Areias Vermelhas",
		"lugar": "Na praça da cidade de barro, o grave bate e a roda se abre."},
	{"saga": 4, "id": "f25_feira", "icon": "torre", "name": "Feira do Mercado", "curto": "Feira", "arena": "feira", "boss": "milly", "reserva": "mamacadela", "nivel": 25,
		"map_pos": Vector2(0.06, 0.70), "color": Color(0.75, 0.35, 0.9),
		"mission": "win", "mission_text": "Vencer a Milly de novo",
		"lugar": "A feira está cheia. Atrás das barracas, uma DJ monta as pick-ups."},
	{"saga": 4, "id": "f26_beco_neon", "icon": "torre", "name": "Beco da Chuva Neon", "curto": "Beco Neon", "arena": "beco_neon", "boss": "mathias", "reserva": "roqueiro", "nivel": 26,
		"map_pos": Vector2(0.24, 0.32), "color": Color(0.75, 0.35, 0.9),
		"mission": "win", "mission_text": "Vencer o Mathias Arte Vida",
		"lugar": "Chuva no beco, luzes de neon e uma parede pintada pela metade."},
	{"saga": 4, "id": "f27_arena_terra", "icon": "torre", "name": "Arena de Terra Batida", "curto": "Arena de Terra", "arena": "arena_terra", "boss": "touro", "reserva": "carneiro", "nivel": 27,
		"map_pos": Vector2(0.42, 0.72), "color": Color(0.75, 0.35, 0.9),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"lugar": "Arena de terra batida. O chão treme antes da porteira abrir."},
	{"saga": 4, "id": "f28_estacao_trem", "icon": "torre", "name": "Estação de Trem Velha", "curto": "Estação de Trem", "arena": "estacao_trem", "boss": "gaston", "reserva": "macaco", "nivel": 28,
		"map_pos": Vector2(0.60, 0.34), "color": Color(0.75, 0.35, 0.9),
		"mission": "time:60", "mission_text": "Vencer em até 60 segundos",
		"lugar": "O último trem atrasou. Na plataforma, alguém come pizza sentado na mala."},
	{"saga": 4, "id": "f29_telhados_luar", "icon": "torre", "name": "Telhados ao Luar", "curto": "Telhados", "arena": "telhados_luar", "boss": "macaco", "reserva": "raposa", "nivel": 29,
		"map_pos": Vector2(0.78, 0.72), "color": Color(0.75, 0.35, 0.9),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"lugar": "Lua cheia sobre os telhados. Telhas soltas e uma risada lá no alto."},
	{"saga": 4, "id": "f30_porto_carga", "icon": "torre", "name": "Porto de Carga", "curto": "Porto", "arena": "porto_carga", "boss": "roqueiro", "reserva": "mathias", "nivel": 30,
		"map_pos": Vector2(0.95, 0.36), "color": Color(0.75, 0.35, 0.9),
		"mission": "boss", "mission_text": "Vencer o Porco Aranha, chefe da Cidade da Noite",
		"lugar": "Luzes, fumaça e guitarra entre os contêineres. É o show do Porco Aranha."},
	{"saga": 5, "id": "f31_vulcao", "icon": "torre", "name": "Vulcão Desperto", "curto": "Vulcão", "arena": "vulcao", "boss": "puma", "reserva": "jaguar", "nivel": 31,
		"map_pos": Vector2(0.06, 0.70), "color": Color(0.95, 0.3, 0.1),
		"mission": "win", "mission_text": "Vencer a Puma Furiosa de novo",
		"lugar": "O vulcão acordou. Cinzas caem como neve quente."},
	{"saga": 5, "id": "f32_floresta_queimada", "icon": "torre", "name": "Floresta Queimada", "curto": "Floresta Queimada", "arena": "floresta_queimada", "boss": "jaguar", "reserva": "leo", "nivel": 32,
		"map_pos": Vector2(0.24, 0.32), "color": Color(0.95, 0.3, 0.1),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"lugar": "A mata queimou, mas o rei ainda está de pé no meio dela."},
	{"saga": 5, "id": "f33_fortaleza", "icon": "torre", "name": "Fortaleza em Ruínas", "curto": "Fortaleza", "arena": "fortaleza", "boss": "barolo", "reserva": "alexandre", "nivel": 33,
		"map_pos": Vector2(0.42, 0.72), "color": Color(0.95, 0.3, 0.1),
		"mission": "time:60", "mission_text": "Vencer em até 60 segundos",
		"lugar": "Muralhas caídas e um portão aberto. O Barolo voltou, e está com fome."},
	{"saga": 5, "id": "f34_campo_lava", "icon": "torre", "name": "Campo de Lava", "curto": "Campo de Lava", "arena": "campo_lava", "boss": "fabio", "reserva": "lucas", "nivel": 34,
		"map_pos": Vector2(0.60, 0.34), "color": Color(0.95, 0.3, 0.1),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"lugar": "Rios de lava e vento quente. O Fábio surfa até no calor."},
	{"saga": 5, "id": "f35_ponte_abismo", "icon": "torre", "name": "SEMIFINAL: Ponte sobre o Abismo", "curto": "SEMIFINAL", "arena": "ponte_abismo", "boss": "kelvin", "reserva": "alexandre", "nivel": 35,
		"map_pos": Vector2(0.78, 0.72), "color": Color(0.95, 0.3, 0.1),
		"mission": "win", "mission_text": "Vencer o Kelvin, que recupera o poder a cada gole",
		"lugar": "Uma ponte sobre o abismo. No meio dela, um balcão de bar e uma coqueteleira."},
	{"saga": 5, "id": "f36_cume_tempestade", "icon": "chefao", "name": "CHEFÃO FINAL: Cume da Tempestade", "curto": "CHEFÃO FINAL", "arena": "cume_tempestade", "boss": "fujango", "reserva": "fujango", "nivel": 36,
		"map_pos": Vector2(0.95, 0.36), "color": Color(0.95, 0.3, 0.1),
		"mission": "boss", "mission_text": "Derrotar o Fudjango, o chefão final",
		"lugar": "Raios no céu. No topo do cume, um gato de chapéu de pirata espera."},
]


static func check_mission(world: Dictionary, stats: Dictionary) -> bool:
	if not stats.get("won", false):
		return false
	var m: String = world.mission
	if m.begins_with("time:"):
		return stats.get("fight_time", 999.0) <= float(m.split(":")[1])
	if m.begins_with("specials:"):
		return stats.get("specials_hit", 0) >= int(m.split(":")[1])
	if m == "perfect_rounds":
		return stats.get("rounds_lost", 1) == 0
	return true


# ---------------------------------------------------------------- dificuldade
## esperteza da CPU na fase: 0.0 (fácil) a 2.0 (difícil), subindo da fase 1 à 36.
## A dificuldade escolhida nas Opções puxa um pouco para baixo ou para cima.
static func nivel_ia(i: int) -> float:
	var base := float(int(WORLDS[i].nivel) - 1) / 35.0 * 2.0
	var ajuste := (int(Game.settings.get("difficulty", 1)) - 1) * 0.3
	return clampf(base + ajuste, 0.0, 2.0)


## estrelas de dificuldade da fase (1 a 5)
static func estrelas(i: int) -> int:
	return clampi(1 + int((int(WORLDS[i].nivel) - 1) / 7.2), 1, 5)


# ---------------------------------------------------------------- adversário
## quem a fase enfrenta: o chefe dela, ou a reserva se o jogador escolheu o próprio chefe
static func oponente(i: int, jogador := "") -> String:
	if jogador == "": jogador = player_id()
	var b := String(WORLDS[i].boss)
	return String(WORLDS[i].reserva) if b == jogador else b


## texto da missão da fase, com o nome do adversário de verdade (a reserva, se for o caso)
static func missao(i: int, jogador := "") -> String:
	var w: Dictionary = WORLDS[i]
	var m := String(w.mission)
	if i >= PENULTIMO or not (m in ["win", "boss"]):
		return String(w.mission_text)
	var op := oponente(i, jogador)
	var nome := String(CharDB.get_char(op).get("name", op)).capitalize()
	if m == "boss":
		return "Derrotar %s, chefe %s" % [nome, ["da Mata Antiga", "da Costa dos Ventos", "dos Picos Gelados", "das Areias Vermelhas", "da Cidade da Noite", "da Terra do Fogo"][saga_of(i)]]
	return "Derrotar %s" % nome


# ---------------------------------------------------------------- progresso
# As fases abrem em ordem. O número salvo é "rpg_fases" (quantas fases foram vencidas).
# Save antigo (3 sagas): começa com o mesmo número de lutas já vencidas. As chaves antigas
# (story_chapter_cleared, saga3_cleared) ficam guardadas como estavam: nada é apagado.

static func vencidas() -> int:
	if not Game.progress.has("rpg_fases"):
		var antigo := int(Game.progress.get("story_chapter_cleared", 0)) + int(Game.progress.get("saga3_cleared", 0))
		Game.progress.rpg_fases = clampi(antigo, 0, WORLDS.size())
	return clampi(int(Game.progress.rpg_fases), 0, WORLDS.size())


static func saga_of(i: int) -> int:
	return int(WORLDS[i].saga)


static func em_breve(i: int) -> bool:
	return String(WORLDS[i].boss) == ""


static func is_done(i: int) -> bool:
	return i < vencidas()


static func is_locked(i: int) -> bool:
	return em_breve(i) or i > vencidas()


static func mark_done(i: int) -> void:
	Game.progress.rpg_fases = maxi(vencidas(), i + 1)


## fase atual de um mundo: a primeira ainda não vencida (ou a última liberada)
static func current_of(k: int) -> int:
	var last := -1
	for i in WORLDS.size():
		if saga_of(i) != k: continue
		if last < 0: last = i
		if not is_locked(i):
			last = i
			if not is_done(i): return i
	return last


## mundo em que o jogador está agora
static func mundo_atual() -> int:
	return saga_of(mini(vencidas(), WORLDS.size() - 1))


## posição da luta dentro do mundo (1 a 6)
static func pos_in_saga(i: int) -> int:
	var n := 0
	for j in i + 1:
		if saga_of(j) == saga_of(i): n += 1
	return n


static func last_of_saga(i: int) -> bool:
	return i + 1 >= WORLDS.size() or saga_of(i + 1) != saga_of(i)


## depois da 4ª luta de cada mundo vem a fase bônus (menos na última luta do mundo)
static func bonus_after(i: int) -> bool:
	return pos_in_saga(i) % BONUS_A_CADA == 0 and not last_of_saga(i)


## qual bônus vem depois da fase i: os bônus se alternam. O 1º é a Festa da Banda, o 2º a Chuva de Cocos,
## o 3º a festa... (no caminho dos 36 mundos: festa depois das fases 4, 16 e 28; cocos depois das 10, 22 e 34)
static func bonus_tipo(i: int) -> String:
	var n := 0
	for j in i + 1:
		if bonus_after(j): n += 1
	return "cocos" if n % 2 == 0 else "festa"


## o mesmo no arcade (st = quantas lutas já foram): festa na 4ª, 12ª, 20ª; cocos na 8ª, 16ª
static func bonus_tipo_arcade(st: int) -> String:
	return "cocos" if st % (BONUS_A_CADA * 2) == 0 else "festa"


static func bonus_nome(tipo: String) -> String:
	match tipo:
		"cocos": return "Chuva de Cocos"
		"carro": return "destrua o carro"
	return "Festa da Banda"


## lutador escolhido pelo jogador (história, arcade e torneio)
static func player_id() -> String:
	var id := String(Game.progress.get("lutador_escolhido", Elenco.PADRAO))
	return id if id in CharDB.ESCOLHA else Elenco.PADRAO   # o Fudjango é o chefão: não dá para escolher
