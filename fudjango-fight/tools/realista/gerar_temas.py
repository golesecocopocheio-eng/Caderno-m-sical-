"""Gera as entradas dos 36 mundos realistas no THEMES de scripts/arena.gd (entre as marcas
'# >>> mundos realistas' e '# <<< mundos realistas'), lendo as cores das imagens já renderizadas.
Uso: python3 gerar_temas.py <pasta com os *_far.jpg>   (roda fora do Blender)"""
import os, sys, re
import numpy as np
from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
ARENA = os.path.join(AQUI, '..', '..', 'scripts', 'arena.gd')

# ordem, bloco, música (das 27 que ele já aprovou, por bloco), clima, efeito no chão, bichos, sol (Blender), extras
M = [
    # ---------------- 1 selva
    ('ruinas', 'Ruínas de Pedra Musgosa', 'selva', 'costa_rica', ['humid_mist'], 'water_ripple', 'passaros', (0.627, 0.527, -0.574), {}),
    ('cachoeira', 'Cachoeira do Véu Negro', 'selva', 'bali', ['mist_spray'], 'water_ripple', 'passaros', (0.86, 0.32, -0.40),
     {'queda': [0.0, 1.8, 16.6, 3.6], 'queda_x': 0.0, 'queda_z': -46.0}),
    ('ponte_cipo', 'Ponte de Cipó do Abismo', 'selva', 'peru', ['humid_mist'], 'poeira', 'passaros', (0.55, 0.62, -0.56), {}),
    ('pantano', 'Pântano dos Jacarés', 'selva', 'tailandia', ['humid_mist'], 'water_ripple', 'passaros', (0.7, 0.45, -0.55), {}),
    ('raizes', 'Raízes da Árvore Gigante', 'selva', 'india', ['humid_mist'], 'poeira', 'passaros', (0.5, 0.55, -0.67), {}),
    ('templo_mata', 'Templo Engolido pela Mata', 'selva', 'vietna', ['humid_mist'], 'water_ripple', 'passaros', (0.62, 0.5, -0.6), {}),
    # ---------------- 2 litoral
    ('praia_negra', 'Praia das Pedras Negras', 'litoral', 'seychelles', ['maresia'], 'poeira', 'gaivotas', (0.6, 0.6, -0.52), {}),
    ('pier_por_do_sol', 'Píer dos Pescadores ao Pôr do Sol', 'litoral', 'filipinas', ['maresia'], 'poeira', 'gaivotas', (0.55, -0.79, -0.27), {'por_do_sol': True}),
    ('farol_ventania', 'Farol na Ventania', 'litoral', 'portugal', ['maresia', 'vento'], 'poeira', 'gaivotas', (0.5, 0.65, -0.57), {'chao_tint': (0.5, 0.42, 0.5)}),
    ('recife_mare', 'Recife na Maré Baixa', 'litoral', 'fiji', [], 'water_ripple', 'gaivotas', (0.55, 0.45, -0.7), {}),
    ('caverna_mar', 'Caverna do Mar', 'litoral', 'maldivas', ['maresia', 'gotas'], 'water_ripple', 'morcegos', (0.35, -0.85, -0.4), {}),
    ('palafitas', 'Vila de Palafitas', 'litoral', 'taiti', ['humid_mist'], 'water_ripple', 'gaivotas', (0.62, 0.5, -0.6), {}),
    # ---------------- 3 montanha e gelo
    ('trilha_neblina', 'Trilha da Neblina', 'montanha', 'japao', ['humid_mist'], 'poeira', 'passaros', (0.55, 0.6, -0.58), {'chao_tint': (0.5, 0.44, 0.48)}),
    ('mosteiro_nuvens', 'Mosteiro nas Nuvens', 'montanha', 'china', ['vento'], 'poeira', 'passaros', (0.6, 0.55, -0.58), {}),
    ('lago_congelado', 'Lago Congelado', 'montanha', 'canada', ['neve'], 'neve', '', (0.6, 0.6, -0.5), {'wet': 0.0}),
    ('geleira_azul', 'Geleira Azul', 'montanha', 'alemanha', ['neve', 'vento'], 'neve', '', (0.65, 0.5, -0.57), {'wet': 0.0}),
    ('ponte_pedra', 'Ponte de Pedra do Vale', 'montanha', 'italia', [], 'poeira', 'passaros', (0.6, 0.5, -0.62), {'chao_tint': (0.48, 0.42, 0.48)}),
    ('mina', 'Mina Abandonada', 'montanha', 'grecia', ['poeira'], 'poeira', 'morcegos', (0.6, 0.55, -0.58), {}),
    # ---------------- 4 deserto
    ('canion', 'Cânion Vermelho', 'deserto', 'eua', ['poeira'], 'poeira', 'passaros', (0.65, 0.4, -0.65), {}),
    ('dunas_entardecer', 'Dunas ao Entardecer', 'deserto', 'egito', ['poeira', 'vento'], 'poeira', '', (0.6, -0.75, -0.25), {'por_do_sol': True}),
    ('oasis', 'Oásis das Palmeiras', 'deserto', 'africa_sul', [], 'poeira', 'passaros', (0.6, 0.5, -0.62), {}),
    ('cidade_barro', 'Cidade de Barro', 'deserto', 'marrocos', ['poeira'], 'poeira', 'passaros', (0.6, 0.5, -0.62), {}),
    ('salinas', 'Salinas Brancas', 'deserto', 'australia', [], 'poeira', '', (0.6, 0.5, -0.62), {'wet': 0.4}),
    ('navio_areia', 'Navio Encalhado na Areia', 'deserto', 'mexico', ['poeira', 'vento'], 'poeira', 'passaros', (0.6, 0.5, -0.62), {}),
    # ---------------- 5 cidade e gente
    ('feira', 'Feira do Mercado', 'cidade', 'cuba', [], 'poeira', 'passaros', (0.6, 0.5, -0.62), {}),
    ('beco_neon', 'Beco da Chuva Neon', 'cidade', 'jamaica', ['chuva', 'noite'], 'water_ripple', '', (0.3, 0.6, -0.74), {'noite': True, 'rim': (1.0, 0.3, 0.7)}),
    ('arena_terra', 'Arena de Terra Batida', 'cidade', 'brasil', ['poeira'], 'poeira', 'passaros', (0.6, 0.5, -0.62), {'plateia': True}),
    ('estacao_trem', 'Estação de Trem Velha', 'cidade', 'italia', ['fumaca'], 'poeira', 'passaros', (0.6, 0.5, -0.62), {}),
    ('telhados_luar', 'Telhados ao Luar', 'cidade', 'grecia', ['noite'], 'poeira', 'morcegos', (0.4, -0.6, -0.7), {'noite': True, 'rim': (0.6, 0.7, 1.0), 'chao_tint': (0.36, 0.3, 0.24)}),
    ('porto_carga', 'Porto de Carga', 'cidade', 'portugal', ['maresia'], 'water_ripple', 'gaivotas', (0.6, 0.5, -0.62), {}),
    # ---------------- 6 final
    ('vulcao', 'Vulcão Desperto', 'final', 'fight', ['brasas', 'fumaca'], 'brasa', '', (0.55, 0.55, -0.63), {'rim': (1.0, 0.45, 0.15)}),
    ('floresta_queimada', 'Floresta Queimada', 'final', 'capoeira', ['brasas', 'fumaca'], 'poeira', 'morcegos', (0.6, 0.5, -0.62), {'rim': (1.0, 0.5, 0.2)}),
    ('fortaleza', 'Fortaleza em Ruínas', 'final', 'alemanha', ['vento'], 'poeira', 'passaros', (0.6, 0.5, -0.62), {}),
    ('campo_lava', 'Campo de Lava', 'final', 'fight', ['brasas'], 'brasa', '', (0.6, 0.5, -0.62), {'rim': (1.0, 0.4, 0.1)}),
    ('ponte_abismo', 'Ponte sobre o Abismo', 'final', 'china', ['vento', 'humid_mist'], 'poeira', 'morcegos', (0.5, 0.6, -0.62), {}),
    ('cume_tempestade', 'Cume da Tempestade Final', 'final', 'fight', ['tempestade'], 'brasa', '', (0.4, 0.6, -0.7), {'rim': (0.6, 0.7, 1.0)}),
]


