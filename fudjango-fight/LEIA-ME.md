# FUDJANGO FIGHT: O Desafio dos Guerreiros
Versão oficial: 5.10.69 (código 141), pacote Android `com.clandestino.fujangofight`, 25 lutadores (Curumim, Javali, Tatu Bala e Onça Negra estão guardados fora do jogo).
Versão de teste: 5.10.70-emocao-teste (código 144, supers e fatalities com emoção, corpo sem torcer), pacote `com.clandestino.fujangofight.teste`, nome na tela "Fudjango TESTE".

Jogo de luta para Android, 100% offline. O jogo em 2 celulares usa o mesmo Wi-Fi (rede local), sem internet,
por isso o APK tem a permissão de rede além da de vibração.

## Teste 5.10.70-emocao (2027-01-02) — supers e fatalities com emoção e corpo sem torcer (branch `fudjango-emocao`, ainda NÃO está na main)
Base: 5.10.69 (main d7851d7). Pedido do Sanka (02/01): arrumar partes e posturas tortas, também nos chutes e socos, e supers e fatalities com mais emoção realista.
- Pés (`PE_LONGE` em `_update_feet`): quando o corpo muda de lugar de repente, o pé acompanha (a perna saía esticada para o lado).
- Giros (`_gira`): o corpo vira de lado sem virar uma tira fina. Derrotado: de pé, cabeça baixa, respirando (antes tombado).
- Emoção pelo corpo (`sente`/`_emocao`): medo, raiva, dor, fôlego e grito. Os rostos não mudam.
- Fatality (`fatality_fx.gd`): olhar do adversário com o coração batendo, carga, avanço, quadro de impacto, fôlego e grito; letreiros não tapam o rosto.
- Supremos: quadro de impacto (`emocao_fx.gd`), coração, câmera lenta na última pancada, menos efeito tapando os corpos. Dano igual.
- Sons novos feitos por código: `em_coracao`, `em_grave`, `em_ar`.

## Versão 5.10.69 (2027-01-01) — nenhum braço torto, em nenhum movimento (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.67`. Testada como 5.10.69-bracos-teste (branch `fudjango-encaixes`); o Sanka disse "Sim" para a main.
- Cada braço é uma peça só, reta, que gira no ombro (`tools/make_bracos.py`, medidas em `tools/bracos_dados.py`); não existe mais cotovelo para entortar. Mãos, objetos e tecidos são os do desenho.
- Parado, andando, agachado, defendendo, pulando e apanhando: os dois braços ao lado do corpo. Soco: braço da frente esticado. Sanka segura o violão e Evilásio, o copo, como no desenho.
- Roupas: o tecido do desenho não é mais refeito (bermuda do Lucas inteira); só o canto da junta e o fundilho são completados no chute.
- Coluna reta em todos (limite `RETO_TRONCO`) e pulo com as pernas perto do desenho.
- Força igual; alcance dos socos e chutes igual, com o soco fraco de alguns um pouco mais longo (braço esticado).

### Base: teste 5.10.68-encaixes (2027-01-01) — braços e pernas inteiros e luz sem manchas (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.66`. Pedido do Sanka (01/01): análise dos corpos tortos e "Sim" para corrigir as
partes soltas e as manchas da luz numa versão de teste.
- Encaixes (`tools/make_encaixes.py` -> `assets/rigs/<id>_E<peça>.png` e a lista "encaixes" em `<id>.json`): peça com a junta redonda e
  completa, pintada com o tecido/pele do próprio desenho. Entra quando o membro gira (`_troca_encaixes`: coxa 26 graus, braço 24) e sai
  quando volta; parado, as pernas são o desenho original. Pernas: Fudjango, Barolo, Jaguar, Porco Aranha, Zé, Puma, Jurema, Lucas, Gaston,
  Macaco. Braços: Fábio, Nikoloco, Zé, Evilásio.
- Touro: o braço de trás quase não sai do lugar nos golpes (`bracos_desenho`), não tampa mais o rosto.
- Luz e sombra: as manchas vinham do contorno de cada peça (emendas dentro do corpo, e sem mipmap). Agora a luz usa o contorno borrado do
  desenho inteiro (`<arte>_vol.png`, `vol_tex` em sprite.gdshader) e acompanha o giro do membro. Vale para os 25.
- Rostos, vozes, dano, alcance e tempo dos golpes não mudaram. Teste novo: `tools/testes/_encaixes.tscn`.

## Versão 5.10.67 (2027-01-01) — sem o trailer antigo e sem os restos da apresentação antiga (a pedido do Sanka)
Pedido do Sanka em 01/01: "Tirar trailer antigo e apresentação antiga"; depois "Deixar apresentação nova" e
"Tirar os restos escondidos". Nenhum lutador, arte de lutador, voz, música ou golpe mudou.
- Saiu o trailer antigo do gato (`screens/trailer.gd`) e o botão TRAILER do menu: o menu fica com 8 opções (7 no navegador).
- Saíram também o registro da tela em `main.gd`, a claquete em `botao_neon.gd`, o ícone `assets/telas/ic_trailer.svg`
  e a entrada dele em `tools/make_telas.py`. A abertura dos superpoderes (`splash.gd`, 5.10.63) continua.
- A chave `trailer_seen` do progresso fica (não é mais usada), para o progresso salvo abrir igual.
- Restos escondidos que ninguém via mais, também tirados: a narração antiga da história (`screens/story_text.gd`, trocada
  pelas cenas de anime de `cena.gd`) com o teste `_toque_historia`, e a arte do menu antigo sem uso (`assets/telas/menu_fundo.jpg`
  e os 8 ícones `ic_*.svg`); `tools/make_telas.py` não gera mais esses arquivos.
- Testes: `_menu` agora confere 8 opções; `_toque_inicio` e `_memoria` não passam mais pelo trailer; `_telas` sem a narração.

## Versão 5.10.66 (2027-01-01) — corpo mais humano e realista: peso no movimento e luz e sombra (na main, a pedido do Sanka)

- Peso no movimento (`REALISTA`, `_peso` em scripts/fighter_model.gd): quando o corpo arranca, para ou gira, a cabeça e a mão livre vêm com um pouco de atraso e assentam (molas). Parado, o corpo continua firme. A mão que segura objeto (violão, rolo, cerveja, paleta) e a Mama não mudam.
- Luz e sombra (`volume` em shaders/sprite.gdshader, `VOLUME` 0,9): cada parte do corpo ganha luz de cima/esquerda e sombra azulada do outro lado, com um contorno de luz fraco; o rosto (osso da cabeça) quase não muda.
- Vale para os 25 lutadores; `SEM_REALISTA` desliga por lutador.
- Golpes, alcance, rostos e artes iguais. Testes iguais à 5.10.64 (etapa1 1323/0, parado 25/0); memória 175,7 -> 179,2 MB.
- Lutas automáticas, 96 por lutador: 5.10.64 33-62%, teste 39-65% (desvio 0,077 -> 0,063).

## Versão 5.10.65 (2027-01-01) — final de bônus de todos os 24 lutadores (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.64`. Testada como 5.10.64-final-teste (branch `fudjango-final-bonus`); o Sanka
disse "Mandar para a main" (01/01/2027).
Pedido do Sanka (26/12): quem vence a fase bônus ganha um final próprio, com plateia. Plano dos 24 finais aprovado em 28/12 ("Pode fazer");
depois "Fazer os próximos" (Lucas e Mathias) e, em 01/01/2027, "Fazer os outros 21".
Código em `scripts/final_bonus.gd`; chamada no fim da festa (`festa.gd`) e da chuva de cocos (`cocos.gd`), fase `bonus_final`.
- Sanka (roda): a plateia senta em volta; ele senta com o violão (arte `sanka_canta`) e toca `vitoria_5` ("Menina mulher... acarajé!").
- Lucas (show): luzes do palco acendem uma a uma; ele canta (`especial` e `vaca`) com o Sanka e o Porco Aranha; a plateia pula.
- Mathias (quadro): pinta a festa no cavalete, o portal leva o quadro e tudo fica colorido e ganha vida ("A ARTE GANHOU VIDA!").
- Os outros 21 (cena, dicionário `CENAS`): o lutador no meio, a plateia em volta e as artes dele já aprovadas (`assets/img/fx`),
  com as vozes dele (`especial` e `vitoria`; Mama Condessa `resposta`). Zé: monta um tablado (martelo); Gaston: pizza gigante;
  Léo: lua cheia e uivo; Barolo: mesa comprida com nhoque e pizza; Jaguar: plantas e tronco; Pantera: desfile com flashes e pirueta;
  Fábio: onda e voo de kite; Kelvin: balcão e martinis para a plateia; Nikoloco: barco pirata; Milly: mesa de DJ, vinis e globo;
  Mama Condessa: ringue e luvas; Evilásio: caixa de som e berimbau (música de capoeira); Jacaré: lago e mergulho; Macaco: bananas;
  Puma: corre em volta num raio de luz; Raposa: cartas e tudo some num truque; Carneiro: paz e plateia sentada meditando;
  Touro: feno nas costas e ferraduras; Jurema: forró com a plateia em pares; Porco Aranha: em cima do amplificador; Alexandre: brinde e "CHATGPT!".
- Na praia dos cocos (sem palco nem cavalete) o Lucas e o Mathias usam `CENAS_PRAIA` (fogueira e peixes; quadrinho e manchas de tinta).
- Um toque depois de 1,5 s pula. Só aparece quando o jogador vence o bônus (cocos: quebrou pelo menos metade). `"sem_final": true` desliga.
  Nenhum lutador novo; rostos, artes, vozes, golpes e músicas não mudaram.
- Testes: `tools/testes/_final_bonus.tscn` (FINAL_TESTE_RESULT ok=627 falhas=0: os 24 finais, pular, perder, praia); `_historia` 362 ok;
  `_cocos` 96 ok (igual à main). Vídeo: `... --write-movie final.avi --fixed-fps 30 tools/testes/_final_bonus.tscn -- --video=id1,id2`.
- APK oficial instala por cima da 5.10.64 sem perder o progresso (mesmo pacote, mesma chave, código maior).

## Versão 5.10.64 (2027-01-01) — braços e pernas retos nos golpes e gestos do corpo todo (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.63`. Testada como 5.10.53-bracos-teste e 5.10.61-gestos-teste; o Sanka
disse "Mandar para a main" (01/01). Pedidos dele de 28/12: "Corrija as partes tortas dos personagens, braço e pernas",
"Trabalhar nos chutes, rasteiras e socos" e "Todos personagens ter expressão, gesticulação no corpo todo".
Tudo em `scripts/fighter_model.gd`; rostos, artes, golpes, dano, alcance e tempo dos golpes não mudaram.
- Braços e pernas retos (`GOLPE_RETO`, `GOLPES_RETOS`): socando e chutando de pé, o quadril fica na altura em que a perna de
  apoio alcança o chão quase reta; o giro da pelve passa para o tronco em volta do mesmo ponto (a mão que bate fica no mesmo
  lugar; no chute a perna gira o mesmo tanto a mais); os pés acompanham o corpo que avança (`PASSO_GOLPE`).
- `CHUTE_ARCO`: a perna do chute sobe esticada, em arco (antes dobrava no meio do caminho).
- `BASE_ABERTA` / `ABERTA_MIN` 0,95: agachado, defesa baixa, rasteira e gancho de baixo abrem os pés em vez de dobrar o joelho de lado.
- Medida (teste novo `_bracos_mede`, `BRACOS_RESULT`: graus que o joelho dobra a mais que o desenho): socos 45 -> 16,
  perna que chuta 84 -> 21, rasteira 87 -> 27.
- Gestos (`GESTOS`, `SEM_GESTOS`, `_gestos`): andando braços/ombros/cabeça no passo; socos com a cabeça junto e a mão de trás
  no peito; chutes com os braços equilibrando; apanhando os braços abrem; pulo os braços sobem. Parado continua firme (corpo
  e cabeça parados): de vez em quando só as mãos fazem um gesto. A mão que segura objeto (cerveja, rolo, paleta, violão) e a
  Mama Condessa (de frente) não gesticulam com os braços. Vídeo: `tools/testes/_gestos_ver.tscn`.
- Testes iguais à 5.10.61 (etapa1 1323/0, parado 25/0, pescoço 25/0, combate, controles, iguais, duplas...). Lutas
  automáticas (96 por lutador): 28-66% -> 39-62%, desvio 0,073 -> 0,068.

## Versão 5.10.63 (2027-01-01) — abertura dos superpoderes (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.62`. Testada como 5.10.57-abertura-teste; o Sanka disse "Mandar para a main" (28/12).
Pedido do Sanka em 27/12 (a luta da abertura parecia turbo e robótica): em vez de lutar, cada lutador carrega e solta o
próprio poder. Feita antes como 5.10.40 na branch `fudjango-abertura-poderes` (nunca foi à main); trazida sem mudanças por
cima da 5.10.62 (a `splash.gd` da main não mudou desde a 5.10.36). Teste na branch `fudjango-abertura-poderes-5.10.57`.
- `screens/splash.gd` refeito: cada lutador entra em destaque com a arte original (sem esqueleto), carrega a energia, vira a
  forma de poder (`kit.tr`: nome, cor e arte) e solta o poder na direção da tela. 4,6 s cada, 8 por vez, 40 s no total; a vez
  seguinte mostra os próximos (guardado em `user://abertura.cfg`, separado do progresso). Um toque pula.
- O que voa de cada um: `scripts/poderes_abertura.gd`. Símbolos: `tools/make_poderes_abertura.py` (`assets/img/poder/`).
- Shaders `aura_lutador` e `energia_fundo`. A abertura não usa mais o mundo 3D: só 1 a 2 artes por lutador na memória.
- Teste `_abertura`: 3 voltas, os 24 aparecem com o nome do poder (138/0). `_menu` 80/0, `_toque_inicio` ok, `_telas` 208/0,
  `_combate` 150/0, `_historia` 232/0, `_correcoes` 139/0.
- APK de teste foi o 5.10.57-abertura-teste (código 140, pacote `.teste`).

## Versão 5.10.62 (2027-01-01) — Chuva de Cocos na praia, um bônus novo (na main, a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.61`. Pedido do Sanka (28/12): "Criar mais bônus, luta 8, outro
conceito"; ele escolheu "Chuva de cocos na praia", viu o APK 5.10.56-cocos-teste (branch `fudjango-cocos`) e disse "Mandar para a main".
- Os bônus se alternam. No caminho dos 36 mundos o bônus vem depois da 4ª fase de cada mundo: Festa da Banda depois das
  fases 4, 16 e 28, Chuva de Cocos depois das 10, 22 e 34 (`StoryDB.bonus_tipo`). No arcade: festa na 4ª, 12ª e 20ª luta,
  cocos na 8ª e 16ª (`bonus_tipo_arcade`). O mapa e o botão do fim da luta dizem qual bônus vem. O Torneio não mudou.
- `scripts/cocos.gd`: quatro coqueiros na praia (`recife_mare`); os cocos balançam no cacho e caem com um aviso amarelo no
  chão. Soco e chute quebram no ar (pulando pega os altos). Coco de ouro: 500 pontos e um pouco de energia. Coco podre
  (escuro, com moscas): deixar cair; quebrar tira 150. Coco na cabeça: TOINC (tonto meio segundo). 40 segundos, cada vez
  mais rápido. Nenhum lutador novo: o escolhido joga sozinho.
- Progresso novo: `bonus_cocos` e `cocos_recorde` (começam em 0; saves antigos carregam normal). Festas e carros salvos não mudam.
- Testes (sobre a 5.10.60): `_historia` 362/0, `_torneio` 147/0, `_convite` 4/0, `_cocos` 96/0 com 8 lutadores.
- Teste novo: `tools/testes/_cocos.tscn` (`COCOS_TESTE`, `CHARS=` escolhe lutadores). Vídeo: `tools/testes/_cocos_video.tscn -- --quem=leo --seg=50`.

## Versão 5.10.61 (2027-01-01) — peito do Fábio no chute baixo (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.60`. Tarefa "Acertar os corpos de três lutadores" (pedidos de 26/12).
O Sanka viu o APK de teste 5.10.56-corpos-teste (branch `fudjango-tres-corpos`) e disse "Mandar para a main". Junta por cima da 5.10.60.
- Conferido antes: a cabeça do Evilásio já fica firme (0,1° parado/andando, igual aos outros) e o corpo desenhado do Gaston
  caído desce só 1,4 cm (igual a todos; o 0,14 m era a mão e o joelho de trás, escondidos, como no Léo e no Kelvin).
- Fábio: no chute baixo o braço do "hang loose" sai do lugar e abria um buraco no peito. O corpo agora guarda a camisa
  (o próprio desenho da barriga) atrás da mão: `OVERRIDE["fabio"]["fundo_corpo"]` em `tools/make_rigs.py`; só
  `assets/rigs/fabio_Lbody.png` mudou (regenerar aqui muda os pesos das pernas, por isso só ele foi copiado).
  Parado, defesa, rosto, roupa, vozes e golpes iguais.
- Sobram: a beirinha do quadril (é o próprio short) e um pedaço da manga de trás por cima do ombro no chute baixo (braço).
- Testes por cima da 5.10.59 (a 5.10.60 só muda a tela de abertura do APK), main x nova iguais, sem falha: etapa1 1323/0,
  combate 150/0, poderes 350/0, formas 58/0, recuo 225/0, chefe ok, bonecos 0.
- Testes novos: `_tres_corpos` (giro da cabeça e quanto desce no chão, todos) e `_tres_ver` (fotos dentro da luta).

## Versão 5.10.60 (2027-01-01) — sem tela branca ao abrir no Android (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.59`. Testada antes como APK 5.10.56-sem-tela-branca-teste (branch `fudjango-sem-tela-branca`);
o Sanka testou no celular: "Sumiu, mandar para a main". Nenhum lutador, arte, voz, música ou golpe mudou; o código do jogo não mudou.
- Causa: com o celular no modo claro, a tela de abertura do próprio Android (ícone no meio, antes do logo do Godot) ficava BRANCA,
  porque o modelo Android do Godot 4.5.1 não dá cor a ela (Android 12+: aponta para uma imagem, que o sistema não aceita como cor;
  Android 7 a 11: usa o fundo do tema).
