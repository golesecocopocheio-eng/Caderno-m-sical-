class_name StoryDB
## Modo História: "A Jornada do Sino Sagrado". Mundos, chefes e missões.

const TITLE := "A Jornada do Sino Sagrado"

const INTRO := [
	"No coração do sertão fica a Vila do Sertão, onde o Sino Sagrado toca toda manhã para chamar a chuva.",
	"Numa noite sem lua, a Raposa Astuta enganou os guardas e levou o sino para sua torre nas nuvens de tempestade.",
	"Sem o sino, a chuva não vem. Mas um lutador da vila não aceita isso calado...",
	"Você parte em viagem pelos mundos para recuperar o Sino Sagrado!",
]

# mission: tipo de missão avaliada no fim da luta
#   win            -> vencer a luta
#   time:N         -> vencer com N segundos ou menos de luta no total
#   specials:N     -> acertar N golpes especiais e vencer
#   perfect_rounds -> vencer sem perder nenhum round
#   boss           -> vencer o chefe final
const WORLDS := [
	{
		"saga": 0, "id": "sertao", "name": "Vila do Sertão", "arena": "cidade_barro", "boss": "lucas", "difficulty": 0,
		"map_pos": Vector2(0.12, 0.72), "color": Color(0.95, 0.65, 0.25),
		"mission": "win", "mission_text": "Vencer o Lucas Curumim",
		"before": "Na saída da vila, o Lucas Curumim bloqueia a estrada com o violão: \"Quer passar? Paga pedágio, forasteiro!\"",
		"after": "O Lucas Curumim conta que viu a Raposa Astuta fugir em direção ao mar. Você segue para a Praia Tropical.",
	},
	{
		"saga": 0, "id": "praia", "name": "Praia Tropical", "arena": "recife_mare", "boss": "gaston", "difficulty": 1,
		"map_pos": Vector2(0.32, 0.45), "color": Color(0.3, 0.8, 0.95),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "De máscara de rato, o Gaston toma conta do único barco da praia: \"¡Dale, dale, arriba muchacho! Só empresto pra quem me vencer!\"",
		"after": "No barco do Gaston, entre caixas de pizza, você acha uma pena de carcará apontando para o fundo do mar...",
	},
	{
		"saga": 0, "id": "submarino", "name": "Reino Submarino", "arena": "caverna_mar", "boss": "ze", "difficulty": 1,
		"map_pos": Vector2(0.5, 0.8), "color": Color(0.2, 0.5, 0.95),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "No palácio de conchas, o Zé Carpinteiro guarda o mapa do céu. \"Só entrego para quem aguentar a minha motosserra!\"",
		"after": "O mapa entalhado na madeira pelo Zé mostra uma escada de nuvens até a Ilha das Nuvens.",
	},
	{
		"saga": 0, "id": "nuvens", "name": "Ilha das Nuvens", "arena": "mosteiro_nuvens", "boss": "leo", "difficulty": 2,
		"map_pos": Vector2(0.7, 0.3), "color": Color(0.95, 0.8, 0.95),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "Léo Lobo, guarda-costas da Raposa Astuta, vigia a ponte de nuvens. \"Daqui ninguém passa.\"",
		"after": "Derrotado, Léo aponta para a tempestade: \"A torre é lá. Mas ela está esperando você.\"",
	},
	{
		"saga": 0, "id": "torre", "name": "Torre da Raposa", "arena": "ponte_cipo", "boss": "raposa", "difficulty": 2,
		"map_pos": Vector2(0.88, 0.55), "color": Color(0.6, 0.35, 0.85),
		"mission": "boss", "mission_text": "Derrotar a Raposa Astuta e recuperar o Sino",
		"before": "No topo da torre, entre raios, a Raposa Astuta sorri no escuro: \"Veio buscar o sino, forasteiro?\"",
		"after": "O Sino Sagrado volta para a Vila do Sertão. Ele toca, e a chuva cai sobre o sertão. Você virou lenda!",
	},
	{
		"saga": 1, "id": "mata", "icon": "sertao", "name": "Mata do Jaguar", "arena": "ruinas", "boss": "jaguar", "difficulty": 1,
		"map_pos": Vector2(0.050, 0.16), "color": Color(0.3, 0.7, 0.25),
		"mission": "win", "mission_text": "Vencer o Jaguar Bravo",
		"before": "Uma carta chega à Vila do Sertão: \"A Liga dos Bichos desafia quem trouxe o sino de volta. Vinte e um campeões. Um troféu. Venha se tiver coragem.\" Na entrada da mata, o Jaguar Bravo ruge: \"Primeiro, passa por mim!\"",
		"after": "O Jaguar entrega a primeira medalha da Liga: \"Tem garra, lutador. Mas a Pantera é mais rápida que eu.\"",
	},
	{
		"saga": 1, "id": "cachoeira", "icon": "praia", "name": "Cachoeira da Pantera", "arena": "cachoeira", "boss": "pantera", "difficulty": 1,
		"map_pos": Vector2(0.190, 0.16), "color": Color(0.95, 0.35, 0.4),
		"mission": "time:50", "mission_text": "Vencer em até 50 segundos",
		"before": "Na beira da cachoeira, a Linda Pantera amarra a faixa vermelha: \"Comigo é rapidinho, querido. Se piscar, perdeu.\"",
		"after": "A Pantera sorri: \"Gostei de você. Agora vai no Clandestino: o Kelvin, o barman, só serve quem aguenta a coqueteleira dele.\"",
	},
	{
		"saga": 1, "id": "templo", "icon": "torre", "name": "Bar Clandestino", "arena": "beco_neon", "boss": "kelvin", "difficulty": 1,
		"map_pos": Vector2(0.330, 0.16), "color": Color(0.85, 0.65, 0.2),
		"mission": "specials:1", "mission_text": "Acertar 1 golpe especial e vencer",
		"before": "Atrás do balcão do Clandestino, o Kelvin gira a coqueteleira: \"Mistura, serve e faz a festa! Hoje o drinque é você, parceiro.\"",
		"after": "O Kelvin seca o balcão: \"Quem chamou todos nós para a Liga foi o Fábio Mirabelli. Lá no porto o Nikoloco te espera no barco pirata.\"",
	},
	{
		"saga": 1, "id": "baia", "icon": "submarino", "name": "Barco Pirata", "arena": "pier_por_do_sol", "boss": "nikoloco", "difficulty": 1,
		"map_pos": Vector2(0.470, 0.16), "color": Color(0.35, 0.55, 0.95),
		"mission": "win", "mission_text": "Vencer o Nikoloco",
		"before": "No convés do barco pirata, o Nikoloco, cantoneiro de bandana, sacode uma garrafa de fernet com cola: \"Quem entra no meu barco sai dentro da garrafa!\"",
		"after": "O Nikoloco guarda a garrafa: \"Perdi, mas o som tá rolando ali no baile. Cuidado com a Milly!\"",
	},
	{
		"saga": 1, "id": "terreiro", "icon": "sertao", "name": "Baile da Milly", "arena": "feira", "boss": "milly", "difficulty": 2,
		"map_pos": Vector2(0.610, 0.16), "color": Color(0.95, 0.3, 0.1),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "Atrás das pick-ups, a Milly DJ Milagros ajeita os fones: \"Dois passinhos pra lá, dois pra cá! Quem é que tá comigo?\"",
		"after": "A Milly desliga o som, rindo. No canto do baile, alguém levanta uma garrafa: o Alexandre.",
	},
	{
		"saga": 1, "id": "pista", "icon": "praia", "name": "Varanda do Alexandre", "arena": "praia_negra", "boss": "alexandre", "difficulty": 1,
		"map_pos": Vector2(0.750, 0.16), "color": Color(0.95, 0.15, 0.2),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "O Alexandre ergue a garrafa: \"ChatGPT! Alô, garotinho! O Grande entre os Grandes chegou.\"",
		"after": "O Alexandre senta na areia e ouve um grave ao longe: \"Ih, a Mama Condessa tá dançando na praça. Não chama ela pelo nome errado...\"",
	},
	{
		"saga": 1, "id": "lamacal", "icon": "sertao", "name": "Praça da Mama Condessa", "arena": "salinas", "boss": "mamacadela", "difficulty": 2,
		"map_pos": Vector2(0.890, 0.16), "color": Color(0.55, 0.3, 0.2),
		"mission": "win", "mission_text": "Vencer a Mama Condessa",
		"before": "Na praça do castelo o grave bate e a roda abre. A Mama Condessa para a dança e vira o boné: \"O quê? Me chamou de Mama Cadela?\"",
		"after": "A Mama Condessa ri e te puxa para a roda: \"Você tem ritmo! Mas lá no deserto quem manda é o Evilásio, o Rei da Resenha.\"",
	},
	{
		"saga": 1, "id": "deserto", "icon": "sertao", "name": "Resenha do Deserto", "arena": "dunas_entardecer", "boss": "evilasio", "difficulty": 2,
		"map_pos": Vector2(0.890, 0.50), "color": Color(0.75, 0.45, 0.2),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "No meio do deserto, uma caixa de som estoura o grave e um rei de capa ajeita os óculos: \"Chegou o Rei da Resenha! Vem pra resenha, parceiro!\"",
		"after": "O som abaixou! O Evilásio levanta o copo para você: \"Respeito, rei. Agora o rio é do Jacaré.\"",
	},
	{
		"saga": 1, "id": "rio", "icon": "submarino", "name": "Rio do Jacaré", "arena": "palafitas", "boss": "jacare", "difficulty": 2,
		"map_pos": Vector2(0.750, 0.50), "color": Color(0.4, 0.65, 0.25),
		"mission": "win", "mission_text": "Vencer o Jacaré Zé",
		"before": "Debaixo do rio escuro, o Jacaré Zé espera de braços cruzados: \"Calma... eu tenho todo o tempo do mundo.\"",
		"after": "O Jacaré afunda devagar: \"Implacável... até hoje. Sobe para as árvores, o Macaco tá rindo de você.\"",
	},
	{
		"saga": 1, "id": "copa", "icon": "nuvens", "name": "Copa das Árvores", "arena": "raizes", "boss": "macaco", "difficulty": 2,
		"map_pos": Vector2(0.610, 0.50), "color": Color(0.95, 0.8, 0.15),
		"mission": "time:40", "mission_text": "Vencer em até 40 segundos",
		"before": "Lá no alto das árvores, o Macaco Mané joga casca de banana: \"Ô mané! Me pega se for capaz!\"",
		"after": "Pego! O Macaco desce do galho: \"Tá bom, tá bom! A Puma está caçando você nas montanhas.\"",
	},
	{
		"saga": 1, "id": "montanha", "icon": "nuvens", "name": "Montanha da Puma", "arena": "trilha_neblina", "boss": "puma", "difficulty": 2,
		"map_pos": Vector2(0.470, 0.50), "color": Color(0.85, 0.55, 0.2),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "Entre as rochas, olhos amarelos observam. A Puma Furiosa salta: \"Você é a minha presa.\"",
		"after": "A caçadora foi caçada. A Puma aponta a floresta: \"A Raposa sabe o segredo do Fábio.\"",
	},
	{
		"saga": 1, "id": "toca", "icon": "torre", "name": "Toca da Raposa", "arena": "mina", "boss": "raposa", "difficulty": 2,
		"map_pos": Vector2(0.330, 0.50), "color": Color(0.3, 0.75, 0.3),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "De volta à toca, sem o sino, a Raposa Astuta sorri: \"Você de novo? Força você tem. Esperteza... vamos ver.\"",
		"after": "A Raposa conta o segredo: \"O Fábio quer o Sino Sagrado para mandar no vento e no mar de todos os mundos. O Carneiro guarda o caminho.\"",
	},
	{
		"saga": 1, "id": "ilha", "icon": "praia", "name": "Ilha da Paz", "arena": "oasis", "boss": "carneiro", "difficulty": 2,
		"map_pos": Vector2(0.190, 0.50), "color": Color(0.2, 0.7, 0.3),
		"mission": "win", "mission_text": "Vencer o Carneiro Roots",
		"before": "Na ilha do reggae, o Carneiro Roots ajeita o gorro: \"Paz, irmão. Mas se quer passar, vai ter cabeçada.\"",
		"after": "O Carneiro te abraça: \"Boa vibe, irmão. Mas cuidado: o Léo Lobo guarda a selva escura.\"",
	},
	{
		"saga": 1, "id": "selva", "icon": "sertao", "name": "Selva Escura", "arena": "templo_mata", "boss": "leo", "difficulty": 2,
		"map_pos": Vector2(0.050, 0.50), "color": Color(0.3, 0.6, 0.15),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "Na selva escura, alguém sai de trás das árvores. É o Léo Lobo: \"Lembra de mim? Aqui quem manda sou eu!\"",
		"after": "O Léo respeita o lutador: \"Tem coragem. Mas o Touro Bravo é força pura.\"",
	},
	{
		"saga": 1, "id": "curral", "icon": "sertao", "name": "Curral do Touro", "arena": "arena_terra", "boss": "touro", "difficulty": 2,
		"map_pos": Vector2(0.050, 0.84), "color": Color(0.85, 0.15, 0.1),
		"mission": "win", "mission_text": "Vencer o Touro Bravo",
		"before": "O chão do curral treme. O Touro Bravo raspa o casco e abaixa os chifres: \"Vem, forasteiro!\"",
		"after": "O Touro cai sentado: \"Arretado! O Mathias está pintando o pântano inteiro.\"",
	},
	{
		"saga": 1, "id": "pantano", "icon": "submarino", "name": "Pântano do Mathias", "arena": "pantano", "boss": "mathias", "difficulty": 2,
		"map_pos": Vector2(0.190, 0.84), "color": Color(0.35, 0.65, 0.2),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "No pântano, o Mathias molha o rolinho de tinta: \"Aí, brow! Vou te pintar de cima a baixo.\"",
		"after": "Sem tinta, o Mathias recua: \"Lá na estrada tem um violão tocando. É o Sanka...\"",
	},
	{
		"saga": 1, "id": "estrada", "icon": "praia", "name": "Estrada do Sanka", "arena": "canion", "boss": "sanka", "difficulty": 2,
		"map_pos": Vector2(0.330, 0.84), "color": Color(0.85, 0.5, 0.2),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "Na beira da estrada, o Sanka Brunelli afina o violão: \"Vou tocar um som para você. Entra na frequência!\"",
		"after": "O Sanka sorri e guarda o violão: \"Boa vibração! Agora ouve essa sanfona... é a Jurema no forró.\"",
	},
	{
		"saga": 1, "id": "forro", "icon": "sertao", "name": "Arraial do Forró", "arena": "telhados_luar", "boss": "jurema", "difficulty": 2,
		"map_pos": Vector2(0.470, 0.84), "color": Color(0.9, 0.2, 0.2),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "No arraial iluminado, a Jurema rodopia a saia: \"Quer passar? Primeiro dança comigo, parceiro!\"",
		"after": "A Jurema sorri, sem fôlego: \"Dança bem e luta melhor! O Barolo te espera no alto da serra.\"",
	},
	{
		"saga": 1, "id": "dojo", "icon": "nuvens", "name": "Dojô da Serra", "arena": "ponte_pedra", "boss": "barolo", "difficulty": 2,
		"map_pos": Vector2(0.610, 0.84), "color": Color(0.85, 0.1, 0.1),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "No dojô entre as nuvens, o Barolo estala os dedos: \"Allora! Mostre o que sabe, forasteiro!\"",
		"after": "O Barolo faz reverência: \"Você é digno. Mas antes do Fábio, enfrente o show do Porco Aranha.\"",
	},
	{
		"saga": 1, "id": "palco", "icon": "torre", "name": "Palco do Rock", "arena": "porto_carga", "boss": "roqueiro", "difficulty": 2,
		"map_pos": Vector2(0.750, 0.84), "color": Color(0.9, 0.2, 0.15),
		"mission": "time:50", "mission_text": "Vencer em até 50 segundos",
		"before": "Luzes, guitarra e fumaça! O Porco Aranha agarra o microfone: \"Essa luta é o meu show, galera!\"",
		"after": "O show acabou! O Porco Aranha aponta o morro: \"O Fábio tá lá em cima. Vai lá e arrebenta, parceiro!\"",
	},
	{
		"saga": 1, "id": "morro", "icon": "torre", "name": "Ventania do Morro", "arena": "farol_ventania", "boss": "fabio", "difficulty": 2,
		"map_pos": Vector2(0.890, 0.84), "color": Color(0.45, 0.35, 0.35),
		"mission": "boss", "mission_text": "Derrotar o Fábio Mirabelli e vencer a Liga",
		"before": "No topo do morro, no meio da ventania, o Fábio Mirabelli desce do céu com o kite: \"Vinte caíram. Eu sou o último. Quando o vento chama, o oceano obedece!\"",
		"after": "O gigante cai. Os vinte e um campeões te erguem nos ombros: você é o campeão da Liga dos Bichos!",
	},
	{
		"saga": 2, "id": "t_manila", "icon": "praia", "name": "Cais de Manila", "arena": "navio_areia", "boss": "leo", "difficulty": 1,
		"map_pos": Vector2(0.050, 0.22), "color": Color(0.35, 0.6, 0.95),
		"mission": "win", "mission_text": "Vencer o Léo Lobo",
		"before": "Um cartaz dourado chega pelo correio: \"TORNEIO MUNDIAL. Oito lutas, duas fases bônus, uma semifinal e o chefão.\" No cais de Manila, o Léo Lobo cruza os braços: \"A primeira luta é comigo.\"",
		"after": "O Léo aperta a sua mão: \"Passou. A Pantera está te esperando na Grécia.\"",
	},
	{
		"saga": 2, "id": "t_santorini", "icon": "nuvens", "name": "Escadarias de Santorini", "arena": "geleira_azul", "boss": "pantera", "difficulty": 1,
		"map_pos": Vector2(0.270, 0.22), "color": Color(0.95, 0.35, 0.45),
		"mission": "time:50", "mission_text": "Vencer em até 50 segundos",
		"before": "Nas escadas brancas de Santorini, a Linda Pantera amarra a faixa vermelha: \"Comigo é rapidinho, querido.\"",
		"after": "A Pantera sorri: \"Rápido mesmo! Na Itália tem um mascarado com fome...\"",
	},
	{
		"saga": 2, "id": "t_amalfi", "icon": "praia", "name": "Pizzaria de Amalfi", "arena": "estacao_trem", "boss": "gaston", "difficulty": 1,
		"map_pos": Vector2(0.490, 0.22), "color": Color(0.95, 0.5, 0.2),
		"mission": "win", "mission_text": "Vencer o Gaston",
		"before": "Entre as casinhas de Amalfi, o Gaston larga a fatia de pizza: \"¡Dale, dale! Depois da luta eu como o resto!\"",
		"after": "O Gaston volta para a pizza: \"Vai, vai! O Macaco tá zoando todo mundo no mercado da Tailândia.\"",
	},
	{
		"saga": 2, "id": "t_mercado", "icon": "submarino", "name": "Mercado Flutuante", "arena": "lago_congelado", "boss": "macaco", "difficulty": 1,
		"map_pos": Vector2(0.710, 0.22), "color": Color(0.95, 0.8, 0.15),
		"mission": "specials:1", "mission_text": "Acertar 1 golpe especial e vencer",
		"before": "No mercado flutuante, o Macaco Mané pula de barco em barco: \"Ô mané! Me pega se for capaz!\"",
		"after": "O Macaco cai na água. Na beira do rio, um som de violão e guitarra: a banda está montando o palco... é a FASE BÔNUS!",
	},
	{
		"saga": 2, "id": "t_inca", "icon": "nuvens", "name": "Trilha Inca", "arena": "vulcao", "boss": "puma", "difficulty": 2,
		"map_pos": Vector2(0.930, 0.22), "color": Color(0.85, 0.55, 0.2),
		"mission": "win", "mission_text": "Vencer a Puma Furiosa",
		"before": "No alto de Machu Picchu, a Puma Furiosa observa entre as pedras: \"Você é a minha presa.\"",
		"after": "A Puma recua: \"Boa caçada. Na Jamaica o som já está ligado.\"",
	},
	{
		"saga": 2, "id": "t_kingston", "icon": "praia", "name": "Som de Kingston", "arena": "campo_lava", "boss": "evilasio", "difficulty": 2,
		"map_pos": Vector2(0.930, 0.72), "color": Color(0.2, 0.7, 0.3),
		"mission": "specials:2", "mission_text": "Acertar 2 golpes especiais e vencer",
		"before": "Na praia da Jamaica, o Evilásio liga a caixa de som: \"Chegou o Rei da Resenha! Vem pra resenha!\"",
		"after": "O Evilásio abaixa o som: \"Respeito! A Jurema está dançando no México.\"",
	},
	{
		"saga": 2, "id": "t_tulum", "icon": "sertao", "name": "Festa de Tulum", "arena": "floresta_queimada", "boss": "jurema", "difficulty": 2,
		"map_pos": Vector2(0.710, 0.72), "color": Color(0.9, 0.2, 0.2),
		"mission": "time:45", "mission_text": "Vencer em até 45 segundos",
		"before": "Na festa ao pé da pirâmide de Tulum, a Jurema rodopia a saia: \"Quer passar? Primeiro dança comigo!\"",
		"after": "A Jurema sorri, sem fôlego: \"Dança bem e luta melhor! O Barolo te espera no castelo.\"",
	},
	{
		"saga": 2, "id": "t_castelo", "icon": "torre", "name": "Castelo Medieval", "arena": "fortaleza", "boss": "barolo", "difficulty": 2,
		"map_pos": Vector2(0.490, 0.72), "color": Color(0.85, 0.1, 0.1),
		"mission": "perfect_rounds", "mission_text": "Vencer sem perder nenhum round",
		"before": "No pátio do castelo, o Barolo estala os dedos: \"Allora! Mostre o que sabe!\"",
		"after": "O Barolo faz reverência. Atrás do castelo, uma praia de coqueiros carregados começa a balançar: FASE BÔNUS!",
	},
	{
		"saga": 2, "id": "t_semifinal", "icon": "torre", "name": "SEMIFINAL", "arena": "ponte_abismo", "boss": "kelvin", "difficulty": 2,
		"map_pos": Vector2(0.270, 0.72), "color": Color(0.6, 0.35, 0.85),
		"mission": "win", "mission_text": "Vencer o Kelvin, que recupera o poder a cada gole",
		"before": "SEMIFINAL! Na ponte sobre o abismo, o Kelvin abre a garrafa da casa: \"A cada gole, o meu poder volta inteiro.\"",
		"after": "O Kelvin fecha o bar. Só falta um: o CHEFÃO FINAL. Um barco pirata se aproxima...",
	},
	{
		"saga": 2, "id": "t_chefao", "icon": "chefao", "name": "CHEFÃO FINAL", "arena": "cume_tempestade", "boss": "fujango", "difficulty": 2,
		"map_pos": Vector2(0.050, 0.72), "color": Color(0.45, 0.35, 0.35),
		"mission": "boss", "mission_text": "Derrotar o Fudjango, o chefão final",
		"before": "Na baía de Ha Long, um barco pirata encosta devagar. Quem desce é ele: FUDJANGO, o gato do sertão, com todo o poder. \"Chegou até aqui? Então vem, que eu não caio fácil!\"",
		"after": "Fudjango perde a sétima vida, cai sentado e ri: \"Arretado! O Torneio Mundial é seu.\" CAMPEÃO DO TORNEIO MUNDIAL!",
	},
]