def cor(c):
    return 'Color(%.3f, %.3f, %.3f)' % tuple(float(x) for x in c)


def amostra(pasta, mid_):
    f = os.path.join(pasta, mid_ + '_far.jpg')
    if not os.path.exists(f):
        return None
    a = np.asarray(Image.open(f).convert('RGB')).astype(float) / 255.0
    H = a.shape[0]
    topo = a[:int(H * 0.02)].mean((0, 1))
    hor = a[int(H * 0.70):int(H * 0.76)].mean((0, 1))          # perto do horizonte
    chao = a[int(H * 0.788):int(H * 0.798)].mean((0, 1))       # chão logo depois da emenda (z -52)
    return topo, hor, chao


def entrada(m, pasta):
    mid_, nome, bloco, musica, clima, fx, bichos, sol, extra = m
    am = amostra(pasta, mid_) or (np.array([0.45, 0.58, 0.72]), np.array([0.5, 0.55, 0.5]), np.array([0.3, 0.32, 0.33]))
    topo, hor, chao = am
    noite = extra.get('noite', False)
    sol_game = (sol[0], sol[2], -sol[1])
    luz = (1.0, 0.9, 0.78)
    if extra.get('por_do_sol'):
        luz = (1.0, 0.68, 0.42)
    if noite:
        luz = (0.55, 0.65, 1.0)
    rim = extra.get('rim', (0.72, 0.88, 0.95))
    campos = [
        '"name": "%s"' % nome, '"realista": true', '"bloco": "%s"' % bloco, '"music": "%s"' % musica,
        '"climas": %s' % ('[' + ', '.join('"%s"' % c for c in clima) + ']'), '"chao_fx": "%s"' % fx, '"bichos": "%s"' % bichos,
        '"sky_top": %s' % cor(topo), '"horizon": %s' % cor(hor * 0.8), '"fog": %s' % cor(hor), '"fog_d": 0.0',
        '"sun": %s' % cor(luz), '"sun_e": %.2f' % (0.35 if noite else 1.2), '"amb": %.2f' % (0.35 if noite else 0.72),
        '"haze": %s' % cor(chao), '"rim": %s' % cor(rim), '"rim_e": %.2f' % (0.9 if noite else 0.6),
        '"chao_tint": %s' % cor(extra.get('chao_tint', (0.6, 0.6, 0.6) if not noite else (0.9, 0.9, 0.9))),
        '"tile": 6.0', '"sol": Vector3(%.3f, %.3f, %.3f)' % sol_game,
        '"sand_a": Color(0.3, 0.3, 0.27)', '"sand_b": Color(0.22, 0.22, 0.2)', '"path": Color(0.3, 0.3, 0.27)',
    ]
    for k, v in extra.items():
        if k in ('rim', 'chao_tint'):
            continue
        if isinstance(v, bool):
            campos.append('"%s": %s' % (k, 'true' if v else 'false'))
        elif isinstance(v, (int, float)):
            campos.append('"%s": %s' % (k, v))
        else:
            campos.append('"%s": %s' % (k, v))
    linhas = []
    atual = '\t"%s": {' % mid_
    for c in campos:
        if len(atual) + len(c) > 150:
            linhas.append(atual)
            atual = '\t\t'
        atual += c + ', '
    linhas.append(atual.rstrip(', ') + '},')
    return '\n'.join(linhas)


def main():
    pasta = sys.argv[1] if len(sys.argv) > 1 else os.path.join(AQUI, '..', '..', 'assets', 'mundos')
    s = open(ARENA, encoding='utf-8').read()
    ini = s.index('\t# >>> mundos realistas')
    fim = s.index('\t# <<< mundos realistas')
    corpo = '\t# >>> mundos realistas (gerado por tools/realista/gerar_temas.py; não editar à mão)\n'
    corpo += '\n'.join(entrada(m, pasta) for m in M) + '\n'
    s = s[:ini] + corpo + s[fim:]
    lista = ', '.join('"%s"' % m[0] for m in M)
    s = re.sub(r'const MUNDOS_REAIS := \[[^\]]*\]', 'const MUNDOS_REAIS := [%s]' % lista, s)
    extras = '"sertao", "praia", "selva", "submarino", "noite", "nuvens", "deserto", "palco", "torre"'
    s = re.sub(r'const ALL := .*', 'const ALL := [%s, %s]' % (lista, extras), s)
    open(ARENA, 'w', encoding='utf-8').write(s)
    print('ok', len(M))


if __name__ == '__main__':
    main()