- Conserto: `tools/splash_escuro.py` troca esses 3 valores dentro do `resources.arsc` do APK exportado pela cor escura do boot splash
  (`boot_splash/bg_color`, #1A0A03). Só valores no lugar: pacote, versão, arquivos e alinhamento iguais; instala por cima sem perder nada.
  Roda no `fudjango-apk.yml` logo depois de exportar e antes de assinar.

## Versão 5.10.59 (2027-01-01) — Torneio contra todos, prêmio a cada 5 lutas (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.58`. Testada antes como 5.10.53 a 5.10.58-torneio-teste (branch `claude/project-thread-aktogj`).
- TORNEIO: agora é contra TODOS os lutadores selecionáveis (menos você e o seu auxiliar), em ordem sorteada,
  até a Semifinal e a Final (22 lutas com o elenco de hoje). Antes eram só 3 lutas. Sem o chefão Fudjango.
- A cada 5 vitórias (`TORNEIO_PREMIO_A_CADA` em fight.gd) a tela "PRÊMIO!" deixa escolher um prêmio só para a luta seguinte:
  "Vida extra" (leva 25% menos dano, `PREMIO_VIDA`), "Barra de poder cheia" (energia 100 no começo de cada round) ou
  "Golpes mais fortes" (+25% de dano, `PREMIO_FORCA`). O prêmio aparece no anúncio do round. Fighter: `premio_vida`, `premio_forca`.
  O Sanka recusou como bônus do Torneio o carro e depois os barris (código dos barris retirado).
- História e Arcade não mudaram (Festa da Banda a cada 4 lutas). Lutadores, golpes, vozes, músicas e o Fudjango não mudaram.
- Teste novo: `tools/testes/_torneio.tscn` (`TORNEIO_RESULT`).

## Versão 5.10.58 (2026-12-28) — Modo História RPG: "O Caminho dos 36 Mundos" (a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.57`. Junta por cima da 5.10.57 (fatality em cena de cinema, tela Personagens nova e Festa da Banda). O Sanka testou o APK 5.10.53-historia-teste (branch
`claude/project-thread-yy90hq`) e escolheu "Levar para a main".
Pedido do Sanka: modo história em mundos e fases, estilo RPG, contando a história de cada lutador, cada cenário com sua dificuldade.
Rascunho do mapa e de 3 histórias aprovado por ele antes de escrever o resto.
- 6 mundos com 6 fases cada, usando os 36 mundos realistas sem repetir: Mata Antiga, Costa dos Ventos, Picos Gelados,
  Areias Vermelhas, Cidade da Noite e Terra do Fogo. A 6ª fase de cada mundo tem o chefe do mundo; fase 35 é a
  semifinal com o Kelvin (recupera o poder a cada gole) e a 36 é o chefão Fudjango.
- Dificuldade por fase, nível 1 a 36: só a esperteza da CPU sobe (`StoryDB.nivel_ia`, 0.0 a 2.0, misturando os níveis
  da `AIBrain` com `AIBrain.nivel`). Força, vida e velocidade continuam iguais para todos. A dificuldade das Opções puxa
  um pouco para cima ou para baixo. Os níveis inteiros (0, 1, 2) ficaram iguais a antes no arcade, torneio e luta rápida.
- História de cada um dos 24 lutadores livres (`scripts/story_roteiro.gd`, `HISTORIAS`): começo, uma cena no fim dos
  mundos 1 a 5, antes do Kelvin e antes do Fudjango. O começo abre na primeira vez com cada lutador (`rpg_prologos`)
  e pode ser revisto no mapa. **O final fica para o Sanka escrever** em `Roteiro.FINAIS`; sem ele aparece "Continua...".
- Se o jogador escolher o adversário de uma fase, entra a reserva daquela fase (`reserva`).
- Progresso: chave nova `rpg_fases` (fases vencidas, em ordem). Save antigo começa com o mesmo número de lutas que já
  tinha vencido nas 3 sagas antigas; as chaves antigas (`story_chapter_cleared`, `saga3_cleared`) ficam guardadas.
- As 3 sagas antigas (Sino Sagrado, Liga dos Bichos, Torneio Mundial) saíram do mapa; as falas dos chefes foram
  aproveitadas em `Roteiro.FALA_CHEFE`. Fase bônus (Festa da Banda) continua depois da 4ª luta de cada mundo (`BONUS_A_CADA`).
- Testes: `_historia` 332/0 (novo conteúdo), `_cena` 10.188/0 (todas as fases para os 24 lutadores), `_barman` 80/0,
  `_etapa1` 1.323/0, `_telas` 208/0, `_convite` 4/0, `_chefe` ok, `_toque_historia` ok.
  Teste novo com tela: `tools/testes/_mapa_rpg.tscn` (fotos do mapa e do começo da história).
- APK de teste: preset "Android TESTE", código 131, pacote `.teste`, 166 MB, chave de teste.


## Versão 5.10.57 (2026-12-28) — fatality evoluídos (a pedido do Sanka)
Pedido do Sanka na lista de tarefas: "Evoluir os fatality"; testado como 5.10.55-fatality-teste e ele escolheu "Levar para a main". Versão de segurança: a 5.10.56 (main 253f000, tela Personagens); a cena foi feita sobre a 5.10.53 (932fb5d); cópia dos
arquivos de antes em `fudjango-backup/fatality-antes/` (pasta do projeto).
- O golpe final virou uma cena (`scripts/fatality_fx.gd`, FatalityFX): faixas pretas de cinema, tela escurece, câmera
  própria (fecha no vencedor, abre na pancada, segue o adversário), carga de energia na cor do lutador com o nome do
  golpe na tela, pancada em câmera lenta (Engine.time_scale 0,3 por 0,5 s; volta sozinho, também se a luta fechar).
- Cada lutador tem o seu objeto e som (`Fatalities.LISTA`: prop, uso, som, fx2, garras, portal): Mathias puxa o
  adversário para dentro de um quadro com portal de tinta; Kelvin para dentro da taça de martíni; Barolo na panela;
  Milly no disco; Raposa na carta; Léo com a lua cheia atrás; Lucas com o farol; Fábio com a onda; Zé com a marreta
  caindo; Macaco com o cacho de bananas; Jacaré cai do céu; Gaston com a pizza gigante; Mama Condessa com a luva;
  Fudjango com sete garradas; os outros com o objeto deles atrás (caixa de som, guitarra, sanfona, montanha...).
- Finais melhorados: explode (fica branco, incha e estoura em brilho), launch (sai girando e vira estrelinha no céu),
  crush (achata, quica, estrelinhas de tontura), vanish (redemoinho, ou para dentro do objeto).
- Sem sangue: tudo em efeito de desenho animado. Nomes, tipos, vozes e o auxiliar no fatality continuam iguais.
  O fatality do Sanka (Boas Vibrações, com o canto dele) não mudou.
- Teste novo: `tools/testes/_fatal_cena.tscn` (CHARS=ids; `FATAL_CENA_RESULT`). Vídeo: `tools/testes/_fatal_video.tscn`.
## Versão 5.10.56 (2026-12-28) — tela Personagens nova (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.55`. Pedido do Sanka: "Evoluir aba de apresentação"; escolheu "Fazer as 4",
testou o APK 5.10.54-personagens-teste (código 136, pacote .teste) e disse "Levar para a main". Junta por cima da 5.10.55.
Só muda `scripts/screens/gallery.gd`. Lutadores, rostos, artes, vozes e golpes não mudaram.
- Fundo com o mundo do lutador (o primeiro mundo da história em que ele é o chefe), trocando suave e andando devagar.
- Botões neon iguais aos do menu: VOLTAR no alto, CORPO/ROSTO/ROUPA/BOTAS num botão só, + e −, GOLPES ON/OFF.
- Faixa de retratos dos 25 embaixo: tocar escolhe, arrastar rola; as setas continuam nas pontas.
- Entrada animada: clarão, lutador crescendo na plataforma, nome, título, mundo e bordão deslizando, e a fala de entrada dele.
- Informações em 3 abas: HISTÓRIA, ESTILO (com o tipo de lutador) e GOLPES.
- Se a tela "poderes" (`scripts/screens/vitrine.gd`, outra tarefa) existir, aparece o botão VER PODERES.
- Testes: `tools/testes/_galeria.tscn` (com tela; `GALERIA_RESULT`, FOTOS=pasta IDS=ids ABA=n guarda fotos) e
  `_galeria_video.tscn` (com `--write-movie`).

## Versão 5.10.55 (2026-12-28) — Festa da Banda no lugar do bônus do carro (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.54`. Plano aprovado por ele ("Pode fazer"); Porco Aranha de vocalista (pedido dele).
Testada antes como 5.10.52-festa-teste (branch `fudjango-festa`); ele disse "Mandar para a main". Junta por cima da 5.10.54 (ritmo e direcional novo).
- Fase bônus (história e arcade, a cada 4 lutas): palco no Bar Clandestino (`beco_neon`). Banda de figurantes: Sanka (violão),
  Lucas (microfone), Porco Aranha (vocalista, no meio), Mama Condessa (dança) e Milly (DJ); o Mathias pinta um quadro à esquerda.
  Quem o jogador escolheu não aparece repetido na banda. Ninguém novo foi criado; rostos, artes, vozes e golpes não mudaram.
- Tocar junto: 24 notas no tempo da `music_brasil` (136 batidas por minuto, medida na gravação). SOCO (A/B) na linha de cima,
  CHUTE (X/Y) na de baixo. Na hora do ritmo só esses botões aparecem. Cada acerto pinta o retrato do jogador no quadro.
- A sombra: o retrato escurece e a sombra do jogador sai do quadro (o mesmo lutador, todo escuro: `FighterModel.sombra`), com os
  mesmos golpes e a mesma força. Um round de 45 s. O ritmo vira energia para a luta. Resultado: pontos do ritmo + vitória.
- Progresso: `bonus_festas` e `festa_recorde` novos; `bonus_carros` salvo não muda. Código em `scripts/festa.gd`.
- O bônus do carro continua no código (fight.gd) e roda com `"bonus_tipo": "carro"` (usado no teste `_historia`).
- Testes: `_historia` 232 ok (antes 202; 30 conferências novas da festa com Léo, Sanka e Mathias). Os outros 11 iguais à main
  (`_toque_historia` já falhava na main). Vídeo: `tools/testes/_festa_video.tscn` (`--write-movie`).
- APK de TESTE 5.10.52-festa-teste: código 126, pacote `.teste`, chave de teste nova (cert 7532da5a…9d98). A oficial instala por cima da 5.10.54.

## Versão 5.10.54 (2026-12-28) — direcional de andar para frente e para trás (a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.53`. Pedido do Sanka: "Ajustar stick de andar pra frente pra trás";
testou o APK 5.10.52-stick-teste e escolheu "Levar para a main".
- Andar tem preferência no direcional de toque: pular e agachar só com o dedo claramente para cima/baixo (o dedo que escorrega
  andando não pula nem agacha); trocar de frente para trás pede arrasto curto; o dedo tremendo não vira corrida nem recuo.
- Corrida, recuo, pulo na diagonal, comandos dos poderes, golpes, lutadores, artes e vozes não mudaram.
- Código: `TouchControls.read_dir()` e os números ALCANCE, X_ENTRA, X_SOLTA, V_MIN, V_DIAG. Teste: `tools/testes/_stick_andar.tscn`.

## Versão 5.10.53 (2026-12-28) — ritmo dos golpes para perto de 50-50 (a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.52`. Pedido do Sanka (27/12): força e defesa iguais para
todos e "Golpes lentos mais rápidos"; depois "Fazer o ajuste" na 5.10.47 e "Enviar para a main".
- `Fighter.RITMO` multiplica a preparação e a volta dos golpes e dos poderes (não o supremo): os lentos ficam até 30% mais
  rápidos (Evilásio 0,70, Carneiro 0,755, Fábio 0,775) e os que mais venciam um pouco mais lentos (Kelvin 1,106, Léo 1,069,
  Sanka e Nikoloco 1,03). Dano, defesa, vida, velocidade e recarga continuam iguais para todos.
- Lutas automáticas (24 escolhíveis, nível 2, Vila do Sertão, 2208 por versão): 5.10.47 24-85% (Kelvin 85%) -> 36-64%;
  por cima da 5.10.49: 34-61%. As 5.10.50 a 5.10.52 (poderes próprios de 9 lutadores) entraram depois da medição.
- `_iguais` agora confere o tempo de cada golpe com o RITMO do lutador (desde a 5.10.53); `_lucas` pula sobre a onda no tempo do ritmo dele.

## Versão 5.10.52 (2026-12-28) — Touro, Carneiro e Porco Aranha com poderes próprios (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.51`. Com estes três, os 24 lutadores selecionáveis têm 5 poderes de comando e 2 supremos próprios (o Fudjango chefe fica como estava).
Mesma regra da 5.10.51: fichas no lugar dos `pd_*`; poderes e supremos de sempre, rosto, arte, roupa, voz e dano não mudaram.
- Artes e sons: `tools/make_fx_grupo7.py`. Kits: `tools/ficha_kit.py`. Teste: `_grupo_poderes` (QUEM=<id>).
- CPU x CPU, 48 lutas cada: Touro 25, Porco Aranha 17, Carneiro 13 (o mais fraco; entra no reajuste geral).
- Wi-Fi: `PROTO` 15, os dois celulares precisam desta versão.

## Versão 5.10.51 (2026-12-28) — Raposa, Jacaré e Macaco com poderes próprios (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.50`.
Mesma regra da 5.10.50: fichas no lugar dos `pd_*`; poderes e supremos de sempre, rosto, arte, roupa, voz e dano não mudaram.
- Artes e sons: `tools/make_fx_grupo6.py`. Kits: `tools/ficha_kit.py`. Teste: `_grupo_poderes` (QUEM=<id>).
- CPU x CPU, 48 lutas cada: Jacaré 30, Raposa 27, Macaco 22.
- Wi-Fi: `PROTO` 14, os dois celulares precisam desta versão.

## Versão 5.10.50 (2026-12-28) — Jaguar, Pantera e Puma com poderes próprios (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.49`.
Mesma regra da 5.10.49: fichas no lugar dos `pd_*`; poderes e supremos de sempre, rosto, arte, roupa, voz e dano não mudaram.
- Artes e sons: `tools/make_fx_grupo5.py`. Kits: `tools/ficha_kit.py`. Teste: `_grupo_poderes` (QUEM=<id>).
- CPU x CPU, 48 lutas cada: Puma 30, Pantera 21, Jaguar 17 (as duas últimas já com golpes mais rápidos primeiro).
- Wi-Fi: `PROTO` 13, os dois celulares precisam desta versão.

## Versão 5.10.49 (2026-12-28) — Zé, Jurema e Léo com poderes próprios; ajuste de Fábio e Barolo (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.48`.
Mesma regra da 5.10.48: fichas no lugar dos `pd_*`; poderes e supremos de sempre, rosto, arte, roupa, voz e dano não mudaram.
- Artes e sons: `tools/make_fx_grupo4.py`. Kits: `tools/ficha_kit.py`. Teste: `_grupo_poderes` (QUEM=<id>).
- Ajuste só nas escolhas da CPU (`cpu_cmds`: golpes mais rápidos primeiro). CPU x CPU, 48 lutas cada: Jurema 31, Zé 27, Léo 26, Barolo 22 (antes 16),
  Fábio 19 (antes 14), Evilásio 14 (não mudou, então as escolhas dele continuam as da 5.10.48).
- Wi-Fi: `PROTO` 12, os dois celulares precisam desta versão.

## Versão 5.10.48 (2026-12-28) — Mathias, Gaston, Nikoloco, Mama Condessa, Evilásio e Fábio com poderes próprios (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.47`. Nestes seis, os 5 poderes de comando e os 2 supremos `pd_*` dão lugar aos da ficha de cada um; os outros 12
ficam como na 5.10.47. Poderes e supremos de sempre, rosto, arte, roupa e voz não mudaram. Mesmo dano de todos.
- Fichas em `scripts/fichas/`; nomes, comandos e escolhas da CPU em `tools/ficha_kit.py` (rodar depois de `tools/poderes_todos.py`, se ele for usado).
- Artes e sons: `tools/make_fx_grupo2.py` e `tools/make_fx_grupo3.py`. Teste: `_grupo_poderes` (QUEM=<id>).
- CPU x CPU (48 lutas cada): Nikoloco 30, Mama Condessa 21, Gaston 20, Mathias 17, Fábio 14, Evilásio 14.
- Wi-Fi: `PROTO` 11, os dois celulares precisam desta versão.

## Versão 5.10.47 (2026-12-28) — os outros 18 lutadores com 5 poderes e 3 supremos, e botões de poder na tela (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.46`. Lista aprovada pelo Sanka em 27/12 ("Pode fazer"); testada antes como
5.10.45-poderes-teste (branch `fudjango-poderes-todos`). Rostos, artes, vozes, músicas e golpes antigos não mudaram; o Fudjango (chefão)
ficou como estava. Lucas, Barolo e Alexandre continuam com os da 5.10.46 (fichas).
- Zé, Gaston, Léo, Jaguar, Pantera, Fábio, Nikoloco, Mama Condessa, Evilásio, Jacaré, Macaco, Puma, Raposa, Carneiro, Touro, Jurema,
  Porco Aranha e Mathias, com os mesmos botões do Sanka e da Milly: ↓↘→ + SP poder à distância (fura a defesa comum); ↓↙← + SP objeto
  que vai e volta (2 acertos); →→ + SP avanço; ↓↓ + SP tremor no chão (quem está no ar escapa); ←→ + SP aparece atrás. → + ULT sequência
  de golpes com o objeto do lutador e chuva no fim (cena `pd_seq`); ← + ULT objeto gigante cai em cima (cena `pd_cai`). ULT de sempre igual.
- Mesmos tempos e mesmo dano para todos (os da Milly; `DANO_PODER` e `DANO_SUPER`). Muda o tema: cores, formas, objetos e sons.
- Fonte única: `tools/poderes_todos.py` (gera `scripts/todos_temas.gd`, o kit de cada um e as tabelas em fighter.gd, char_db.gd e
  powers.gd). Artes: `tools/make_fx_todos.py` (38 `pd_*.png`). Desenho, poses e cenas: `scripts/todos_fx.gd`. Só sons que já existiam.
- **Botões de poder na tela** (pedido do Sanka, 28/12): quem tem os 5 poderes de comando (os 24 escolhíveis) ganha uma coluna de 5
  botões com os nomes, à esquerda, acima do direcional. Um toque solta o poder sem fazer o movimento (o movimento continua valendo);
  cinza quando falta energia. Só na tela inteira (no Versus de dois na mesma tela não aparece). `FInput.poder`, `_le_poder` (fight.gd),
  `set_poderes` e `_desenha_poderes` (touch_controls.gd). Wi-Fi: o poder escolhido vai junto na rede; `PROTO` 10.
- Testes novos: `_todos_poderes` (CHARS, VS) e `_botoes_poder` (FOTO=arquivo.png tira foto da tela).

## Versão 5.10.46 (2026-12-27) — Lucas Curumim, Barolo e Alexandre com 5 poderes e 3 supremos (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.45`.
Lista aprovada pelo Sanka. Os poderes e supremos de sempre continuam; rosto, arte, roupa e voz não mudaram. Mesmo dano de todos.
- Os poderes novos são fichas: `scripts/fichas/<id>.gd` (CMDS = poderes, CENAS = supremos), lidas por `scripts/comando_fx.gd`. Para outro lutador: criar a ficha, pôr em `FICHAS` e escrever `spc`, `cmds`, `cpu_cmds` e `ults` no kit dele.
- Artes e sons em `tools/make_fx_grupo1.py`. Teste: `_grupo_poderes` (QUEM=<id>).
- CPU x CPU: Lucas 23 de 48, Alexandre 22 de 48, Barolo 16 de 48.
- Wi-Fi: `PROTO` 9, os dois celulares precisam desta versão.