const ENDING := [
	"O sino tocou, a chuva caiu e a vila fez a maior festa de São João que o sertão já viu.",
	"Mas lá longe, no horizonte, novos mundos esperam o lutador mais arretado do sertão...",
	"Mas uma carta misteriosa chega à vila... Uma nova saga começa: A LIGA DOS BICHOS!",
]

const SAGAS := ["Saga 1: O Sino Sagrado", "Saga 2: A Liga dos Bichos", "Saga 3: Torneio Mundial"]
const SAGA1_LAST := 4
const SAGA2_LAST := 25     # último capítulo da Liga (Fábio)
const SAGA3_FIRST := 26    # Torneio Mundial: progresso próprio em Game.progress.saga3_cleared
const PENULTIMO := 34      # semifinal do Torneio Mundial: Kelvin, o penúltimo chefão (recupera o poder a cada gole)
const BONUS_A_CADA := 4    # fase bônus a cada 4 lutas de uma saga: Festa da Banda (antes o carro) ou Chuva de Cocos (8ª, 16ª)
const BONUS_ARENA := "cuba"          # bônus antigo do carro (guardado)
const FESTA_ARENA := "beco_neon"     # Festa da Banda: no Bar Clandestino (28/12/2026)
const COCOS_A_CADA := 8              # Chuva de Cocos: na 8ª, 16ª... luta (pedido do Sanka, 28/12/2026); nas outras, a festa
const COCOS_ARENA := "recife_mare"   # Chuva de Cocos: na praia (areia clara e mar)

