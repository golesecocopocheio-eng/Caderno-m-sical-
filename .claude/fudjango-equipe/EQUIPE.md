# Equipe do FUDJANGO FIGHT 3D: 20 agentes

Pedido do Sanka em 2026-12-25. Vale só para o jogo (pasta `fudjango-fight/`), nunca para Bar Connect, Caixa Bar ou outros apps do repositório.

| Vaga | Especialidade | Agente | Arquivos que cuida |
|---|---|---|---|
| 1 | diretor técnico do projeto | `diretor-geral` | QUADRO.md (não edita o jogo) |
| 2 | programação do jogo | `fudjango-programador` | fight.gd, fighter.gd, fighter_model.gd, game.gd, main.gd, net.gd |
| 3 | motor Godot, mundo 3D e desempenho | `otimizador-3d` | shaders/, project.godot (renderização) |
| 4 | modelagem e arte dos lutadores | `modelador-3d` | assets/sprites/, ferramentas de arte |
| 5 | esqueletos e articulações | `rigging-3d` | assets/rigs/, tools/make_rigs.py |
| 6 | animação corporal | `animador-combate` | poses em fighter_model.gd; POSTURA dos lutadores |
| 7 | movimentação e física | `movimento-fisica` | física em fighter.gd; _separate em fight.gd |
| 8 | combate e equilíbrio | `fudjango-combate` | combat_data.gd; números das fichas dos lutadores |
| 9 | golpes e combos | `golpes-combos` | golpes e combos no KIT; combos em clan_super_power.gd |
| 10 | poderes especiais e supers | `poderes-supers` | powers.gd, fatalities.gd, apoio.gd, clan_super_power.gd |
| 11 | inteligência artificial dos adversários | `ia-adversarios` | ai_brain.gd |
| 12 | personagens e identidade visual | `fudjango-personagens` | elenco.gd, char_db.gd; identidade nas fichas dos lutadores |
| 13 | rostos e fidelidade às fotografias | `animador-facial` | rosto em assets/sprites/ (só confere); assets/rigs/*_boca.* |
| 14 | cenários e arenas | `cenarios-arenas` | arena.gd, assets/arenas/, story_db.gd |
| 15 | áudio e vozes | `fudjango-audio` | assets/audio/, sfx.gd, falas.gd, ganhos_voz.gd |
| 16 | efeitos visuais | `efeitos-visuais` | efeitos em fight.gd e fighter_model.gd; make_fx_poderes.py |
| 17 | controles e interface | `controles-interface` | touch_controls.gd, ui.gd, screens/ |
| 18 | testes e bugs | `fudjango-testador` | tools/testes/ (só roda) |
| 19 | Android, Windows, Web e builds | `fudjango-versoes` | export_presets.cfg, LEIA-ME.md, versão, workflow do APK |
| 20 | auditoria de qualidade e integração | `testador-qa` | nenhum (só confere) |

Apoio: `diretor-camera` ajuda a vaga 16 com a câmera. Não conta como vaga.

O Sanka pediu "Unity/3D" na vaga 3. O jogo é feito em Godot 4.5, então a vaga cuida do Godot.

## Como a equipe trabalha
1. O Sanka pede. O `diretor-geral` lê a main atual e o `QUADRO.md`.
2. Ele aciona de 3 a 5 agentes por vez e reserva os arquivos de cada um no quadro.
3. Os agentes fazem o diagnóstico sem editar. O diretor junta num relatório só.
4. **O Sanka autoriza.** Sem o sim dele, nada muda.
5. `fudjango-versoes` faz o backup e `fudjango-testador` roda os testes de antes.
6. O agente responsável muda só os arquivos reservados.
7. `fudjango-testador` testa de novo e `testador-qa` audita.
8. **O Sanka autoriza** o envio para a main e a publicação.

## Regras de convivência
- Um arquivo tem um só responsável por vez. Alguns arquivos aparecem em mais de uma vaga: vale a reserva do quadro.
- Quem descobrir algo útil para outra área conta ao diretor, que repassa.
- Antes de começar, olhe o quadro. Tarefa com responsável não é refeita.
- Quem fez a mudança não audita a própria mudança.
- Outras conversas também mexem na main. Confira a versão antes de começar e antes de juntar.