## Versão 5.10.45 (2026-12-27) — Milly com 5 poderes e 3 supremos de DJ (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.44`. Lista aprovada pelo Sanka, com o Kelvin de modelo. Rosto, arte, voz e golpes antigos da Milly não mudaram.
- Poderes: ↓↘→ + SP Agulha Certeira ("fura": passa pela defesa comum); ↓↙← + SP Scratch Duplo; →→ + SP Patins de Vinil;
  ↓↓ + SP Grave no Chão (quem está no ar escapa); ←→ + SP Troca de Faixa (aparece atrás do adversário).
- Supremos: ULT Baile da Milly (como antes); → + ULT Pista de Dança; ← + ULT Drop Final. Mesmo dano de todos.
- Código em `scripts/milly_fx.gd`, artes e sons em `tools/make_fx_milly.py`. `scripts/poderes_fx.gd` liga cada lutador novo ao arquivo dele.
- Teste: `_milly_poderes`. CPU x CPU: Milly venceu 21 de 48.

## Versão 5.10.44 (2026-12-27) — Sanka de música, Kelvin novo e história em anime (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.43`. Entram as três partes abaixo (Sanka, Kelvin/história e falas do Evilásio).
- Visual do Sanka: luta sempre de turbante (retrato também); cabelo solto só nos supremos (`arte_super` no kit, `_update_arte_super`) e no
  Modo Boas Vibrações. Só trocou qual arte dele aparece em cada momento: nada foi repintado. `sanka.png` = turbante, `sanka_4.png` = dreads.
  Corpo do mesmo tamanho nas duas artes. Teste: `_sanka_visual`.
- Rede: `Net.PROTO` 7. Os dois celulares precisam da mesma versão.

### Sanka com 5 poderes e 3 supremos de música
Pedido do Sanka, com o Kelvin de modelo. Junta a main 5.10.41, o Kelvin novo (`fudjango-kelvin-coqueteleira`) e o auxiliar
escolhido (`dupla-escolhida`). Rosto, artes, vozes e os golpes antigos do Sanka não mudaram.
- Poderes: ↓↘→ + SP Cordas Cortantes; ↓↙← + SP Batida em Loop; →→ + SP Solo de Joelhos; ↓↓ + SP Fora do Ritmo (lento por 2,6 s);
  ←→ + SP Rebobina (puxa e dá a violada). Golpe, pose, desenho e som em `scripts/sanka_fx.gd`; artes e sons em `tools/make_fx_sanka.py`.
- Supremos: ULT Super Disco da Destruição; → + ULT Gravando! (usa o poder e o efeito do próprio adversário); ← + ULT Banda de Um Homem Só.
- Kit para os próximos lutadores: "cmds" {meia, volta, frente, baixo, tras}, "cpu_cmds" {perto, meio, longe} e "ults" {frente, tras}.
  "partes" em `Fighter.SPC` divide o dano para a soma dar `DANO_PODER` (corrige também os poderes do Kelvin, que somavam mais ao juntar com a 5.10.41).
- Regra nova: ninguém é parceiro fixo do Sanka; entra o auxiliar escolhido. Só O Farol (supremo e fatality do Lucas) é sempre Lucas + Sanka
  (`Apoio.FAROL_COM`). Sugestão de auxiliar do Sanka: Lucas.
- Teste: `_sanka_poderes`. CPU x CPU: Sanka venceu 54 de 96.

### Kelvin novo, Coqueteleira Gigante e história em cenas de anime

- **Kelvin, arte nova** (três vistas do Sanka; entra a de frente, `tools/kelvin_novo.py`): esqueleto refeito, braços soltos, postura da
  arte, tênis e altura 2,02 (antes 1,85; o Mathias tem 1,76). Força, alcance e golpes não mudaram.
- **Supremo do Kelvin: Coqueteleira Gigante** (cena `drinque_gigante`, `_drinque_*` em fight.gd): bebe a garrafa, quebra na cabeça, fica
  fortão, espreme o adversário na coqueteleira, gira, bate e serve na taça em pose de praia. Dano igual ao supremo de todos (330 de base).
- **Recarga de fúria do Kelvin** (segurar TRF): bebe da garrafa. Peças em `tools/make_fx_kelvin.py`.
- **Penúltimo chefão da história: Kelvin** (semifinal do Torneio Mundial, `StoryDB.PENULTIMO`). Com a barra baixa toma um gole e enche o
  poder; um golpe interrompe; espera 12 s entre goles. O progresso salvo não muda (o capítulo é o mesmo).
- **História em cenas de anime** (`scripts/screens/cena.gd`, roteiro em `scripts/story_roteiro.gd`): cena antes e depois de cada uma das 36
  lutas. Roteiro próprio: abertura, Saga 1, Bar Clandestino, castelo, semifinal e chefão; os outros usam os textos antigos em quadros.
- Testes: `_barman` e `_cena`. Inclui as falas novas do Evilásio (abaixo).

#### Kelvin: 5 poderes de comando e 3 supremos
- Os 4 especiais antigos continuam nos mesmos botões. Novos (kit "cmds", `_comando_extra` e `_kv_update` em fighter.gd):
  ↓↘→ + SP Drink Flamejante; ↓↙← + SP Tornado de Coqueteleira; →→ + SP Escorregão do Balcão; ↓↓ + SP Chuva de Gelo (adversário anda a
  55% por 2,6 s); ←→ + SP Malabarismo Mortal. O botão SP mostra o nome na hora.
- Supremos (kit "ults", mesmo dano de 330): ULT = O Último Drink da Casa; → + ULT = Super Coqueteleira Humana; ← + ULT = Drinque da Casa
  (a cena da taça de martini). O especial → + SP continua "Coqueteleira Humana".
- Desenho, som e câmera em `scripts/barman_fx.gd`; artes e sons em `tools/make_fx_kelvin2.py`. Os outros lutadores não mudaram.
- Rede: o estado do lutador ganhou 2 campos no fim (`super_var`, `gelado_t`); os dois celulares devem usar a mesma versão.
- CPU x CPU: Kelvin venceu 32 de 92 (antes dos poderes, 34 de 92). Teste: `_kelvin_poderes`.

### Falas de golpe do Evilásio

- A pedido do Sanka, sai "Me chama de Evilásio Madeira!" e entram "Me chama de Evilásio, Evilazinho!" (`evilasio_golpe.ogg`) e
  "Chama de Evilásio, Evilazinho!" (`evilasio_golpe_2.ogg`), na mesma voz. "Aumenta!" e as outras falas não mudaram.

## Versão 5.10.43 (2026-12-27) — convite do Wi-Fi com o link da versão certa
Versão de segurança: branch `backup-fudjango-5.10.42`. Só `scripts/screens/online.gd` mudou no jogo.
- O convite baixava sempre a 5.9.13 (branch `fudjango-apk`, parada em 22/12) e a sala não conectava. Agora o link é o da
  versão instalada no celular de quem convida (`link_do_jogo`), publicada pelo fluxo do APK.
- Saiu do convite o link do Windows: o pronto também é o da 5.9.13 e não conectaria. Volta quando houver Windows na mesma versão.
- `config/version` (project.godot) e `version/name` (export_presets.cfg) têm que ser iguais. Teste: `_convite` (`CONVITE_RESULT`).

## Versão 5.10.42 (2026-12-27) — auxiliar escolhido, socorro e fatality em dupla (na main, a pedido do Sanka)
Pedido do Sanka. Versão de segurança: branch `backup-fudjango-5.10.41`. Nenhum rosto, arte, voz ou golpe mudou.
- Auxiliar escolhido (`select.gd`, `online.gd`, `Apoio.resolve`): segundo passo depois do lutador, em todos os modos. A dupla
  oficial vem como sugestão e cada lutador lembra o último auxiliar (`progress.duplas`). Ele entra nos especiais e no supremo.
  O Fudjango não pode ser auxiliar e luta sozinho. No arcade e no torneio o auxiliar sai da lista de adversários; na história
  entra um reserva. O supremo Dança em Grupo (Mama Condessa) continua só com os dançarinos.
- Socorro (`_socorro_tick`): abaixo de 25% da vida o auxiliar entra sozinho e dá meia barra, uma vez por luta, para os dois lados.
- Fatality em dupla (`_fatal_dupla_*`): o auxiliar bate, segura o adversário, bate junto no golpe final e comemora. No do Sanka ele dança.
  O Wi-Fi continua sem fatality, como antes.
- Supremos iguais: o dano já ficou igual na 5.10.41 (`DANO_SUPER`); aqui o do Mathias também deixou de roubar energia (a cena da alma
  ficou). Cada um mantém nome, efeito e final próprios.
- Rede: `Net.PROTO` 6. Os dois celulares precisam da mesma versão.
- Testes novos: `_dupla_escolhida` (`DUPLA_RESULT`) e `_supers` (`SUPERS_RESULT`).
## Versão 5.10.41 (2026-12-27) — todos iguais, quebra de guarda e combo aéreo (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.40`. Testada antes como 5.10.36, 37 e 39-teste (branch `fudjango-etapa2-padrao`).
- Iguais para todos: vida, andar, correr, investida, dano, preparo e recuperação dos golpes normais, turbo (+20% de dano e
  +15% de velocidade). Dano sai de `Fighter.ATK`, `DANO_PODER` (90) e `DANO_SUPER` (330); vários acertos dividem o total.
  "speed" e "power" da ficha agora só mudam o jeito do boneco se mexer. Continua próprio de cada um: golpes, alcance,
  poderes, altura do pulo, armadura e contra-golpe do estilo. O chefão Fudjango segue como na main 5.10.38.
- Quebra de guarda (`GUARDA_*`): defender gasta a guarda; três pesados seguidos quebram e deixam tonto 0,9 s.
  Depois da quebra o lutador leva no máximo 6 golpes (`QUEBRA_GOLPES`) e cai, para poder se levantar.
- Combo aéreo: ↓ + B lança; pulo na hora sobe atrás; até 3 golpes no ar. O computador também usa.
- Vieram do teste antigo `fudjango-teste-5.10.33`; o chefão e a postura de lá NÃO entraram aqui.
- Recarga PADRÃO (pedido do Sanka, 27/12): a energia ganha lutando enche a 50% para TODOS (`Fighter.RECARGA`), sem exceção.
  O ajuste individual de alcance e recarga de 9 lutadores (5.10.37-teste) foi retirado por inteiro.
- Testes novos: `_iguais`, `_forca`, `_combo_ar`, `_ver_ar`, `_equilibrio`.

## Versão 5.10.40 (2026-12-27) — artes novas do Sanka Brunelli (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.39`. Testada antes na branch `fudjango-sanka-visual`. Nenhum outro lutador mudou.
- As quatro artes que ele mandou em 27/12 no lugar das antigas: normal = dreads (1000369607), golpe especial = dreads mais
  compridos (610), super = dreads até o chão (611), Modo Boas Vibrações = turbante (606). Recorte: `tools/sanka_artes_novas.py`.
- Nada repintado no rosto, cabelo, roupa ou violão. Os dreads que caem atrás das pernas são uma peça própria (`tools/sanka_dreads.py`).
- Retrato novo. Golpes, força, vozes, altura e desenho do fatality não mudaram. As pernas já vêm compridas: não rodar `pernas_sanka.py`.
- Testes: `_forca_sanka` igual à main, `_formas` 58/0, `_fatal_sanka` 10/0, `_chao --so=sanka` sem afundar.

## Versão 5.10.39 (2026-12-27) — parado firme (na main, a pedido do Sanka)
Etapa 1 da ficha nova do Sanka. Versão de segurança: branch `backup-fudjango-5.10.38`. Testada antes nas branches
`fudjango-parado-v2` e `fudjango-parado-main`. Só `scripts/fighter_model.gd` mudou no jogo; golpes, força, vozes, rostos e artes iguais.
- `PARADO_FIRME`: parado (e na apresentação) o corpo não estica, não encolhe e não entorta mais (antes a escala
  ia e voltava 1,4% e a cabeça subia e descia ~1,5 cm sem parar). Todos os 25 ficam parados como o Léo: 0,0 cm.
  A forma de prancha do Fábio continua no ar, mas sem a onda quando está parada. `false` volta o parado antigo.
- Coluna e pescoço do Léo: ficam como entraram na 5.10.35 (`pescoco_reto`); esta versão não mexe neles.
- Testes: 30 iguais à 5.10.37; 600 lutas automáticas sobre a 5.10.35: acerto 69,1% -> 69,5%.
- Testes novos: `tools/testes/_parado.tscn` (`PARADO_RESULT`; CHARS escolhe lutadores) e `tools/testes/_parado_ver.tscn`
  (vídeo com tela: MODO=parado ou golpes).

## Versão 5.10.38 (2026-12-27) — macacos na selva, ponte do Abismo, frestas e Barolo caído (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.37`. Testada antes na branch `fudjango-macacos-frestas`. Rostos, vozes, golpes e músicas não mudam.
- Macacos de verdade no fundo dos 6 mundos da selva (Ruínas, Cachoeira, Ponte de Cipó, Pântano, Raízes, Templo):
  2 a 4 por mundo, dos lados e atrás da luta; sentam, coçam a cabeça, comem, andam de quatro e pulam com golpe forte.
  São figurantes do cenário, não lutadores. Folha de 8 quadros feita no Blender (`tools/realista/macaco.py`,
  `assets/mundos/macaco.png`); código em `scripts/arena.gd` (`MACACOS`, `_macacos`, `_update_macacos`).
  No gráfico leve ficam no máximo 2.
- Ponte sobre o Abismo: além da ponte reta até o portal (que sumia no horizonte), uma ponte alta de pedra em arcos
  cruza o abismo de um lado ao outro, com lampiões (`_ponte_alta` em `tools/realista/mundos.py`; fundo novo
  `assets/mundos/ponte_abismo_far.jpg`).
- Alexandre e Fábio: o corpo guarda o desenho do short no alto das coxas até o gancho (`preencher` em
  `tools/make_rigs.py`), e no chute não abre mais a fresta do fundo entre a camisa e a coxa. Só mudaram
  `alexandre_Lbody.png`, `fabio_Lbody.png`, `fabio_Lbody_w.png` e `fabio.json`. No Fábio ainda sobra uma
  beirinha do lado do quadril no chute baixo (fora do desenho: precisaria pintar roupa nova).
- Barolo caído: o rolo de massa é do tronco e deixava o corpo apoiado nele, no ar. Agora o rolo afunda um pouco
  e o Barolo deita no chão, com o rolo ainda aparecendo (POSTURA `deitado_sobre_objeto`, `_atras_do_tronco` em
  `scripts/fighter_model.gd`).

## Versão 5.10.37 (2026-12-27) — escolha sem rolar a tela e chefão sem as 7 recargas (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.36`. Testada antes na branch `fudjango-escolha-chefe` (APK de teste 5.10.35-escolha-teste).
Nenhum lutador, arte, voz ou golpe mudou.
- Escolha de lutador e de mundo SEM ROLAR a tela (pedido do Sanka, 26/12): a tela da branch `fudjango-telas-abertura`
  (scripts/screens/select.gd, ui.gd, showcase.gd, assets/telas/). Escolhe assim que o dedo encosta. A janela dos mundos
  mostra os 45 de uma vez (5 colunas, `MUNDOS_COLUNAS`, tamanho do botão pela tela). O menu é o da 5.10.36.
  Teste `_telas`: 208 ok, 0 falhas (escolha sem rolagem e mundos dentro da tela).
- Chefão FUDJANGO (pedido do Sanka, 27/12: "senão ninguém vence o jogo"): sem as 7 vidas/recargas, uma barra só e mais
  forte (`Fighter.chefe`: `CHEFE_VIDA` = 1,4x de vida e `CHEFE_DANO` = 1,12x de dano, além da forma Gato Negro). O código
  das vidas ficou, sem uso. Lutas automáticas (24 lutadores x 4, jogador difícil x chefão normal,
  `tools/testes/_chefe_forca.tscn`): o jogador vencia 8 de 96 e agora vence 38 de 96. Textos da história sem "sete vidas".
- A quebra de guarda e o combo aéreo da `fudjango-teste-5.10.33` não entraram.
- Sanka vai montar depois uma história para o final do jogo (anotado, nada feito).

## Versão 5.10.36 (2026-12-27) — abertura em batalha, logo novo e menu na tela toda (branch `fudjango-menu-tela-cheia`)
Pedido do Sanka. Versão de segurança: branch `backup-fudjango-5.10.35`. Nenhum lutador, arte, voz ou golpe mudou.
- Menu (`screens/menu.gd`): saiu o gato; as 9 opções são botões grandes na tela toda (`botao_neon.gd`: placa inclinada, cor e ícone
  próprios), por cima de uma paisagem viva (`paisagem.gd`, imagens de `tools/make_paisagem.py`): praia no pôr do sol, farol
  girando, mar e coqueiros se mexendo. A mesma paisagem fica atrás do logo na tela de título. Sem fundo marrom.
- Abertura (`screens/splash.gd`): os 24 lutadores aparecem brigando em 12 duplas sorteadas, com nome e apelido, em 4
  cenários realistas; no fim chega o logo, com um lutador de cada lado. O Fudjango não aparece (é o chefão surpresa).
  As imagens da dupla seguinte são lidas em segundo plano durante a luta atual.
- O trailer antigo não passa mais sozinho na primeira vez: fica só no botão TRAILER.
- Logo só de letra e impacto: `tools/make_logo.py` (fonte Anton, licença OFL, também nos botões). A imagem de carregamento
  (`assets/img/splash.png`) é o logo; a antiga tinha o gato e o Curumim, que já saiu do jogo.
- Testes novos (com tela): `_menu` e `_abertura`.

## Versão 5.10.35 (2026-12-27) — Léo reto e botão SAIR (na main, a pedido do Sanka)
Versão de segurança: branch `backup-fudjango-5.10.34`. Testada antes na branch `fudjango-leo-sair`.
- Léo: POSTURA "pescoco_reto" (`_apply_rig` em fighter_model.gd). De pé, batendo, defendendo, pulando, nos poderes e na
  vitória a coluna inclina no máximo 9 graus (antes até 33) e a cabeça no máximo 2 (antes até 37). Apanhando, caído e
  levantando continua igual. Arte, rosto, golpes, dano e alcance não mudaram. Nenhum outro lutador usa a opção.
- Menu: botão SAIR no canto de cima, com pergunta antes de fechar. Só Android e PC (navegador e iPhone não deixam).
- Teste novo: `tools/testes/_pescoco` (CHARS=ids para medir outros lutadores).

