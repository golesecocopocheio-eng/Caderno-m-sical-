# FUJANGO FIGHT 3D: ficha técnica dos modelos 3D profissionais

O jogo (Godot 4.5) já está pronto para receber modelos feitos por artista ou por IA de geração 3D (Meshy, Tripo, Rodin, 3D AI Studio).
Basta salvar o arquivo como `assets/chars_hd/<id>.glb`. O jogo detecta o arquivo, preserva texturas e materiais e encaixa o esqueleto nos golpes.

## Requisitos de cada modelo
| Item | Requisito |
|---|---|
| Formato | **GLB** (glTF binário) com texturas embutidas |
| Pose de repouso | Pose **T** ou **A** (braços abertos), de frente para +Z |
| Esqueleto | Humanoide com nomes padrão: Mixamo (`mixamorig:Hips`, `LeftArm`...), Meshy, Tripo, Unreal (`upperarm_l`) ou Blender (`upper_arm.L`). Cauda opcional (ossos com "tail" no nome) |
| Polígonos | 15 a 30 mil triângulos por personagem (celular). LOD é gerado automaticamente na importação |
| Texturas | PBR: cor (albedo), normal, rugosidade/metal. Até 2048×2048, idealmente 1024×1024 |
| Escala | Qualquer: o jogo ajusta para 1,90 m de altura e apoia os pés no chão |
| Animações | Não obrigatórias: os golpes, a defesa, a corrida e as poses de vitória são aplicados pelo próprio jogo |

## IDs dos arquivos
| Personagem | Arquivo |
|---|---|
| Fujango | `assets/chars_hd/fujango.glb` |
| Curumim Cara de Rato | `assets/chars_hd/curumim.glb` |
| Zé Artista / Mathias | `assets/chars_hd/mathias.glb` |
| Gastão Ligeirinho | `assets/chars_hd/gastao.glb` |
| Léo Lobo | `assets/chars_hd/leo.glb` |
| Capitão Carcará | `assets/chars_hd/carcara.glb` |
| Novos personagens | precisam ser cadastrados no jogo antes (nome, golpes, IA) |

## Passo a passo com IA de geração 3D (ex.: Meshy)
1. **Image to 3D**: envie a imagem recortada do personagem (pasta de referências) e use o prompt correspondente.
2. **Texture**: estilo "realistic stylized", PBR ligado.
3. **Remesh**: 20 mil triângulos (quad ou triangle).
4. **Auto Rig**: humanoide (bípede).
5. **Download**: GLB, sem animação ou com "idle".
6. Envie o GLB para integração.

## Esqueleto completo do jogo (piloto Fudjango, 52 ossos)
`hips` → `spine` → `chest` → `neck` → `head` (+ `jaw`, `lid_l/r`, `brow_l/r`, `ear_l/r`)
`chest` → `cl_l/r` (clavícula) → `sh_l/r` (braço) → `el_l/r` (antebraço) → `hand_l/r` → dedos `f00..f21_l/r` e polegar `th0/th1_l/r`
`hips` → `hip_l/r` (coxa) → `kn_l/r` (canela) → `foot_l/r` (tornozelo) → `toe_l/r` (dedos do pé)
`hips` → `tail0..tail7` (cauda)

Modelos externos com nomes Mixamo/Unreal/Blender também funcionam: o jogo encontra o osso equivalente sozinho.

## Sistema de animação
- `scripts/anim_lib.gd`: biblioteca de clipes por quadros-chave (golpes sincronizados com as fases de dano).
- Camadas automáticas: piscar, sobrancelhas, mandíbula, orelhas, punho fechado/aberto, cauda viva.
- IK de duas articulações nas pernas (pés apoiados no chão).
- Hitboxes nos punhos/pés e hurtboxes em cápsulas pelos ossos (`fighter.gd`: `limb_world`, `hurt_capsules`).
