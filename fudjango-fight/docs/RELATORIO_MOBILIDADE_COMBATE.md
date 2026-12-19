# FUDJANGO FIGHT — Relatório de mobilidade, combate e controles (v2.9.0)

## 1. Auditoria (antes das mudanças)

| Item | Situação encontrada |
|---|---|
| Engine | Godot 4.5.1, GDScript, renderizador GL Compatibility (Android) |
| Personagens | 28 lutadores em 2D: a arte dos pôsteres num plano subdividido dentro das arenas 3D. Os modelos 3D antigos (Blender/GLB, 52 ossos) continuam no projeto, mas não são exibidos. |
| Esqueleto | Esqueleto 2D de 13 ossos (v2.7–2.8) com pesos gerados por `tools/make_rigs.py` |
| Pulo | Saía do chão no mesmo quadro (sem preparação); mesma altura para todos; aterrissagem só visual |
| Golpes | 9 golpes normais com startup/active/recovery separados; soco 1 e soco 2 usavam o mesmo braço |
| Defesa | Bandeira "golpe baixo" existia mas não fazia efeito: defesa em pé segurava tudo |
| Controles | SOCO, CHUTE, DEFESA, PULO, ESPECIAL, FÚRIA; especiais só com direção + botão |
| Especiais | Mesma mecânica para todos (mudavam só nome e visual do projétil) |
| Câmera | Já suave (interpolação exponencial) e acompanhando pulos |

## 2. O que foi implementado

**Esqueleto e IK (CharacterRigSystem — `fighter_model.gd`, `shaders/sprite.gdshader`, `tools/make_rigs.py`)**
- 13 ossos: quadril (root), tronco, cabeça, braço e antebraço (×2), coxa e canela (×2), pé (×2).
- IK de 2 ossos para mãos e pés; joelhos e cotovelos dobram como no desenho.
- Pés travados no chão (foot locking) com passos previstos; tornozelo flexiona ao levantar o pé.
- Juntas ajustadas à mão para Fudjango, Barolo, Jurema, Zé Artista e Rato Neon.

**Máquina de estados e animações (AnimationController / CombatStateMachine — `fighter.gd`, `fighter_model.gd`)**
- IDLE (postura de combate por estilo) → WALK/RUN (quadril gira com o passo) → GUARD → ATTACK → HIT → PREJUMP → JUMP → LANDING → RECOVERY → FALL → GET UP.
- Pulo em 6 fases: preparação (estado `prejump`, 0,07 s), impulso, no ar (joelhos recolhidos, braços equilibram, quadril gira conforme a direção), descida, aterrissagem (joelhos absorvem) e recuperação.
- Golpes com preparação → impacto → recuperação: jab, cross (braço de trás + giro do quadril), gancho (arco do braço + tronco), uppercut (pernas empurram), chute frontal, chute alto (quadril gira, braços equilibram), chute baixo, chute lateral aéreo, soco aéreo.
- Reações: golpe alto joga cabeça e tronco para trás; golpe baixo dobra o corpo para frente; cambalear com perda e recuperação de equilíbrio; queda com membros soltos; levantar empurrando com as pernas.

**Controles (PlayerInputController — `touch_controls.gd`, `fight.gd`)**
- Direcional de 8 direções (↑ pula, ↖ ↗ pulos para trás/frente, ↓ agacha, ↙ ↘).
- A soco rápido • B soco forte • X chute rápido • Y chute forte • DEF defesa • SP especial • ULT supremo.
- Retorno visual ao apertar; ULT apagado até a barra encher.
- Teclado (J U K I / L O H / espaço; J2 no teclado numérico) e controle físico Bluetooth/USB (controle 1 = J1, controle 2 = J2).
- Versus: cada jogador usa uma metade da tela.

**Combos (ComboSystem — `fighter.gd` CHAINS)**
- Buffer de entrada (0,18 s) e janela de cancelamento no impacto.
- Rotas: A-A-X, A-B-Y, A-X-X, ↓X-A, ↓A-X, no ar A-X, mais o combo exclusivo de cada estilo.