## Versão 5.10.34 (2026-12-27) — golpes que fazem o que prometem e mesma força para todos (na main, a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.33`. Feito na branch fudjango-golpes e juntado por cima da 5.10.33 (corpos).
- Teste novo tools/testes/_efeitos: solta cada golpe que promete um efeito (puxa, deixa tonto, hipnotiza, joga
  para o alto, derruba, rouba energia, agarra, vários acertos, aparece atrás, salto, onda) num adversário parado,
  nos 28 lutadores, e confere o efeito. Na 5.10.24: 211 certos e 15 falhas em 6 lutadores; agora sem falha.
- Puxar: Chicote de Espaguete e Enrolada Total (Barolo), Chama pra Roda e Paredão de Som (Evilásio) empurravam o
  adversário para longe. Agora o golpe que puxa e derruba faz cair perto de quem bateu (PUXA_QUEDA); a investida
  que puxa para de avançar depois de pegar; nos golpes de vários acertos o puxão vem depois do ajuste deles (PUXA_MULTI).
- Deixar tonto: a Garrafada do Alexandre (Y) derrubava; golpe com "stun" no kit e sem kd/launch não derruba mais.
- Vários acertos: Investida Felina e Bote do Gato Negro (Fudjango), Mordida de Rato e Chicote de Cauda (Gaston),
  Disparo do Tatu, Ricochete e Enrola e Bate (Tatu Bala) só acertavam uma vez (o 1º acerto derrubava). Agora só o
  último acerto derruba ou joga para o alto, sem tranco para cima nos do meio, e o dano de cada acerto é dividido
  para o total ficar igual ao do golpe de um acerto (MULTI_TOTAL em clan_super_power.gd). A onda pelo chão também
  divide. Transformado, golpe de um acerto que derruba, joga ou agarra continua com um acerto.
- Golpe especial com vários acertos vindo da lista "spc" do kit (ex.: Arrastão do Clandestino do Sanka) também divide
  o dano; teste _forca_sanka: Sanka com 97% da força do Gaston (na main 100%).
- Mesma força para todos (pedido do Sanka, 26/12): só o número "power" mudou, em 19 lutadores (Alexandre, Barolo,
  Carneiro, Evilásio, Fábio, Fudjango, Jacaré, Jurema, Léo, Macaco, Mathias, Milly, Nikoloco, Pantera, Puma, Raposa,
  Roqueiro, Touro, Zé), em rodadas de lutas automáticas (sertão, nível 2). Gaston fica com 1,257. Sanka: com 1,257
  (a força do Gaston, da 5.10.30) vencia 83%; a pedido dele baixou para 0,82 (cerca de 50-55%). Na 5.10.29, 1200 lutas por versão: vitórias de 36-64% (main) para 40-61%. Com 48 lutas por
  lutador a sorte muda uns 7 pontos de uma rodada para outra, então isso é o máximo que as lutas automáticas medem.
  Na 5.10.31, 600 lutas por versão: 33-85% (main, Sanka 85%) para 40-69% (Sanka 42%).

## Versão 5.10.33 (2026-12-27) — defeitos no corpo dos lutadores (na main, a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.32`. A Mama Condessa ficou como na 5.10.32 (postura frontal aprovada);
os ajustes dela desta branch ("bracos_desenho", "postura_reta", "deitado_desenho") continuam no código para quem precisar, mas ninguém usa.
Testes: 26 de 26 sem falha (etapa1 1323/0, história 202/0, capturas 34/0, apelido 289/0, bonecos 25 sem balançar).
Pedido do Sanka: "Arrumar todos defeitos corporais dos personagens" (pernas, braço, corpo, rosto, partes faltando).
Revisão com `tools/testes/_defeitos.tscn` (novo, com tela): cada lutador em 16 poses (parado, andando, agachado,
defesa, soco, chutes, apanhando, pulo, caído, levantando, vitória e a forma de poder). `TINGIR=1` pinta cada peça de
uma cor; `OCULTAR=peça` esconde uma peça; `CAM=tamanho,x,y` chega perto.
- Mama Cadela: no pulo, na vitória e caída o cotovelo ia para dentro da barriga e o braço virava um toco no ombro.
  POSTURA "bracos_desenho": ["f", "b"]: fora do soco, da defesa e do deitado os braços ficam soltos como no desenho
  oficial (o Sanka mandou de novo a arte de frente, de costas e de lado em 27/12; a de frente é a mesma do jogo).
- Gaston: o braço de trás cruzava na frente da camiseta e a pele aparecia como um buraco no peito (vitória, soco de
  trás). POSTURA "braco_tras_atras": o braço de trás fica logo atrás do corpo (`_braco_tras_atras`, sem mudar a arte).
  Retângulo marrom no quadril andando/chutando: o que é pintado por baixo da bermuda fica na cor da bermuda
  (make_rigs.py, opção nova "fill_cor"; só `gaston_Lbody.png` mudou).
- Touro caído: o braço de trás esticava e mostrava o preenchimento liso (mancha rosa embaixo do peito). POSTURA
  "deitado_desenho": ["b"] (deitado, o braço fica dobrado como no desenho).
- Puma, Jurema e Touro: o pedaço escondido do braço (que liga a manga ao antebraço no soco) era cor lisa; agora leva a
  textura do próprio braço ("braco_de" em make_rigs.py; só as peças de braço `_Lfua`/`_Lbua` mudaram).
- Fábio no kite: caído, a prancha nos pés não segura mais o corpo no ar (`_folga_extra`, só com "flutua").
- Chefão FUDJANGO (Gato Negro): de perto o pelo ficava salpicado de manchas (cara de camuflado). `sprite.gdshader`
  (negro): a parte "sem cor" é decidida pela média de 5 pontos e o escurecer é suave. Desenho e rosto iguais.
- Testes (main 5.10.29 x branch): 24 iguais; `_boca` oscila 0 ou 1 falha de tempo nas duas.
- Não mexidos (pequenos): braço/capa entrando uns centímetros no chão quando caído (de propósito desde a 5.10.13),
  Barolo caído apoiado no rolo, short do Kelvin no chute alto, fresta pequena no short do Alexandre e do Fábio.
## Versão 5.10.32 (2026-12-26) — Mama Cadela agora é Mama Condessa (na main, a pedido do Sanka)
Só ela mudou, mais a provocação dos adversários. A versão anterior está guardada na branch `backup-fudjango-5.10.31`.
- Nome na tela: MAMA CONDESSA (o id continua `mamacadela`, o progresso salvo não muda). Também na história, no mapa e na Hipnose Mama Condessa.
- Provocação (`_apelido`/`_furia` em `fight.gd`): o adversário a chama de "Mama Cadela!" ou "Vem, Cadela!" (quando ela usa o poder, quando
  acertam nela e de vez em quando); ela fica furiosa, corre para cima e responde "Brazilian boxe! Uhaaa! Tum, tá! Toma! Sou uma dama!".
  No máximo a cada 12 s; por 4,5 s anda 20% mais rápido; a força não muda. Se o jogador aperta o direcional, ele manda.
  Vozes `<id>_apelido` em Kokoro. Sanka, Lucas, Mathias, Gaston e Alexandre têm voz própria: só a legenda, até o Sanka gravar.
- Corpo no padrão aprovado pelo Sanka (POSTURA "frontal", só ela): de pé e de braços soltos em todo movimento; só o braço que soca estica.
  Quadril sem degrau (`divisa_perna`/`divisa_corpo`), braço da frente inteiro (`braco_espelho`), corpo 8% mais cheio e pernas mais fortes.
- Óculos escuros sempre; os fones só na Hipnose e no supremo.
- Testes novos: `_apelido` e a folha de poses `_posturas` (com tela).

## Versão 5.10.31 (2026-12-26) — 36 mundos realistas no lugar dos 27 países (na main, a pedido do Sanka)
A versão anterior está guardada na branch `backup-fudjango-5.10.30`.
- A pedido do Sanka ("deixa gráfico realista", "Substituir todos", "Fazer os 34"): 36 mundos novos no lugar dos 27 países,
  feitos em 3D no Blender (tools/realista/, só conteúdo feito aqui, sem texturas de terceiros) e postos no jogo como fundo + meio + chão.
- 6 blocos: Selva, Litoral, Montanha, Deserto, Cidade e Final (lista em tools/realista/gerar_temas.py, que também escreve os THEMES em arena.gd).
- Cada mundo tem clima (neblina, borrifo, maresia, poeira, vento, neve, chuva, tempestade com raios, fumaça, brasas), efeito nos passos
  (água, poeira, neve, brasa), bichos ao fundo (pássaros, gaivotas, morcegos), marca no chão onde alguém cai e contra-luz.
- Música: as 27 músicas dos países continuam, divididas por bloco (campo "music" de cada mundo). Nenhuma foi apagada.
- Versus: os 36 mundos e depois os 9 cenários de código. Arcade e torneio sorteiam entre os 36. História: cada um dos 36 capítulos
  com um mundo diferente (story_db.gd). Os 27 países continuam no código (THEMES), só não aparecem mais nas listas.
- Versão de segurança: branch `fudjango-seguranca-cenarios-5.10.27`.
- Testes (sobre a main 5.10.30): etapa1 1323/0, história 202/0, capturas 34/0, 36 mundos abrindo 36/36, memória de vídeo 71,1 MB.
  APK de teste 5.10.30-realista-teste (código 104, pacote .teste): 150,8 MB.

## Versão 5.10.30 (2026-12-26) — Sanka Brunelli mais forte e com falas novas (na main, a pedido do Sanka)
Só o lutador dele mudou. A versão anterior está guardada na branch `backup-fudjango-5.10.29`.
- Mesma força do Gaston, conferida golpe a golpe, normal e transformado (`tools/testes/_forca_sanka.tscn`, `FORCA_RESULT`);
  mesma velocidade e alcance parecido.
- Um poder diferente em cada direção do SP: Acorde das Boas Vibrações, Arrastão do Clandestino (→), Giro do Violão (←) e
  Onda das Boas Vibrações (↓). No Modo Boas Vibrações viram Acorde Hipnótico, Arrastão da Bahia, Ciclone de Notas e
  Tsunami de Som, e os botões A, B, X e Y ganham golpes próprios.
- Pernas 42 pixels mais compridas nas quatro artes (`tools/pernas_sanka.py`); cabeça, camisa, violão e botas com os mesmos pixels.
- As duas mãos nunca largam o violão (POSTURA "violao"): quem golpeia é a ponta do violão, levada pelo tronco.
- Fala nova gravada pelo Sanka: "Espere! Vai pra onde? Vai pra onde?" no lugar de "Tá viajando, é?" (provocação e vitória; no golpe, só o
  "Espere!"). Ruído reduzido e volume igualado, sem mudar tom nem timbre.
- No fatality Boas Vibrações ele diz "Boas vibrações, sinta o som" (gravação dele, `sanka_boas.ogg`) e só então canta.

## Versão 5.10.29 (2026-12-26) — Mama Cadela (na main, a pedido do Sanka)
- Lutadora nova, MAMA CADELA, no lugar do Javali (`scripts/lutadores/mamacadela.gd`): boxe brasileiro, agarrão com giro, chute afro,
  sequência de socos; especial Hipnose Mama Cadela (põe óculos e fones, o adversário dança) e supremo Dança em Grupo.
- Dupla: ela chama o Sanka, e na Onda das Boas Vibrações do Sanka (↓ + SP) quem entra é ela (`Apoio.POR_GOLPE`). Nos outros golpes dele
  continua a Milly.
- Quando leva golpe responde "O QUÊ? ME CHAMOU DE MAMA CADELA?" (KIT "resposta", no máximo uma vez a cada 10 s).
- História: chefe do 7º capítulo da Saga 2 (Praça da Mama Cadela). Nenhum capítulo saiu, o progresso salvo continua.
- Provisórios: voz (Kokoro, igual aos outros), óculos e fones desenhados por cima da arte (`tools/mamacadela_arte.py`) e os dançarinos,
  que são silhuetas de luz dela mesma, até chegar a arte e a gravação.
- Só ela muda: força, golpes, rostos e vozes dos outros lutadores iguais.

## Versão 5.10.28 (2026-12-26) — sem engasgo na pancada (na main, a pedido do Sanka)
Vem da branch `fudjango-engasgo` (APK de teste 5.10.25-teste aprovado pelo Sanka), por cima da 5.10.27.
Visual, golpes, dano, vozes e lutadores iguais. Cópia de antes: commit 3693562 (5.10.27).
- Medição (PC de teste com placa de vídeo por software, luta Zé x Fábio no Sertão, cache de desenho vazio): a 1ª pancada
  de cada luta travava 0,9 a 1,9 s; depois, cada pancada custava só ~15% a mais que um quadro normal. A travada é a placa
  de vídeo preparando, na 1ª vez, o desenho dos efeitos (faísca, anel, vento, rastro do golpe, poder). O código do
  golpe em si leva menos de 1 ms. A pausa de impacto (hitstop) é de propósito e não mudou.
- `scripts/fight.gd` (`_aquecer_efeitos`): no 1º quadro da luta, ainda coberto pela tela preta da troca de tela,
  os efeitos de pancada dos dois lutadores, o rastro do golpe e o poder que eles atiram aparecem minúsculos por 3
  quadros (longe e perto da luz do poder) e somem. Não roda nas lutas automáticas (`sim_mode`).
- `scripts/fight.gd` (`_malha`, `_malhas`): as formas dos efeitos (bola, raios, anéis, garras e faíscas) são feitas
  uma vez só e reaproveitadas, com as mesmas medidas e cores; antes eram criadas de novo a cada pancada.
- `scripts/sfx.gd` (`precarrega_vozes`): as falas dos dois lutadores (golpe, provocação, especial, ult, fatal,
  transformação e vitória) são carregadas antes da luta; antes cada uma era lida do aparelho na hora em que saía.
- Resultado no mesmo PC (3 lutas de cada, cache vazio): 1ª pancada 0,9-1,9 s -> 0,16-0,38 s; pior quadro da luta
  0,9-3,4 s -> 0,9-1,0 s; desenhos novos preparados no meio da luta 10 -> 3 ou 4.
- Na branch (sobre a 5.10.25): 24 testes iguais à main (_cenarios precisa de tela); equilíbrio em 756 lutas por versão,
  acerto 68,7% -> 68,4%, desvio entre lutadores 0,084 -> 0,082 (as lutas automáticas não usam o aquecimento).
- Teste novo: `tools/testes/_engasgo.tscn` (com tela; `-- --modo=luta|batida|partes`, `ENGASGO_RESULT`).

## Versão 5.10.27 (2026-12-26) — reconstrução dos corpos, postura reta e fim do sacolejo
Autorizada pelo Sanka (backup: branch `backup-fudjango-5.10.25`). Junta as branches `fudjango-tres-personagens`, `fudjango-sem-rato-neon` e `fudjango-lucas-braco`.
- Parado, o boneco fica quieto; andando, só pernas e um balanço leve dos braços (`QUIETO` em fighter_model.gd). O
  computador pula e recua menos (ai_brain.gd).
- Postura: parte da inclinação do desenho é desfeita no tronco (`RETO_PARTE`, no máximo 9 graus); a cabeça não muda.
- Braços: quem tem o braço solto (Milly, Léo) só levanta a mão na defesa; o soco sobe em arco, esticado; POSTURA
  "cotovelo": "baixo", "soco_tras", "toca" (mãos no violão).
- Lucas: sem microfone na mão (tools/lucas_mao_livre.py); ele só aparece quando canta. A mão descansa no braço do violão.
- Artes (tools/completar_artes.py): alto da cabeça do Barolo, alto do focinho do Jacaré, sandália do Nikoloco, tênis do
  Léo, peito do Jaguar, manga do Macaco, sobras de fundo. Só o que faltava foi pintado. Retratos: tools/retratos_completos.py.
- Peças (RECONSTRUCAO em make_rigs.py): coxas inteiras em cada perna, rabo do Jaguar inteiro, faixa do Touro sem rasgar.
- Risquinhos soltos ao lado do corpo: a textura da peça repetia na borda (sprite.gdshader, repeat_disable).
- Duplas fixas da 5.10.26 mantidas. Como Onça, Javali e Tatu Bala saíram: Jaguar chama a Pantera; Touro e Jacaré, um ao outro.
- Ordem para refazer: completar_artes.py (uma vez, nas artes antigas), make_rigs.py, lucas_mao_livre.py.

## Versão 5.10.26 (2026-12-26) — braços inteiros e três lutadores fora do jogo (branch fudjango-tres-personagens, entrou na main com a 5.10.27)
- Kelvin e Milly recortados de novo das artes reenviadas pelo Sanka (tools/recorte_contorno.py): ombros e cintura do
  Kelvin sem borda roída, vãos e sombra do chão limpos. Cabeça idêntica pixel a pixel à de antes.
- Milly: os dois braços inteiros (antes metade ficava presa no corpo e o braço afinava no soco); o braço da frente sai
  de trás do busto; as coxas continuam por baixo da saia, que fica na frente das duas pernas.
- Kelvin: cotovelo sem ponta, mão aberta sem metal entre os dedos, coqueteleira inteira, short sem pontas no chute.
- Fudjango: braço listrado ligado ao punho em todos os golpes; sem retalhos do colete no antebraço nem cópia da faixa
  vermelha na coxa. Tudo em tools/make_rigs.py (opções novas: so_mao, objeto_inteiro, tampa_cotovelo, perna_atras,
  braco_atras, coxa_sob_roupa, tampa_sem_vermelho).
- Fora do jogo a pedido do Sanka: Javali, Tatu Bala e Onça Negra (Elenco.FORA_DO_JOGO, com o Curumim). Os arquivos
  continuam; para voltar, pôr o id de novo em ROSTER e OPPONENTS.
- Modo história: mesmas fases e mesmo progresso salvo; os chefes trocados são Zé (Lamaçal), Léo (Selva Escura) e
  Sanka (Estrada).
- O Mathias agora se chama MATHIAS ARTE VIDA.
- Backup: branch `backup-fudjango-5.10.25`.

## Versão 5.10.26 (2026-12-26) — duplas fixas de apoio, fatality do Sanka Brunelli e Rato Neon fora do jogo

- Rato Neon excluído do jogo a pedido do Sanka: ficha, arte, esqueleto, vozes, fatality e listas. Para recuperar: branch
  `backup-fudjango-5.10.25`. Ficam 27 lutadores (26 de escolha livre e o Fudjango chefão).
- História: a Raposa Astuta (já existente) rouba o sino, é a chefe da Torre da Raposa (saga 1) e a semifinal (saga 3); a
  abertura mostra ela. A fala dela na Toca (saga 2) lembra a luta da torre. Quem estava com o Rato Neon escolhido volta para o Léo.
- Sanka: nome na tela agora é SANKA BRUNELLI; o desenho "boas vibrações" saiu da apresentação e virou o fatality dele
  (kind `baile` em scripts/fatalities.gd, cena `_baile_*` em scripts/fight.gd): ele senta e canta a gravação dele (vitoria_5), o
  adversário e a plateia dançam (`Arena.dancar`) e no fim da frase o adversário voa. Teste: `_fatal_sanka.tscn`.
