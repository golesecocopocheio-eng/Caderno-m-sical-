"""Mundo 1: Ruínas de Pedra Musgosa (bloco selva, clima neblina úmida).
Uso: python3 mundo01_ruinas.py far|mid|chao [pct] [samples] [saida]"""
import sys, math, random
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib

parte = sys.argv[1] if len(sys.argv) > 1 else 'far'
pct = int(sys.argv[2]) if len(sys.argv) > 2 else 25
spp = int(sys.argv[3]) if len(sys.argv) > 3 else 16
out = sys.argv[4] if len(sys.argv) > 4 else '/tmp/r1_%s.png' % parte

sc = lib.reset(7)
rng = random.Random(7)
SUN_E, SUN_R = lib.sun_angles()
lib.sky(SUN_E, SUN_R, 0.18, air=1.0, dust=2.0, ozone=1.0)
sc.view_settings.exposure = -1.0
lib.sun_dir(None, 5.0, (1.0, 0.88, 0.7), 2.0)

stone = lib.mat_stone('pedra', (0.17, 0.16, 0.13), moss=0.95)
stone2 = lib.mat_stone('pedra2', (0.20, 0.18, 0.145), moss=0.8, seed=3.1)
ground = lib.mat_ground('chao', stone=(0.20, 0.185, 0.15), mud=(0.05, 0.04, 0.028), puddles=0.35, moss_amt=0.7)
leaf = lib.mat_leaf('folha', (0.05, 0.14, 0.025))
leaf2 = lib.mat_leaf('folha2', (0.08, 0.17, 0.03))
bark = lib.mat_bark('casca')
vine_m = lib.mat_simple('cipo', (0.05, 0.08, 0.03), 0.7)
leafo = lib.leaf_mesh('folha_o', 0.2, 0.45, 0.08)
leafc = lib.leaf_mesh('folha_c', 0.16, 1.1, 0.35, shape='long')
for o in (leafo, leafc):
    o.data.materials.append(leaf)
    o.hide_render = True; o.location = (0, -500, -500)
leafo2 = lib.leaf_mesh('folha_o2', 0.22, 0.5, 0.1); leafo2.data.materials.append(leaf2); leafo2.hide_render = True; leafo2.location = (0, -500, -500)

FAR = lib.collection('longe')
MID = lib.collection('meio')


def ground_plane(coll, y0, y1, x=400, sub=0, hills=False):
    v = [(-x, y0, 0), (x, y0, 0), (x, y1, 0), (-x, y1, 0)]
    o = lib.mesh_obj('chao', v, [(0, 1, 2, 3)], coll)
    o.data.materials.append(ground)
    return o


# ---------------- longe: templo, muros caídos e a mata
def templo(cx, cy, base=34.0, steps=6, sh=3.2):
    for i in range(steps):
        w = base - i * (base / (steps + 1.5))
        # cada degrau é feito de blocos, com alguns faltando
        nblk = max(4, int(w / 2.6))
        for side in range(4):
            for k in range(nblk):
                if rng.random() < 0.06 + i * 0.02:
                    continue
                t = (k + 0.5) / nblk - 0.5
                bw = w / nblk * rng.uniform(0.92, 1.0)
                if side == 0: p = (cx + t * w, cy - w / 2, i * sh + sh / 2)
                elif side == 1: p = (cx + t * w, cy + w / 2, i * sh + sh / 2)
                elif side == 2: p = (cx - w / 2, cy + t * w, i * sh + sh / 2)
                else: p = (cx + w / 2, cy + t * w, i * sh + sh / 2)
                size = (bw, 2.4, sh * rng.uniform(0.94, 1.0)) if side < 2 else (2.4, bw, sh * rng.uniform(0.94, 1.0))
                lib.cube('tb', p, size, (rng.uniform(-0.03, 0.03), rng.uniform(-0.03, 0.03), rng.uniform(-0.03, 0.03)), stone if rng.random() < 0.6 else stone2, FAR, bevel=0.18)
        lib.cube('miolo', (cx, cy, i * sh + sh / 2), (w - 2.0, w - 2.0, sh), (0, 0, 0), stone, FAR, bevel=0)
    # escadaria na frente
    top = steps * sh
    nst = 22
    for k in range(nst):
        z = (k + 0.5) * top / nst
        yy = cy - base / 2 - 2 + k * (base / 2 - 4) / nst
        lib.cube('esc', (cx, yy, z / 2), (6.5, 1.8, z), (0, 0, 0), stone2, FAR, bevel=0.08)
    # santuário no topo
    tw = base - steps * (base / (steps + 1.5))
    lib.cube('sant', (cx, cy, top + 3), (tw * 0.8, tw * 0.6, 6), (0, 0, 0), stone, FAR, bevel=0.2)
    lib.cube('porta', (cx, cy - tw * 0.3, top + 2.2), (2.4, 0.6, 4.2), (0, 0, 0), lib.mat_simple('escuro', (0.01, 0.01, 0.01), 1.0), FAR, bevel=0)
    lib.cube('teto', (cx, cy, top + 6.6), (tw * 0.9, tw * 0.7, 1.2), (0, 0, 0), stone2, FAR, bevel=0.2)
    # árvores e cipós por cima das ruínas
    for i in range(7):
        a = rng.uniform(0, 2 * math.pi); rr = rng.uniform(0.2, 0.45) * base
        lev = rng.randint(1, steps - 1)
        lib.tree('tt%d' % i, cx + math.cos(a) * rr, cy + math.sin(a) * rr, rng.uniform(7, 11), rng, leafo, bark, FAR, crown=1.2, leaf_count=500, z0=lev * sh)
    for i in range(26):
        x = cx + rng.uniform(-base / 2, base / 2); lev = rng.randint(2, steps)
        lib.vine('cp', (x, cy - (base - lev * (base / (steps + 1.5))) / 2 - 1.3, lev * sh), rng.uniform(2, 7), rng, vine_m, FAR)