**Especiais (SpecialMoveSystem — `fighter.gd`)**
- Comandos: ↓↘→ + SP, ↓↙← + SP, →→ + SP, ↓ + SP (mais atalhos simples para o celular).

**Dados individuais (CharacterCombatData — `combat_data.gd`)**
- 5 estilos: Rápido, Pesado, Acrobático, Técnico e Imprevisível, cada um com tempo, força, empurrão, altura do pulo, janela de contra-ataque, armadura, ataques aéreos e variações próprias dos especiais (velocidade e tamanho do projétil, projétil duplo, investida com salto, giro com mais acertos, projétil ondulante).
- Somados à velocidade e força próprias de cada lutador e à sua personalidade de movimento (peso, agilidade, passo).

**Defesa alta e baixa (PhysicsCombatSystem — `fighter.gd`)**
- Chute baixo e rasteira só se defendem agachado; golpes aéreos só em pé.
- A IA agacha para defender golpes baixos.
- Projétil alto passa por cima de quem está agachado.

## 3. Testes (arena de testes `scripts/screens/mobtest.gd`)

| Teste | Resultado |
|---|---|
| Andar, recuar, correr | OK |
| Pulo parado / para frente / para trás (6 fases cada) | OK |
| Jab, cross, gancho, uppercut, chute frontal, alto, baixo, aéreo | OK (todos executados) |
| Combo A-A-Y | OK |
| Defesa alta contra jab | defendeu — OK |
| Defesa baixa contra chute baixo | defendeu — OK |
| Defesa em pé contra chute baixo (deve falhar) | levou o golpe — OK |
| Esquiva, queda, levantar, vitória | OK |
| Deslizamento de pé apoiado | 0,0000 m |
| ↓↘→ SP, ↓↙← SP, →→ SP, ↓ SP, SP parado | OK |
| Dois jogadores: botões e toques separados | OK |
| Lutas entre estilos (IA difícil × IA difícil) | estilos equilibrados (pesados 5 de 8 vitórias, várias no 3º round) |

## 4. Pendências e limites

- Os personagens são desenhos 2D: não há modelos 3D com malha, dedos articulados, física de roupa/cabelo nem ragdoll.
- Cada estilo compartilha a mesma base de golpes. O que muda entre estilos é tempo, força e variações. Animações totalmente exclusivas por personagem exigiriam desenhos próprios de cada pose.
- Em poses extremas (chute baixo esticado, joelho muito dobrado) a arte estica um pouco.
- Zé Artista: a imagem veio cortada embaixo, por isso parece "flutuar".
- Os controles físicos (Bluetooth) e o multitoque de dois jogadores precisam de teste real no celular.

## 5. Versão 3.0.0 — evolução cinematográfica (etapa 1)

- Poder exclusivo para cada um dos 28 lutadores (`scripts/powers.gd`): forma, cor e trajetória próprias (reto, em arco, bumerangue, rasteiro, 3 de uma vez, ondulando, raio).
- Apresentação dos lutadores antes do 1º round: close no rosto, cartão com nome, título e estilo (toque para pular).
- Câmera lenta e aproximação da câmera no início de cada especial.
- Trailer de abertura feito com o próprio jogo (`scripts/screens/trailer.gd`), exibido na 1ª vez e no botão TRAILER do menu.
- Clima: chuva na Torre e às vezes no Sertão, Praia e Selva.
- Pose de vitória própria de cada estilo (pesado bate no peito, técnico faz reverência, acrobático ergue a perna, rápido pula, imprevisível dança).

Não feito (exige produção externa): modelos 3D de alta qualidade, texturas PBR, pelos e roupas com física, vozes gravadas e sincronia labial.
Próximas etapas possíveis: cenas do Modo História com diálogos em balões e câmera, tela de carregamento, nova interface de menus.

## 6. Versão 3.1.0 — motor de animação profissional (skill de animação de luta)

