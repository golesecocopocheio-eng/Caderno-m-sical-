# FUDJANGO FIGHT 3D: O Desafio dos Guerreiros
Versão 1.1.0 (código de versão 2). Pacote Android: `com.clandestino.fujangofight`

Jogo de luta 3D 100% offline. Não usa internet, cadastro, login nem servidor.
O APK não tem permissão de internet (só a de vibração), então o Android bloqueia qualquer acesso à rede.

## Novidades da 4.0.0: superpoderes (ClanSuperPowerSystem)
Módulo `scripts/clan_super_power.gd`, só de dados, com um kit próprio para cada um dos 29 lutadores:
4 golpes normais exclusivos (A, B, X, Y), poder à distância + especial de assinatura, defesa especial
(DEF + SP), transformação (botão TRF, 50 de energia, 12 s), Ultimate com finalização própria, combo
exclusivo e vitória própria. Teclado: T transforma. Controle físico: L3, R3 ou Select transformam.
Teste automático dos 29: `godot --headless --path . --fixed-fps 60 tools/testes/_poderes.tscn`.

## Novidades da 1.1.0
- Nome oficial: **FUDJANGO**.
- Personagens refeitos: corpo orgânico com esqueleto (gerado no Blender pelo script `tools/build_chars.py`), pelo de verdade em camadas, olhos expressivos, listras que acompanham o movimento.
- Visual moderno: bloom, contraste, contra-luz nos lutadores, vinheta, câmera mais próxima, faíscas, anel de impacto e flash nos golpes fortes.
- HUD novo com retratos dos lutadores, barras inclinadas e estrelas de vitória.
- Configuração **Gráficos: Leve / Normal / Ultra**.

## O que tem nesta versão
- **Fudjango** em 3D (gato cinza listrado, olhos verdes, chapéu de couro meia-lua com estrela, botas, lenço vermelho, cinturão com cacto, cauda listrada).
- **5 adversários com IA (Fácil, Normal e Difícil)**: Capitão Carcará, Mathias o Pintor, Curumim Cara de Rato, Léo Cara de Lobo e Gastão Ligeirinho.
- **5 mundos**: Vila do Sertão, Praia Tropical, Reino Submarino, Ilha das Nuvens e Torre do Carcará.
- **Modos**: Jogar (luta rápida), Modo História com mapa e missões, Arcade (5 lutas), Torneio (Copa do Sertão, 3 lutas), Treinamento, Personagens e Configurações.
- **Combate**: socos, chutes, pulos, defesa, contra-ataque, esquiva 3D, combos, 4 especiais e 1 golpe cinematográfico por personagem, barras de vida e energia, rounds (melhor de 3), K.O. e tempo.

## Controles (tela de toque)
| Ação | Como fazer |
|---|---|
| Andar / pular | Direcional (esquerda) ou botão PULO |
| Golpes | SOCO, CHUTE |
| Combos | SOCO-SOCO-CHUTE, SOCO-CHUTE-CHUTE |
| Defesa | Segurar DEFESA |
| Contra-ataque | Apertar DEFESA bem na hora do golpe |
| Esquiva 3D | DEFESA + direção |
| Patada do Sertão | ESPECIAL parado |
| Investida do Cangaceiro | Frente + ESPECIAL |
| Giro das Botas | Trás + ESPECIAL |
| Rabo Relâmpago | Baixo + ESPECIAL |
| Fúria de Fudjango | Botão FÚRIA (aparece com a energia cheia) |

No computador: setas ou WASD, J soco, K chute, L defesa, Espaço pulo, I especial, O fúria, Esc pausa.

## Como abrir e compilar o código
- Motor: **Godot 4.5.1** (gratuito). Renderizador: Compatibilidade (OpenGL ES 3), o mais compatível com celulares intermediários.
- Abra a pasta do projeto no Godot e use Projeto > Exportar > Android.
- Tudo é gerado no aparelho a partir do código: os modelos 3D, as arenas e as animações. Sons e músicas vêm em `assets/audio`.
- O progresso e as configurações ficam em `user://fujango_save.cfg`, no próprio celular.

## Atualizações sem perder o progresso
Para que uma versão nova substitua a antiga e mantenha o progresso salvo:
1. Mantenha o mesmo pacote: `com.clandestino.fujangofight`.
2. Assine com a **mesma chave** (`fujango-release.keystore`, entregue à parte).
3. Aumente o **código de versão** (`version/code`): 2, 3, 4...

O arquivo de save só acrescenta dados novos e nunca apaga os antigos.
