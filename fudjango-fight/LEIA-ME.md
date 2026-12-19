# FUDJANGO FIGHT: O Desafio dos Guerreiros
Versão 4.3.0 (código de versão 32). Pacote Android: `com.clandestino.fujangofight`

Jogo de luta para Android, 100% offline. O jogo em 2 celulares usa o mesmo Wi-Fi (rede local), sem internet,
por isso o APK tem a permissão de rede além da de vibração.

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
4. Gere o esqueleto: `python3 tools/make_rigs.py <id>` (juntas manuais em `OVERRIDE`, dentro do script).
5. Rode o teste: `godot --headless --path . --fixed-fps 60 tools/testes/_poderes.tscn -- --so=<id>`.

## Testes
- `tools/testes/_poderes.tscn`: testa os poderes dos 30 lutadores dentro da luta (golpes, combo, especiais,
  defesa, transformação, Ultimate, volta ao normal, vitória). Mostra uma tabela e `POWERS_RESULT ok=N falhas=M`.
- Luta automática IA x IA: `godot --headless --path . --fixed-fps 30 -- --player=fujango --sim=leo:japao:2:quick`.
- Rede local automática: um processo com `-- --nethost=fujango` e outro com `-- --netjoin=127.0.0.1:leo`.
- Outras cenas de conferência visual: `_animsheet`, `_queda`, `_andar`, `_linha`, `_demo_poderes`, `_vitrine_poderes`.

## Controles (tela de toque)
| Ação | Como fazer |
|---|---|
| Andar / pular / agachar | Direcional ou botão de pulo |
| Golpes | A soco, B soco forte, X chute, Y chute forte (cada lutador tem os seus) |
| Defesa / contra-ataque / esquiva | Segurar DEF / DEF na hora do golpe / DEF + direção |
| Especiais | SP parado ou ↓↘→ + SP, → + SP, ← + SP, ↓ + SP |
| Defesa especial | DEF + SP |
| Transformação | TRF (metade da barra; no Fudjango, TRF de novo = Supremo) |
| Ultimate | ULT com a barra cheia |

Teclado: setas ou WASD, J U K I = A B X Y, L defesa, O especial, T transformar, H supremo, Esc pausa.
Controle físico: A B X Y, L1 defesa, R1 especial, R2 supremo, L3/R3/Select transformar.

## Jogo em 2 celulares
Os dois precisam estar na **mesma versão**. O jogo confere isso ao entrar na sala (`Net.PROTO` em `scripts/net.gd`)
e avisa se forem diferentes. Mude `PROTO` sempre que mudar o que vai e volta pela rede.

## Compilar e atualizar sem perder o progresso
1. Abra a pasta no Godot 4.5.1 e use Projeto > Exportar > Android.
2. Mesmo pacote: `com.clandestino.fujangofight`.
3. Assine com a **mesma chave** (`fujango-release.keystore`, guardada fora do repositório).
4. Aumente o **código de versão** (`version/code` em `export_presets.cfg`).

O progresso fica em `user://fujango_save.cfg`; o jogo só acrescenta dados novos e nunca apaga os antigos.
Os APKs **não** vão para o repositório (pesam ~76 MB); guarde-os fora dele.
