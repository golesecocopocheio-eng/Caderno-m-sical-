class_name StoryDB
## Modo História: "A Jornada do Sino Sagrado". Mundos, chefes e missões.

const TITLE := "A Jornada do Sino Sagrado"

const INTRO := [
	"No coração do sertão fica a Vila do Sertão, onde o Sino Sagrado toca toda manhã para chamar a chuva.",
	"Numa noite sem lua, o temido Rato Neon saiu das sombras e levou o sino para sua torre nas nuvens de tempestade.",
	"Sem o sino, a chuva não vem. Mas um gato laranja, de colete vermelho e garras afiadas, não aceita isso calado...",
	"FUDJANGO parte em viagem pelos mundos para recuperar o Sino Sagrado!",
]

# mission: tipo de missão avaliada no fim da luta
#   win            -> vencer a luta
#   time:N         -> vencer com N segundos ou menos de luta no total
#   specials:N     -> acertar N golpes especiais e vencer
#   perfect_rounds -> vencer sem perder nenhum round
#   boss           -> vencer o chefe final
const WORLDS := [
	{
		"saga": 0, "id": "sertao", "name": "Vila do Sertão", "arena": "sertao", "boss": "curumim", "difficulty": 0,
		"map_pos": Vector2(0.12, 0.72), "color": Color(0.95, 0.65, 0.25),
		"mission": "win", "mission_text": "Vencer o Curumim",
		"before": "Na saída da vila, o Curumim Cara de Rato bloqueia a estrada: \"Quer passar? Paga pedágio, gatinho!\"",
		"after": "O Curumim conta que viu um brilho de neon fugir em direção ao mar. Fudjango segue para a Praia Tropical.",
	},
	{
		"saga": 0, "id": "praia", "name": "Praia Tropical", "arena": "praia", "boss": "gaston", "difficulty": 1,
		"map_pos": Vector2(0.32, 0.45), "color": Color(0.3, 0.8, 0.95),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "De máscara de rato, o Gaston toma conta do único barco da praia: \"¡Dale, dale, arriba muchacho! Só empresto pra quem me vencer!\"",
		"after": "No barco do Gaston, entre caixas de pizza, Fudjango acha uma pena de carcará apontando para o fundo do mar...",
	},
	{
		"saga": 0, "id": "submarino", "name": "Reino Submarino", "arena": "submarino", "boss": "ze", "difficulty": 1,
		"map_pos": Vector2(0.5, 0.8), "color": Color(0.2, 0.5, 0.95),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "No palácio de conchas, o Zé Carpinteiro guarda o mapa do céu. \"Só entrego para quem aguentar a minha motosserra!\"",
		"after": "O mapa entalhado na madeira pelo Zé mostra uma escada de nuvens até a Ilha das Nuvens.",
	},
	{
		"saga": 0, "id": "nuvens", "name": "Ilha das Nuvens", "arena": "nuvens", "boss": "leo", "difficulty": 2,
		"map_pos": Vector2(0.7, 0.3), "color": Color(0.95, 0.8, 0.95),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "Léo Lobo, guarda-costas do Rato Neon, vigia a ponte de nuvens. \"Daqui ninguém passa.\"",
		"after": "Derrotado, Léo aponta para a tempestade: \"A torre é lá. Mas ele está esperando você.\"",
	},
	{
		"saga": 0, "id": "torre", "name": "Torre do Rato Neon", "arena": "torre", "boss": "ratoneon", "difficulty": 2,
		"map_pos": Vector2(0.88, 0.55), "color": Color(0.6, 0.35, 0.85),
		"mission": "boss", "mission_text": "Derrotar o Rato Neon e recuperar o Sino",
		"before": "No topo da torre, entre raios, os olhos do Rato Neon brilham no escuro: \"Veio buscar o sino, gatinho?\"",
		"after": "O Sino Sagrado volta para a Vila do Sertão. Ele toca, e a chuva cai sobre o sertão. Fudjango virou lenda!",
	},
	{
		"saga": 1, "id": "mata", "icon": "sertao", "name": "Mata do Jaguar", "arena": "selva", "boss": "jaguar", "difficulty": 1,
		"map_pos": Vector2(0.050, 0.16), "color": Color(0.3, 0.7, 0.25),
		"mission": "win", "mission_text": "Vencer o Jaguar Bravo",
		"before": "Uma carta chega à Vila do Sertão: \"A Liga dos Bichos desafia o gato do sino. Vinte e um campeões. Um troféu. Venha se tiver coragem.\" Na entrada da mata, o Jaguar Bravo ruge: \"Primeiro, passa por mim!\"",
		"after": "O Jaguar entrega a primeira medalha da Liga: \"Tem garra, gato. Mas a Pantera é mais rápida que eu.\"",
	},
	{
		"saga": 1, "id": "cachoeira", "icon": "praia", "name": "Cachoeira da Pantera", "arena": "selva", "boss": "pantera", "difficulty": 1,
		"map_pos": Vector2(0.190, 0.16), "color": Color(0.95, 0.35, 0.4),
		"mission": "time:50", "mission_text": "Vencer em até 50 segundos",
		"before": "Na beira da cachoeira, a Linda Pantera amarra a faixa vermelha: \"Comigo é rapidinho, querido. Se piscar, perdeu.\"",
		"after": "A Pantera sorri: \"Gostei de você. Agora vai no Clandestino: o Kelvin, o barman, só serve quem aguenta a coqueteleira dele.\"",
	},
	{
		"saga": 1, "id": "templo", "icon": "torre", "name": "Bar Clandestino", "arena": "noite", "boss": "kelvin", "difficulty": 1,
		"map_pos": Vector2(0.330, 0.16), "color": Color(0.85, 0.65, 0.2),
		"mission": "specials:1", "mission_text": "Acertar 1 golpe especial e vencer",
		"before": "Atrás do balcão do Clandestino, o Kelvin gira a coqueteleira: \"Mistura, serve e faz a festa! Hoje o drinque é você, gatinho.\"",
		"after": "O Kelvin seca o balcão: \"Quem chamou todos nós para a Liga foi o Fábio Mirabelli. Lá no porto o Nikoloco te espera no barco pirata.\"",
	},
	{
		"saga": 1, "id": "baia", "icon": "submarino", "name": "Barco Pirata", "arena": "praia", "boss": "nikoloco", "difficulty": 1,
		"map_pos": Vector2(0.470, 0.16), "color": Color(0.35, 0.55, 0.95),
		"mission": "win", "mission_text": "Vencer o Nikoloco",
		"before": "No convés do barco pirata, o Nikoloco, cantoneiro de bandana, sacode uma garrafa de fernet com cola: \"Quem entra no meu barco sai dentro da garrafa!\"",
		"after": "O Nikoloco guarda a garrafa: \"Perdi, mas o som tá rolando ali no baile. Cuidado com a Milly!\"",
	},
	{
		"saga": 1, "id": "terreiro", "icon": "sertao", "name": "Baile da Milly", "arena": "noite", "boss": "milly", "difficulty": 2,
		"map_pos": Vector2(0.610, 0.16), "color": Color(0.95, 0.3, 0.1),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "Atrás das pick-ups, a Milly DJ Milagros ajeita os fones: \"Dois passinhos pra lá, dois pra cá! Quem é que tá comigo?\"",
		"after": "A Milly desliga o som, rindo. No canto do baile, alguém levanta uma garrafa: o Alexandre.",
	},
	{
		"saga": 1, "id": "pista", "icon": "praia", "name": "Varanda do Alexandre", "arena": "praia", "boss": "alexandre", "difficulty": 1,
		"map_pos": Vector2(0.750, 0.16), "color": Color(0.95, 0.15, 0.2),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "O Alexandre ergue a garrafa: \"ChatGPT! Alô, garotinho! O Grande entre os Grandes chegou.\"",
		"after": "O Alexandre senta na areia e aponta para a lama: \"O Javali tá furioso com você...\"",
	},
	{
		"saga": 1, "id": "lamacal", "icon": "sertao", "name": "Lamaçal do Javali", "arena": "selva", "boss": "javali", "difficulty": 2,
		"map_pos": Vector2(0.890, 0.16), "color": Color(0.55, 0.3, 0.2),
		"mission": "win", "mission_text": "Vencer o Javali Furioso",
		"before": "O chão treme. O Javali Furioso bufa, raspando o casco na lama: \"SAI DA FRENTE!\"",
		"after": "Exausto, o Javali resmunga: \"Até que você é duro... mas lá no deserto quem manda é o Evilásio, o Rei da Resenha.\"",
	},
	{
		"saga": 1, "id": "deserto", "icon": "sertao", "name": "Resenha do Deserto", "arena": "deserto", "boss": "evilasio", "difficulty": 2,
		"map_pos": Vector2(0.890, 0.50), "color": Color(0.75, 0.45, 0.2),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "No meio do deserto, uma caixa de som estoura o grave e um rei de capa ajeita os óculos: \"Chegou o Rei da Resenha! Vem pra resenha, gato!\"",
		"after": "O som abaixou! O Evilásio levanta o copo para Fudjango: \"Respeito, rei. Agora o rio é do Jacaré.\"",
	},
	{
		"saga": 1, "id": "rio", "icon": "submarino", "name": "Rio do Jacaré", "arena": "submarino", "boss": "jacare", "difficulty": 2,
		"map_pos": Vector2(0.750, 0.50), "color": Color(0.4, 0.65, 0.25),
		"mission": "win", "mission_text": "Vencer o Jacaré Zé",
		"before": "Debaixo do rio escuro, o Jacaré Zé espera de braços cruzados: \"Calma... eu tenho todo o tempo do mundo.\"",
		"after": "O Jacaré afunda devagar: \"Implacável... até hoje. Sobe para as árvores, o Macaco tá rindo de você.\"",
	},
	{
		"saga": 1, "id": "copa", "icon": "nuvens", "name": "Copa das Árvores", "arena": "selva", "boss": "macaco", "difficulty": 2,
		"map_pos": Vector2(0.610, 0.50), "color": Color(0.95, 0.8, 0.15),
		"mission": "time:40", "mission_text": "Vencer em até 40 segundos",
		"before": "Lá no alto das árvores, o Macaco Mané joga casca de banana: \"Ô mané! Me pega se for capaz!\"",
		"after": "Pego! O Macaco desce do galho: \"Tá bom, tá bom! A Puma está caçando você nas montanhas.\"",
	},
	{
		"saga": 1, "id": "montanha", "icon": "nuvens", "name": "Montanha da Puma", "arena": "nuvens", "boss": "puma", "difficulty": 2,
		"map_pos": Vector2(0.470, 0.50), "color": Color(0.85, 0.55, 0.2),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "Entre as rochas, olhos amarelos observam. A Puma Furiosa salta: \"Você é a minha presa.\"",
		"after": "A caçadora foi caçada. A Puma aponta a floresta: \"A Raposa sabe o segredo do Fábio.\"",
	},
	{
		"saga": 1, "id": "toca", "icon": "torre", "name": "Toca da Raposa", "arena": "selva", "boss": "raposa", "difficulty": 2,
		"map_pos": Vector2(0.330, 0.50), "color": Color(0.3, 0.75, 0.3),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "Na toca, a Raposa Astuta sorri: \"Força você tem. Esperteza... vamos ver.\"",
		"after": "A Raposa conta o segredo: \"O Fábio quer o Sino Sagrado para mandar no vento e no mar de todos os mundos. O Carneiro guarda o caminho.\"",
	},
	{
		"saga": 1, "id": "ilha", "icon": "praia", "name": "Ilha da Paz", "arena": "praia", "boss": "carneiro", "difficulty": 2,
		"map_pos": Vector2(0.190, 0.50), "color": Color(0.2, 0.7, 0.3),
		"mission": "win", "mission_text": "Vencer o Carneiro Roots",
		"before": "Na ilha do reggae, o Carneiro Roots ajeita o gorro: \"Paz, irmão. Mas se quer passar, vai ter cabeçada.\"",
		"after": "O Carneiro abraça Fudjango: \"Boa vibe, irmão. Mas cuidado: a Onça Negra guarda a selva escura.\"",
	},
	{
		"saga": 1, "id": "selva", "icon": "sertao", "name": "Selva Escura", "arena": "selva", "boss": "onca", "difficulty": 2,
		"map_pos": Vector2(0.050, 0.50), "color": Color(0.3, 0.6, 0.15),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "Na selva escura, dois olhos dourados brilham. A Onça Negra ruge: \"Aqui quem manda sou eu!\"",
		"after": "A Onça respeita o gato: \"Tem coragem. Mas o Touro Bravo é força pura.\"",
	},
	{
		"saga": 1, "id": "curral", "icon": "sertao", "name": "Curral do Touro", "arena": "deserto", "boss": "touro", "difficulty": 2,
		"map_pos": Vector2(0.050, 0.84), "color": Color(0.85, 0.15, 0.1),
		"mission": "win", "mission_text": "Vencer o Touro Bravo",
		"before": "O chão do curral treme. O Touro Bravo raspa o casco e abaixa os chifres: \"Vem, gatinho!\"",
		"after": "O Touro cai sentado: \"Arretado! O Mathias está pintando o pântano inteiro.\"",
	},
	{
		"saga": 1, "id": "pantano", "icon": "submarino", "name": "Pântano do Mathias", "arena": "selva", "boss": "mathias", "difficulty": 2,
		"map_pos": Vector2(0.190, 0.84), "color": Color(0.35, 0.65, 0.2),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "No pântano, o Mathias molha o rolinho de tinta: \"Aí, brow! Vou te pintar de cima a baixo.\"",
		"after": "Sem tinta, o Mathias recua: \"O Tatu Bala é o último antes do Fábio...\"",
	},
	{
		"saga": 1, "id": "estrada", "icon": "praia", "name": "Estrada do Tatu Bala", "arena": "deserto", "boss": "tatubala", "difficulty": 2,
		"map_pos": Vector2(0.330, 0.84), "color": Color(0.85, 0.5, 0.2),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "Uma bola laranja vem rolando pela estrada e vira um tatu: \"Sou o Tatu Bala! Me acompanha se puder!\"",
		"after": "O Tatu Bala para, tonto: \"Você é mais rápido que bala! Mas ouve essa sanfona... é a Jurema no forró.\"",
	},
	{
		"saga": 1, "id": "forro", "icon": "sertao", "name": "Arraial do Forró", "arena": "noite", "boss": "jurema", "difficulty": 2,
		"map_pos": Vector2(0.470, 0.84), "color": Color(0.9, 0.2, 0.2),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "No arraial iluminado, a Jurema rodopia a saia: \"Quer passar? Primeiro dança comigo, gatinho!\"",
		"after": "A Jurema sorri, sem fôlego: \"Dança bem e luta melhor! O Barolo te espera no alto da serra.\"",
	},
	{
		"saga": 1, "id": "dojo", "icon": "nuvens", "name": "Dojô da Serra", "arena": "nuvens", "boss": "barolo", "difficulty": 2,
		"map_pos": Vector2(0.610, 0.84), "color": Color(0.85, 0.1, 0.1),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "No dojô entre as nuvens, o Barolo estala os dedos: \"Diocan! Mostre o que sabe, gatinho!\"",
		"after": "O Barolo faz reverência: \"Você é digno. Mas antes do Fábio, enfrente o show do Porco Aranha.\"",
	},
	{
		"saga": 1, "id": "palco", "icon": "torre", "name": "Palco do Rock", "arena": "palco", "boss": "roqueiro", "difficulty": 2,
		"map_pos": Vector2(0.750, 0.84), "color": Color(0.9, 0.2, 0.15),
		"mission": "time:50", "mission_text": "Vencer em até 50 segundos",
		"before": "Luzes, guitarra e fumaça! O Porco Aranha agarra o microfone: \"Essa luta é o meu show, galera!\"",
		"after": "O show acabou! O Porco Aranha aponta o morro: \"O Fábio tá lá em cima. Vai lá e arrebenta, gato!\"",
	},
	{
		"saga": 1, "id": "morro", "icon": "torre", "name": "Ventania do Morro", "arena": "torre", "boss": "fabio", "difficulty": 2,
		"map_pos": Vector2(0.890, 0.84), "color": Color(0.45, 0.35, 0.35),
		"mission": "boss", "mission_text": "Derrotar o Fábio Mirabelli e vencer a Liga",
		"before": "No topo do morro, no meio da ventania, o Fábio Mirabelli desce do céu com o kite: \"Vinte caíram. Eu sou o último. Quando o vento chama, o oceano obedece!\"",
		"after": "O gigante cai. Os vinte e um campeões erguem Fudjango nos ombros: ele é o campeão da Liga dos Bichos!",
	},
]

const ENDING := [
	"O sino tocou, a chuva caiu e a vila fez a maior festa de São João que o sertão já viu.",
	"Mas lá longe, no horizonte, novos mundos esperam o gato mais arretado do sertão...",
	"Mas uma carta misteriosa chega à vila... Uma nova saga começa: A LIGA DOS BICHOS!",
]

const SAGAS := ["Saga 1: O Sino Sagrado", "Saga 2: A Liga dos Bichos"]
const SAGA1_LAST := 4

const ENDING2 := [
	"Os vinte e um campeões da Liga dos Bichos se curvaram diante do gato do sertão.",
	"O Fábio Mirabelli aprendeu que vento sem coração não leva a lugar nenhum, e virou amigo de Fudjango.",
	"No São João seguinte, a vila recebeu bichos de todos os mundos para a maior festa já vista.",
	"FUDJANGO, CAMPEÃO DA LIGA DOS BICHOS!",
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