- Movimento secundário: 14º osso para rabos, saias e acessórios, com física de mola (balança parado, fica para trás na corrida, atrasa nos pulos, treme ao levar golpe).
- Reações por tipo de golpe: soco leve, soco pesado, chute (alto ou na barriga), especial (gira e solta os braços) e ataque aéreo (esmaga para baixo).
- Personalidade individual (`MOVESET` em `fighter_model.gd`): cada lutador tem postura, altura da base, gingado, guarda, balanço do quadril ao andar, animação de vitória e animação de derrota próprias. Fudjango é explosivo e acrobático; Curumim, Gastão, Macaco, Raposa e Tatu Bala têm esquivas curtas e imprevisíveis.
- 14 animações de vitória e 5 de derrota (ajoelhar, sentar, mãos nos joelhos, balançar a cabeça, ombros caídos).
- Colisão: a distância mínima entre lutadores usa a largura real do corpo de cada um (Gorila e Touro não "entram" mais no adversário).
- Poderes pedidos: Barolo com "Espaguete do Poder" (golpes com nomes italianos); Curumim com "Cantoria do Curumim" (notas musicais, pose de canto); Porco Aranha com "Canto Hipnótico" (deixa o adversário tonto por 1,25 s com espiral sobre a cabeça).

### Testes individuais dos 28 lutadores (arena de testes completa)

| Teste | Resultado nos 28 |
|---|---|
| Andar, recuar, correr, 3 tipos de pulo (6 fases), aterrissagem | OK |
| Golpes jab, cross, gancho, uppercut, chutes frontal, alto, baixo e aéreo | OK (nos 8 pesados o jab é cancelado pelo combo antes da foto; a captura foi ajustada) |
| Defesa alta x jab | 28/28 defendeu |
| Defesa baixa x chute baixo | 28/28 defendeu |
| Defesa em pé x chute baixo (deve falhar) | 28/28 levou o golpe |
| Pé apoiado deslizando | 0,0000 m nos 28 |
| Esquiva, queda, levantar, vitória | OK |
| Dois jogadores (botões e toques separados), comandos de especiais | OK |

## 7. Versão 3.2.0 — jogar com amigo pelo Wi-Fi

- Saiu o Versus com dois controles na mesma tela.
- Entrou "JOGAR COM AMIGO (Wi-Fi)" (`scripts/net.gd`, `scripts/screens/online.gd`): cada um no seu celular, no mesmo Wi-Fi ou com um celular roteando para o outro. Não usa internet.
- Um toca em CRIAR SALA e aparece um código (ex.: 43.17); o outro toca em ENTRAR NA SALA e digita o código, ou toca na sala que aparece sozinha na lista.
- O celular de quem criou a sala calcula a luta; o do amigo envia os comandos e recebe o estado da luta em tempo real (vida, golpes, poderes, efeitos, placar).
- Revanche pelo celular de quem criou a sala; se alguém sair, a luta avisa e volta ao menu.
- Testes: dois jogos conversando pela rede, entrando pela lista e pelo código. Os dois terminaram com o mesmo placar e a mesma vida; os golpes do convidado chegaram e acertaram.
- Permissão de internet no Android: necessária para qualquer conexão (mesmo só no Wi-Fi). O resto do jogo continua funcionando sem internet.

## 8. Versão 3.5.0 — colisão real do desenho e testes A–L

- Acerto pelo desenho: o golpe só acerta quando a mão, o pé, o joelho ou a arma (rolo de massa, espaguete, pincel) encosta no corpo desenhado do adversário. As caixas de dano seguem braços, pernas, tronco e cabeça. Os poderes à distância também acertam o corpo desenhado.
- Três velocidades: caminhada, caminhada acelerada (segurando para frente: até 4 m/s) e corrida (dois toques).
- Andar agachado.
- Cotovelada e joelhada: para frente + soco/chute colado no adversário. Combo: cotovelada → joelhada → gancho ou chute alto.
- O segundo soco do combo virou gancho com a mão da frente, porque nos desenhos o braço de trás não alcança.
- Empurrão menor dentro do combo, para os 4 golpes encaixarem.
- Arena de testes com os testes A–L e modo rápido (`--mobquick`). Os 29 lutadores passaram em tudo: defesas, andar agachado, caminhada acelerada, combo de 4 golpes, contra-ataque, golpe fora do alcance que não pode acertar, supergolpe e pé sem deslizar.
