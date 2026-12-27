"""Mundo 2: Cachoeira do Véu Negro (bloco selva, clima borrifo de névoa, chão de pedra escorregadia).
Uso: python3 mundo02_cachoeira.py far|mid [pct] [samples] [saida]"""
import sys, math, random, os
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib

parte = sys.argv[1] if len(sys.argv) > 1 else 'far'
pct = int(sys.argv[2]) if len(sys.argv) > 2 else 25
spp = int(sys.argv[3]) if len(sys.argv) > 3 else 16
out = sys.argv[4] if len(sys.argv) > 4 else '/tmp/r2_%s.png' % parte

sc = lib.reset(11)
rng = random.Random(11)
SOL = (0.86, 0.32, -0.40)
SUN_E, SUN_R = lib.sun_angles(SOL)
lib.sky(SUN_E, SUN_R, 0.2, air=1.0, dust=2.5, ozone=1.0)
sc.view_settings.exposure = -0.9
lib.sun_dir(SOL, 4.6, (1.0, 0.9, 0.78), 2.0)

basalto = lib.mat_stone('basalto', (0.06, 0.058, 0.056), moss=0.9, wet=0.6, moss_col=(0.05, 0.09, 0.022), juntas=1.7)
basalto2 = lib.mat_stone('basalto2', (0.075, 0.07, 0.066), moss=0.7, wet=0.5, seed=5.3, moss_col=(0.06, 0.1, 0.025), juntas=2.3)
ground = lib.mat_ground('chao', stone=(0.13, 0.13, 0.13), mud=(0.05, 0.05, 0.045), moss=(0.06, 0.11, 0.035), puddles=0.55, moss_amt=0.45, cobble=0.55)
leaf = lib.mat_leaf('folha', (0.045, 0.12, 0.022))
leaf2 = lib.mat_leaf('folha2', (0.07, 0.15, 0.03))
bark = lib.mat_bark('casca', (0.11, 0.09, 0.07))
vine_m = lib.mat_simple('cipo', (0.04, 0.07, 0.025), 0.7)
leafo = lib.leaf_mesh('folha_o', 0.2, 0.45, 0.08); leafo.data.materials.append(leaf)
leafo2 = lib.leaf_mesh('folha_o2', 0.22, 0.5, 0.1); leafo2.data.materials.append(leaf2)
leafc = lib.leaf_mesh('folha_c', 0.16, 1.1, 0.35, shape='long'); leafc.data.materials.append(leaf)
for o in (leafo, leafo2, leafc):
    o.hide_render = True; o.location = (0, -500, -500)