- 5.10.26, DUPLAS FIXAS DE APOIO (`Apoio.DUPLAS` em scripts/apoio.gd): cada lutador tem um parceiro só, sem sorteio.
  Ele entra no especial (ao lado do dono, bate junto e pula fora) e no supremo (do outro lado do adversário, acerta nas 7
  pancadas). Nunca há mais de um apoio na arena; contra o próprio parceiro só a entrada dele é cancelada. É só visual: a luta
  fica idêntica quadro a quadro com e sem parceiro. Teste: `_duplas.tscn` (variável PARTE=1..6 roda em pedaços).
- Nome comprido encolhe no cartão da apresentação para não ficar embaixo do retrato.
- Corpos (fichas `CORPOS_51026` em `tools/make_rigs.py`; rostos, vozes, golpes e desenhos iguais): Jacaré e Carneiro com a mão
  do braço de trás (`tools/partes_corpos/mao.png`), peito do Jacaré, capa e tênis do Evilásio, braço da Milly. A caixa de som do
  Evilásio fica parada onde o round começa (`chao_x` em `scripts/fighter_model.gd`) e foi completada (`tools/evilasio_caixa.py`).

## Versão 5.10.25 (2026-12-26) — levantar sem ajoelhar de lado, rabos em cima do chão e testes em dia
- Levantar (scripts/fighter_model.gd, LEVANTA_RETO): o corpo sobe com as pernas quase retas, pés na abertura do
  desenho e a perna girando no quadril (sem encurtar). Mesmo tempo (0,55 s) e mesma invencibilidade. Joelho a mais
  que a arte levantando: 34-75 -> 1-27 graus.
- Andando para trás, quem não tem guarda própria fica com o braço como parado (o cotovelo não entorta para o lado):
  Léo, Barolo, Milly, Ratoneon, Mathias e Alexandre.
- Rabo caído/levantando/derrotado gira o mínimo para ficar em cima do chão (_cauda_no_chao): Puma, Onça, Touro,
  Jurema, Roqueiro, Ratoneon, Jaguar, Pantera e Tatu Bala (antes sobrava só a ponta, solta no chão).
- tools/make_rigs.py: Milly com a saia inteira no quadril (attach_poly so_roupa, legtop_sem_pele); Kelvin e Nikoloco
  com a virilha preenchida pelo desenho do short (preencher com desenho/escuro).
- scripts/fight.gd: a provocação espera a voz/canto do lutador acabar (+1,5 s); não corta mais o Lucas.
- Testes: _boca sem erro de índice; _canto e _voz_lucas montam a escada do arcade; _canto_lucas com caso novo;
  _cenarios e _telas usam Elenco.PADRAO. 21 testes iguais à 5.10.24; equilíbrio igual em 756 lutas (acerto 68,5% -> 68,3%).
- Achados não corrigidos: fresta menor no short do Fábio andando; Gaston desce 0,14 m caído/levantando; Evilásio
  balança a cabeça; Kelvin termina o levantar com a guarda do modo próprio.
## Lucas Curumim, braço e boneco (2026-12-26) — em teste na branch `fudjango-lucas-braco`

- A pedido do Sanka: parado, andando e defendendo, o braço do microfone fica como na arte (microfone perto da boca, atrás
  do violão). Antes descia por cima do violão (`descanso`, que saiu). Só no Lucas; o rosto não mudou.
- Violão desenhado também por cima dos braços e das pernas (peça `violao`, opção `frente` do `make_rigs.py`).
- `mao_leve` (POSTURA): nos chutes e pulos o braço não vira por cima do rosto. Soco e vitória iguais.
- Falhas corrigidas: pedaço preto do violão na perna de trás, ponta e fresta da bermuda no chute e no pulo, barba cortada
  quando o microfone saía da frente e pontinho embaixo do chinelo. Dano, alcance e tempo dos golpes iguais. Backup: `backup-fudjango-5.10.24`.

## Versão 5.10.24 (2026-12-26) — lutadores sem perna torta, juntas no lugar e Curumim fora do jogo
- Pernas retas de pé (scripts/fighter_model.gd, constantes PERNA_*): parado e andando, o quadril fica na altura
  em que as pernas alcançam o chão quase retas (o pôster é de frente e o joelho só dobra de lado; abaixar o corpo
  entortava as pernas), com mola; pés na abertura do desenho; o pé do passo sobe 55%; caído, perna esticada.
  Joelho a mais que a arte (média): parado 46 -> 12 graus, andando 44 -> 30, caído 34 -> 18.
- Juntas no lugar da anatomia em 14 lutadores (tools/make_rigs.py, JUNTAS_ANATOMIA): Léo, Barolo, Gaston, Fábio,
  Nikoloco, Macaco, Alexandre, Raposa, Javali, Roqueiro, Touro, Evilásio, Lucas e Ratoneon. As joelhadas do
  Roqueiro e do Evilásio (que dobravam o joelho para trás) voltaram ao alcance normal; alguns chutes mudam 3-8 cm.
- Pedaços: Lucas sem o toco do braço antigo no ombro (ombro_cap 0); Léo com o pano vermelho preso ao quadril
  (attach_fixo) e a virilha pintada (sem fresta entre as coxas).
- Curumim (o rato) fora do jogo a pedido do Sanka: fora da escolha, arcade, história e telas de abertura. Os
  arquivos dele continuam (Elenco.FORA_DO_JOGO); para voltar, pôr "curumim" de novo em ROSTER e OPPONENTS.
  O Lucas Curumim é o chefe da Vila do Sertão; o lutador inicial é o Léo (Elenco.PADRAO) e um save com o
  Curumim escolhido passa para ele.
- Testes iguais à 5.10.23 (_historia agora confere 27 lutadores livres). Equilíbrio: 756 lutas por versão,
  acerto dos golpes 68,5% -> 68,1%, mesmo espalhamento.

## Versão 5.10.23 (2026-12-25) — o Lucas Curumim canta

- Gravação real do Lucas cantando (só corte, grave de fundo e volume): a frase inteira em A Maré Tá Cheia
  (`lucas_especial.ogg`) e "No tempo da vaca preta" na Vaca Preta (`lucas_vaca.ogg`, chave nova `voz` do poder em `scripts/lutadores/lucas.gd`).
- As falas do Lucas da 5.10.22, rosto, arte, golpes e os outros lutadores não mudaram.
- Teste novo: `tools/testes/_canto_lucas.tscn`. Backup: branch `backup-fudjango-5.10.22`.

## Versão 5.10.22 (2026-12-25) — voz oficial do Lucas Curumim

- O LUCAS CURUMIM não tinha voz. As 7 falas de luta saem da gravação dele, aprovada pelo Sanka (ruído reduzido e volume igualado,
  sem mudar tom nem timbre): golpe, provocação, entrada e vitória. Textos na tela iguais ao que ele fala.
- Ainda sem voz: os poderes (A Maré Tá Cheia, Vaca Preta e O Farol) e o fatality, até o Lucas gravar as frases cantadas.
- Os geradores de voz (`tools/make_voices*.py`) pulam o Lucas. O Curumim (Cara de Rato), rostos, artes, golpes e os outros lutadores não mudaram.
- Teste novo: `tools/testes/_voz_lucas.tscn`. Backup: branch `backup-fudjango-5.10.21`.

## Versão 5.10.21 (2026-12-25) — o Sanka canta

- Gravação do Sanka cantando a música dele (ruído reduzido e volume igualado, sem mudar tom nem timbre): um trecho curto no
  Super Disco da Destruição, logo depois da fala (`sanka_canto.ogg`), e o refrão inteiro no sorteio da vitória da luta
  (`sanka_vitoria_5.ogg`, cerca de 1 em 4). No fim de round comum não toca; sair da luta para o canto.
- Quando o refrão toca, o jingle de vitória não toca por cima. Falas aprovadas, rosto, arte, golpes e os outros lutadores não mudaram.
- Teste novo: `tools/testes/_canto.tscn`. Backup: branch `backup-fudjango-5.10.20`.

## Versão 5.10.20 (2026-12-25) — Lucas Curumim, O Menino da Bahia

- A pedido do Sanka, o título do LUCAS CURUMIM passa de "O Menino do Violão" para "O Menino da Bahia" (título e bio em
  `scripts/lutadores/lucas.gd`). Só texto: arte, golpes e músicas iguais. Backup: branch `backup-fudjango-5.10.19`.

## Versão 5.10.19 (2026-12-25) — voz oficial do Sanka

- O Sanka não tinha voz. Agora as 13 falas dele saem da gravação que ele mesmo enviou e aprovou (ruído de fundo reduzido,
  volume igualado, sem mudar tom nem timbre). Textos na tela iguais ao que ele fala.
- `tools/make_voices.py` e `tools/make_voices_ia.py` pulam o Sanka. Rosto, arte, golpes e os outros lutadores não mudaram.

## Versão 5.10.18 (2026-12-25) — dez correções do diagnóstico da 5.10.15

Dez defeitos do diagnóstico, a pedido do Sanka. Rostos, artes, vozes, cenários, golpes e força dos lutadores não mudaram.
Feitas na branch `fudjango-correcoes-5.10.16`; na main junto com o Lucas Curumim (5.10.17). Backup: branch `backup-fudjango-5.10.17`.
- Wi-Fi (`net.gd`): o jogo de quem entrou na sala não fecha mais quando a conexão cai.
- Wi-Fi (`fight.gd`, `online.gd`): quem sai do resultado pelo voltar deixa a sala e não é puxado para a revanche; se o amigo
  sair, o resultado avisa e a revanche desliga; o aviso de versões diferentes fica na tela. Estas correções não mudam o protocolo da rede (`Net.PROTO` segue 5).
- Pausa: a lista de golpes rola e os três botões ficam sempre à vista.
- Treino: o painel começa fechado ("Ver golpes"); aberto, rola, e "Boneco" e "Caixas de golpe" ficam em cima.
- Defender com pouca vida deixa pelo menos 1 de vida (antes ficava abaixo de zero sem K.O.). Armadura dos pesados sem vida
  para aguentar o golpe agora termina em K.O.
- Quem sai de uma captura fica protegido 0,30 s além da tontura (`CAP_FOLGA`): a garrafa do Nikoloco não prende mais em sequência.
- Chefão: se o tempo acabar e ele ainda tiver vidas extras, vence o round. Computador contra o chefão: 1 vitória em 12 antes e depois.
- Chefão: continua Gato Negro (pelo negro) no Fudjango Supremo.
- Torneio continua Torneio até a final (antes virava Arcade depois da primeira vitória).
- Testes novos: `tools/testes/_correcoes.tscn` (103 das 153 verificações falhavam na 5.10.15) e `_wifi_queda.tscn` (dois processos).

## Versão 5.10.17 (2026-12-25) — Lucas Curumim entra no jogo, com o Sanka no apoio

- Lutador novo, 29 no elenco: LUCAS CURUMIM, O Menino do Violão. O Sanka confirmou que o Lucas autorizou nome, rosto e músicas
  (as músicas são do Sanka e do Lucas). O Curumim (Cara de Rato) e os outros lutadores não mudaram.
- Ainda sem voz: as frases das músicas aparecem escritas. Jogo em 2 celulares: os dois precisam desta versão (`Net.PROTO` 5).

## Lucas Curumim, junção com a 5.10.15 (2026-12-25) — branch `fudjango-lucas-curumim`, na main desde a 5.10.17

- Entraram na versão de teste as novidades da main, da 5.10.8 à 5.10.15 (Barolo, textos do modo história, boca do Porco Aranha, movimento natural, padrão 9 e equilíbrio).
- O Lucas usa o movimento natural e o combate do padrão 9 como os outros; nenhum ajuste no código foi preciso.
- Força do Lucas mantida em 1.12: 38 vitórias em 84 lutas automáticas (45%).
- `_boca` mede o som em tempo real: rodar sozinho e sem `--fixed-fps`.

## Lucas Curumim, Vaca Preta vira rugido (2026-12-25) — branch `fudjango-lucas-curumim`, na main desde a 5.10.17

A manada saiu, a pedido do Sanka (estava apelona). Agora o Lucas enche o peito, a vaca preta aparece como um espírito
atrás dele e solta um rugido forte: golpe de perto (uns 2,5 m), dano 87 de 1000, custo 20, só empurra; dá para defender
ou pular. Forma e movimento `rugido`, `_vaca_espirito` em `fight.gd`, som `rugido.wav`. Saíram `vaca_2.png`,
`mugido.wav` e `boiada.wav`. A Maré Tá Cheia e O Farol não mudaram.

## Lucas Curumim, etapa 4 (2026-12-25) — branch `fudjango-lucas-curumim`, na main desde a 5.10.17

SUPER FATAL, O FAROL (ULT, barra cheia): o farol sobe do mar com céu de pôr do sol, o Lucas canta as duas frases e o
Sanka entra em tamanho normal tocando violão ao lado (é o único poder com ele; o lutador Sanka não mudou). A luz fecha
no adversário, explode e joga ele longe. Dano de super normal (330 de 1000), só na explosão.
- Usa o sistema de apoio (`apoio.gd`, cena "farol") e a captura "farol" em `fight.gd`. Torre do pôster do Sanka;
  raios, facho e céu desenhados em `tools/make_fx_lucas.py`.
- Aviso novo na tela não é mais apagado pelo sumiço do anterior (`_popup`).
- Teste: `tools/testes/_lucas.tscn` (com PARTE=0, 1 e 2 para dividir): 215 ok, 0 falhas. Falta a voz do Lucas.

## Lucas Curumim, etapa 3 (2026-12-25) — branch `fudjango-lucas-curumim`, na main desde a 5.10.17

- ARTE NOVA (pôster 1000368292 do Sanka): rosto novo, violão preto e microfone. Troca a arte do violão reggae, que
  fica no histórico. Parado, o microfone fica abaixado (`descanso`); cantando, vai à boca (`canta` em `fighter_model.gd`).
  O braço do microfone, que o violão tapava no pôster, está inteiro em `tools/partes_lucas/` (opção `pecas` do
  `make_rigs.py`); a ponta do violão veio do quadro do Farol do mesmo pôster.
- SUPER 2, VACA PRETA (→ + SP, custa 35): cinco vacas pretas passam em disparada e jogam o adversário longe.
  Dá para defender ou pular. Dano perto de 120 de 1000. Vacas do pôster, com a testa branca pintada de preto.
  Forma e movimento `manada` em `powers.gd` e `fight.gd`; sons `mugido.wav` e `boiada.wav`.
- Teste: `tools/testes/_lucas.tscn` (LUCAS_RESULT ok=71 falhas=0). Faltam: O Farol (com o Sanka) e a voz do Lucas.

## Lucas Curumim, etapa 2 (2026-12-25) — branch `fudjango-lucas-curumim`, na main desde a 5.10.17

SUPER 1, A MARÉ TÁ CHEIA (↓ + SP): o Lucas toca e canta, a onda corre pelo chão com a rede e os peixes, o adversário
cai na rede, os peixes mordem (6 de vida cada mordida, a cada 0,36 s) e no fim a rede estoura e joga ele longe.
- Dá para defender ou pular por cima. Dano total perto de 114 de 1000.
- Onda e peixes recortados dos pôsteres do Sanka; rede e sons (`onda.wav`, `violao.wav`) feitos em `tools/make_fx_lucas.py`.
- Código: forma `mare` em `powers.gd`, movimento `mare` e captura `rede` em `fight.gd`, mordidas em `fighter.gd`,
  chaves `toca` (pose tocando) e `frase` no kit. Teste: `tools/testes/_lucas.tscn` (LUCAS_RESULT ok=37 falhas=0).
- Faltam: Vaca Preta, O Farol (com o Sanka) e a voz do Lucas.

## Lucas Curumim, etapa 1 (2026-12-25) — branch `fudjango-lucas-curumim`, na main desde a 5.10.17

Lutador novo LUCAS CURUMIM, O Menino do Violão (id `lucas`), a pedido do Sanka. O elenco vai de 28 para 29.
O Curumim (Cara de Rato) continua no jogo e nenhum outro lutador mudou. Backup: branch `backup-fudjango-5.10.7`.
- Arte: o Lucas do pôster do Sanka (rosto sem mexer), violão de madeira verde, amarelo e vermelho.
  Ficha em `scripts/lutadores/lucas.gd`, recorte em `tools/make_rigs.py` (fim de `ETAPA4`).
- O violão vai com o tronco e a mão das cordas fica nele; os socos saem do outro braço.
- Nesta etapa os poderes já têm os nomes dele, mas usam os efeitos comuns do jogo. Faltam as cenas (onda com rede e
  peixes, manada de vacas pretas, farol com o Sanka) e a voz (sem voz por enquanto, só a frase na tela).
- `Net.PROTO` subiu: no jogo em 2 celulares, os dois precisam da mesma versão.
- `_historia.gd` passou a esperar 28 lutadores livres.

## Versão 5.10.16 (2026-12-25) — Alexandre no apoio do Barolo

- Na Macarronada Suprema o Barolo chama "Ah, Alexandre, toma!" e o Alexandre entra em miniatura do outro lado do adversário, fala
  "Toma, campeão!", bate junto e fecha com a garrafada. Nome, 7 pancadas e dano do super iguais: a participação é só visual.
- Contra o próprio Alexandre ele não entra. Configuração em `scripts/lutadores/barolo.gd` ("apoio", golpe `super_junto`, cena
  `bate_junto`), desenho em `scripts/fight.gd` (`_junto_*`). `tools/testes/_apoio.tscn` testa contra todo o elenco.

## Versão 5.10.15 (2026-12-25) — padrão 9, etapas 2 a 7, e equilíbrio (na main, a pedido do Sanka)

Jogabilidade dos jogos de luta modernos, sem mudar lutadores, rostos, artes, vozes, cenários nem o esquema de botões.
- Etapa 2, controles: dois botões no mesmo toque soltam o mais forte (ULT com barra cheia > TRF > SP > B/Y > A/X); memória
  do toque 0,20 s; esquiva só com DEF e direção juntas (0,10 s); aviso SUPREMO PRONTO!. Teste `tools/testes/_controles.tscn`.
- Etapa 3, combate: frente + A longe = soco médio; frente + X longe = chute médio; contra-golpe (+10% de dano e 6 passos de
  atordoamento) e punição (+10%), com aviso na tela. Teste `tools/testes/_combate.tscn`.
- Etapa 4, IA: estratégia por estilo (rápido, pesado, acrobático, técnico, imprevisível) e combo exclusivo. Teste `_ia.tscn`.
- Etapa 5, movimento: recuo rápido (trás, trás) com a pose da esquiva; reação ao impacto pela força do golpe para os 28.
  Teste `tools/testes/_recuo.tscn`.
- Etapa 6, apresentação: som de vento a 60% da preparação, impacto por tipo, poeira nas quedas, câmera do supremo por estilo
  (no máximo 20 graus). Teste `tools/testes/_apresentacao.tscn`.