const ENDING2 := [
	"Os vinte e um campeões da Liga dos Bichos se curvaram diante de você.",
	"O Fábio Mirabelli aprendeu que vento sem coração não leva a lugar nenhum, e virou seu amigo.",
	"No São João seguinte, a vila recebeu bichos de todos os mundos para a maior festa já vista.",
	"VOCÊ É O CAMPEÃO DA LIGA DOS BICHOS!",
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


# ---------------------------------------------------------------- progresso por saga
# Sagas 1 e 2 seguem o mesmo número salvo de sempre (story_chapter_cleared), então
# quem atualizar o APK não perde nada. A Saga 3 guarda o próprio número (saga3_cleared)
# e já começa liberada.

static func saga_of(i: int) -> int:
	return int(WORLDS[i].saga)


static func em_breve(i: int) -> bool:
	return WORLDS[i].get("em_breve", false) or String(WORLDS[i].boss) == ""


static func is_done(i: int) -> bool:
	if saga_of(i) == 2:
		return i - SAGA3_FIRST < int(Game.progress.get("saga3_cleared", 0))
	return i < int(Game.progress.story_chapter_cleared)


static func is_locked(i: int) -> bool:
	if em_breve(i):
		return true
	if saga_of(i) == 2:
		return i - SAGA3_FIRST > int(Game.progress.get("saga3_cleared", 0))
	return i > int(Game.progress.story_chapter_cleared)


static func mark_done(i: int) -> void:
	if saga_of(i) == 2:
		Game.progress.saga3_cleared = maxi(int(Game.progress.get("saga3_cleared", 0)), i - SAGA3_FIRST + 1)
	else:
		Game.progress.story_chapter_cleared = maxi(int(Game.progress.story_chapter_cleared), i + 1)


## capítulo atual de uma saga: o primeiro ainda não vencido (ou o último)
static func current_of(k: int) -> int:
	var last := -1
	for i in WORLDS.size():
		if saga_of(i) != k: continue
		last = i
		if not is_done(i) and not is_locked(i):
			return i
	# tudo vencido ou o próximo ainda em criação: fica no último liberado
	for i in range(WORLDS.size() - 1, -1, -1):
		if saga_of(i) == k and not is_locked(i):
			return i
	return last


## posição da luta dentro da saga (1, 2, 3...)
static func pos_in_saga(i: int) -> int:
	var n := 0
	for j in i + 1:
		if saga_of(j) == saga_of(i): n += 1
	return n


static func last_of_saga(i: int) -> bool:
	return i + 1 >= WORLDS.size() or saga_of(i + 1) != saga_of(i)


## depois da 4ª, 8ª, 12ª... luta de uma saga vem a fase bônus (menos na última luta da saga)
static func bonus_after(i: int) -> bool:
	return pos_in_saga(i) % BONUS_A_CADA == 0 and not last_of_saga(i)


## qual bônus vem depois da luta i: Chuva de Cocos na 8ª, 16ª...; Festa da Banda na 4ª, 12ª, 20ª...
static func bonus_tipo(i: int) -> String:
	return "cocos" if pos_in_saga(i) % COCOS_A_CADA == 0 else "festa"


## o mesmo no arcade (st = quantas lutas já foram)
static func bonus_tipo_arcade(st: int) -> String:
	return "cocos" if st % COCOS_A_CADA == 0 else "festa"


static func bonus_nome(tipo: String) -> String:
	match tipo:
		"cocos": return "Chuva de Cocos"
		"carro": return "destrua o carro"
	return "Festa da Banda"


## lutador escolhido pelo jogador (história, arcade e torneio)
static func player_id() -> String:
	var id := String(Game.progress.get("lutador_escolhido", Elenco.PADRAO))
	return id if id in CharDB.ESCOLHA else Elenco.PADRAO   # o Fudjango é o chefão: não dá para escolher