def mat_agua_queda():
    m, n, b, outn, tc = lib.new_mat('queda')
    p = tc.outputs['Object']
    st = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, st.inputs[0]); st.inputs[1].default_value = (0.9, 0.9, 0.05)
    s1 = n.noise(st.outputs[0], 2.5, 10, 0.75)
    s2 = n.noise(p, 1.2, 4, 0.5)
    fac = n.math('MULTIPLY', n.math('ADD', s1.outputs['Fac'], n.math('MULTIPLY', s2.outputs['Fac'], 0.4)), 1.0)
    col = n.ramp(fac, [(0.4, (0.10, 0.13, 0.14)), (0.55, (0.55, 0.6, 0.62)), (0.75, (0.95, 0.97, 1.0))])
    n.link(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.25
    a = n.ramp(fac, [(0.3, (0.55, 0.55, 0.55)), (0.65, (1, 1, 1))])
    sep = n('ShaderNodeSeparateColor'); n.link(a, sep.inputs[0])
    n.link(sep.outputs['Red'], b.inputs['Alpha'])
    b.inputs['Emission Color'].default_value = (0.7, 0.75, 0.78, 1)
    b.inputs['Emission Strength'].default_value = 0.15
    return m


def mat_lago():
    m, n, b, outn, tc = lib.new_mat('lago')
    b.inputs['Base Color'].default_value = (0.012, 0.02, 0.018, 1)
    b.inputs['Roughness'].default_value = 0.06
    nn = n.noise(tc.outputs['Object'], 1.5, 6, 0.6)
    bump = n('ShaderNodeBump', strength=0.25, distance=0.1); n.link(nn.outputs['Fac'], bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


FAR = lib.collection('longe')
MID = lib.collection('meio')


def chao(coll, y0, y1, x=400):
    o = lib.mesh_obj('chao', [(-x, y0, 0), (x, y0, 0), (x, y1, 0), (-x, y1, 0)], [(0, 1, 2, 3)], coll)
    o.data.materials.append(ground)
    return o


def anfiteatro(cx, cy, R, h, arco=150):
    """Paredão de colunas de basalto (prismas de 6 lados), em arco, como nas cachoeiras de basalto de verdade."""
    k = 0
    for fila in range(3):
        rr = R + fila * 2.1
        n = int(math.radians(arco) * rr / 2.4)
        for i in range(n):
            th = math.radians(-arco / 2) + math.radians(arco) * (i + 0.5 * (fila % 2)) / n
            x = cx + math.sin(th) * rr
            y = cy + fila * 2.0 - (1 - math.cos(th)) * R * 0.9
            degrau = math.floor((math.sin(th * 7.0) + math.sin(th * 13.0 + 1.0)) * 1.5) * 1.4
            perfil = h * (0.85 + 0.15 * math.cos(th * 1.3)) + degrau + rng.uniform(-0.8, 0.8) + fila * 2.5
            if abs(x - cx) < 5.5 and fila == 0:
                perfil -= 4.0
            r0 = rng.uniform(1.0, 1.5)
            c = lib.cylinder('col%d' % k, (x, y, -1), r0, r0 * 0.98, perfil + 1, 6, basalto if (i + fila) % 3 else basalto2, FAR, rot=(0, 0, rng.uniform(0, 1)))
            bm = c.modifiers.new('b', 'BEVEL'); bm.width = 0.08; bm.segments = 1
            k += 1
        # topo coberto de mato
        for j in range(int(n / 3)):
            th = math.radians(-arco / 2) + math.radians(arco) * rng.random()
            x = cx + math.sin(th) * rr; y = cy + 8 - (1 - math.cos(th)) * R * 0.9
            topo = h * (0.85 + 0.15 * math.cos(th * 1.3)) + 5
            if fila == 2:
                lib.tree('tp%d' % k, x, y + 6, rng.uniform(8, 14), rng, leafo if j % 2 else leafo2, bark, FAR, crown=1.2, leaf_count=450, z0=topo - 0.5)
                k += 1
    # musgo e plantas penduradas no paredão
    for j in range(60):
        th = math.radians(-arco / 2) + math.radians(arco) * rng.random()
        x = cx + math.sin(th) * R; y = cy - 1.6 - (1 - math.cos(th)) * R * 0.9
        b2 = lib.ico('pend', (x, y, rng.uniform(4, h * 0.9)), 1.0, 2, None, FAR, scale=(rng.uniform(0.8, 2.2), 0.6, rng.uniform(0.6, 1.6)))
        lib.scatter_on(b2, leafc if j % 2 else leafo, 140, size=1.2, seed=j)
    # pedaços de coluna caídos no pé do paredão
    for j in range(70):
        th = math.radians(-arco / 2) + math.radians(arco) * rng.random()
        x = cx + math.sin(th) * R; y = cy - rng.uniform(2.5, 9) - (1 - math.cos(th)) * R * 0.9
        r0 = rng.uniform(0.7, 1.1)
        c = lib.cylinder('caco', (x, y, rng.uniform(0.0, 0.8)), r0, r0, rng.uniform(1.0, 2.8), 6, basalto2, FAR,
                         rot=(rng.uniform(0.6, 1.57), rng.uniform(-0.3, 0.3), rng.uniform(0, 6)))


if parte == 'far':
    chao(FAR, -6, 900)
    QX, QY, QTOP = 0.0, 122.0, 34.0
    # o "véu negro": paredão de colunas de basalto em arco
    anfiteatro(QX, QY + 2, 38, 36, 120)
    # laje de rocha comum por cima das colunas (a borda de onde a água cai)
    for i in range(16):
        th = math.radians(-62 + i * 124 / 15)
        lib.rock('laje', (QX + math.sin(th) * 39, QY + 6 - (1 - math.cos(th)) * 38 * 0.9, 36 + rng.uniform(0, 3)), (rng.uniform(5, 8), rng.uniform(5, 7), rng.uniform(2.5, 4)), basalto, FAR, rough=1.2)
    # morro de terra e mata em cima do paredão
    for i in range(10):
        th = math.radians(-60 + i * 120 / 9)
        mx = QX + math.sin(th) * 42; my = QY + 20 - (1 - math.cos(th)) * 38 * 0.9
        mo = lib.ico('topo', (mx, my, 32), 1.0, 3, lib.mat_simple('terra', (0.05, 0.06, 0.03), 0.9), FAR, scale=(18, 16, 12))
        lib.scatter_on(mo, leafo2 if i % 2 else leafo, 4200, size=2.6, seed=i + 40)
    # queda d'água: faixa branca levemente curva saindo de uma fenda
    v = []; f = []
    nseg = 24
    for i in range(nseg + 1):
        t = i / nseg
        z = QTOP - t * (QTOP - 1.0)
        bulge = math.sin(t * math.pi) * 1.2
        wv = 6.0 + t * 4.0
        v.append((QX - wv / 2, QY - 1.5 - bulge - t * 1.0, z)); v.append((QX + wv / 2, QY - 1.5 - bulge - t * 1.0, z))
    for i in range(nseg):
        f.append((i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2))
    q = lib.mesh_obj('queda', v, f, FAR); q.data.materials.append(mat_agua_queda())
    # lago escuro no pé da queda, com pedras em volta
    lago = lib.ico('lago', (QX, QY - 14, 0.05), 1.0, 3, mat_lago(), FAR, scale=(22, 11, 0.02))
    for i in range(26):
        a = rng.uniform(0, 2 * math.pi)
        lib.rock('pl', (QX + math.cos(a) * 22 * rng.uniform(0.95, 1.15), QY - 14 + math.sin(a) * 11 * rng.uniform(0.95, 1.15), 0.3),
                 (rng.uniform(1.2, 3.5), rng.uniform(1.2, 3.0), rng.uniform(0.8, 2.0)), basalto2, FAR)
    # espuma e névoa subindo no pé da queda
    vol = lib.cube('borrifo', (QX, QY - 8, 7), (30, 18, 14), mat=None, coll=FAR, bevel=0)
    vm, n, b, outn, tc = lib.new_mat('borrifo_m'); vm.node_tree.nodes.remove(b)
    vs = n('ShaderNodeVolumePrincipled'); vs.inputs['Color'].default_value = (0.92, 0.95, 0.97, 1); vs.inputs['Anisotropy'].default_value = 0.3
    sep = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['Generated'], sep.inputs[0])
    fall = n.math('SUBTRACT', 1.0, sep.outputs['Z'])
    edge = n.math('MULTIPLY', n.math('SUBTRACT', 1.0, n.math('ABSOLUTE', n.math('SUBTRACT', n.math('MULTIPLY', sep.outputs['X'], 2.0), 1.0))), 1.0)
    nn = n.noise(tc.outputs['Object'], 0.25, 4, 0.6)
    dens = n.math('MULTIPLY', n.math('MULTIPLY', n.math('MULTIPLY', fall, fall), edge), n.math('MULTIPLY_ADD', nn.outputs['Fac'], 0.25, 0.0))
    n.link(dens, vs.inputs['Density'])
    n.link(vs.outputs[0], outn.inputs['Volume'])
    vol.data.materials.append(vm)
    # encostas verdes dos dois lados do paredão
    for lado in (-1, 1):
        for i in range(5):
            ex = QX + lado * (44 + i * 24); ey = QY - 14 + i * 12
            en = lib.ico('encosta', (ex, ey, -6), 1.0, 3, lib.mat_simple('terra2', (0.04, 0.05, 0.025), 0.9), FAR, scale=(26, 30, 40 - i * 3))
            lib.scatter_on(en, leafo2 if i % 2 else leafo, 30000, size=3.6, seed=70 + i + lado)
            for j in range(6):
                lib.tree('te%d_%d' % (i, j), ex + rng.uniform(-18, 18), ey + rng.uniform(-14, 14), rng.uniform(10, 16), rng, leafo, bark, FAR, crown=1.1, leaf_count=500, z0=rng.uniform(10, 28))
    # mata em volta do lago e na frente
    for i in range(70):
        x = rng.uniform(-200, 200); y = rng.uniform(62, 150)
        if abs(x - QX) < 50:
            continue
        lib.tree('t%d' % i, x, y, rng.uniform(12, 26), rng, leafo if i % 3 else leafo2, bark, FAR, crown=1.15, leaf_count=600)
    for i in range(50):
        x = rng.uniform(-110, 110); y = rng.uniform(52, 78)
        if abs(x) < 8:
            continue
        b2 = lib.ico('arb', (x, y, 0.3), 1.0, 2, None, FAR, scale=(rng.uniform(1.5, 3.5), rng.uniform(1.2, 2.0), rng.uniform(0.8, 1.6)))
        lib.scatter_on(b2, leafc if i % 2 else leafo, 380, size=1.4, seed=i)
    for i in range(24):
        lib.rock('pd', (rng.uniform(-80, 80), rng.uniform(54, 85), 0.2), (rng.uniform(0.8, 2.6), rng.uniform(0.8, 2.2), rng.uniform(0.5, 1.4)), basalto2, FAR)
    # morros com mata atrás do paredão
    for i in range(8):
        h = lib.ico('morro', (rng.uniform(-260, 260), rng.uniform(300, 460), -20), 1.0, 3, None, FAR, scale=(rng.uniform(60, 110), 50, rng.uniform(70, 110)))
        lib.scatter_on(h, leafo2 if i % 2 else leafo, 26000, size=11.0, size_rand=0.6, seed=i)
    # umidade geral do vale
    vol2 = lib.cube('neblina', (0, 260, 18), (900, 440, 36), mat=None, coll=FAR, bevel=0)
    vm2, n, b, outn, tc = lib.new_mat('neblina_m'); vm2.node_tree.nodes.remove(b)
    vs = n('ShaderNodeVolumePrincipled'); vs.inputs['Color'].default_value = (0.8, 0.85, 0.85, 1); vs.inputs['Anisotropy'].default_value = 0.5
    sep = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['Object'], sep.inputs[0])
    dens = n.math('MULTIPLY', n.math('SUBTRACT', 1.0, n.math('MULTIPLY', n.math('ADD', sep.outputs['Z'], 18), 1 / 30.0, clamp=True)), 0.0015)
    n.link(dens, vs.inputs['Density'])
    n.link(vs.outputs[0], outn.inputs['Volume'])
    vol2.data.materials.append(vm2)
    lib.camera_for_plane(52, 140, 52.5, 15.75, 2560, 960)
    lib.render(out, spp, False, pct)