- Etapa 7: regras do padrão 9 nos agentes de combate, animação, câmera e testes (`.claude/agents/`).
- Equilíbrio: só a força ("power") de 19 lutadores, em 2 rodadas de 756 lutas automáticas (vitórias de 26-80% para 37-65%).
  Fudjango não mexido. Backups de cada etapa na pasta do projeto `fudjango-backup/`.

## Versão 5.10.14 (2026-12-25) — falas novas do Barolo, sem "Diocan"

- A pedido do Sanka, o Barolo não fala mais "Diocan", nem na voz nem nos textos. Gritos de golpe sorteados: "Magari!", "Che casino!",
  "Allora!" e "Non importa!"; fatality: "Che casino!". Esses 5 áudios usam a voz italiana gerada (`tools/make_voices_ia.py barolo`)
  até existir gravação. Provocações, entrada, especial, supremo e vitória 1 seguem na gravação oficial, só sem a palavra.

## Versão 5.10.13 (2026-12-25) — movimento natural em todos os lutadores

Primeiro foi uma amostra no Kelvin e no Sanka (branch `fudjango-movimento-natural`); o Sanka aprovou e agora vale para
**todos os lutadores** (para tirar alguém, ponha o id em `SEM_NATURAL` em `scripts/fighter_model.gd`).
Rostos, artes, vozes, músicas, golpes e números de combate não mudaram.
- Andar: passo de lutador (o pé do lado para onde ele anda vai primeiro e o outro vem atrás), sem cruzar as pernas e
  sem espacate; o tempo do passo acompanha a velocidade e o pé apoiado escorrega um pouco junto (`ESCORREGA`).
  Abertura máxima das pernas: 0,66 → 0,43 da altura (Kelvin), 0,63 → 0,45 (Sanka).
- Braços, quadril e peito balançam no ritmo dos passos de verdade (`_fase_passo`), não de um relógio.
- Parado, andando, caído e na vitória/derrota, o corpo vai para cada pose como uma mola (`_molas`/`MOLAS`,
  `MOLAS_ESTADOS`): sai devagar, acelera e freia; cabeça e braços chegam um pouco depois do tronco. Golpes, reações,
  agachar, defender, pular e esquivar continuam com a resposta rápida de antes (o acerto depende da posição do corpo).
- Equilíbrio (todos contra todos, 756 lutas por versão, nível 2, sobre a 5.10.8): acerto dos golpes 69,3% sem e 68,9%
  com o movimento novo; lado esquerdo vence 50% e 51%; do mais fraco ao mais forte 31-70% sem e 33-72% com
  (mesmo desvio, 0,095). As diferenças de cada lutador (até ±20 pontos em 54 lutas) ficam dentro do que muda de uma
  rodada para outra. Lutas guardadas fora do repositório (pasta do projeto, `fudjango-movimento/equilibrio_*.txt`).
- Caído: a mão descansa em cima da barriga e o objeto (coqueteleira, violão) fica em cima do peito; o corpo encosta as
  costas no chão em vez de ficar apoiado na mão ou no objeto (Kelvin ficava com as costas 6 cm no ar). O violão do
  Sanka afundava 3,8 cm no chão; agora no máximo 1,5 cm (`_folga_chao`, `_folga_extra`, `_na_frente`). Quem encosta no
  chão são as costas, o quadril e a cabeça: braços e pernas podem entrar até 15 cm (ficam por baixo do corpo, escondidos
  pelo chão), o rabo/capa e a capa do Evilásio não seguram o corpo, e já no chão o corpo também desce até encostar.
  Antes Gaston, Onça, Touro, Rato Neon, Léo, Zé e outros ficavam de 20 a 50 cm no ar, apoiados no braço, no rabo ou na
  capa; agora 26 dos 28 encostam as costas no chão (Barolo fica apoiado no rolo de massa, que continua à vista).
  O `_chao.tscn` passa a acusar a mão de baixo entrando no chão caído (é de propósito).
- Teste novo: `tools/testes/_movimento.tscn` (mesmo roteiro de comandos para comparar versões; `CHAR=id`, grave com
  `--write-movie`; com `MEDE=1` e sem tela imprime `MOV_RESULT` com abertura das pernas, quanto afunda/flutua caído e trancos).

## Versão 5.10.12 (2026-12-25) — Barolo mais jovem, com a barba branca

- A pedido do Sanka, só no Barolo: rugas, bolsas dos olhos e manchas mais suaves, barba branca mantida igual à original. Traços, expressão,
  roupa, recorte e golpes iguais. Feito por `tools/barolo_mais_jovem.py` a partir das artes da branch `backup-fudjango-5.10.10`.

## Versão 5.10.11 (2026-12-25) — boca do Porco Aranha acompanha a voz (na main, a pedido do Sanka)

A boca do Porco Aranha acompanha a voz dele e fica fechada quando está calado. Só arte aprovada: a mandíbula do desenho sobe
em 7 posições (a última é a arte original); só o pedaço de pescoço atrás dela foi pintado. O olho não mudou.
Código Android 84. Backup da versão anterior: branch `backup-fudjango-5.10.10`.
- `tools/make_boca.py` gera `assets/rigs/roqueiro_boca.png` e `roqueiro_boca.json` (abertura de cada fala, 30 por segundo).
  Rode de novo se trocar alguma voz dele.
- `shaders/sprite.gdshader` (`boca_*`), `scripts/fighter_model.gd` (`_load_boca`, `_update_boca`), `scripts/sfx.gd` (`fala_agora`).
  Quem não tem arquivo `_boca` fica igual. Lutador com rosto realista de pessoa não ganha boca móvel.
- Teste: `godot --headless --path . tools/testes/_boca.tscn` (`BOCA_RESULT`).

## Versão 5.10.10 (2026-12-25) — nhoque no poder do Barolo

- Poder à distância (agora "Espaguete e Nhoque do Poder"): nhoques com molho rodam em volta da bola de espaguete e espalham no acerto.
- "Macarronada Suprema": chuva de nhoques junto do macarrão. Dano, alcance, velocidade e botões não mudaram; o espaguete continua.
- Desenho original em `tools/make_nhoque.py` (gera `assets/img/fx/nhoque.png`).

## Versão 5.10.9 (2026-12-25) — textos do modo história

Pedido do Sanka (aprovou os 3 grupos). Só textos: rostos, vozes, golpes, lutadores e progresso salvo não mudaram.
- Chefão de 7 vidas (arcade e Torneio Mundial) aparece com o nome FUDJANGO no nome, na barra de vidas e no aviso
  "Chefão final" (`scripts/fight.gd`). A transformação dele continua se chamando Gato Negro.
- Sagas 1 e 2 (`scripts/story_db.gd`): as falas que contavam o Fudjango como herói agora falam com "você", o lutador
  escolhido, porque o Fudjango virou o chefão e não dá para escolher.
- Os rivais deixaram de chamar o jogador de "gato/gatinho": dizem "forasteiro", "parceiro" ou "lutador".
- Versão 5.10.9, código 82 (instala por cima da 5.10.8). Cópia de antes: commit 4ef1b60 (5.10.8).

## Versão 5.10.8 (2026-12-25) — voz oficial do Barolo

- 10 falas do Barolo agora saem da gravação enviada pelo Sanka (ruído de fundo reduzido, sem mudar tom nem timbre):
  golpe 1 a 3, provoca 1 e 2, entrada, especial, ult, fatal e vitoria. `tools/make_voices_ia.py` pula essas falas (`GRAVADAS`);
  não rode `tools/make_voices.py` para o Barolo.
- `barolo_vitoria_2` a `_4` continuam com a voz gerada: as frases da ficha não estão na gravação.
- Textos na tela (cartão de entrada e legendas) iguais ao que ele fala. As vozes antigas estão na branch `backup-fudjango-5.10.7`.

## Versão 5.10.7 (2026-12-25) — corpos de dez lutadores (na main, a pedido do Sanka)

Manchas, rasgos e pedaços soltos de dez lutadores. Desenhos (assets/sprites), rostos, vozes, poderes e força não mudaram.
Backups: branches `backup-fudjango-5.10.6` (versão anterior) e `backup-fudjango-5.10.3`. Código Android 80.
- Touro, Onça, Tatu Bala, Puma, Javali, Jurema, Macaco e Porco Aranha: braços recortados à mão e roupa pintada por trás
  deles (`tools/make_rigs.py`, fichas no fim de `ETAPA4`).
- Rabo da Onça, do Tatu Bala e da Puma: uma peça só, da ponta ao quadril.
- Zé: a mão do martelo fica ligada à manga também parado.
- Evilásio: a capa é uma peça só atrás do corpo; saíram os restos da caixa de som.
- Jurema e Porco Aranha: saiu a sobra branca do fundo da imagem (`"apagar_claro"`). Onça e Touro: saíram os cacos ao lado da bota.
- Alcance dos socos conservado com `"alcance"` na POSTURA (Touro, Onça, Tatu Bala, Javali, Macaco): soco forte com até 4 cm de diferença.
- `tools/testes/_chao.gd` não mede mais a junta do braço de trás em quem não tem esse braço como peça (Sanka, Barolo):
  acusava 13 cm no Sanka, mas o desenho dele encosta no chão certo.
- Falta arte: Javali (buracos no desenho original, na cara e no peito).

## Versão 5.10.6 (2026-12-25) — Mathias com as duas vozes

A pedido do Sanka, o Mathias usa a voz oficial gravada (5.10.4) e também as falas antigas, sorteadas na luta. As gravações
ficam em entrada, golpe, especial, ult, fatal, provoca, provoca_2 e vitoria, vitoria_2, vitoria_3; as antigas em entrada_2, golpe_2, golpe_3,
especial_2, ult_2, fatal_2, provoca_3, provoca_4 e vitoria_4 a vitoria_6. A frase na tela é sempre a que ele fala
(`BORDOES_2` em fight.gd para a entrada). Nenhum outro lutador mudou. Cópia de antes: tag `fudjango-v5.10.5` ou commit b48d8fe.

## Versão 5.10.5 (2026-12-25) — padrão 9, etapa 1: relógio fixo da luta (na main, a pedido do Sanka)

A luta anda sempre em passos iguais de 1/60 s, em qualquer aparelho (`scripts/fight.gd`: `PASSO`, `_process`, `_passos`).
Celular lento (30 quadros por segundo) faz 2 passos por quadro; rápido faz 1. Tremida pequena de quadro conta como um passo
exato; travada longa faz no máximo 4 passos. Na rede, o estado sai só no último passo do quadro. Lutadores, golpes, controles,
vozes, cenários e animações não mudaram. Backup do `fight.gd` anterior: pasta do projeto `fudjango-backup/etapa1-relogio-antes`.
- Teste novo: `godot --headless --path . --fixed-fps 60 tools/testes/_relogio.tscn` (`RELOGIO_RESULT`). O mesmo combo, apertado
  no mesmo instante, dá o mesmo dano a 60, 45 e 30 quadros nos 28 lutadores (antes: só 16 de 28 iguais a 30 quadros).
- Tabela de quadros (só leitura): `godot --headless --path . --fixed-fps 60 tools/testes/_quadros.tscn -- --csv=/tmp/quadros.csv`.
- Lutas automáticas (`--sim`) agora rodam em passos de 1/60 s, como o jogo de verdade (antes, em 1/30 s).

## Versão 5.10.4 (2026-12-25) — voz oficial do Mathias

As 13 falas do Mathias (`assets/audio/voz/mathias_*.ogg`) deixaram de ser voz de computador: agora são trechos da gravação
real entregue pelo Sanka (só corte de pausas, limpeza de ruído e volume; timbre e tom não mudaram). São 7 trechos;
golpe_2/3, ult, fatal e vitoria_3/4 repetem trechos. As frases na tela (bordão, provocações, vitória) batem com a voz.
`tools/make_voices.py` não gera mais voz do Mathias. Nenhum outro lutador mudou. Cópia de antes: branch `backup-fudjango-5.10.3`.

## Versão 5.10.3 (2026-12-24) — corpos de Kelvin, Barolo, Sanka, Gaston e Alexandre

Correção dos recortes das artes novas de 24/12 (`tools/make_rigs.py`, fichas no fim de `ETAPA4`). Desenhos (assets/sprites),
rostos, vozes, golpes e números não mudaram.
- Kelvin: sem buraco na barriga; o braço do soco fica ligado ao ombro; a coqueteleira aparece inteira quando a mão da frente sai.
- Barolo: o rolo de massa não cobre mais o rosto (vai com o tronco, `mao_fixa: "b"`); sem manchas atrás do espaguete.
- Sanka (as 4 artes): o violão fica inteiro com o corpo e a mão de trás tocando; o soco sai com o braço da frente.
- Gaston: a capa é uma peça só atrás do corpo, inteira também por trás das pernas (`"rabo"` com `"inteira"`).
- Alexandre: sem mancha perto da garrafa.

## Versão 5.10.2 (2026-12-24) — na main, a pedido do Sanka

Tudo do APK de teste 5.10.2-teste (abaixo) foi para a main. Configuração oficial: pacote `com.clandestino.fujangofight`,
preset "Android" código 75, versão 5.10.2 (o preset "Android TESTE" continua só para os APKs de teste).
`Net.PROTO` subiu para 4: o jogo em 2 celulares pede os dois na 5.10.2 (a 5.9.15 não conhece o Sanka).
O progresso salvo continua: o jogo só acrescenta dados novos. O APK oficial é assinado pelo dono com a chave dele.

## Versão 5.10.2-teste (2026-12-24) — artes novas de 7 lutadores, Sanka Brunelli e Milly de apoio

Terceira versão de teste, na branch `claude/project-thread-ir6wpa` (não está na main). Junta a 5.10.1-teste
(`claude/project-thread-me9dee`), o Sanka Brunelli (`claude/project-thread-aw6pr1`), a Milly de apoio no super do
Sanka (`claude/project-thread-h5uodq`) e as artes pintadas novas que o Sanka mandou em 24/12/2026.
- Artes novas: Evilásio, Barolo, Alexandre, Gaston, Milly, Kelvin e Léo. Recorte em `tools/artes_novas_recorte.py`
  (fundo, respingos, sombra e reflexo saem; nada é repintado), esqueletos em `tools/make_rigs.py`, retratos novos de
  Evilásio, Barolo, Alexandre e Léo em `tools/artes_novas_retrato.py` (Gaston, Milly e Kelvin mantêm o retrato pintado).
- Evilásio: a caixa de som fica no chão ao lado dele na luta (`assets/img/fx/evilasio_caixa.png`, ficha `"no_chao"`,
  `tools/evilasio_caixa.py`); o copo está na mão da frente (`mao_fixa: "f"`).
- Gaston: a capa vem pintada na arte; a capa que balança fica só no Rato Poderoso (`"capa_so_forma"`).
  O esqueleto do Rato Poderoso continua o antigo (`GASTON_ANTIGO` em `make_rigs.py`).
- Kelvin: parado segura a coqueteleira com as duas mãos (`sem_descanso`, `mao_fixa: "b"`).
- As formas de poder (Rei da Resenha, Rato Poderoso) não mudaram.
- Chave de teste NOVA (a das 5.10.0/5.10.1 se perdeu): para instalar, desinstale o Fudjango TESTE antes. O jogo
  oficial não é afetado.

## Parceira de apoio: Milly no Super Disco da Destruição do Sanka (2026-12-24)

Branch `claude/project-thread-h5uodq` (a partir da branch do Sanka, `claude/project-thread-aw6pr1`). Ainda fora da main.
- O super do Sanka passou a se chamar **Super Disco da Destruição** (antes "Show no Clandestino").
- Quando o super acerta, sem outro botão: o adversário vira um disco de vinil, a **Milly** aparece em miniatura
  (o próprio boneco dela, com a arte, o esqueleto e as animações do jogo, menor), faz o remix (mãos no disco num
  vai e volta cada vez mais rápido, cabeça e corpo na batida), o disco gira e acelera, a batida acelera, saem ondas
  de frequência, luz colorida e partículas na batida; no fim ela faz o golpe final de DJ ("DROP!"), o disco explode
  numa onda sonora, o adversário volta à forma normal e só então leva o dano do super. A cena dura 3 s e a Milly
  sai junto com a explosão (também se o round acabar no meio).
- Personagens de apoio para todos: `scripts/apoio.gd`. Cada lutador pode ter um parceiro exclusivo no KIT dele
  (chave `"apoio"`: quem, golpe, cena, escala). Hoje só o Sanka tem (Milly). Se a arte da Milly mudar, a miniatura
  muda junto (usa os arquivos dela, sem cópia).
- Arquivos mudados: `scripts/apoio.gd` (novo), `scripts/lutadores/sanka.gd`, `scripts/fighter.gd` (super com apoio),
  `scripts/fight.gd` (captura "remix", câmera da cena), `scripts/fighter_model.gd` (pose de DJ do parceiro).
- Testes novos: `tools/testes/_apoio.tscn` (Super Disco contra os 28 lutadores, super da Milly igual, chefão de
  7 vidas, nocaute, fim de round; `APOIO_RESULT`) e `tools/testes/_apoio_toque.tscn` (com tela, botão de toque ULT;
  `APOIO_TOQUE_RESULT`).

## Versão 5.10.1-teste (2026-12-23) — músicas dos 21 países e Kelvin mais forte

Segunda versão de teste, na mesma branch `claude/project-thread-me9dee`, por cima da 5.10.0-teste.
- Entrou: música própria para cada um dos 21 países novos (branch `claude/project-thread-6t5vtk`) e o Kelvin
  mais musculoso, com pernas mais grossas e retas (branch `fudjango-bonecos`, commit 7cf206f).
- Kelvin: tirada a ponta que sobrava na lateral da bermuda, do lado de trás (`kelvin_Lbody.png`, linhas 399 a 471
  na beira esquerda, e a ponta da barra em `kelvin_Lbleg.png`). Rosto e o resto do desenho não mudaram.
- Mesmo pacote de teste e mesma chave de teste da 5.10.0-teste: instala por cima do TESTE anterior sem perder o progresso de teste.

## Versão 5.10.0-teste (2026-12-23) — tudo junto para testar no celular

Versão só de teste, na branch `claude/project-thread-me9dee` (não está na main). Junta as partes abaixo, criadas
separadas a partir da main 5.9.15 (`3140886`, versão de segurança): modo história e telas, equilíbrio e carga do
turbo, bonecos, vozes naturais, figurantes nos 27 cenários e abertura nova. As músicas novas por país ainda não entraram.
- APK de teste: preset "Android TESTE" em `export_presets.cfg`, pacote `com.clandestino.fujangofight.teste`,
  nome "Fudjango TESTE". Instala AO LADO do jogo oficial (não por cima): progresso separado, assinado com uma chave
  de teste só para isso. O preset "Android" oficial continua igual (5.9.15, código 74).
- Vozes: Mathias, Gaston e Alexandre continuam com as vozes da main; os outros 24 com voz nova (Kokoro).

### Modo história no estilo Street Fighter

