# Mundos realistas (amostra)

Cenas 3D feitas do zero em Python para o Blender (pip install bpy; Cycles no processador). Tudo procedural:
nenhuma textura, modelo ou foto de terceiros, então não há licença a seguir.

- `lib.py`: materiais (pedra com musgo, chão de pedra molhada, folhas, casca, água), árvores, pedras, cipós, céu e a câmera
  igual à da luta (x 0, altura 1,55, 6 m na frente), que projeta exatamente sobre os quadros do jogo.
- `mundo01_ruinas.py far|mid [pct] [amostras] [saída]`: Ruínas de Pedra Musgosa.
- `mundo02_cachoeira.py far|mid ...`: Cachoeira do Véu Negro.
- `assar_chao.py <mundo> <prefixo> [res]`: textura do chão (cor, relevo, brilho) de 8 m que repete sem emenda.
- `passaro.py saída.png`: folha de 4 quadros do pássaro voando.

No jogo (`scripts/arena.gd`, temas com `"realista": true`): fundo `<mundo>_far.jpg` (140 x 52,5 m em z -52),
meio `<mundo>_mid.png` (72 x 22,5 m em z -21), chão `shaders/ground_real.gdshader` até z -52.
Render final: `python3 mundo01_ruinas.py far 100 48 ruinas_far.png` (cerca de 4 min em 4 núcleos).
- `macaco.py saída.png [amostras]`: folha de 8 quadros (160 px cada) do macaco do fundo dos mundos da selva
  (0-3 andando, 4 sentado, 5 coçando, 6 pulando, 7 comendo). Corpo com o modificador Skin sobre um esqueleto de pontos.
- Ponte sobre o Abismo: `python3 mundos.py ponte_abismo far 100 48 /tmp/ponte_abismo_far.png`, depois salvar em JPG
  qualidade 90 em `assets/mundos/ponte_abismo_far.jpg`.
