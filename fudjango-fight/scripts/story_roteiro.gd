class_name Roteiro
extends RefCounted
## ROTEIRO DO MODO HISTÓRIA RPG (pedido do Sanka, 28/12/2026): "O Caminho dos 36 Mundos".
## Cada lutador escolhido tem a própria história: um começo (prologo), uma cena no fim de cada um dos
## 5 primeiros mundos (mundos), uma antes do Kelvin (kelvin, semifinal) e uma antes do Fudjango (fudjango).
## O FINAL é do Sanka: escreva em FINAIS (id do lutador -> quadros). Sem final escrito, aparece "Continua...".
## Quadro: [quem, texto, plano, fundo]. quem: "" = narrador, "eu" = lutador escolhido, "boss" = adversário
## da fase, ou o id de um lutador. plano (opcional): "aberto", "close", "impacto". fundo (opcional): outro mundo.
## Pessoas reais (Sanka, Lucas, Mathias, Gaston, Kelvin, Milly, Alexandre, Evilásio, Fábio, Barolo, Nikoloco...):
## histórias leves e respeitosas.

const HISTORIAS := {
	"ze": {
		"prologo": [["", "O Zé Carpinteiro recebe uma encomenda estranha: uma ponte que ligue os 36 mundos.", "aberto"], ["", "Para isso, ele precisa da madeira certa de cada lugar.", "aberto"], ["eu", "Bora trabalhar! Martelo na mão e motosserra nas costas.", "close"]],
		"mundos": [
			[["eu", "Madeira da Mata Antiga, dura que só. Primeira tábua da ponte!", "close"], ["", "O Zé amarra as tábuas e segue para a costa.", "aberto"]],
			[["", "Na costa, ele pega madeira de barco velho, que já aguentou muita onda.", "aberto"], ["eu", "Madeira que aguentou o mar aguenta qualquer coisa.", "close"]],
			[["eu", "Pinho da montanha, cheiroso e leve.", "close"], ["", "As vigas velhas da mina viram pilares novos.", "aberto"]],
			[["", "No deserto, o Zé acha um navio inteiro encalhado na areia.", "aberto"], ["eu", "Isso aqui dá umas dez pontes!", "close"]],
			[["eu", "Na cidade, aprendi a montar rápido, que nem palco de show.", "close"], ["", "A ponte está quase pronta. Falta o último trecho: sobre o abismo.", "aberto"]],
		],
		"kelvin": [["", "No abismo já existe uma ponte. E no meio dela, o balcão do Kelvin.", "aberto"], ["eu", "Ponte bonita! Mas quem vai passar sou eu.", "close"]],
		"fudjango": [["", "No cume da tempestade, a última tábua treme com os raios.", "aberto"], ["eu", "Falta pregar esta aqui. Sai da frente, gato!", "close"]],
	},
	"gaston": {
		"prologo": [["", "O Gaston escuta uma lenda: no fim dos 36 mundos existe a maior pizza já feita.", "aberto"], ["eu", "¡Dale, dale, arriba muchacho! Essa pizza tem dono!", "close"], ["", "Ele ajeita a capa vermelha e sai correndo, de barriga vazia.", "aberto"]],
		"mundos": [
			[["eu", "Na mata só tem fruta. Gostosa, mas não é pizza!", "close"], ["", "O Gaston segue o cheiro de maresia, esperando achar uma pizzaria na praia.", "aberto"]],
			[["", "Na costa, ele divide um peixe com os pescadores e conta vantagem a noite toda.", "aberto"], ["eu", "Fui eu que ganhei aquela luta, viu? Eu! Agora, montanha.", "close"]],
			[["eu", "Lá no vale tinha cheiro de molho de tomate. Estou chegando perto!", "close"], ["", "O cheiro de queijo derretido vem lá do deserto. Ou é miragem?", "aberto"]],
			[["", "Era miragem. Mas no deserto o Gaston aprende a dividir o último pedaço de pão.", "aberto"], ["eu", "Rato pequeno, coração grande. Bora pra cidade!", "close"]],
			[["eu", "Na cidade tem pizza em toda esquina... mas nenhuma é a maior do mundo.", "close"], ["", "Dizem que lá em cima, no fogo, tem um forno que nunca apaga.", "aberto"]],
		],
		"kelvin": [["", "Na ponte sobre o abismo, o Kelvin serve um drinque e um petisco.", "aberto"], ["eu", "Petisco? Eu quero é a pizza! Mas primeiro, a luta.", "close"]],
		"fudjango": [["", "No cume, o Fudjango está sentado ao lado de um forno de pedra.", "aberto"], ["eu", "Esse forno é meu! Arriba!", "close"]],
	},
	"leo": {
		"prologo": [["", "Uma tempestade espalhou a alcateia do Léo Lobo pelos 36 mundos.", "aberto"], ["eu", "Lobo não abandona a alcateia. Vou achar cada um.", "close"], ["", "Ele ajeita o colete jeans e solta um uivo para o caminho.", "impacto"]],
		"mundos": [
			[["", "Na mata, um uivo fraco responde. É o primeiro irmão da alcateia!", "aberto"], ["eu", "Um voltou. Faltam os outros.", "close"]],
			[["eu", "Na costa, o vento levou o meu uivo longe. Alguém respondeu lá dos picos.", "close"], ["", "O Léo sobe a trilha com mais um lobo do lado.", "aberto"]],
			[["", "Nas montanhas, a alcateia cresce. O frio não assusta lobo.", "aberto"], ["eu", "Agora somos cinco. Bora pro deserto.", "close"]],
			[["eu", "No deserto quase não tem água, mas a alcateia divide tudo.", "close"], ["", "As pegadas dos últimos irmãos levam para a cidade.", "aberto"]],
			[["", "Nos telhados ao luar, a alcateia inteira uiva junto.", "impacto"], ["eu", "Todo mundo de volta. Agora a alcateia quer ver o fim do caminho.", "close"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin levanta o copo para a alcateia.", "aberto"], ["eu", "A alcateia tá olhando, Kelvin. Não vou fazer feio.", "close"]],
		"fudjango": [["", "No cume, a tempestade ruge, igual à que espalhou a alcateia.", "aberto"], ["eu", "Agora eu encaro essa tempestade de frente.", "close"]],
	},
	"barolo": {
		"prologo": [["", "O Barolo quer cozinhar o macarrão perfeito. Falta um tempero de cada um dos 36 mundos.", "aberto"], ["eu", "Allora! Rolo de massa na mão, e vamos!", "close"]],
		"mundos": [
			[["eu", "Manjericão da mata. Magari, que cheiro!", "close"], ["", "Na panela, o primeiro tempero ferve.", "aberto"]],
			[["", "Na costa, o Barolo pega sal do mar e um peixinho para o molho.", "aberto"], ["eu", "Non importa o vento, o molho não esfria!", "close"]],
			[["eu", "Nos picos, a massa descansa no frio. Fica perfeita.", "close"], ["", "Ao longe, o Alexandre levanta a garrafa: vai acompanhar o Barolo no deserto.", "aberto"]],
			[["", "No deserto, o Barolo e o Alexandre dividem um prato de nhoque na sombra do navio.", "aberto"], ["eu", "Che casino, que calor! Mas o nhoque ficou bom.", "close"]],
			[["eu", "Na feira da cidade, o último queijo. Agora só falta o fogo para cozinhar.", "close"], ["", "Lá em cima, um vulcão acende como um fogão gigante.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin oferece um vinho para acompanhar a massa.", "aberto"], ["eu", "Grazie, mas primeiro a luta. Depois a gente brinda.", "close"]],
		"fudjango": [["", "No cume, a água da panela finalmente ferve com o calor dos raios.", "aberto"], ["eu", "Allora, gatto! Depois desta luta, o jantar está servido.", "close"]],
	},
	"jaguar": {
		"prologo": [["", "Na Mata Antiga, todos chamam o Jaguar Bravo de rei.", "aberto"], ["", "Mas um dia ele escuta: \"Rei só na mata. Lá fora, ninguém sabe quem você é.\"", "aberto"], ["eu", "O rei da selva sou eu! E vou provar em qualquer chão.", "close"]],
		"mundos": [
			[["eu", "A minha mata eu conheço. Agora quero ver o mar.", "close"], ["", "O Jaguar sai da sombra das árvores pela primeira vez.", "aberto"]],
			[["", "Na costa, a areia queima as patas e o vento bagunça o pelo.", "aberto"], ["eu", "Aprendi a andar na areia. Um rei também aprende.", "close"]],
			[["eu", "Neve! Na mata ninguém me contou que existia chão branco.", "close"], ["", "O Jaguar sobe os picos devagar, aprendendo com cada tombo.", "aberto"]],
			[["", "No deserto não tem sombra. O Jaguar descobre que paciência também é força.", "aberto"], ["eu", "Na mata eu caçava. Aqui eu espero.", "close"]],
			[["eu", "A cidade é uma selva de pedra. Mas selva é comigo.", "close"], ["", "As luzes ficam para trás. Na frente, só fogo.", "aberto"]],
		],
		"kelvin": [["", "Na ponte sobre o abismo, o Kelvin oferece um copo.", "aberto"], ["eu", "Rei não bebe antes da luta. Serve depois.", "close"]],
		"fudjango": [["", "No cume, um gato espera de chapéu. Felino contra felino.", "aberto"], ["eu", "Gato pequeno, rei grande. Vamos ver quem manda aqui.", "close"]],
	},
	"pantera": {
		"prologo": [["", "A Linda Pantera é a mais rápida da mata. Mas corrida sem rival não tem graça.", "aberto"], ["eu", "Dizem que no fim dos 36 mundos tem alguém mais rápido que eu. Duvido.", "close"]],
		"mundos": [
			[["eu", "A mata ficou pequena. Rapidinho, querido: próximo mundo.", "close"], ["", "A Pantera amarra a faixa vermelha e corre para a costa.", "aberto"]],
			[["", "Na costa, ela aposta corrida com o vento do farol. E ganha.", "aberto"], ["eu", "Até o vento piscou. Agora, gelo.", "close"]],
			[["eu", "No gelo, escorreguei pela primeira vez. Aprendi a frear.", "close"], ["", "Rápida e com controle, a Pantera desce para o deserto.", "aberto"]],
			[["", "No deserto, a areia segura os pés. A Pantera descobre que pular é melhor que correr.", "aberto"], ["eu", "Linda e perigosa, até na areia.", "close"]],
			[["eu", "Na cidade, corri pelos telhados mais rápido que o trem.", "close"], ["", "Só falta o fogo. E o tal lutador mais rápido de todos.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin vira um drinque num gole só.", "aberto"], ["eu", "Bebe rápido, Kelvin. Eu não vou esperar.", "close"]],
		"fudjango": [["", "No cume, o Fudjango aparece num piscar de olhos.", "aberto"], ["eu", "Então é você o mais rápido? Se piscar, perdeu.", "close"]],
	},
	"fabio": {
		"prologo": [["", "O Fábio Mirabelli sente o vento mudar. Ele sopra de um lugar que ninguém conhece.", "aberto"], ["eu", "Quando o vento chama, o oceano obedece! E eu vou atrás dele.", "close"], ["", "Ele pega o kite e segue o vento pelos 36 mundos.", "aberto"]],
		"mundos": [
			[["eu", "Na mata o vento é fraco, mas aponta para o mar.", "close"], ["", "O Fábio corre para a costa com o kite enrolado.", "aberto"]],
			[["", "Na Costa dos Ventos, o Fábio voa mais alto que o farol.", "impacto"], ["eu", "Tá de boa na Gamboa! Mas o vento continua subindo.", "close"]],
			[["eu", "Nos picos, o vento é gelado e forte. Kite na neve, quem diria.", "close"], ["", "Do alto, o vento vira para o deserto.", "aberto"]],
			[["", "Nas dunas, o Fábio descobre que dá para surfar na areia também.", "aberto"], ["eu", "Onda de areia! O vento está me ensinando coisa nova.", "close"]],
			[["eu", "Entre os prédios da cidade, o vento faz curva. Segui todas.", "close"], ["", "Agora o vento sopra direto para o fogo, para o cume da tempestade.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o vento do abismo balança o balcão do Kelvin.", "aberto"], ["eu", "Segura o copo, Kelvin. O vento chegou junto comigo.", "close"]],
		"fudjango": [["", "No cume, o vento dos 36 mundos gira em volta do Fudjango.", "aberto"], ["eu", "Então é aqui que o vento vem dar. Vamos ver o que ele quer.", "close"]],
	},
	"kelvin": {
		"prologo": [["", "O Kelvin fecha o Clandestino tarde da noite e acha um bilhete no balcão.", "aberto"], ["", "\"Quem servir um drinque com o sabor dos 36 mundos vira o maior barman de todos.\"", "aberto"], ["eu", "Mistura, serve e faz a festa! Coqueteleira nas costas, vamos.", "close"]],
		"mundos": [
			[["eu", "Fruta da mata, doce e azeda. Primeiro ingrediente!", "close"], ["", "O Kelvin chacoalha a coqueteleira e segue para a costa.", "aberto"]],
			[["", "Na costa, água de coco e uma pitada de sal na borda do copo.", "aberto"], ["eu", "Agora sim, gosto de praia.", "close"]],
			[["eu", "Gelo da geleira azul. Drinque bom é drinque gelado.", "close"], ["", "A coqueteleira fica pesada, mas o Kelvin aguenta.", "aberto"]],
			[["", "No deserto, uma tâmara do oásis entra na mistura.", "aberto"], ["eu", "Doce como o pôr do sol nas dunas.", "close"]],
			[["eu", "Na cidade, um toque de canela da feira. Falta pouco.", "close"], ["", "Lá em cima, na ponte sobre o abismo, alguém montou um balcão igual ao do Kelvin.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, atrás do balcão, está o Alexandre com uma garrafa na mão.", "aberto"], ["eu", "Alexandre! Hoje o balcão é meu. Sai daí, garotinho.", "close"]],
		"fudjango": [["", "No cume, o Fudjango estende um copo vazio.", "aberto"], ["eu", "O drinque dos 36 mundos está pronto. Mas quem quer beber tem que lutar.", "close"]],
	},
	"nikoloco": {
		"prologo": [["", "Numa tempestade, o mapa do barco pirata do Nikoloco rasgou em seis pedaços.", "aberto"], ["", "Cada pedaço caiu num mundo diferente.", "aberto"], ["eu", "Bem-vindo ao meu barco! Quer dizer... ao meu caminho. Vamos achar esse mapa.", "close"]],
		"mundos": [
			[["eu", "O primeiro pedaço estava preso num cipó da mata!", "close"], ["", "O Nikoloco guarda o papel dentro de uma garrafa, bem tampada.", "aberto"]],
			[["", "Na costa, o segundo pedaço estava no píer, embaixo de uma rede.", "aberto"], ["eu", "Dois pedaços. O desenho mostra uma montanha.", "close"]],
			[["eu", "Terceiro pedaço, congelado no lago. Ainda bem que garrafa boia.", "close"], ["", "O mapa aponta para um navio... no meio do deserto?", "aberto"]],
			[["", "No deserto, o navio encalhado guardava o quarto pedaço no leme.", "aberto"], ["eu", "Quatro! E o mapa mostra as luzes de uma cidade.", "close"]],
			[["eu", "Quinto pedaço, perdido entre os contêineres do porto.", "close"], ["", "O mapa já mostra um X em cima do cume da tempestade.", "aberto"]],
		],
		"kelvin": [["", "Na ponte sobre o abismo, o Kelvin está com o último pedaço do mapa embaixo do copo.", "aberto"], ["eu", "Esse papel aí é meu, Kelvin. Vem buscar ele comigo.", "close"]],
		"fudjango": [["", "O X do mapa marca o lugar exato onde o Fudjango está de pé.", "aberto"], ["eu", "O que tem aí atrás de você, gato? Vou ter que passar para ver.", "close"]],
	},
	"milly": {
		"prologo": [["", "A Milly DJ Milagros quer fazer a maior festa de todas, com uma batida de cada mundo.", "aberto"], ["eu", "Dois passinhos pra lá, dois pra cá! Fones no ouvido e bora!", "close"]],
		"mundos": [
			[["eu", "Batida de tambor da mata, salva no pen drive!", "close"], ["", "A Milly segue para a costa, mexendo os ombros.", "aberto"]],
			[["", "Na costa, o barulho das ondas vira grave na mesa de som.", "aberto"], ["eu", "Esse grave é de arrepiar! Próxima parada: gelo.", "close"]],
			[["eu", "O gelo estalando parece palma. Já tá no remix.", "close"], ["", "Do alto, dá para ver a roda de dança lá no deserto.", "aberto"]],
			[["", "Na Cidade de Barro, a Milly toca e a Mama Condessa puxa a dança.", "aberto"], ["eu", "Quem é que tá comigo? A praça inteira!", "close"]],
			[["eu", "A cidade da noite é a minha casa. Mas a festa grande é lá em cima.", "close"], ["", "A Milly fecha a mala de som e olha para o fogo.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin já está com o bar montado. Só falta o som.", "aberto"], ["eu", "Bar sem música não dá, Kelvin. Mas primeiro, a gente luta.", "close"]],
		"fudjango": [["", "No cume, os raios batem no ritmo da batida.", "aberto"], ["eu", "Até a tempestade tá dançando. Agora é você, gato.", "close"]],
	},
	"mamacadela": {
		"prologo": [["", "A Mama Condessa é a rainha da roda de dança da Cidade de Barro.", "aberto"], ["", "Ela quer levar a roda para os 36 mundos e ensinar todo mundo a dançar e a lutar.", "aberto"], ["eu", "Vem dançar, vem! Sou uma dama, mas a luva é pesada.", "close"]],
		"mundos": [
			[["eu", "Na mata, os bichos aprenderam o passo rapidinho.", "close"], ["", "A roda cresce. A Mama segue para a costa.", "aberto"]],
			[["", "Na costa, a roda vira roda de praia, com o mar marcando o tempo.", "aberto"], ["eu", "Aumenta o grave aí! Agora, montanha.", "close"]],
			[["eu", "No gelo, a dança fica escorregadia. Mais divertido ainda!", "close"], ["", "A Mama desce para as areias, de volta para perto de casa.", "aberto"]],
			[["", "Na Cidade de Barro, a roda agora tem gente de todos os mundos.", "aberto"], ["eu", "Brazilian boxe! Agora a roda vai para a cidade grande.", "close"]],
			[["eu", "Na cidade da noite, até o trem parou para ver a roda.", "close"], ["", "Só falta o fogo. E quem será que não dança lá em cima?", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin bate a coqueteleira no ritmo da roda.", "aberto"], ["eu", "Gostei do ritmo, Kelvin. Mas na luta quem marca o passo sou eu.", "close"]],
		"fudjango": [["", "No cume, o Fudjango cruza os braços. Não dança.", "aberto"], ["eu", "Todo mundo dança no fim. Até gato.", "close"]],
	},
	"evilasio": {
		"prologo": [["", "O Evilásio, o Rei da Resenha, quer fazer a maior resenha de todos os tempos.", "aberto"], ["", "Ele decide convidar um amigo de cada mundo.", "aberto"], ["eu", "Chegou o Rei da Resenha! Caixa de som no ombro e pé na estrada.", "close"]],
		"mundos": [
			[["eu", "Os bichos da mata confirmaram presença. A resenha vai ser braba!", "close"], ["", "O Evilásio aumenta o som e segue para a costa.", "aberto"]],
			[["", "Na costa, o pessoal do píer promete levar o peixe.", "aberto"], ["eu", "Resenha com peixe na brasa. Respeito!", "close"]],
			[["eu", "Nos picos, a caixa de som fez eco até o mosteiro. Ninguém dormiu.", "close"], ["", "A resenha anda. O Evilásio desce para as dunas.", "aberto"]],
			[["", "Nas dunas, a caixa de som do Evilásio faz a areia pular.", "aberto"], ["eu", "Me chama de Evilásio, Evilazinho! Bora pra cidade.", "close"]],
			[["eu", "Na cidade, a lista de convidados não cabe mais no papel.", "close"], ["", "Só faltam os dois lá de cima: o barman e o gato.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin já sabe da resenha.", "aberto"], ["eu", "Kelvin, você é o barman da resenha! Mas antes, um round.", "close"]],
		"fudjango": [["", "No cume, o Fudjango escuta a caixa de som de longe.", "aberto"], ["eu", "Falta só você na lista, gato. Mas convite meu se ganha na luta.", "close"]],
	},
	"jacare": {
		"prologo": [["", "O Jacaré Zé passou cem anos parado no mesmo rio. Um dia, ele resolveu sair.", "aberto"], ["eu", "Calma... eu tenho todo o tempo do mundo. Mas hoje eu quero ver o mundo.", "close"]],
		"mundos": [
			[["eu", "A mata é bonita. Devagar, a gente vê mais coisa.", "close"], ["", "O Jacaré segue o rio até o mar, sem pressa.", "aberto"]],
			[["", "Na costa, a água salgada é nova para ele. Ele boia e sorri.", "aberto"], ["eu", "Água grande. Gostei.", "close"]],
			[["eu", "Lago congelado. Primeira vez que eu ando em cima da água.", "close"], ["", "O frio deixa o Jacaré mais lento. Mas ele não desiste.", "aberto"]],
			[["", "No deserto, o oásis vira a casa dele por uma noite.", "aberto"], ["eu", "Achei um rio no meio da areia. Eu sempre acho.", "close"]],
			[["eu", "A cidade corre demais. Eu espero o trem passar e sigo.", "close"], ["", "Lá em cima tem fogo. Jacaré não gosta de fogo, mas vai assim mesmo.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin oferece um copo de água gelada.", "aberto"], ["eu", "Esse sim é o meu drinque. Mas eu espero você atacar primeiro.", "close"]],
		"fudjango": [["", "No cume, o Fudjango está com pressa.", "aberto"], ["eu", "Gato com pressa. Eu, não. Vem.", "close"]],
	},
	"macaco": {
		"prologo": [["", "O Macaco Mané quer pregar a maior peça de todas: chegar ao topo dos 36 mundos antes de todo mundo.", "aberto"], ["eu", "Zoeira total! Pega eu se puder!", "close"]],
		"mundos": [
			[["eu", "Na mata eu sou o dono dos galhos. Fácil demais.", "close"], ["", "O Macaco pula de árvore em árvore até a praia.", "aberto"]],
			[["", "Na costa, ele esconde as sandálias dos pescadores. Depois devolve, rindo.", "aberto"], ["eu", "Brincadeira! Toma uma banana de desculpa.", "close"]],
			[["eu", "No gelo, eu escorreguei. A zoeira virou comigo. Justo.", "close"], ["", "O Macaco ri de si mesmo e desce para o deserto.", "aberto"]],
			[["", "No deserto não tem árvore. O Macaco aprende a subir no mastro do navio.", "aberto"], ["eu", "Onde tem altura, tem macaco.", "close"]],
			[["eu", "Os telhados da cidade são os galhos mais altos que eu já vi.", "close"], ["", "Do telhado mais alto, ele vê o cume da tempestade.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin esconde as garrafas antes do Macaco chegar.", "aberto"], ["eu", "Esconde não, Kelvin! Eu só quero o canudinho.", "close"]],
		"fudjango": [["", "No cume, o Fudjango não ri de nenhuma piada.", "aberto"], ["eu", "Gato sério! Vou te fazer rir na marra.", "close"]],
	},
	"puma": {
		"prologo": [["", "A Puma Furiosa é a melhor caçadora das montanhas. Mas ela sente que tem algo maior para caçar.", "aberto"], ["eu", "A caçada começou. O rastro passa pelos 36 mundos.", "close"]],
		"mundos": [
			[["eu", "Na mata, os rastros eram fáceis. Fáceis demais.", "close"], ["", "As pegadas levam para a costa.", "aberto"]],
			[["", "Na areia da costa, o mar apaga as pegadas. A Puma aprende a seguir pelo cheiro.", "aberto"], ["eu", "Nenhum rastro me escapa.", "close"]],
			[["eu", "Minhas montanhas. Aqui eu caço de olhos fechados.", "close"], ["", "O rastro desce para o deserto.", "aberto"]],
			[["", "No deserto, a Puma descansa na sombra e espera a presa vir até ela.", "aberto"], ["eu", "Paciência também é caçada.", "close"]],
			[["eu", "Na cidade tem cheiro de tudo. Mas o rastro continua lá em cima.", "close"], ["", "O rastro termina no fogo.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin sorri como quem sabe para onde o rastro vai.", "aberto"], ["eu", "Te achei. Agora sai do caminho.", "close"]],
		"fudjango": [["", "No cume, o rastro acaba nas patas do Fudjango.", "aberto"], ["eu", "Gato grande, presa grande. Vem.", "close"]],
	},
	"raposa": {
		"prologo": [["", "A Raposa Astuta ouve falar de um tesouro guardado no fim dos 36 mundos.", "aberto"], ["eu", "Força todo mundo tem. Esperteza é comigo. Esse tesouro é meu.", "close"]],
		"mundos": [
			[["eu", "Na mata, ninguém me pegou. Nem chegou perto.", "close"], ["", "A Raposa segue para a costa com um sorriso.", "aberto"]],
			[["", "Na costa, a Raposa troca um mapa falso por uma carona de barco.", "aberto"], ["eu", "Mapa falso, viagem de verdade. Negócio fechado.", "close"]],
			[["eu", "No gelo deixei pegadas para o lado errado. Funciona sempre.", "close"], ["", "Mas no fundo da mina, a Raposa acha um bilhete: \"Esperteza sozinha não chega ao topo.\"", "aberto"]],
			[["", "No deserto, a Raposa divide a água com quem estava perdido. Ninguém viu. Ela também não contou.", "aberto"], ["eu", "Não espalha, hein? Tenho uma fama a zelar.", "close"]],
			[["eu", "A cidade é cheia de truques. Gostei. Mas o tesouro está lá em cima.", "close"], ["", "A Raposa olha para o cume e, pela primeira vez, pensa duas vezes.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin conta as moedas do caixa duas vezes quando a Raposa chega.", "aberto"], ["eu", "Calma, Kelvin. Hoje eu vim só lutar. Juro.", "close"]],
		"fudjango": [["", "No cume, o Fudjango olha para a Raposa sem piscar.", "aberto"], ["eu", "Esse olhar não cai em truque. Então vai ser na luta mesmo.", "close"]],
	},
	"carneiro": {
		"prologo": [["", "Na Ilha da Paz, o Carneiro Roots sente que os 36 mundos andam brigando demais.", "aberto"], ["eu", "Paz, irmão. Vou levar boa vibe para cada mundo. E cabeçada, se precisar.", "close"]],
		"mundos": [
			[["eu", "Na mata, todo mundo respirou fundo depois da luta. Boa vibe.", "close"], ["", "O Carneiro ajeita o gorro e segue para a costa.", "aberto"]],
			[["", "Na costa, o Carneiro se sente em casa. Reggae, mar e sol.", "aberto"], ["eu", "Aqui a paz já mora. Bora para onde ela falta.", "close"]],
			[["eu", "Nos picos, ensinei todo mundo a respirar fundo. Até o frio passou.", "close"], ["", "O Carneiro desce para as areias, cantando baixinho.", "aberto"]],
			[["", "No deserto, a resenha do Evilásio e a roda da Mama Condessa viraram uma festa só.", "aberto"], ["eu", "Paz, amor e pancada. Hoje, só paz.", "close"]],
			[["eu", "A cidade é barulhenta, mas tem coração bom.", "close"], ["", "Lá em cima, a tempestade nunca para. O Carneiro quer saber por quê.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin oferece um chá gelado.", "aberto"], ["eu", "Respeito, irmão. Mas a luta vem antes do chá.", "close"]],
		"fudjango": [["", "No cume, os raios caem sem parar.", "aberto"], ["eu", "Respira fundo, gato. Depois a gente conversa. Agora, em guarda.", "close"]],
	},
	"touro": {
		"prologo": [["", "O Touro Bravo é o mais forte do sertão. Mas força sem direção só derruba cerca.", "aberto"], ["eu", "Vou pelos 36 mundos aprender a usar essa força direito.", "close"]],
		"mundos": [
			[["eu", "Na mata, aprendi a não derrubar as árvores pelo caminho.", "close"], ["", "O Touro segue para a costa, com cuidado em cada passo.", "aberto"]],
			[["", "Na costa, o Touro ajuda os pescadores a puxar o barco para a areia.", "aberto"], ["eu", "Força boa é força que ajuda. Arretado!", "close"]],
			[["eu", "No gelo, força demais quebra o chão. Aprendi a pisar leve.", "close"], ["", "O Touro desce para as areias vermelhas, mais calmo.", "aberto"]],
			[["", "No deserto, ele carrega água do oásis para a Cidade de Barro.", "aberto"], ["eu", "Agora a força tem direção.", "close"]],
			[["eu", "Na cidade, lutei sem raiva. Ficou melhor.", "close"], ["", "Lá em cima, o fogo espera a força mais calma do sertão.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin segura o balcão com as duas mãos quando o Touro chega.", "aberto"], ["eu", "Calma, Kelvin. Eu aprendi a não quebrar nada. Quase nada.", "close"]],
		"fudjango": [["", "No cume, o chão treme com os raios.", "aberto"], ["eu", "Agora eu uso toda a força. Sem medo e sem raiva.", "close"]],
	},
	"jurema": {
		"prologo": [["", "A Jurema sonha com um arraial que junte gente de todos os 36 mundos.", "aberto"], ["eu", "Dança comigo, meu bem! Vou convidar todo mundo pro forró.", "close"]],
		"mundos": [
			[["eu", "Na mata, os bichos arrastaram o pé direitinho.", "close"], ["", "A Jurema rodopia a saia e segue para a costa.", "aberto"]],
			[["", "Na costa, o forró vira forró pé na areia.", "aberto"], ["eu", "Xote na beira do mar. Que coisa boa!", "close"]],
			[["eu", "Nos picos, dancei para não congelar. Funcionou!", "close"], ["", "A Jurema desce para o deserto, onde a sanfona soa mais longe.", "aberto"]],
			[["", "No oásis, a sanfona dela junta uma roda enorme.", "aberto"], ["eu", "O arraial está crescendo!", "close"]],
			[["eu", "Na cidade, até o Porco Aranha tocou um xote na guitarra.", "close"], ["", "O arraial está quase pronto. Faltam o barman e o gato.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin já pendurou bandeirinhas no balcão.", "aberto"], ["eu", "Arraial com bar! Mas antes, uma dança de luta.", "close"]],
		"fudjango": [["", "No cume, o Fudjango olha para a saia rodando da Jurema.", "aberto"], ["eu", "Arrasta o pé, gatinho! Vem pro arraial.", "close"]],
	},
	"roqueiro": {
		"prologo": [["", "O Porco Aranha quer fazer o maior show de rock de todos, num palco em cada um dos 36 mundos.", "aberto"], ["eu", "Rock and roll, bebê! A turnê começa agora!", "close"]],
		"mundos": [
			[["eu", "Show na mata! Os bichos fizeram roda de pogo.", "close"], ["", "O Porco Aranha guarda o microfone e pega a estrada.", "aberto"]],
			[["", "Na costa, o show foi no farol, com a ventania fazendo a fumaça.", "aberto"], ["eu", "Aumenta o som! Próximo show: no gelo.", "close"]],
			[["eu", "Show no gelo é frio, mas a plateia esquentou.", "close"], ["", "A turnê desce para o deserto.", "aberto"]],
			[["", "Nas dunas, o eco da guitarra voltou três vezes.", "aberto"], ["eu", "O deserto sabe fazer rock.", "close"]],
			[["eu", "No porto da cidade, o show mais lotado da turnê!", "close"], ["", "Faltam dois shows: na ponte e no cume.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin monta o bar do show.", "aberto"], ["eu", "Bar pronto, palco pronto. Só falta ganhar de você.", "close"]],
		"fudjango": [["", "No cume, os raios fazem a luz do show.", "aberto"], ["eu", "Último show da turnê! Grita comigo, gato!", "close"]],
	},
	"mathias": {
		"prologo": [["", "No ateliê, o Mathias Arte Vida acorda e leva um susto: todos os quadros estão cinza.", "aberto"], ["", "As cores fugiram para os 36 mundos.", "impacto"], ["eu", "Aí, brow! Sem cor não tem obra-prima. Vou buscar uma cor em cada mundo.", "close"]],
		"mundos": [
			[["", "Na Mata Antiga, o Mathias molha o pincel no verde das folhas.", "aberto"], ["eu", "Verde garantido! Agora o azul do mar.", "close"]],
			[["eu", "Azul de onda, azul de céu. Esse quadro vai ficar bonito, mano!", "close"], ["", "Na paleta, o verde e o azul brilham. O caminho sobe para o gelo.", "aberto"]],
			[["", "Nos Picos Gelados, ele raspa um pouco do branco da geleira.", "aberto"], ["eu", "Branco puro. Agora o vermelho do cânion.", "close"]],
			[["eu", "Vermelho de barro e de pôr do sol. A paleta tá quase cheia, brow.", "close"], ["", "Ao longe, a Cidade da Noite pisca em neon.", "aberto"]],
			[["", "No beco da chuva neon, o Mathias termina a parede que estava pela metade.", "aberto"], ["eu", "Neon na paleta! Só falta o laranja do fogo.", "close"]],
		],
		"kelvin": [["", "Na ponte sobre o abismo, o Kelvin serve um drinque laranja como o fogo.", "aberto"], ["eu", "Essa cor eu quero, mas vou ter que merecer.", "close"]],
		"fudjango": [["", "No cume, o Fudjango espera. Os raios desenham no céu.", "aberto"], ["eu", "Seis cores na paleta. Agora eu pinto o sete!", "close"]],
	},
	"alexandre": {
		"prologo": [["", "O Alexandre, o Grande entre os Grandes, escuta que existe alguém maior no fim dos 36 mundos.", "aberto"], ["eu", "Maior que eu? Isso eu preciso ver, garotinho!", "close"], ["", "Ele enche as garrafas da bermuda e pega a estrada.", "aberto"]],
		"mundos": [
			[["eu", "Na mata, todo mundo me conhece agora. O grande aqui sou eu, viu?", "close"], ["", "O Alexandre segue para a costa, contando vantagem.", "aberto"]],
			[["", "Na costa, o Alexandre descansa no píer e divide a garrafa com os pescadores.", "aberto"], ["eu", "Grande de verdade divide. Toma, campeão!", "close"]],
			[["eu", "Lá no vale, o Barolo me guardou um prato de macarrão. Que amigo!", "close"], ["", "Os dois amigos se despedem. O Alexandre desce para o deserto.", "aberto"]],
			[["", "Nas salinas, o Alexandre olha o horizonte branco e pensa no tal maior de todos.", "aberto"], ["eu", "Seja quem for, vai ter que me encarar.", "close"]],
			[["eu", "A cidade é grande. Mas grande mesmo sou eu. Ou não?", "close"], ["", "O caminho sobe para o fogo.", "aberto"]],
		],
		"kelvin": [["", "Na ponte, o Kelvin serve a bebida preferida do Alexandre.", "aberto"], ["eu", "Kelvin, você sabe do que eu gosto. Mas hoje é luta, garotinho!", "close"]],
		"fudjango": [["", "No cume, o Fudjango é pequeno. Mas os raios obedecem a ele.", "aberto"], ["eu", "Então é você o maior? Vem cá, garotinho, vem!", "close"]],
	},
	"sanka": {
		"prologo": [["", "Noite de música no Clandestino. O Sanka Brunelli toca o violão para a casa cheia.", "aberto"], ["", "De repente, a última nota some no ar. O violão fica mudo, e os 36 mundos ficam em silêncio.", "impacto"], ["eu", "Sem som não tem festa. Vou buscar um ritmo em cada mundo e trazer a música de volta.", "close"]],
		"mundos": [
			[["", "Na mata, a chuva bate nas folhas como um tambor.", "aberto"], ["eu", "Primeiro ritmo, gravado! Agora vou ouvir o mar.", "close"]],
			[["", "Na costa, os pescadores cantam puxando a rede, e o vento faz o coro.", "aberto"], ["eu", "Canto de pescador e ventania. Boa vibração! Agora, o eco das montanhas.", "close"]],
			[["eu", "Nos picos, cada nota volta três vezes. O eco virou o meu segundo violão.", "close"], ["", "Lá embaixo, o deserto chama com um grave que faz a areia dançar.", "aberto"]],
			[["", "Nas areias, a roda da Mama Condessa ensina o Sanka a tocar no passo da dança.", "aberto"], ["eu", "Ritmo de praça, ritmo de gente. Agora, a cidade.", "close"]],
			[["", "Na cidade da noite, guitarra, buzina e chuva no neon viram uma música só.", "aberto"], ["eu", "Cinco ritmos. Só falta o fogo.", "close"]],
		],
		"kelvin": [["", "Na ponte sobre o abismo, um balcão de bar. O Kelvin serve um copo e espera.", "aberto"], ["eu", "Kelvin, meu parceiro do Clandestino! Bora ver quem toca mais alto.", "close"]],
		"fudjango": [["", "No cume da tempestade, os raios param. O Fudjango ajeita o chapéu de pirata.", "aberto"], ["eu", "Trouxe os ritmos de todos os mundos. Agora a gente vê quem dança no fim.", "close"]],
	},
	"lucas": {
		"prologo": [["", "Na Bahia, o Lucas Curumim canta na beira do mar desde pequeno.", "aberto"], ["", "Um dia chega o convite: quem atravessar os 36 mundos canta no palco mais alto de todos.", "aberto"], ["eu", "A maré tá cheia! Bora levar o som da Bahia pro mundo inteiro.", "close"]],
		"mundos": [
			[["eu", "Na mata, até os passarinhos entraram no refrão.", "close"], ["", "O Lucas pendura o violão nas costas e segue o cheiro de maresia.", "aberto"]],
			[["", "Na costa, o Lucas se sente em casa. Os pescadores pedem bis.", "aberto"], ["eu", "Valeu, galera! Mas o caminho sobe. Bora pras montanhas.", "close"]],
			[["eu", "Frio danado! Mas violão aquecido não desafina.", "close"], ["", "Do alto do vale dá para ver o deserto vermelho lá embaixo.", "aberto"]],
			[["", "No cânion, o Lucas encontra o Sanka afinando o violão. Os dois tocam juntos até o sol se pôr.", "aberto"], ["eu", "Som bom é som dividido. Agora, a cidade.", "close"]],
			[["", "Na cidade da noite, a voz do Lucas atravessa a chuva e as janelas se acendem.", "aberto"], ["eu", "Falta pouco pro palco mais alto. Só tem fogo no caminho.", "close"]],
		],
		"kelvin": [["", "Na ponte sobre o abismo, o Kelvin bate a coqueteleira no ritmo.", "aberto"], ["eu", "Kelvin! Depois da luta, toca um som comigo?", "close"]],
		"fudjango": [["", "No cume, o palco mais alto é uma pedra no meio dos raios. E o Fudjango está em cima dela.", "aberto"], ["eu", "Então o palco é aqui. Bora, gato, que a maré tá cheia!", "close"]],
	},
}

## O final de cada lutador, depois de vencer o Fudjango no Cume da Tempestade. O Sanka vai escrever.
## Exemplo: "sanka": [["", "texto do narrador", "aberto"], ["eu", "fala do Sanka", "close"]],
const FINAIS := {
}

const SEM_FINAL := [
	["", "O que o Fudjango guarda no Cume da Tempestade... essa parte da história ainda vai ser contada.", "aberto"],
	["", "CONTINUA...", "impacto"],
]

## falas dos adversários: [antes da luta, depois da luta, revanche]. As que começam igual a uma fala
## gravada (falas.gd) tocam a voz do lutador.
const FALA_CHEFE := {
	"macaco": ["Pega eu se puder! Ô mané, olha a banana!", "Tá bom, tá bom! Pode passar.", "Zoeira total! Você de novo? Agora eu não caio."],
	"pantera": ["Se piscar, perdeu. Comigo é rapidinho, querido.", "Gostei de você. Pode passar.", "Linda e perigosa! Desta vez eu não pisco."],
	"raposa": ["Esperta demais pra você! Força você tem. Esperteza... vamos ver.", "Tá bom, você ganhou essa. Mas eu volto.", "Olha o truque! Agora eu sei como você luta."],
	"jacare": ["Calma... vem cá. Eu tenho todo o tempo do mundo.", "Implacável... até hoje. Pode seguir.", "Eu espero, eu tenho tempo. E esperei você voltar."],
	"ze": ["Bora trabalhar! Quem entra aqui sem bater, sai em tábuas.", "Madeira boa é madeira que não racha. Você é madeira boa.", "Liga a motosserra! Afiei a corrente para você."],
	"jaguar": ["O rei da selva sou eu! Ajoelha, ou luta.", "Tem garra. A mata te respeita.", "Ajoelha, súdito! O rei quer revanche."],
	"lucas": ["Canta comigo! Quem passa aqui entra no ritmo.", "Que luta boa! Vai lá, a maré tá contigo.", "A maré tá cheia! Bora de novo."],
	"carneiro": ["Respira fundo, irmão. Paz... mas se quer passar, vai ter cabeçada.", "Boa vibe, irmão. Segue em paz.", "Paz, amor e pancada! De novo, irmão?"],
	"gaston": ["¡Dale, dale, arriba muchacho! Só passa quem me vencer!", "Trato é trato. Pode passar, muchacho!", "Rato pequeno, mordida grande! Agora de barriga cheia."],
	"milly": ["Dois passinhos pra lá, dois pra cá! Quem é que tá comigo?", "Dançou bonito! A pista é sua.", "Quem é que tá comigo? Agora com batida nova!"],
	"nikoloco": ["Bem-vindo ao meu barco! Quem entra aqui sai dentro da garrafa.", "Perdi, mas o barco continua navegando. Segue.", "Dentro da garrafa até o poder acabar! Agora é sério."],
	"fabio": ["Quando o vento chama, o oceano obedece! E hoje o vento está comigo.", "Vento bom. Você mereceu passar.", "Vem pegar onda comigo! Mas desta vez a onda é de fogo."],
	"puma": ["A caçada começou! Você é a minha presa.", "A caçadora foi caçada. Pode ir.", "Te achei! Eu nunca esqueço uma presa."],
	"leo": ["A alcateia tá olhando! Daqui ninguém passa.", "Tem coragem. A alcateia te deixa passar.", "Auuuuuu! A alcateia quer revanche."],
	"barolo": ["Allora! Mostre o que sabe, forasteiro!", "Magari! Você é digno. Pode seguir.", "Che casino! Você de novo? Allora, vamos!"],
	"sanka": ["Vem cá pra ver, neném, o que tem pra ser? Entra na frequência!", "Boa vibração! Segue a música.", "Espere! Vai pra onde? Vai pra onde? A revanche é agora."],
	"evilasio": ["Chegou o Rei da Resenha! Vem pra resenha, parceiro!", "Respeito, rei. O som é seu.", "Vem pra resenha! Desta vez o som tá mais alto."],
	"jurema": ["Dança comigo, meu bem! Quer passar? Primeiro dança.", "Dança bem e luta melhor! Pode ir.", "Arrasta o pé, gatinho! Mais uma dança."],
	"alexandre": ["O grande aqui sou eu, viu? Alô, garotinho!", "Tá bom, garotinho. Você é grande também.", "Vem cá, garotinho, vem! Agora é pra valer."],
	"mamacadela": ["Vem dançar, vem! A roda está aberta.", "Você tem ritmo! Pode seguir.", "Aumenta o grave aí! A roda abriu de novo."],
	"mathias": ["Fica parado que eu te pinto! Aí, brow!", "Essa luta deu um quadro bonito, brow. Pode seguir.", "Vou desenhar a sua alma, brow! Agora com mais tinta."],
	"touro": ["Vem, forasteiro! O chão vai tremer.", "Arretado! Pode passar.", "De novo? O chão ainda tá tremendo!"],
	"roqueiro": ["Rock and roll, bebê! Essa luta é o meu show!", "O show acabou! Vai lá e arrebenta!", "Aumenta o som! Segundo show da noite!"],
	"kelvin": ["Mistura, serve e faz a festa! E presta atenção: a cada gole, o meu poder volta inteiro.", "Acabou a garrafa... e você continua de pé. Pode subir.", "Um drinque pra você, por conta da casa!"],
	"fujango": ["Vem, cabra, vem! Chegou até aqui? Então vem, que eu não caio fácil!", "Arretado... Fazia tempo que ninguém me sentava no chão.", "Vem, cabra, vem!"],
}

const FALA_PADRAO := ["Quer passar? Então luta!", "Pode seguir.", "De novo? Então vem!"]

## respostas do lutador escolhido antes das lutas comuns
const RESPOSTAS := ["Eu cheguei até aqui. Não vou parar agora.", "Fala menos e luta mais.", "Se é esse o caminho, eu passo por ele.",
	"Já ouvi pior de gente maior.", "Então vamos resolver logo.", "Eu não vim passear.", "Depois a gente fica amigo. Agora, em guarda!"]


## mundo de fundo do começo da história de cada lutador (a casa dele)
const FUNDO_PROLOGO := {"sanka": "beco_neon", "kelvin": "beco_neon", "mathias": "beco_neon", "lucas": "praia_negra", "mamacadela": "cidade_barro",
	"carneiro": "recife_mare", "puma": "trilha_neblina", "nikoloco": "pier_por_do_sol", "fabio": "farol_ventania", "evilasio": "dunas_entardecer",
	"milly": "feira", "roqueiro": "porto_carga", "alexandre": "salinas", "touro": "arena_terra", "jurema": "oasis", "jacare": "pantano",
	"barolo": "ponte_pedra", "leo": "mosteiro_nuvens", "pantera": "cachoeira", "jaguar": "templo_mata", "ze": "raizes", "gaston": "estacao_trem",
	"macaco": "ruinas", "raposa": "ponte_cipo"}


static func fundo_prologo(eu: String) -> String:
	return String(FUNDO_PROLOGO.get(eu, StoryDB.WORLDS[0].arena))


static func historia(eu: String) -> Dictionary:
	return HISTORIAS.get(eu, HISTORIAS.get(Elenco.PADRAO, {}))


## começo da história do lutador escolhido
static func prologo(eu: String) -> Array:
	var q: Array = (historia(eu).get("prologo", []) as Array).duplicate()
	q.append(["", StoryDB.TITLE.to_upper() + ". Mundo 1: " + StoryDB.SAGAS[0] + ".", "impacto"])
	return q


## final do lutador (o Sanka escreve em FINAIS)
static func final(eu: String) -> Array:
	return (FINAIS.get(eu, SEM_FINAL) as Array).duplicate()


static func _fala(id: String, k: int) -> String:
	return String((FALA_CHEFE.get(id, FALA_PADRAO) as Array)[k])


## o adversário desta fase já apareceu numa fase anterior (com o mesmo lutador escolhido)?
static func revanche(i: int, eu: String) -> bool:
	var op := StoryDB.oponente(i, eu)
	for j in i:
		if StoryDB.oponente(j, eu) == op: return true
	return false


## quadros da cena de uma fase ("antes" ou "depois") para o lutador escolhido
static func quadros(i: int, momento: String, eu := "") -> Array:
	if eu == "": eu = StoryDB.player_id()
	var w: Dictionary = StoryDB.WORLDS[i]
	var op := StoryDB.oponente(i, eu)
	var h := historia(eu)
	var mundo := StoryDB.saga_of(i)
	var q := []
	if momento == "antes":
		if StoryDB.pos_in_saga(i) == 1 and i > 0:
			q.append(["", "MUNDO %d: %s" % [mundo + 1, String(StoryDB.SAGAS[mundo]).to_upper()], "impacto"])
		q.append(["", String(w.lugar), "aberto"])
		if i == StoryDB.PENULTIMO:
			q.append_array(h.get("kelvin", []))
			q.append(["boss", _fala(op, 0), "close"])
		elif i == StoryDB.CHEFAO_FASE:
			q.append_array(h.get("fudjango", []))
			q.append(["boss", _fala(op, 0), "impacto"])
		else:
			q.append(["boss", _fala(op, 2 if revanche(i, eu) else 0), "close"])
			q.append(["eu", RESPOSTAS[i % RESPOSTAS.size()], "impacto"])
		return q
	q.append(["boss", _fala(op, 1), "close"])
	if i == StoryDB.CHEFAO_FASE:
		q.append_array(final(eu))
	elif i == StoryDB.PENULTIMO:
		q.append(["", "Só falta um: o chefão final, no Cume da Tempestade.", "impacto"])
	elif StoryDB.last_of_saga(i):
		var ms: Array = h.get("mundos", [])
		if mundo < ms.size(): q.append_array(ms[mundo])
		q.append(["", "Próximo mundo: " + String(StoryDB.SAGAS[mini(mundo + 1, StoryDB.SAGAS.size() - 1)]) + ".", "impacto"])
	return q


## fala gravada que é igual ao texto do quadro ("" = não tem gravação dessa frase)
static func voz(id: String, txt: String) -> String:
	var t := txt.to_lower()
	var ps: Array = Falas.provoca(id)
	for k in ps.size():
		if t.begins_with(String(ps[k]).to_lower().replace("\n", " ").trim_suffix(".").trim_suffix("!")):
			return "provoca" if k == 0 else "provoca_%d" % (k + 1)
	var qs: Array = CharDB.get_char(id).get("win_quotes", [])
	for k in mini(qs.size(), 3):
		if t.begins_with(String(qs[k]).to_lower().trim_suffix(".").trim_suffix("!")):
			return "vitoria_%d" % (k + 2)
	return ""