- **27 cenários pintados na história**: os 26 capítulos das Sagas 1 e 2 trocaram os 9 cenários antigos (feitos em código) por cenários pintados, um diferente para cada capítulo (ex.: Vila do Sertão = Brasil, Bar Clandestino = Velho Oeste/saloon, Rio do Jacaré = Tailândia, Fábio = México). Os números dos capítulos não mudaram, então o progresso salvo continua valendo.
- **Fase bônus: destruir o carro**: depois da 4ª, 8ª, 12ª... luta de cada saga (e depois da 4ª luta do arcade) vem a fase bônus em Cuba: 30 segundos para destruir um carro. Ele quebra em 4 etapas (vidros, capô e porta, rodas e para-choque, destruído). Dá para pular o bônus.
- **Saga 3: Torneio Mundial** (começa liberada, progresso próprio em `saga3_cleared`): 4 lutas, bônus, 4 lutas, bônus, SEMIFINAL (Rato Neon) e o CHEFÃO FINAL.
- **Fudjango é o chefão final**: o mesmo chefão do arcade (Gato Negro, sempre transformado, sete vidas). Só aparece no fim do arcade e do Torneio Mundial e saiu de todas as telas de escolha (luta rápida, versus, treino, Wi-Fi, história, arcade e torneio). Ele continua na galeria de personagens.
- **Lutador livre**: história, arcade e torneio abrem a tela de escolha antes (26 lutadores). A escolha fica salva (`lutador_escolhido`). Save antigo com o Fudjango escolhido passa para o Curumim.
- **Voltar**: botão "◀ Voltar" fixo no alto das telas de escolha e da narração; o botão voltar do celular (e o Esc) volta uma tela (na luta abre e fecha a pausa) e não fecha mais o jogo (`quit_on_go_back=false`).
- **Narração**: botão grande CONTINUAR, além de tocar em qualquer lugar.
- **Letras maiores**: nenhuma letra de menu menor que 22 (`UI.MIN_LETRA`); narração e retratos da escolha maiores.
- Testes novos: `tools/testes/_historia.tscn` (sem tela, `SAGAS_RESULT`) e `tools/testes/_telas.tscn` (com tela, toques de dedo, `TELAS_RESULT`).
- Não mudou: lutadores, rostos, artes, vozes, músicas, golpes e equilíbrio.

### Equilíbrio dos lutadores e carga do turbo

- Lutas automáticas computador x computador (nível 2, 1.404 lutas): antes iam de 24% (Barolo, Fábio) a 74% (Pantera);
  agora todos ficam entre cerca de 38% e 62%. O Fudjango não foi mexido (vai virar o chefão final).
- Só números mudaram: a força dos golpes ("power") de 25 lutadores; Jurema e Tatu Bala um pouco mais lentos (3,5),
  Zé um pouco mais rápido (3,0) e a transformação da Jurema acelera menos (1,2). Golpes, poderes, visual e vozes iguais.
- Lado esquerdo: o jogador da esquerda agia primeiro em cada quadro e ganhava toda troca de golpes no mesmo instante
  (57% das lutas). Agora a vez alterna a cada quadro (`step_flip` em `scripts/fight.gd`) e fica em 50%.
- **Carga do turbo (todos os 27)**: sem energia para transformar, segure **TRF** (teclado T) e o lutador carrega
  parado, com a aura e o efeito da própria transformação na cor dela (20 de energia por segundo). Soltar, apertar
  outro botão ou levar um golpe para a carga. Com meia barra, um toque no TRF transforma, como antes. Alexandre
  carrega bebendo a garrafa, Barolo o Campari e Kelvin o martini (`CARGA_PROP` em `scripts/fight.gd`). O botão TRF
  mostra "segure: carregar" e "CARREGANDO...". O computador também carrega quando está longe. Na rede, o TRF
  segurado vai no fim da lista do controle (celular com versão antiga continua jogando). Teste:
  `tools/testes/_carga.tscn` (`CARGA_RESULT`; com tela, `-- --so=<id> --foto=/pasta` tira uma foto).
- Lutas automáticas com a carga ligada: todos entre cerca de 38% e 64%; lado esquerdo 52%.

### Revisão dos bonecos
- Parado natural: ninguém fica mais com a guarda levantada mais alta que o desenho, pulando no lugar ou gingando; só a respiração. A guarda e os golpes saem quando o jogador manda.
- Kelvin: parado com os braços soltos ao lado do corpo (antes mão na cintura) e sem balançar de um lado para o outro (de 8 cm para menos de 1 cm). Mesmo braço solto para Léo, Jacaré, Carneiro e Raposa.
- Queda: o corpo deitado gira até ficar reto no chão, braços e pernas na linha do tronco, quique curto (9 cm em vez de 24 cm) e nada fica flutuando (antes até 12 cm acima do chão).
- Kelvin bem mais musculoso (pedidos do Sanka "mais músculo" e "arrumar as pernas"): ombros, peito e braços 28% mais largos (`tools/corpo_forte.py` ID=kelvin LARG=1.28 CX=0.5 Y0=0.6 Y1=0.7), pernas 28% mais grossas em volta da própria linha e músculos mais marcados na pele (`tools/pernas_fortes.py` LEG=1.28 DEF=0.65), pés mais juntos parado (pernas retas) e braços soltos colados ao corpo; esqueleto refeito com `tools/make_rigs.py kelvin`. A cabeça é copiada pixel por pixel: o rosto não muda.
- Fora o Kelvin, rostos e artes não mudaram. Arquivo mudado: scripts/fighter_model.gd. Testes novos: tools/testes/_bonecos_mede.tscn (mede balanço e queda) e _bonecos_ver.tscn (gera as imagens).

### Vozes naturais
- 24 lutadores com voz nova gerada pelo Kokoro (modelo Apache-2.0, offline, `tools/make_voices_ia.py`), sem
  mudar o tom e sem eco. Barolo grita em italiano. Mathias, Gaston e Alexandre ficaram com as vozes da main.
  Volumes em `scripts/ganhos_voz.gd`.

### Figurantes nos 27 cenários
- Plateia e passantes de cada país no fundo, que acenam e vibram com os golpes, e enfeites que se mexem
  (bandeirinhas, pipas, lanternas, pétalas, carros, balões...). Tudo em `Arena.FIGURANTES` (`scripts/arena.gd`),
  desenhos feitos por `tools/make_figurantes.py`. No modo leve aparecem menos. Teste com tela: `tools/testes/_cenarios.tscn`.

### Abertura nova
- Abertura de fliperama (~13 s, original): "27 GUERREIROS / UM SÓ CAMPEÃO", cortes rápidos dos lutadores, VS,
  silhueta do chefão Fudjango e o logotipo com os 27 retratos. Um toque pula. Só `scripts/screens/splash.gd` mudou.

## Versão 5.9.15 — Transformações com corpo e golpes próprios

- **Rato Poderoso (Gaston)**: corpo próprio na transformação (assets/sprites/gaston_rato.png, feito por tools/gaston_rato.py a partir do desenho aprovado): tronco largo, pelo cinza e cauda. Rosto, máscara, camiseta e capa iguais; o desenho normal do Gaston não mudou. Mordida, Investida, Rabada e Chicote de Cauda têm animação própria (KIT.tr.anim) e o impacto sai da boca e da cauda ("limb": "head" / "cauda"). Ao se transformar, os braços ficam baixos.
- **Gato Negro (Fudjango)**: Rasteira Felina e Salto do Gato Negro com animação própria (antes eram chutes).
- **Rainha do Vinil (Milly)**: a Milly mixa o disco enquanto ele toca, o vinil não afunda mais no chão e solta uma onda no chão a cada quatro batidas.
- Teste novo: tools/testes/_formas.tscn (alcance dos dois lados, chão, volta ao desenho normal).

## Versão 5.9.14 — Etapa 4, parte 1: manchas e rabos

- **Jacaré, Carneiro, Raposa, Jaguar, Pantera e Alexandre**: braços recortados à mão (make_rigs.py, "ETAPA4"). O tronco escondido atrás dos braços foi pintado com a roupa do próprio desenho ("fundo"), sem a mancha lisa; o braço continua ligado ao ombro no soco.
- **Jaguar**: a lateral do colete não balança mais junto com o rabo.
- **Rato Neon e Jurema**: o rabo é uma peça só, da ponta até o quadril, também por trás das pernas ("rabo").
- Desenhos originais (assets/sprites), rostos, vozes, golpes e fichas não mudaram. Os outros lutadores não mudaram.

## Versão 5.9.13 — Gato Negro, Rato Poderoso e Rainha do Vinil

- **Fudjango — GATO NEGRO** (transformação): "Eu sou o Gato Negro!". O pelo fica negro, cinza e listrado (olhos verdes, chapéu e roupa ficam), garras com energia verde, mais rápido e mais forte. Golpes próprios da forma: Patada Sombria, Garra Energizada, Rasteira Felina, Salto do Gato Negro, Bote do Gato Negro, Garra de Energia e Redemoinho das Sete Vidas.
- **Chefão final do Arcade**: depois das sete lutas vem o GATO NEGRO, sempre transformado e com **sete vidas** (contador na tela; a cada vida perdida ele volta com a vida cheia).
- **Gaston — RATO PODEROSO**: "¡Dale, dale! ¡Ahora van a conocer al verdadero ratón!". Fica bem maior e mais forte; golpes próprios: Mordida (rouba energia), Investida do Rato, Rabada, Chicote de Cauda, Mordida do Rato Poderoso e Rabada Rasteira. Desenho, braços, capa e rosto do Gaston não mudaram.
- **Milly — RAINHA DO VINIL**: o adversário vira o selo do disco e gira junto; a Milly mixa com batida a cada tempo, scratch, ondas de choque e o disco pulsando, e fecha com a MIXAGEM FINAL (explosão do disco). A captura dura mais e tira mais vida.
- Novo teste: tools/testes/_chefe.tscn (chefão com sete vidas).

## Versão 5.9.12 — Sobrenome do Fábio

- O sobrenome do Fábio agora está certo: **Fábio Mirabelli** (com I no final) no nome, no supremo "Tsunami Mirabelli", na história e nas falas.

## Versão 5.9.11 — Camisa do Gaston e força do Evilásio

- **Gaston**: a marca registrada da camisa saiu e no lugar entrou um rato desenhado para o jogo (`tools/estampa_gaston.py`). Só a área da estampa mudou; rosto, máscara, corpo e capa iguais.
- **Evilásio** no nível dos outros: um pouco mais rápido (3,6) e mais forte (1,21); Bênção (A) e Rasteira (X) saem antes e batem mais. Golpes, poderes, vozes e visual são os mesmos.
- Versão anterior guardada na branch `backup-fudjango-5.9.10`.

## Versão 5.9.10 — Etapa 3, parte 1: volumes

- **Falas mais claras**: cada fala tem seu ajuste de volume (`scripts/ganhos_voz.gd`, gerado por `tools/medir_vozes.py`; rode de novo ao trocar ou incluir vozes).
- **Música abaixa quando alguém fala** (8 dB na fala inteira, 3 dB no grito curto) e volta sozinha; os efeitos abaixam 5 dB na fala inteira.
- **Músicas no mesmo nível** (`Sfx.MUSIC_DB`), inclusive a capoeira do supremo do Evilásio.
- Limitador no volume geral (Android e PC) para não chiar quando muitos sons tocam juntos.
- Nenhum arquivo de som foi alterado. Teste: `tools/testes/_etapa3.tscn` e `tools/testes/etapa3_mede.py`.
- Versão anterior guardada na branch `backup-fudjango-5.9.9`.

## Versão 5.9.9 — Etapa 2: controles e rede

- **Botões fiéis ao nome**: A e X soltam sempre o golpe que mostram, também andando para a frente. Colado no adversário, → + A é a cotovelada e → + X a joelhada, como antes.
- **Letras maiores** nos nomes dos golpes dentro de A, B, X e Y (`TouchControls.fit_name`: até 3 linhas, na maior letra que couber).
- **Jogo em 2 celulares**: a Mixagem Corporal da Milly inverte os lados também de quem entrou na sala e aparece nos dois celulares; quem entrou vê os nomes dos golpes nos botões. O protocolo da rede mudou (PROTO 3): os dois celulares precisam da mesma versão.
- Teste: `godot --headless --path . --fixed-fps 60 tools/testes/_etapa2.tscn` (27 lutadores).
- Versão anterior guardada na branch `backup-fudjango-5.9.8`.

## Versão 5.9.8 — Etapa 1: combate justo

- **Golpe sem saída**: repetir o mesmo golpe na mesma sequência segura cada vez menos o adversário (STALE_MUL) e empurra mais; no máximo 12 acertos seguidos (COMBO_MAX), depois ele cai. Os combos exclusivos não perdem força.
- **ULT e SP** só interrompem um golpe se o poder puder sair (energia e tempo de espera): `Fighter.can_pay`.
- **Defesa andando**: DEF andando defende na hora. A esquiva continua com DEF e direção apertadas juntas (até 0,15 s de diferença).
- **Alcance**: o "reach" de cada golpe do kit agora vale na área de impacto (`Fighter.reach_bonus`), para mais ou para menos.
- **Pulo** apertado durante um golpe fica guardado e sai quando o golpe termina; apertar outro golpe depois cancela.
- Teste: `godot --headless --path . --fixed-fps 60 tools/testes/_etapa1.tscn` (27 lutadores).
- Versão anterior guardada nas branches `backup-fudjango-5.9.7` (código) e `backup-fudjango-apk-5.9.7` (jogos prontos).

## Versão 5.9.7 — Botões com o nome do golpe, Evilásio capoeirista e supremos por estilo

- **Botões mostram o golpe**: A, B, X e Y mostram o nome do golpe do lutador escolhido; ULT mostra o nome do supremo e TRF o da transformação.
- **SP ao vivo**: o nome embaixo do SP muda conforme a direção apertada (nada, frente, trás, baixo ou segurando DEF), para saber qual especial vai sair antes de apertar.
- **Evilásio capoeirista**: fica na ginga; Bênção (A), Meia-lua de Frente (B), Rasteira (X), Armada (Y), Armada Rodada, Rasteira do Rei, Chama pra Roda e a Esquiva da Ginga (DEF+SP). O berimbau só toca no supremo (Roda de Capoeira do Rei); os golpes normais não usam mais o efeito de nota musical.
- **Supremos com sequência própria por estilo de luta**: boxe (jabs rápidos e uppercut), pancada (marteladas com as duas mãos e pancada no chão), chutes (chutes em alturas diferentes e voadora), giro (gira entre os golpes) e capoeira. O Gaston fica com a sequência de sempre.
- **Fábio** agora diz "Olha a onda, tá de boa na Gamboa!" na sequência de golpes.

## Versão 5.9.6 — Gaston reto, com os braços soltos

- **Gaston**: corpo nas proporções do pôster (sem o alargamento), postura reta e os dois braços para baixo, com punhos fechados (o punho é o do desenho do chute no pôster). Sem "hang loose" no boneco; na defesa e nos chutes a mão não sobe. Capa, rosto e máscara iguais.
- **Soco reto** (POSTURA "soco_reto"): o braço estica na horizontal e volta, com o tronco quase sem inclinar. Só o Gaston usa.
- Ombro de trás inteiro e pé da frente recuperado do pôster.
- Não rodar `tools/corpo_forte.py` no Gaston: o desenho novo já é o definitivo.

## Versão 5.9.5 — Capoeira do Evilásio

- **Super do Evilásio** agora é a **Roda de Capoeira do Rei**: ginga na entrada e, a cada pancada, um golpe de capoeira (meia-lua de frente, armada com giro, martelo, queixada) até fechar com a meia-lua de compasso, com a mão no chão.
- Durante o super entra uma **música de capoeira** própria (berimbau no toque de São Bento, caxixi, atabaque, pandeiro, agogô e palmas), feita para o jogo. Depois de alguns segundos volta a música do cenário.

## Versão 5.9.4 — Bordão do Evilásio

- **Evilásio** agora fala "Me chama de Evilásio Madeira!" na sequência de golpes (bordão, como o Barolo e o Kelvin).

## Versão 5.9.3 — Milly com o braço inteiro

- **Milly**: arte recortada de novo do pôster original, agora com o cotovelo do "hang loose" inteiro (antes ficava cortado na borda). Rosto, roupa e cores iguais; dedos do pé direito recuperados e sombra roxa do chão removida.

## Versão 5.9.2 — Fudjango pirata, Léo novo, Fábio em pé e Kelvin ajustado

- **Fudjango** com a arte nova de gato pirata (chapéu com estrelas, colete e faixa vermelhos, tênis vermelho). Rosto e olhos verdes como na imagem.
- **Léo** com a arte nova (cabelo black power), na mesma pose de lobo.
- **Fábio Mirabelle** agora luta em pé: anda, corre e pula normal, com o "hang loose" na mão de trás. A prancha e o kite só aparecem na forma de poder.
- **Kelvin**: parado com as mãos na cintura, como no desenho; o braço estica no soco; tirado o caco laranja perto do pé e o borrão no ombro.
- Retratos novos do Fudjango, do Léo e do Fábio.

## Versão 5.9.1 — Milly e Niko completos
- Milly e Niko voltam a ficar parados como no desenho original (hang loose erguido): o braço abaixado deixava o ombro cortado e a mão de cabeça para baixo atravessando o corpo.
- Niko: o braço da garrafa foi recortado de novo (manga preta até o cotovelo; antebraço tatuado, mão e garrafa juntos), sem a "placa" preta em pé no ombro.
- Milly: o braço da frente leva só a pele (a alça e o lado do top azul ficam no corpo) e os dois ombros ganharam tampa.

## Versão 5.9.0 — Evilásio Pakadelao (duas posturas), braços do Mathias e guitarra do Curumim
- Sai o Tatu Ferro; entra EVILÁSIO PAKADELAO — O Rei da Resenha (scripts/lutadores/evilasio.gd), com DUAS POSTURAS: a normal (cabeça raspada, óculos, copo na mão e a caixa de som no ombro) e a forma de poder "Rei da Resenha" (segunda foto, hang loose), que entra na transformação. Poderes: Grave Pesado, Chama pra Resenha (puxa), Brinde do Rei (deixa tonto), Rodada de Resenha, Capa Real e o supremo Paredão do Rei. Ele é o chefe do capítulo "Resenha do Deserto".
- Motor: forma de poder com arte própria (KIT.tr.arte + tr.forma): ao transformar, o desenho e o esqueleto trocam inteiros (FighterModel.build com art_id). Pronto também para o Fábio (falta a arte dele em pé).
- Mathias: a paleta fica sempre na mão de trás (POSTURA "mao_fixa"), o soco não trava o cotovelo ("alcance" 0,88), o tronco gira menos ("giro" 0,3) e parado os braços ficam como no desenho (sem o braço esticado).
- Curumim: a guitarra inteira (corpo, braço, escala e tarraxas) é uma peça só presa ao tronco (make_rigs "attach_poly" com "menos_so_pele"); no soco a mão sai e a guitarra continua inteira.
- make_rigs.py: "attach_poly" (contorno à mão para objeto inteiro, com cor de capa ou recorte das mãos) e a limpeza de ilhas respeita o que foi escolhido à mão.