def muro(x0, y, n, h=4.0, coll=FAR):
    for k in range(n):
        hh = h * rng.uniform(0.3, 1.0) if rng.random() < 0.5 else h
        for j in range(int(hh / 1.0)):
            if rng.random() < 0.1:
                continue
            lib.cube('m', (x0 + k * 1.9 + (0.9 if j % 2 else 0), y + rng.uniform(-0.1, 0.1), j * 1.0 + 0.5), (1.8, 1.2, 0.96),
                     (rng.uniform(-0.04, 0.04), 0, rng.uniform(-0.05, 0.05)), stone2 if (k + j) % 3 else stone, coll, bevel=0.1)


if parte == 'far':
    ground_plane(FAR, -6, 900)
    templo(6, 100, base=40)
    muro(-70, 70, 14, 4.5); muro(30, 66, 12, 3.6); muro(-26, 82, 6, 5.0)
    # colunas quebradas no meio do caminho
    for (x, y, h) in ((-34, 60, 7), (-24, 61, 4.5), (24, 58, 6), (40, 62, 3)):
        for j in range(int(h / 1.3)):
            lib.cylinder('col', (x, y, j * 1.3), 1.0, 1.0, 1.25, 18, stone, FAR, rot=(rng.uniform(-0.04, 0.04), rng.uniform(-0.04, 0.04), rng.uniform(0, 6)))
    for i in range(30):
        lib.rock('pd', (rng.uniform(-90, 90), rng.uniform(55, 140), 0.2), (rng.uniform(0.6, 2.2), rng.uniform(0.6, 2.2), rng.uniform(0.4, 1.2)), stone, FAR)
    # a mata: árvores em volta e atrás
    for i in range(130):
        x = rng.uniform(-200, 200); y = rng.uniform(72, 260)
        if abs(x - 6) < 22 and y < 150:
            continue
        lib.tree('t%d' % i, x, y, rng.uniform(16, 32), rng, leafo if i % 3 else leafo2, bark, FAR, crown=1.15, leaf_count=650)
    for i, (x, y) in enumerate(((-62, 58), (-48, 66), (58, 60), (70, 70), (-80, 75), (85, 62))):
        lib.tree('mold%d' % i, x, y, rng.uniform(26, 34), rng, leafo, bark, FAR, crown=1.3, leaf_count=1100)
    # mata baixa (sub-bosque) bem fechada
    for i in range(110):
        x = rng.uniform(-200, 200); y = rng.uniform(68, 200)
        if abs(x - 6) < 24 and y < 135:
            continue
        lib.tree('s%d' % i, x, y, rng.uniform(6, 11), rng, leafo2 if i % 2 else leafo, bark, FAR, crown=1.4, leaf_count=380)
    # morros cobertos de mata bem longe
    for i in range(9):
        h = lib.ico('morro', (rng.uniform(-260, 260), rng.uniform(320, 480), -20), 1.0, 3, None, FAR, scale=(rng.uniform(60, 110), 50, rng.uniform(45, 80)))
        lib.scatter_on(h, leafo2 if i % 2 else leafo, 26000, size=11.0, size_rand=0.6, seed=i)
    # arbustos na beira do caminho
    for i in range(40):
        x = rng.uniform(-110, 110); y = rng.uniform(45, 70)
        if abs(x) < 9:
            continue
        b = lib.ico('arb', (x, y, 0.3), 1.0, 2, None, FAR, scale=(rng.uniform(1.5, 3.5), rng.uniform(1.2, 2.0), rng.uniform(0.8, 1.6)))
        lib.scatter_on(b, leafc if i % 2 else leafo, 380, size=1.4, seed=i)
    # neblina úmida da mata
    vol = lib.cube('neblina', (0, 260, 18), (900, 440, 36), mat=None, coll=FAR, bevel=0)
    vm, n, b, outn, tc = lib.new_mat('neblina_m')
    nt = vm.node_tree; nt.nodes.remove(b)
    vs = n('ShaderNodeVolumePrincipled'); vs.inputs['Color'].default_value = (0.78, 0.84, 0.80, 1); vs.inputs['Anisotropy'].default_value = 0.5
    sep = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['Object'], sep.inputs[0])
    dens = n.math('MULTIPLY', n.math('SUBTRACT', 1.0, n.math('MULTIPLY', n.math('ADD', sep.outputs['Z'], 18), 1 / 30.0, clamp=True)), 0.006)
    nn = n.noise(tc.outputs['Object'], 0.04, 3, 0.5)
    n.link(n.math('MULTIPLY', dens, n.math('MULTIPLY_ADD', nn.outputs['Fac'], 1.2, 0.3)), vs.inputs['Density'])
    n.link(vs.outputs[0], outn.inputs['Volume'])
    vol.data.materials.append(vm)
    import os
    if os.environ.get('SEM_NEBLINA'): bpy.data.objects.remove(vol)
    lib.camera_for_plane(52, 140, 52.5, 15.75, 2560, 960)
    lib.render(out, spp, False, pct)