elif parte == 'mid':
    pl = chao(MID, -5, 60)
    pl.is_shadow_catcher = True
    # pedregulhos molhados e cobertos de musgo nas pontas
    for (x, y, s) in ((-17, 22, (3.2, 2.4, 2.6)), (-23, 24, (4.5, 3.2, 4.0)), (-31, 23, (5.5, 3.5, 6.5)), (-13, 25, (1.8, 1.5, 1.3)),
                      (16, 22, (2.8, 2.2, 2.2)), (22.5, 24, (4.8, 3.4, 5.0)), (32, 23, (5.0, 3.6, 7.5)), (12.5, 24.5, (1.6, 1.4, 1.1))):
        lib.rock('pg', (x, y, s[2] * 0.4), s, basalto if x < 0 else basalto2, MID, rough=0.6)
    for i in range(18):
        x = rng.choice([-1, 1]) * rng.uniform(9, 36)
        lib.rock('pp', (x, rng.uniform(20, 27), 0.15), (rng.uniform(0.4, 1.2), rng.uniform(0.4, 1.0), rng.uniform(0.25, 0.6)), basalto2, MID, rough=0.2)
    for i in range(30):
        x = rng.uniform(-36, 36)
        if abs(x) < 8:
            continue
        b2 = lib.ico('sam', (x, rng.uniform(22, 28), 0.15), 1.0, 2, None, MID, scale=(rng.uniform(0.9, 2.0), rng.uniform(0.7, 1.4), rng.uniform(0.35, 0.8)))
        lib.scatter_on(b2, leafc if i % 3 else leafo, 170, size=1.1, seed=i)
    for i in range(10):
        x = rng.choice([-1, 1]) * rng.uniform(22, 34)
        lib.vine('cpm', (x, 23, rng.uniform(5, 8)), rng.uniform(2, 5), rng, vine_m, MID, 0.2)
    lib.tree('tg1', -36, 27, 19, rng, leafo, bark, MID, 0.9, 700, z0=0)
    lib.tree('tg2', 37, 26, 21, rng, leafo2, bark, MID, 0.9, 700, z0=0)
    lib.camera_for_plane(21, 72, 22.5, 11.25 - 0.3, 2560, 800)
    lib.render(out, spp, True, pct)