## Versão 5.8.0 — Mathias com arte nova e Fábio Mirabelle no lugar do Gorila
- Mathias: arte nova (pincel azul pingando na mão da frente, paleta na de trás). Recorte sem fundo, retrato novo, esqueleto com os braços recortados à mão e tampa do ombro (sem mancha quando o braço se mexe). Altura 1,76 mantida.
- Sai o Gorila do Morro; entra FÁBIO MIRABELLE — O Senhor das Ondas (scripts/lutadores/fabio.gd). Luta flutuando em cima da prancha (POSTURA "flutua": a perna e a prancha andam com o quadril, sem passos). Poderes: Onda de Energia (onda azul pelo chão que derruba), Voo do Kite (decola e cai por cima), Onda Gigante (onda pelo chão), Rodopio do Kite (dois golpes), Escudo de Vento (devolve poderes), transformação Senhor das Ondas e o supremo Tsunami Mirabelle. Frase de efeito: "Quando o vento chama, o oceano obedece!" (entrada, vitória e vozes).
- O Fábio também é o chefe final da história ("Ventania do Morro"), no lugar do Gorila; as falas da história foram ajustadas. Progresso salvo continua valendo (o capítulo mantém o mesmo id).
- make_rigs.py: opção "sem_sec" (lutador sem parte solta balançando).

## Versão 5.7.0 — revisão dos 27 lutadores
- Kelvin: o contorno da manga não fica mais solto no ombro, a mão que estava na cintura sai inteira com o braço (sem dedos esquecidos na bermuda) e, na joelhada, o punho não tapa o rosto.
- Pedaços soltos (todos): make_rigs.py ganhou duas limpezas automáticas. "ilhas_soltas": pedaço pequeno de uma peça que ficou separado dela e encosta em outra (ponta de rabo, bandana, cabo de martelo, cabeça da guitarra) passa para a peça em que encosta. "migalhas": restos de preenchimento que não encostam em nada saem da imagem da peça. Medido com tools/testes/_todos.tscn (SOLO=1) em parado, andando, soco e defesa: de 102 pedaços soltos (em 52 casos) para 22 (em 17 casos); os que sobraram são do próprio desenho (rabo que passa por trás da perna ou da saia, poeira no chão) ou migalhas de poucos pixels.
- Jurema: o rabo inteiro é uma peça só (antes a ponta ficava voando).
- Zé: braços recortados à mão; parado, ele fica com o martelo baixo na mão e o outro punho na cintura.
- Roqueiro: o braço da mão do rock foi separado da cabeça e agora fica abaixado quando ele está parado; o microfone continua na boca.

## Versão 5.6.0 — Kelvin Santana reconstruído (personagem-piloto)
- Ombros: o braço começa na costura da manga (antes levava uma cunha da camiseta até a gola, que virava uma lasca fina no ombro). A junta do ombro foi para o centro do deltoide e o corpo ganhou uma "tampa" do ombro: ao erguer o braço, o ombro e a axila mantêm volume.
- Guarda de luta própria (POSTURA "guarda"): o desenho é com a mão na cintura; agora ele luta com os braços cruzados à frente do peito, cotovelos para baixo e o punho nunca tapa o rosto.
- Soco direto sai da guarda e estica o braço inteiro (antes era puxado de volta para a cintura e o cotovelo subia).
- Biomecânica (POSTURA "bio", FighterModel._bio): ombro e quadril giram no golpe, o peso passa de uma perna para a outra, joelhos dobram, a outra mão protege. Cruzado sem "cair" para a frente; defesa e esquiva com guarda fechada.
- Só o Kelvin usa isso; os outros 26 lutadores, os poderes e os controles não mudaram.
- Folha técnica: tools/testes/_kelvin.tscn (CHAR=<id>) mostra cada movimento em 6 momentos.

## Versão 5.5.0 — cenários mais realistas e bichos que reagem à luta
- Os 21 cenários novos ganharam acabamento: névoa no horizonte, brilho do sol na água, luz e sombra nas construções e textura de tinta.
- Cada país tem seus bichos: gaivotas e araras voando, golfinhos pulando no mar, caranguejos e tartarugas na areia, camelos (Egito, Marrocos), lhamas (Peru), elefantes (Índia, Tailândia), cangurus (Austrália), macacos, flamingos, pinguins (África do Sul) e gatos.
- Os bichos reagem à luta: golpe forte ou nocaute faz as aves fugirem para o alto, o caranguejo correr e os outros pularem; o golfinho salta na hora.
- Fudjango agora fica com o braço de trás relaxado quando parado. Léo, Touro e Jurema continuam com a guarda de punho erguido (o punho faz parte do desenho da cabeça).

## Como o projeto está organizado
- **Motor:** Godot 4.5.1, renderizador Compatibilidade (OpenGL ES 3), para celulares intermediários.
- **Linguagem:** GDScript. As ferramentas (esqueletos, sons, cenários) são scripts Python em `tools/`.
- **Lutadores:** 30, todos em 2D: a arte do pôster (`assets/sprites/<id>.png`) animada por um esqueleto 2D
  de 14 ossos, calculado no código (sem quadros desenhados à mão).

| Onde | O quê |
|---|---|
| `scripts/lutadores/<id>.gd` | **Tudo de um lutador num arquivo só:** ficha (INFO), estilo de luta (ESTILO), poder à distância (PODER), postura e animação (POSTURA) e superpoderes (KIT) |
| `scripts/elenco.gd` | Lista dos lutadores (ROSTER) e acesso aos arquivos acima |
| `scripts/fighter.gd` | Lógica do lutador: movimento, golpes, combos, defesa, especiais, transformação, rede |
| `scripts/fighter_model.gd` | Desenho e animação: esqueleto 2D, peças, poses, aura, efeitos |
| `scripts/clan_super_power.gd` | Regras do sistema de superpoderes (como os KITs viram golpes) |
| `scripts/combat_data.gd` | Os 5 estilos de luta (rápido, pesado, acrobático, técnico, imprevisível) |
| `scripts/powers.gd` | Como os poderes à distância são montados na tela |
| `scripts/fight.gd` | A luta: rounds, câmera, HUD, projéteis, efeitos, rede |
| `scripts/char_db.gd` | Atalho para a ficha (`CharDB.get_char`) e comandos dos especiais |
| `assets/rigs/` | Esqueleto de cada lutador (gerado por `tools/make_rigs.py`) |
| `tools/testes/` | Cenas de teste (não vão para o APK) |

## Criar um lutador novo
1. Arte de corpo inteiro com fundo transparente em `assets/sprites/<id>.png` (altura 760 px) e retrato 256×256 em `assets/img/portrait_<id>.png`.
2. Copie um arquivo de `scripts/lutadores/` para `<id>.gd` e ajuste a ficha, o estilo, o poder, a postura e o kit.
3. Acrescente o id em `ROSTER`, `OPPONENTS` e `ARQ` de `scripts/elenco.gd`.
4. Marque as juntas (ombro, cotovelo, mão, quadril, joelho, tornozelo, frente e trás) em `JUNTAS`, dentro de
   `tools/make_rigs.py`, e gere o esqueleto: `python3 tools/make_rigs.py <id>`. O script recorta o desenho em
   peças (braço, antebraço, pernas, corpo, rabo), pinta o corpo por baixo dos membros e grava os pesos em
   imagens RGB (sem canal alfa: alfa zerado apagava os pesos).
5. Rode o teste: `godot --headless --path . --fixed-fps 60 tools/testes/_poderes.tscn -- --so=<id>`.

## Testes
- `tools/testes/_poderes.tscn`: testa os poderes dos 27 lutadores dentro da luta (golpes, combo, especiais,
  defesa, transformação, Ultimate, volta ao normal, vitória). Mostra uma tabela e `POWERS_RESULT ok=N falhas=M`.
- Luta automática IA x IA: `godot --headless --path . --fixed-fps 30 -- --player=fujango --sim=leo:japao:2:quick`.
- Rede local automática: um processo com `-- --nethost=fujango` e outro com `-- --netjoin=127.0.0.1:leo`.
- Convite da sala: em JOGAR COM AMIGO > CRIAR SALA aparecem WHATSAPP e COPIAR CONVITE (link do APK + código). Quem entra toca em Colar, ou o código entra sozinho se o convite estiver copiado.
- `tools/testes/_joystick.tscn` (com tela): arrasta o dedo no direcional e aperta os botões; confere andar, recuar,
  agachar, pular e golpes (`JOY_RESULT`).
- `tools/testes/_stick_andar.tscn`: direcional de andar no celular (28/12/2026, em teste: APK 5.10.52-stick-teste, código 127).
  Andar tem preferência: pular e agachar só com o dedo claramente para cima/baixo (o dedo que escorrega andando não pula
  nem agacha); trocar de frente para trás pede arrasto curto (o direcional fica todo apertado a 3/4 do raio); frente/trás
  liga em 0,28 e só solta abaixo de 0,15 (dedo tremendo não vira corrida nem recuo). Corrida, recuo, pulo na diagonal e
  comandos dos poderes continuam iguais. Números em `TouchControls` (ALCANCE, X_ENTRA, X_SOLTA, V_MIN, V_DIAG).
  Versão de segurança: main 5.10.52 (`ea1998e`). `STICK_RESULT`.
- `tools/testes/_chao.tscn`: lutas IA x IA medindo se alguma parte do corpo passa para baixo do chão (`CHAO_RESULT`).
- `tools/testes/_corpo.tscn` (com tela, `--write-movie`): cada lutador em 7 poses lado a lado (parado, andando,
  soco forte, chute alto, chute baixo, combo, defesa) para conferir braços, pernas e corpo. `CHARS=a,b` escolhe quem.
- `tools/testes/_toque_inicio.tscn` (com tela): toca na tela inicial e confere se chega no menu (`TOQUE_RESULT`).
- `tools/testes/_fatal.tscn` (com tela): luta computador x computador até o fim, conferindo TERMINE -> FATALITY ->
  vitória (`FATAL_RESULT`). `P1=ze P2=gorila` escolhe quem.
- Vozes: `python3 tools/make_voices.py` (espeak-ng + vozes brasileiras MBROLA) gera `assets/audio/voz/`.
  Fatalities de cada lutador: `scripts/fatalities.gd`.
- `tools/testes/_revisao.tscn` (com tela): uma luta completa com cada um dos 27 lutadores (`REV_RESULT`).
- `tools/testes/_memoria.tscn` (com tela): memória de vídeo e RAM na tela inicial, personagens, menu e lutas (`MEM_RESULT`).
- Outras cenas de conferência visual: `_animsheet`, `_queda`, `_andar`, `_linha`, `_demo_poderes`, `_vitrine_poderes`.

## Elenco novo (dez/2026, versão 5.2.0)
- Saíram: Boto, Cobra, Naja, Galo de Ouro, Galo Turbo, Galo Bravo e o rato Gastão (cópia de tudo na tag
  `backup-elenco-antigo-5.1.0`). As fases da história deles ficaram com os novos (o progresso salvo continua).
- Entraram (artes aprovadas, recortadas de corpo inteiro; braços recortados à mão com `arm_polys` em
  `tools/make_rigs.py`):
  - **Gaston Cara de Rato**: Pizza Faminta (pizza gigante que morde e solta queijo), Mordida de Rato.
  - **Milly DJ Milagros**: Disco Onda Sonora (o vinil para, puxa o adversário e prende dentro do disco),
    Mixagem Corporal (adversário de cabeça para baixo e com os lados trocados por 4 s), vitória dançando.
  - **Nikoloco**: Jato de Fernet com Cola, Garrafa Aprisionadora (preso na garrafa 2,2 s), Garrafa Congelada
    (congela 1,5 s e o gelo quebra).
  - **Kelvin Santana**: Coqueteleira Humana (prende, sacode 1,8 s e devolve), Shake Duplo (dois acertos),
    Sequência de Garrafadas (três garrafas e o combo A-B-B).
- Capturas: o golpe com `cap` (garrafa, coqueteleira, vinil, gelo) deixa o adversário no estado `captured`
  (não age, não leva outro golpe) por `cap_t` segundos; ao sair leva `cap_dmg`. O visual fica em
  `fight.gd` (`_cap_fx_*`). Imagens dos poderes: `tools/make_fx_poderes.py` -> `assets/img/fx/`.
- Teste: `tools/testes/_capturas.tscn` (`CAP_RESULT`).

## Versão 5.4.0
- Braços em repouso: quem foi desenhado com um braço num gesto (Gaston, Milly e Nikoloco com o "hang loose",
  Mathias com o pincel esticado) agora descansa o braço em posição natural. POSTURA "descanso" no arquivo do
  lutador: {"f"/"b": [frente, altura]} em comprimentos de braço a partir do ombro (scripts/fighter_model.gd,
  _apply_rig). Golpes, guarda e especiais partem dessa posição.
- 27 países: os 6 antigos + 21 paradisíacos pintados por tools/paint_paraisos.py (Maldivas, Grécia, Tailândia,
  Bali, México, Taiti, Fiji, Seychelles, Jamaica, Cuba, Egito, Marrocos, Índia, Peru, Austrália, África do Sul,
  Itália, Portugal, Filipinas, Vietnã, Costa Rica). Cada um usa a música mais parecida ("music" no tema).

## Versão 5.3.2
- Rostos intactos: Kelvin, Gaston e Mathias são alargados só do pescoço para baixo; a cabeça é copiada pixel por
  pixel do desenho aprovado (o Mathias antes tinha sido esticado inteiro, rosto junto).

## Versão 5.3.1
- Kelvin volta ao nível dos outros (força 1,03) mas com o corpo mais musculoso (`tools/corpo_forte.py`:
  ombros, peito e braços mais largos; o rosto não muda) e guarda de lutador.
- Gaston também alargado sem mexer no rosto/máscara.
- Milly mais baixinha (1,58 m). Mathias mais baixinho (1,76 m) e mais gordinho (desenho 15% mais largo).

## Versão 5.3.0
- Kelvin mais forte (força 1,16, mais rápido) e com um poder a mais: **Taça Martini** (↓ + SP, deixa tonto);
  a Coqueteleira Humana termina servindo na taça martini.
- Barolo mais fraco (força 0,86) e comemora a vitória bebendo um Campari (`"prop"` na vitória do kit).
- Mathias: Ultimate **Desenha a Alma** (`"finish": "alma"`): a alma do adversário sai do corpo, é desenhada no ar,
  volta, e o Mathias rouba energia.
- Gaston mais forte (ombros, peito e braços alargados por `tools/corpo_forte.py`), mais rápido ("ligeirinho")
  e com capa vermelha (`"capa"` na ficha; a capa segue os ombros e balança).
- Falas: todas as antigas continuam; variações novas em `scripts/falas.gd` (gritos e falas espontâneas no meio da
  luta, com legenda) e as frases de vitória da ficha agora também são faladas.

## Controles (tela de toque)
| Ação | Como fazer |
|---|---|
| Andar / pular / agachar | Direcional ou botão de pulo |
| Golpes | A soco, B soco forte, X chute, Y chute forte (cada lutador tem os seus) |
| Defesa / contra-ataque / esquiva | Segurar DEF / DEF na hora do golpe / DEF e direção juntas |
| Especiais | SP parado ou ↓↘→ + SP, → + SP, ← + SP, ↓ + SP |
| Defesa especial | DEF + SP |
| Transformação | TRF (metade da barra; no Fudjango, TRF de novo = Supremo) |
| Ultimate | ULT com a barra cheia |

Teclado: setas ou WASD, J U K I = A B X Y, L defesa, O especial, T transformar, H supremo, Esc pausa.
Controle físico: A B X Y, L1 defesa, R1 especial, R2 supremo, L3/R3/Select transformar.

## Jogo em 2 celulares
Os dois precisam estar na **mesma versão**. O jogo confere isso ao entrar na sala (`Net.PROTO` em `scripts/net.gd`)
e avisa se forem diferentes. Mude `PROTO` sempre que mudar o que vai e volta pela rede.

## Gerar o APK (sem Android Studio) e atualizar sem perder o progresso
1. Exporte sem assinatura (o preset já está com `package/signed=false`):
   `godot --headless --path . --export-release "Android" /tmp/fj.apk`
   (o Godot só confere se as pastas `platform-tools` e `build-tools` do Android SDK existem).
2. Assine com a chave do jogo: `python3 tools/assinar_apk.py /tmp/fj.apk FudjangoFight-vX.Y.Z.apk fudjango-release-2026.keystore`
   (a senha é pedida na hora). A chave e a senha ficam **fora** do repositório, guardadas pelo dono do jogo.
   Certificado da versão 4.3.0 em diante (SHA-256): `dbc9c576ec248424a0c4d7c5622dcddb8c784caf715f948653dac516b5207d44`.
3. Antes de cada versão nova aumente o **código de versão** (`version/code` em `export_presets.cfg`)
   e o `config/version` em `project.godot`.

Mesmo pacote (`com.clandestino.fujangofight`) + mesma chave + código maior = instala por cima sem perder nada.
O progresso fica em `user://fujango_save.cfg`; o jogo só acrescenta dados novos e nunca apaga os antigos.
Os APKs **não** vão para o repositório; guarde-os fora dele.

### APK oficial gerado pelo GitHub (assinatura automática)
O fluxo `.github/workflows/fudjango-apk.yml` faz os passos acima sozinho: roda a cada envio para a main que mexe em
`fudjango-fight/` e também pelo botão **Run workflow** (aba Actions > "FUDJANGO - APK oficial assinado").
A chave fica só nos **segredos** do GitHub (Settings > Secrets and variables > Actions), nunca no repositório:
- `FUDJANGO_KEYSTORE_B64`: o arquivo `.keystore` convertido em texto base64;
- `FUDJANGO_KEYSTORE_SENHA`: a senha da chave.

O fluxo exporta com Godot 4.5.1, assina com `tools/assinar_apk.py`, confere com `tools/conferir_assinatura.py` e com o
`apksigner` que o certificado é o oficial (se não for, para e não publica), e publica o APK na página de Releases com a
etiqueta `fudjango-vX.Y.Z` (sem virar a "última versão" dos outros apps do repositório). Versão que já tem página não é
publicada de novo: suba a versão antes. Sem os segredos, o fluxo para com um aviso dizendo o que falta.

## Computador e navegador
- Windows: preset "Windows" (exe + pck). Teclado: W A S D anda, ESPAÇO pula, J/U soco fraco/forte, K/I chute fraco/forte,
  L defesa, O especial, H supremo, T transformar, ESC pausa. Controle de videogame também funciona.
- Navegador (iPhone/iPad e computador): preset "Web" (sem threads, texturas para celular e computador). Precisa ser
  hospedado num site (ex.: itch.io, enviando o zip da pasta web). No navegador não existe o modo Wi-Fi.
- No computador sem tela de toque os botões da tela ficam escondidos.