elif parte == 'mid':
    sc.render.use_motion_blur = False
    pl = ground_plane(MID, -5, 60)
    pl.is_shadow_catcher = True
    # colunas quebradas cobertas de musgo, esquerda e direita
    for (x, y, h, r) in ((-15.5, 22, 7.5, 1.05), (-21.5, 24, 4.0, 1.0), (15.0, 22, 6.2, 1.0), (22.5, 25, 8.4, 1.1), (-30, 23, 9.5, 1.15), (31, 23, 5.0, 1.05)):
        nseg = int(h / 1.2)
        for j in range(nseg):
            c = lib.cylinder('col', (x + rng.uniform(-0.05, 0.05), y, j * 1.2), r, r * 0.98, 1.17, 24, stone if j % 2 else stone2, MID, rot=(rng.uniform(-0.03, 0.03), rng.uniform(-0.03, 0.03), rng.uniform(0, 6)))
            for p in c.data.polygons: p.use_smooth = True
        lib.cube('cap', (x, y, nseg * 1.2 + 0.35), (2.8 * r, 2.8 * r, 0.7), (0, 0, rng.uniform(-0.2, 0.2)), stone2, MID, bevel=0.12)
        for i in range(5):
            lib.vine('cp', (x + rng.uniform(-r, r), y - r * 0.9, nseg * 1.2 + 0.6), rng.uniform(1.5, nseg * 1.0), rng, vine_m, MID, 0.2)
    # pedaço de coluna caído e blocos soltos
    lib.cylinder('caida', (8.5, 23.5, 1.0), 1.0, 1.0, 3.6, 24, stone, MID, rot=(0, math.pi / 2, 0.4))
    for i in range(16):
        lib.cube('bl', (rng.choice([-1, 1]) * rng.uniform(10, 34), rng.uniform(20, 27), 0.4), (rng.uniform(0.9, 1.8), rng.uniform(0.8, 1.4), rng.uniform(0.6, 1.0)),
                 (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(0, 3)), stone2, MID, bevel=0.12)
    # muro baixo de pedras ao fundo do meio
    muro(-34, 27.5, 10, 2.6, MID); muro(14, 28, 11, 3.2, MID)
    # samambaias e arbustos na base
    for i in range(34):
        x = rng.uniform(-36, 36)
        if abs(x) < 7:
            continue
        b = lib.ico('sam', (x, rng.uniform(21, 28), 0.15), 1.0, 2, None, MID, scale=(rng.uniform(0.9, 2.0), rng.uniform(0.7, 1.4), rng.uniform(0.35, 0.8)))
        lib.scatter_on(b, leafc if i % 3 else leafo, 160, size=1.1, seed=i)
    # árvores grandes nas pontas
    lib.tree('tg1', -35, 26, 20, rng, leafo, bark, MID, 0.9, 700)
    lib.tree('tg2', 36, 27, 22, rng, leafo2, bark, MID, 0.9, 700)
    lib.camera_for_plane(21, 72, 22.5, 11.25 - 0.3, 2560, 800)
    lib.render(out, spp, True, pct)

elif parte == 'chao':
    # textura de chão para o jogo: vista de cima de 6x6 m, sem sombra de nada
    pl = ground_plane(None, -50, 50, 50)
    bpy.data.worlds.remove(sc.world)
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (1, 1, 1, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1.0
    for o in list(bpy.data.objects):
        if o.type == 'LIGHT':
            bpy.data.objects.remove(o)
    c = bpy.data.cameras.new('top'); c.type = 'ORTHO'; c.ortho_scale = 6.0
    co = bpy.data.objects.new('top', c); lib.link(co); co.location = (3, 3, 10); sc.camera = co
    sc.render.resolution_x = 1024; sc.render.resolution_y = 1024
    sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'
    # passa só a cor (albedo) direto do material
    sc.render.bake.use_pass_direct = False
    vl = sc.view_layers[0]; vl.use_pass_diffuse_color = True
    lib.render(out, spp, False, pct)
