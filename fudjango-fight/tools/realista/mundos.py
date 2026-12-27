"""Mundos realistas 3 a 36 (o 1 e o 2 estão em mundo01_ruinas.py e mundo02_cachoeira.py).
Uso: python3 mundos.py <id> far|mid|chao [pct] [amostras] [saida]
Cada mundo tem: chão (material, também assado para o jogo), fundo (far), meio (mid) e o céu/sol."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib

MUNDOS = {}


def mundo(mid_, **cfg):
    def deco(f):
        MUNDOS[mid_] = dict(cfg, build=f)
        return f
    return deco


class Kit:
    """Peças prontas de um mundo (folhas, cascas, pedras), criadas na hora."""
    def __init__(self, rng):
        self.rng = rng
        self._c = {}

    def folha(self, k='o', cor=(0.05, 0.14, 0.025)):
        key = ('folha', k, cor)
        if key not in self._c:
            m = lib.mat_leaf('folha', cor)
            if k == 'o':
                o = lib.leaf_mesh('folha_o', 0.2, 0.45, 0.08)
            elif k == 'g':
                o = lib.leaf_mesh('folha_g', 0.5, 1.1, 0.25)
            elif k == 'c':
                o = lib.leaf_mesh('folha_c', 0.16, 1.1, 0.35, shape='long')
            elif k == 'palm':
                o = lib.folha_palmeira('folha_palm', None)
            o.data.materials.append(m)
            o.hide_render = True; o.location = (0, -500, -500)
            self._c[key] = o
        return self._c[key]

    def casca(self, cor=(0.16, 0.13, 0.10)):
        key = ('casca', cor)
        if key not in self._c:
            self._c[key] = lib.mat_bark('casca', cor)
        return self._c[key]

    def pedra(self, base=(0.17, 0.16, 0.13), moss=0.8, wet=0.0, seed=0.0, juntas=0.0, moss_col=(0.07, 0.10, 0.025)):
        key = ('pedra', base, moss, wet, seed, juntas, moss_col)
        if key not in self._c:
            self._c[key] = lib.mat_stone('pedra', base, moss=moss, wet=wet, seed=seed, juntas=juntas, moss_col=moss_col)
        return self._c[key]

    def mata(self, coll, n, xr, yr, hr, vazio=None, crown=1.15, leaves=650, cores=None):
        rng = self.rng
        cores = cores or [(0.05, 0.14, 0.025), (0.08, 0.17, 0.03)]
        for i in range(n):
            x = rng.uniform(*xr); y = rng.uniform(*yr)
            if vazio and vazio(x, y):
                continue
            lib.tree('t', x, y, rng.uniform(*hr), rng, self.folha('o', cores[i % len(cores)]), self.casca(), coll, crown=crown, leaf_count=leaves)

    def selva(self, coll, vazio=None, y0=58, x=200, dens=1.0, cores=None):
        """Mata fechada em 3 andares: árvores altas (copa larga), árvores baixas e moitas na frente."""
        rng = self.rng
        cores = cores or [(0.05, 0.14, 0.025), (0.08, 0.17, 0.03), (0.06, 0.12, 0.03)]
        for i in range(int(70 * dens)):
            xx = rng.uniform(-x, x); yy = rng.uniform(y0 + 6, y0 + 110)
            if vazio and vazio(xx, yy):
                continue
            lib.tree('ta', xx, yy, rng.uniform(26, 40), rng, self.folha('o', cores[i % len(cores)]), self.casca(), coll, crown=1.35, leaf_count=900)
        for i in range(int(90 * dens)):
            xx = rng.uniform(-x, x); yy = rng.uniform(y0 + 2, y0 + 60)
            if vazio and vazio(xx, yy):
                continue
            lib.tree('tb', xx, yy, rng.uniform(6, 13), rng, self.folha('g' if i % 3 == 0 else 'o', cores[(i + 1) % len(cores)]), self.casca(), coll, crown=1.7, leaf_count=420)
        self.moitas(coll, int(60 * dens), (-x * 0.6, x * 0.6), (y0, y0 + 18), (1.5, 4.0), vazio=vazio)

    def moitas(self, coll, n, xr, yr, sz=(1.5, 3.5), vazio=None, dens=380, z=0.3):
        rng = self.rng
        for i in range(n):
            x = rng.uniform(*xr); y = rng.uniform(*yr)
            if vazio and vazio(x, y):
                continue
            b = lib.ico('arb', (x, y, z), 1.0, 2, None, coll, scale=(rng.uniform(*sz), rng.uniform(sz[0] * 0.8, sz[1] * 0.6), rng.uniform(sz[0] * 0.5, sz[1] * 0.45)))
            lib.scatter_on(b, self.folha('c') if i % 2 else self.folha('o'), dens, size=1.4, seed=i)


def preparar(cfg):
    sc = lib.reset(cfg.get('seed', 1))
    sol = cfg.get('sol', (0.627, 0.527, -0.574))
    el, rot = lib.sun_angles(sol)
    lib.sky(el, rot, cfg.get('ceu', 0.2), air=cfg.get('ar', 1.0), dust=cfg.get('poeira', 2.0), ozone=1.0)
    sc.view_settings.exposure = cfg.get('expo', -1.0)
    lib.sun_dir(sol, cfg.get('sol_e', 5.0), cfg.get('sol_cor', (1.0, 0.9, 0.78)), cfg.get('sol_ang', 2.0))
    if cfg.get('ceu_cor'):
        # céu de outra cor (pôr do sol, tempestade, noite): mistura uma cor por cima do céu físico
        w = sc.world.node_tree; n = lib.N(w)
        bg = w.nodes['Background']
        sky = bg.inputs['Color'].links[0].from_socket
        mix = n('ShaderNodeMix', data_type='RGBA', blend_type='MULTIPLY'); mix.inputs[0].default_value = 1.0
        n.link(sky, mix.inputs[6]); mix.inputs[7].default_value = (*cfg['ceu_cor'], 1)
        n.link(mix.outputs[2], bg.inputs['Color'])
    return sc


def rodar(mid_, parte, pct, spp, out):
    cfg = MUNDOS[mid_]
    sc = preparar(cfg)
    rng = random.Random(cfg.get('seed', 1))
    kit = Kit(rng)
    chao_m = cfg['chao'](None)
    if parte == 'chao':
        return assar(cfg, out)
    coll = lib.collection(parte)
    if parte == 'far':
        lib.chao(coll, chao_m, -6, cfg.get('corte', 900))
    else:
        pl = lib.chao(coll, chao_m, -5, 60)
        pl.is_shadow_catcher = True
    cfg['build'](parte, coll, kit, rng, cfg)
    if parte == 'far':
        lib.camera_for_plane(52, 140, 52.5, 15.75, 2560, 960)
        lib.render(out, spp, False, pct)
    else:
        lib.camera_for_plane(21, 72, 22.5, 11.25 - 0.3, 2560, 800)
        lib.render(out, spp, True, pct)


def assar(cfg, pref, res=1024):
    import numpy as np
    from PIL import Image
    sc = bpy.context.scene
    sc.cycles.samples = 8; sc.cycles.use_denoising = False
    m = cfg['chao'](8.0)
    S = 8.0
    o = lib.mesh_obj('p', [(0, 0, 0), (S, 0, 0), (S, S, 0), (0, S, 0)], [(0, 1, 2, 3)])
    o.data.uv_layers.new(name='uv')
    for i, l in enumerate(o.data.loops):
        v = o.data.vertices[l.vertex_index].co
        o.data.uv_layers['uv'].data[i].uv = (v.x / S, v.y / S)
    o.data.materials.append(m)
    bpy.context.view_layer.objects.active = o; o.select_set(True)
    nt = m.node_tree
    for tipo, nome in (('DIFFUSE', 'cor'), ('ROUGHNESS', 'brilho'), ('NORMAL', 'normal')):
        img = bpy.data.images.new(nome, res, res, float_buffer=(tipo == 'NORMAL'))
        if tipo != 'DIFFUSE':
            img.colorspace_settings.name = 'Non-Color'
        tn = nt.nodes.new('ShaderNodeTexImage'); tn.image = img; nt.nodes.active = tn
        if tipo == 'DIFFUSE':
            sc.render.bake.use_pass_direct = False; sc.render.bake.use_pass_indirect = False; sc.render.bake.use_pass_color = True
        if tipo == 'NORMAL':
            sc.render.bake.normal_space = 'TANGENT'
        bpy.ops.object.bake(type=tipo, margin=0)
        a = np.array(img.pixels[:], dtype=np.float32).reshape(res, res, 4)[::-1]
        if nome == 'cor':
            im = Image.fromarray((np.clip(a[..., :3], 0, 1) * 255 + 0.5).astype(np.uint8), 'RGB')
        elif nome == 'normal':
            im = Image.fromarray((np.clip(a[..., :3], 0, 1) * 255 + 0.5).astype(np.uint8), 'RGB')
        else:
            im = Image.fromarray((np.clip(a[..., 0], 0, 1) * 255 + 0.5).astype(np.uint8), 'L')
        im.save('%s_%s.png' % (pref, nome))
        nt.nodes.remove(tn)
    print('ok chao')


# =========================================================================== BLOCO 1: SELVA
@mundo('ponte_cipo', nome='Ponte de Cipó do Abismo', seed=31, sol=(0.55, 0.62, -0.56), expo=-0.9,
       chao=lambda t: lib.mat_ground('chao', stone=(0.15, 0.14, 0.12), mud=(0.05, 0.04, 0.03), puddles=0.2, moss_amt=0.9, cobble=0.7, tile=t))
def _ponte(parte, coll, kit, rng, cfg):
    pedra = kit.pedra((0.13, 0.12, 0.1), 0.9)
    cipo = lib.mat_simple('cipo', (0.05, 0.07, 0.03), 0.8)
    madeira = lib.mat_tabuas('tabua', (0.16, 0.11, 0.06), 0.3)
    if parte == 'far':
        # o chão acaba num penhasco: o abismo começa logo depois do quadro
        buraco = lib.mesh_obj('abismo', [(-400, 66, -0.02), (400, 66, -0.02), (400, 900, -0.02), (-400, 900, -0.02)], [(0, 1, 2, 3)], coll)
        buraco.data.materials.append(lib.mat_simple('vazio', (0, 0, 0), 1.0))
        bpy.data.objects['chao'].scale = (1, 1, 1)
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 60:
                v.co.y = 66
        buraco.location.z = -120
        # borda do penhasco: pedras grandes
        for i in range(36):
            x = rng.uniform(-120, 120)
            if abs(x) < 8:
                continue
            lib.rock('borda', (x, rng.uniform(62, 68), rng.uniform(-1.5, 0.5)), (rng.uniform(2, 5), rng.uniform(2, 4), rng.uniform(1.5, 3.5)), pedra, coll, rough=0.8)
        # paredão do outro lado do abismo, com mata em cima
        rocha = lib.mat_rocha_neve('rocha', (0.07, 0.066, 0.06), neve=0.0, verde=1.0)
        for i in range(9):
            lib.montanha(coll, (-200 + i * 50 + rng.uniform(-8, 8), rng.uniform(128, 140), -60), (rng.uniform(30, 40), 22, rng.uniform(82, 92)), rocha, seed=i, sub=5, forca=0.45)
        kit.selva(coll, y0=150, x=260, dens=0.7)
        # a mata do lado de cá, nas pontas
        kit.selva(coll, vazio=lambda x, y: abs(x) < 45, y0=56, x=160, dens=0.5)
        # a ponte de cipó: tábuas penduradas numa curva, cordas dos lados
        x0, y0, z0 = -4, 62, 0.4
        x1, y1, z1 = 12, 104, 16
        n = 70
        for i in range(n + 1):
            t = i / n
            x = x0 + (x1 - x0) * t; y = y0 + (y1 - y0) * t
            z = z0 + (z1 - z0) * t - math.sin(t * math.pi) * 3.0
            if rng.random() < 0.07:
                continue
            ang = math.atan2(y1 - y0, x1 - x0)
            lib.cube('tb', (x, y, z), (0.45, 3.0, 0.16), (rng.uniform(-0.05, 0.05), 0, ang + math.pi / 2 + rng.uniform(-0.06, 0.06)), madeira, coll, bevel=0.01)
        for lado in (-1.5, 1.5):
            for alt in (0.0, 1.4):
                cu = bpy.data.curves.new('corda', 'CURVE'); cu.dimensions = '3D'
                sp = cu.splines.new('POLY'); sp.points.add(n)
                ang = math.atan2(y1 - y0, x1 - x0)
                ox, oy = -math.sin(ang) * lado, math.cos(ang) * lado
                for i in range(n + 1):
                    t = i / n
                    sp.points[i].co = (x0 + (x1 - x0) * t + ox, y0 + (y1 - y0) * t + oy, z0 + (z1 - z0) * t - math.sin(t * math.pi) * 3.0 + alt + 0.05, 1)
                cu.bevel_depth = 0.1
                o = bpy.data.objects.new('corda', cu); lib.link(o, coll); o.data.materials.append(cipo)
        for i in range(0, n, 3):
            t = i / n
            x = x0 + (x1 - x0) * t; y = y0 + (y1 - y0) * t; z = z0 + (z1 - z0) * t - math.sin(t * math.pi) * 3.0
            lib.vine('pend', (x + rng.uniform(-1, 1), y, z), rng.uniform(1, 4), rng, cipo, coll, 0.1)
        for (px, py, pz) in ((x0 - 1.7, y0, z0), (x0 + 1.7, y0, z0), (x1 - 1.7, y1, z1), (x1 + 1.7, y1, z1)):
            lib.cylinder('poste', (px, py, pz - 0.5), 0.3, 0.25, 3.2, 8, madeira, coll)
        # névoa subindo do abismo
        lib.nevoa(coll, (0.85, 0.88, 0.88), 0.02, centro=(0, 400, -100), tam=(900, 680, 100), altura=90, ruido=0.03)
        lib.nevoa(coll, (0.8, 0.85, 0.85), 0.0025)
        lib.morros(coll, [kit.folha('o'), kit.folha('o', (0.08, 0.17, 0.03))], 8, (320, 480), (70, 110), seed=31)
    else:
        for (x, y, s) in ((-18, 23, (3.5, 2.5, 3.2)), (-26, 24, (5, 3.5, 5)), (17, 23, (3, 2.4, 2.6)), (27, 24, (5.5, 3.6, 6.5))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, pedra, coll, rough=0.6)
        kit.moitas(coll, 26, (-36, 36), (21, 28), (0.9, 2.0), vazio=lambda x, y: abs(x) < 9, dens=170, z=0.15)
        lib.tree('tg1', -34, 27, 19, rng, kit.folha('o'), kit.casca(), coll, 0.9, 700)
        lib.tree('tg2', 36, 26, 21, rng, kit.folha('o', (0.08, 0.17, 0.03)), kit.casca(), coll, 0.9, 700)
        for i in range(14):
            lib.vine('cp', (rng.choice([-1, 1]) * rng.uniform(26, 36), 25, rng.uniform(12, 17)), rng.uniform(3, 9), rng, cipo, coll, 0.3)


@mundo('pantano', nome='Pântano dos Jacarés', seed=41, sol=(0.7, 0.45, -0.55), expo=-0.8, ceu=0.15, poeira=4.0,
       chao=lambda t: lib.mat_terra('lama', (0.08, 0.065, 0.045), (0.045, 0.035, 0.025), wet=0.8, folhas=0.4, pedrinhas=0.1, poca=0.6, tile=t))
def _pantano(parte, coll, kit, rng, cfg):
    agua = lib.mat_agua('agua', (0.012, 0.018, 0.01), 0.6, 0.5, 0.04)
    pele = lib.mat_stone('jacare', (0.05, 0.055, 0.035), moss=0.3, wet=0.6)
    musgo_pend = lib.mat_simple('barba', (0.18, 0.2, 0.14), 0.9)
    if parte == 'far':
        lib.chao(coll, agua, 58, 900, 400, 0.02)
        # ilhas de lama e raízes, árvores de mangue com barba-de-velho
        kit.selva(coll, vazio=lambda x, y: abs(x) < 16 and y < 110, y0=70, dens=0.7, cores=[(0.06, 0.12, 0.03), (0.07, 0.11, 0.035)])
        for i in range(45):
            x = rng.uniform(-150, 150); y = rng.uniform(60, 140)
            if abs(x) < 14 and y < 100:
                continue
            h = rng.uniform(12, 24)
            lib.tree('m', x, y, h, rng, kit.folha('o', (0.06, 0.12, 0.03)), kit.casca((0.1, 0.09, 0.07)), coll, crown=1.3, leaf_count=500)
            for k in range(6):
                a = rng.uniform(0, 2 * math.pi)
                r = lib.cylinder('raiz', (x, y, 2.2), 0.12, 0.05, 3.0, 6, kit.casca((0.1, 0.09, 0.07)), coll)
                r.rotation_euler = (math.pi - 0.6, 0, a)
            for k in range(8):
                lib.vine('barba', (x + rng.uniform(-3, 3), y + rng.uniform(-3, 3), h * rng.uniform(0.6, 0.9)), rng.uniform(1.5, 4), rng, musgo_pend, coll, 0.15)
        for i in range(20):
            lib.ico('ilha', (rng.uniform(-150, 150), rng.uniform(60, 200), -0.6), 1.0, 2, cfg['chao'](None), coll, scale=(rng.uniform(4, 10), rng.uniform(3, 7), 1.0))
        for i in range(7):
            lib.jacare(coll, (rng.uniform(-40, 40), rng.uniform(62, 95), 0.05), rng.uniform(0, 6.28), pele, rng.uniform(2.8, 4.2))
        kit.moitas(coll, 40, (-120, 120), (58, 75), (1.0, 2.5), vazio=lambda x, y: abs(x) < 8, dens=260, z=0.1)
        lib.nevoa(coll, (0.75, 0.8, 0.72), 0.016, altura=18, ruido=0.02)
        lib.morros(coll, [kit.folha('o', (0.06, 0.12, 0.03))], 8, (320, 480), (40, 70), seed=41)
    else:
        lib.chao(coll, agua, 26, 60, 60, 0.02)
        for (x, y) in ((-22, 25), (24, 26), (-33, 27), (34, 25)):
            h = rng.uniform(14, 20)
            lib.tree('mg', x, y, h, rng, kit.folha('o', (0.06, 0.12, 0.03)), kit.casca((0.1, 0.09, 0.07)), coll, 0.9, 650)
            for k in range(8):
                a = rng.uniform(0, 2 * math.pi)
                r = lib.cylinder('raiz', (x, y, 2.4), 0.16, 0.06, 3.2, 6, kit.casca((0.1, 0.09, 0.07)), coll)
                r.rotation_euler = (math.pi - 0.65, 0, a)
            for k in range(10):
                lib.vine('barba', (x + rng.uniform(-3, 3), y + rng.uniform(-2, 2), h * rng.uniform(0.55, 0.85)), rng.uniform(1.5, 4.5), rng, musgo_pend, coll, 0.15)
        kit.moitas(coll, 22, (-36, 36), (21, 25.5), (0.8, 1.6), vazio=lambda x, y: abs(x) < 10, dens=150, z=0.1)
        lib.jacare(coll, (14, 27.5, 0.05), 2.6, pele, 3.6)
        for i in range(10):
            lib.cylinder('tronco_morto', (rng.choice([-1, 1]) * rng.uniform(12, 30), rng.uniform(21, 25), 0.15), 0.18, 0.15, rng.uniform(2, 4), 8,
                         kit.casca((0.1, 0.09, 0.07)), coll, rot=(math.pi / 2, 0, rng.uniform(0, 3)))


@mundo('raizes', nome='Raízes da Árvore Gigante', seed=51, sol=(0.5, 0.55, -0.67), expo=-0.9,
       chao=lambda t: lib.mat_terra('terra', (0.11, 0.08, 0.05), (0.06, 0.045, 0.03), wet=0.3, folhas=0.8, pedrinhas=0.15, grama=0.3, tile=t))
def _raizes(parte, coll, kit, rng, cfg):
    casca = kit.casca((0.13, 0.1, 0.075))
    if parte == 'far':
        # a árvore gigante: tronco de 9 m de raio, raízes-tábua em volta e copa enorme
        gx, gy = 4, 82
        for k in range(7):
            a = 2 * math.pi * k / 7
            r0 = rng.uniform(3.5, 5.0)
            t = lib.cylinder('gigante', (gx + math.cos(a) * 5, gy + math.sin(a) * 4, -1), r0, r0 * 0.6, 92, 20, casca, coll,
                             rot=(rng.uniform(-0.04, 0.04), rng.uniform(-0.04, 0.04), rng.uniform(0, 6)))
            for p in t.data.polygons: p.use_smooth = True
            tex = bpy.data.textures.new('gt%d' % k, 'CLOUDS'); tex.noise_scale = 1.5
            sb = t.modifiers.new('s', 'SUBSURF'); sb.levels = 2; sb.render_levels = 2; sb.subdivision_type = 'SIMPLE'
            dd = t.modifiers.new('d', 'DISPLACE'); dd.texture = tex; dd.strength = 0.9
        for k in range(14):
            a = 2 * math.pi * k / 14 + rng.uniform(-0.1, 0.1)
            ini = Vector((gx + math.cos(a) * 6, gy + math.sin(a) * 5, rng.uniform(8, 12)))
            fim = Vector((gx + math.cos(a) * rng.uniform(16, 22), gy + math.sin(a) * rng.uniform(13, 18), -0.5))
            r = lib.cylinder('raiz', tuple(ini), rng.uniform(1.6, 2.4), 0.6, (fim - ini).length, 12, casca, coll)
            r.rotation_euler = (fim - ini).to_track_quat('Z', 'Y').to_euler()
        for k in range(8):
            a = rng.uniform(0, 2 * math.pi); bz = rng.uniform(62, 80)
            c = (gx + math.cos(a) * 34, gy + math.sin(a) * 18, bz + 10)
            br = lib.cylinder('galho', (gx, gy, bz), 2.6, 0.8, (Vector(c) - Vector((gx, gy, bz))).length, 12, casca, coll)
            br.rotation_euler = (Vector(c) - Vector((gx, gy, bz))).to_track_quat('Z', 'Y').to_euler()
            e = lib.ico('copa', c, 1.0, 2, None, coll, scale=(16, 14, 8))
            lib.scatter_on(e, kit.folha('o'), 2600, size=4.5, seed=k)
        for i in range(40):
            lib.vine('cp', (gx + rng.uniform(-30, 30), gy + rng.uniform(-14, 6), rng.uniform(40, 62)), rng.uniform(10, 40), rng, lib.mat_simple('cipo', (0.05, 0.07, 0.03), 0.8), coll, 0.4)
        kit.selva(coll, vazio=lambda x, y: abs(x - 4) < 28 and y < 110)
        lib.nevoa(coll, (0.85, 0.88, 0.8), 0.006, altura=40, ruido=0.015, aniso=0.75)
    else:
        for side in (-1, 1):
            # raízes grossas saindo do chão nas pontas
            for k in range(5):
                x = side * rng.uniform(14, 34); y = rng.uniform(21, 27)
                r = lib.cylinder('raiz', (x, y, 0), 0.9, 0.3, rng.uniform(6, 12), 12, casca, coll, rot=(math.radians(rng.uniform(70, 84)), 0, rng.uniform(0, 6.28)))
                r.modifiers.new('s', 'SUBSURF').levels = 1
        kit.moitas(coll, 26, (-36, 36), (21, 28), (0.9, 2.0), vazio=lambda x, y: abs(x) < 9, dens=170, z=0.15)
        lib.tree('tg1', -34, 27, 22, rng, kit.folha('o'), casca, coll, 0.9, 700)
        lib.tree('tg2', 35, 26, 20, rng, kit.folha('o', (0.08, 0.17, 0.03)), casca, coll, 0.9, 700)


@mundo('templo_mata', nome='Templo Engolido pela Mata', seed=61, sol=(0.62, 0.5, -0.6), expo=-0.9,
       chao=lambda t: lib.mat_ground('chao', stone=(0.19, 0.18, 0.15), mud=(0.05, 0.04, 0.028), puddles=0.25, moss_amt=0.85, cobble=0.5, tile=t))
def _templo(parte, coll, kit, rng, cfg):
    p1 = kit.pedra((0.18, 0.17, 0.14), 1.0)
    p2 = kit.pedra((0.21, 0.19, 0.15), 0.9, seed=2.2)
    casca = kit.casca((0.15, 0.12, 0.09))
    if parte == 'far':
        cx, cy = 0, 74
        # fachada: escadaria larga, colunas e portal escuro, tudo coberto de raízes
        for k in range(14):
            lib.cube('degrau', (cx, cy - 12 + k * 0.9, k * 0.45 + 0.22), (34 - k * 0.6, 1.0, 0.45), (0, 0, 0), p2, coll, bevel=0.05)
        base_z = 6.3
        lib.cube('corpo', (cx, cy + 6, base_z + 9), (40, 16, 18), (0, 0, 0), p1, coll, bevel=0.3)
        lib.cube('topo', (cx, cy + 6, base_z + 19.5), (44, 18, 3), (0, 0, 0), p2, coll, bevel=0.3)
        lib.cube('topo2', (cx, cy + 7, base_z + 23), (30, 12, 4), (0, 0, 0), p1, coll, bevel=0.3)
        lib.cube('portal', (cx, cy - 2.1, base_z + 5), (6, 1.0, 10), (0, 0, 0), lib.mat_simple('escuro', (0.005, 0.005, 0.005), 1.0), coll, bevel=0)
        for x in (-14, -9, 9, 14):
            c = lib.cylinder('col', (cx + x, cy - 3, base_z), 1.2, 1.1, 14, 20, p2, coll)
            for p in c.data.polygons: p.use_smooth = True
        lib.cube('verga', (cx, cy - 3, base_z + 14.6), (34, 3, 1.4), (0, 0, 0), p1, coll, bevel=0.2)
        # rosto de pedra em cima do portal
        lib.ico('rosto', (cx, cy - 2.6, base_z + 12), 1.0, 3, p1, coll, scale=(3.2, 1.0, 2.2))
        # raízes descendo pela fachada e árvores em cima
        for k in range(26):
            x = cx + rng.uniform(-20, 20)
            r = lib.cylinder('raiz', (x, cy - 2.6, base_z + rng.uniform(14, 22)), rng.uniform(0.3, 0.6), 0.1, rng.uniform(10, 22), 8, casca, coll,
                             rot=(math.pi + rng.uniform(-0.15, 0.15), rng.uniform(-0.25, 0.25), 0))
        for k in range(5):
            lib.tree('tt', cx + rng.uniform(-18, 18), cy + rng.uniform(2, 10), rng.uniform(12, 18), rng, kit.folha('o'), casca, coll, 1.3, 800, z0=base_z + 21)
        for k in range(30):
            lib.vine('cp', (cx + rng.uniform(-22, 22), cy - 3.2, base_z + rng.uniform(12, 22)), rng.uniform(3, 12), rng, lib.mat_simple('cipo', (0.05, 0.07, 0.03), 0.8), coll, 0.3)
        kit.selva(coll, vazio=lambda x, y: abs(x) < 30 and y < 95)
        lib.nevoa(coll, (0.8, 0.85, 0.82), 0.005, altura=30)
        lib.morros(coll, [kit.folha('o')], 8, (320, 480), (50, 80), seed=61)
    else:
        # estátuas de guardião quebradas nas pontas e blocos caídos
        for side in (-1, 1):
            x = side * 17
            lib.cube('pedestal', (x, 23, 0.8), (3, 3, 1.6), (0, 0, 0), p2, coll, bevel=0.1)
            lib.ico('corpo_est', (x, 23, 3.8), 1.0, 3, p1, coll, scale=(1.0, 0.8, 2.2))
            lib.ico('cab_est', (x, 23, 6.4), 0.8, 2, p1, coll)
            for k in range(4):
                lib.vine('cp', (x + rng.uniform(-1, 1), 22.2, rng.uniform(4, 6.5)), rng.uniform(1.5, 4), rng, lib.mat_simple('cipo', (0.05, 0.07, 0.03), 0.8), coll, 0.2)
        for i in range(18):
            lib.cube('bl', (rng.choice([-1, 1]) * rng.uniform(10, 35), rng.uniform(20, 28), 0.4), (rng.uniform(0.9, 2.2), rng.uniform(0.8, 1.4), rng.uniform(0.6, 1.1)),
                     (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(0, 3)), p2, coll, bevel=0.12)
        kit.moitas(coll, 26, (-36, 36), (21, 28), (0.9, 2.0), vazio=lambda x, y: abs(x) < 9, dens=170, z=0.15)
        lib.tree('tg1', -30, 27, 21, rng, kit.folha('o'), casca, coll, 0.9, 700)
        lib.tree('tg2', 32, 26, 19, rng, kit.folha('o', (0.08, 0.17, 0.03)), casca, coll, 0.9, 700)


# =========================================================================== BLOCO 2: LITORAL
def areia(cor=(0.35, 0.3, 0.22), cor2=(0.26, 0.22, 0.16), wet=0.3, conchas=0.2, poca=0.0):
    return lambda t: lib.mat_terra('areia', cor, cor2, wet=wet, folhas=0.0, pedrinhas=conchas, grama=0.0, tile=t, poca=poca, rough=0.9, scale=1.0)


@mundo('praia_negra', corte=66, nome='Praia das Pedras Negras', seed=71, sol=(0.6, 0.6, -0.52), expo=-0.9, ceu=0.18, poeira=3.0,
       chao=areia((0.07, 0.068, 0.065), (0.035, 0.034, 0.032), wet=0.5, conchas=0.4))
def _praia_negra(parte, coll, kit, rng, cfg):
    basalto = kit.pedra((0.05, 0.048, 0.046), 0.3, wet=0.5)
    if parte == 'far':
        lib.mar(coll, 64, (0.006, 0.03, 0.04), 1.2, espuma=0.9, seed=7)
        # pedras negras no mar (colunas e torres de basalto)
        for (x, y, h, w) in ((-30, 120, 38, 9), (-18, 132, 26, 6), (22, 110, 30, 7), (40, 150, 44, 10), (-70, 180, 50, 12), (75, 170, 34, 8)):
            lib.montanha(coll, (x, y, -h * 0.15), (w, w * 0.8, h * 0.6), lib.mat_rocha_neve('torre', (0.05, 0.048, 0.046), neve=0.0, verde=0.3), seed=int(x), sub=5, forca=0.25)
        for i in range(40):
            lib.rock('pm', (rng.uniform(-120, 120), rng.uniform(62, 90), 0.2), (rng.uniform(0.8, 3), rng.uniform(0.8, 2.5), rng.uniform(0.6, 2.0)), basalto, coll, rough=0.4)
        rocha = lib.mat_rocha_neve('enc', (0.06, 0.058, 0.055), neve=0.0, verde=0.8)
        for i, x in enumerate((-230, -170, 170, 240)):
            lib.montanha(coll, (x, rng.uniform(90, 160), -30), (60, 50, 110), rocha, seed=i, sub=5, forca=0.4)
        lib.nevoa(coll, (0.75, 0.8, 0.85), 0.003, altura=40)
    else:
        for (x, y, s) in ((-17, 23, (2.8, 2.2, 2.4)), (-25, 24.5, (4.5, 3.2, 4.2)), (-34, 23, (6, 4, 7.5)), (16, 23, (2.5, 2.0, 2.0)), (24, 24.5, (5, 3.5, 5.5)), (33, 23, (5.5, 4, 8.5))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, basalto, coll, rough=0.7)
        madeira = lib.mat_bark('troncoseco', (0.35, 0.33, 0.3))
        for i in range(6):
            lib.cylinder('troncomar', (rng.choice([-1, 1]) * rng.uniform(10, 30), rng.uniform(20, 26), 0.2), 0.22, 0.15, rng.uniform(3, 6), 8, madeira, coll, rot=(math.pi / 2, 0, rng.uniform(0, 3)))
        for i in range(30):
            lib.rock('pp', (rng.choice([-1, 1]) * rng.uniform(9, 36), rng.uniform(20, 28), 0.1), (rng.uniform(0.3, 0.9), rng.uniform(0.3, 0.8), rng.uniform(0.2, 0.5)), basalto, coll, rough=0.15)


@mundo('pier_por_do_sol', corte=58, nome='Píer dos Pescadores ao Pôr do Sol', seed=81, sol=(0.55, -0.79, -0.27), expo=-0.7, ceu=0.3, poeira=5.0, sol_cor=(1.0, 0.62, 0.35), sol_e=4.0,
       chao=lambda t: lib.mat_tabuas('deck', (0.2, 0.14, 0.09), 0.25, tile=t, gasto=0.6))
def _pier(parte, coll, kit, rng, cfg):
    madeira = lib.mat_tabuas('poste', (0.12, 0.09, 0.06), 0.4)
    corda = lib.mat_simple('corda', (0.35, 0.3, 0.2), 0.9)
    if parte == 'far':
        # o píer acaba no quadro; depois é mar
        lib.mar(coll, 58, (0.01, 0.02, 0.03), 0.6, espuma=0.3, seed=8)
        for i in range(12):
            lib.cylinder('estaca', (rng.choice([-1, 1]) * rng.uniform(4, 10), 58 + i * 4, -2), 0.2, 0.18, 3.2, 8, madeira, coll)
        for i in range(9):
            lib.barco(coll, (rng.uniform(-90, 90), rng.uniform(75, 220), 0.3), rng.uniform(0, 6.28), rng.uniform(5, 9), rng)
        # vila de pescadores e morros do outro lado da baía
        rocha = lib.mat_rocha_neve('morro', (0.06, 0.06, 0.05), neve=0.0, verde=1.0)
        for i in range(6):
            lib.montanha(coll, (-260 + i * 100, rng.uniform(420, 520), -40), (90, 60, rng.uniform(70, 110)), rocha, seed=i, sub=5, forca=0.3)
        cores = [(0.7, 0.55, 0.3), (0.6, 0.3, 0.25), (0.75, 0.72, 0.65), (0.3, 0.45, 0.6), (0.65, 0.6, 0.35)]
        for i in range(40):
            x = rng.uniform(-200, 200)
            lib.casa(coll, (x, rng.uniform(340, 380), rng.uniform(0, 8)), rng.uniform(5, 9), 5, rng.uniform(3, 6), lib.mat_simple('pd', rng.choice(cores), 0.8),
                     lib.mat_simple('telha', (0.35, 0.12, 0.06), 0.7), rng, rot=rng.uniform(-0.2, 0.2))
        for i in range(30):
            lib.palmeira('pal', rng.uniform(-200, 200), rng.uniform(320, 360), rng.uniform(9, 14), rng, kit.folha('palm', (0.06, 0.12, 0.03)), kit.casca((0.2, 0.17, 0.13)), coll)
        lib.nevoa(coll, (1.0, 0.75, 0.55), 0.0025, altura=40, aniso=0.8)
    else:
        # beira do píer: estacas, corrimão de corda, redes, caixotes, lampião
        for side in (-1, 1):
            for k in range(6):
                x = side * (10 + k * 5.2)
                lib.cylinder('estaca', (x, 22, -1), 0.22, 0.2, 2.4, 10, madeira, coll)
            cu = bpy.data.curves.new('corda', 'CURVE'); cu.dimensions = '3D'
            sp = cu.splines.new('POLY'); sp.points.add(25)
            for i in range(26):
                t = i / 25
                x = side * (10 + t * 26)
                sp.points[i].co = (x, 22, 1.2 - 0.25 * math.sin((t * 5 % 1) * math.pi), 1)
            cu.bevel_depth = 0.04
            o = bpy.data.objects.new('corda', cu); lib.link(o, coll); o.data.materials.append(corda)
        for i in range(8):
            lib.cube('caixote', (rng.choice([-1, 1]) * rng.uniform(13, 34), rng.uniform(23, 27), 0.45), (0.9, 0.9, 0.9), (0, 0, rng.uniform(0, 1)), madeira, coll, bevel=0.03)
        rede = lib.mat_simple('rede', (0.15, 0.2, 0.25), 0.9)
        for i in range(4):
            lib.ico('rede', (rng.choice([-1, 1]) * rng.uniform(14, 30), rng.uniform(23, 26), 0.2), 1.0, 2, rede, coll, scale=(1.4, 1.0, 0.35))
        for side in (-1, 1):
            lib.cylinder('poste_luz', (side * 16, 22.5, 0), 0.08, 0.07, 4.0, 8, lib.mat_simple('ferro', (0.03, 0.03, 0.03), 0.5), coll)
            lib.ico('lampiao', (side * 16, 22.5, 4.1), 0.25, 2, lib.mat_emissivo('lamp', (1.0, 0.75, 0.4), 12.0), coll)


@mundo('farol_ventania', corte=62, nome='Farol na Ventania', seed=91, sol=(0.5, 0.65, -0.57), expo=-0.8, ceu=0.12, poeira=6.0, sol_e=3.0, sol_cor=(0.9, 0.92, 1.0),
       ceu_cor=(0.7, 0.72, 0.75),
       chao=lambda t: lib.mat_terra('capim', (0.09, 0.1, 0.06), (0.05, 0.06, 0.035), wet=0.5, folhas=0.0, pedrinhas=0.5, grama=0.8, tile=t))
def _farol(parte, coll, kit, rng, cfg):
    rocha = lib.mat_rocha_neve('costao', (0.09, 0.085, 0.08), neve=0.0, verde=0.7)
    if parte == 'far':
        # costão de pedra com o farol na ponta, mar bravo em volta
        lib.mar(coll, 62, (0.01, 0.03, 0.035), 1.6, espuma=1.0, seed=9, z=-0.6)
        for i in range(10):
            lib.montanha(coll, (rng.uniform(-60, 80), rng.uniform(80, 120), -14), (rng.uniform(14, 26), rng.uniform(12, 18), rng.uniform(16, 24)), rocha, seed=i, sub=5, forca=0.35)
        # farol mais baixo e à esquerda, para não ficar atrás do placar
        lib.montanha(coll, (-45, 112, -30), (30, 24, 40), rocha, seed=20, sub=5, forca=0.3)
        lib.farol(coll, (-45, 112, 8), 17, rng)
        for i in range(30):
            lib.rock('pm', (rng.uniform(-140, 140), rng.uniform(70, 100), -2), (rng.uniform(1.5, 5), rng.uniform(1.5, 4), rng.uniform(1, 3)), kit.pedra((0.1, 0.095, 0.09), 0.4, wet=0.6), coll, rough=0.6)
        lib.nevoa(coll, (0.78, 0.8, 0.82), 0.007, altura=50, ruido=0.01)
    else:
        for (x, y, s) in ((-18, 23, (3, 2.4, 2.4)), (-27, 24, (5, 3.4, 4.8)), (18, 23, (2.8, 2.2, 2.2)), (28, 24.5, (5.5, 3.6, 5.6))):
            lib.rock('pg', (x, y, s[2] * 0.35), s, kit.pedra((0.1, 0.095, 0.09), 0.5, wet=0.4), coll, rough=0.6)
        cerca = lib.mat_tabuas('cerca', (0.2, 0.18, 0.15), 0.3, gasto=0.9)
        for k in range(14):
            x = -34 + k * 5
            if abs(x) < 9:
                continue
            lib.cylinder('mourao', (x, 27, 0), 0.1, 0.09, 1.4, 6, cerca, coll, rot=(rng.uniform(-0.08, 0.08), rng.uniform(-0.08, 0.08), 0))
        kit.moitas(coll, 20, (-36, 36), (21, 28), (0.6, 1.2), vazio=lambda x, y: abs(x) < 9, dens=150, z=0.1)


@mundo('recife_mare', corte=70, nome='Recife na Maré Baixa', seed=101, sol=(0.55, 0.45, -0.7), expo=-1.0, ceu=0.22,
       chao=areia((0.42, 0.38, 0.3), (0.3, 0.27, 0.2), wet=0.7, conchas=0.4, poca=0.5))
def _recife(parte, coll, kit, rng, cfg):
    coral = kit.pedra((0.12, 0.11, 0.09), 0.8, wet=0.8, moss_col=(0.08, 0.12, 0.03))
    if parte == 'far':
        agua = lib.mat_agua('raso', (0.01, 0.12, 0.11), 0.5, 0.4, 0.12)
        lib.chao(coll, agua, 70, 900, 400, 0.05)
        lib.mar(coll, 200, (0.005, 0.06, 0.09), 0.7, espuma=0.4, seed=10, z=0.1)
        for i in range(120):
            x = rng.uniform(-150, 150); y = rng.uniform(60, 180)
            lib.rock('recife', (x, y, -0.2), (rng.uniform(1, 5), rng.uniform(1, 4), rng.uniform(0.4, 1.2)), coral, coll, rough=0.5)
        for i in range(22):
            lib.palmeira('pal', rng.choice([-1, 1]) * rng.uniform(28, 110), rng.uniform(56, 72), rng.uniform(12, 20), rng, kit.folha('palm', (0.07, 0.14, 0.03)), kit.casca((0.22, 0.19, 0.15)), coll)
        lib.nevoa(coll, (0.85, 0.9, 0.95), 0.0015, altura=40)
    else:
        for (x, y, s) in ((-17, 23, (2.4, 1.8, 1.4)), (-26, 24.5, (4.0, 2.6, 2.4)), (17, 23, (2.2, 1.8, 1.2)), (27, 24, (4.6, 3.0, 2.8))):
            lib.rock('pg', (x, y, s[2] * 0.3), s, coral, coll, rough=0.5)
        for side in (-1, 1):
            lib.palmeira('pal', side * 31, 27, 14, rng, kit.folha('palm', (0.07, 0.14, 0.03)), kit.casca((0.22, 0.19, 0.15)), coll)
        for i in range(25):
            lib.rock('pp', (rng.choice([-1, 1]) * rng.uniform(9, 36), rng.uniform(20, 28), 0.05), (rng.uniform(0.3, 0.8), rng.uniform(0.3, 0.7), rng.uniform(0.15, 0.35)), coral, coll, rough=0.12)


@mundo('caverna_mar', nome='Caverna do Mar', seed=111, sol=(0.35, -0.85, -0.4), expo=-0.5, ceu=0.35, sol_e=6.0,
       chao=lambda t: lib.mat_ground('chao', stone=(0.1, 0.095, 0.09), mud=(0.03, 0.03, 0.028), moss=(0.05, 0.08, 0.04), puddles=0.7, moss_amt=0.3, cobble=0.45, tile=t))
def _caverna(parte, coll, kit, rng, cfg):
    pedra = kit.pedra((0.09, 0.085, 0.08), 0.35, wet=0.6, moss_col=(0.05, 0.08, 0.04))
    if parte == 'far':
        # boca da caverna emoldurando o mar lá fora
        lib.mar(coll, 120, (0.006, 0.04, 0.06), 1.0, espuma=0.6, seed=11, z=-0.3)
        agua = lib.mat_agua('poça', (0.01, 0.03, 0.035), 0.4, 0.6, 0.03)
        lib.chao(coll, agua, 75, 125, 200, 0.03)
        rocha = lib.mat_rocha_neve('cav', (0.035, 0.033, 0.03), neve=0.0, verde=0.2)
        # paredes e teto: grandes massas de rocha em arco
        for k in range(16):
            a = math.radians(-100 + k * 200 / 15)
            r = 70
            x = math.cos(math.radians(90) - a) * 0 + math.sin(a) * 55
            z = math.cos(a) * 45
            lib.montanha(coll, (x * 1.2, 70 + rng.uniform(-5, 5), z + 10), (22, 18, 22), rocha, seed=k, sub=5, forca=0.35)
        for i in range(30):
            x = rng.uniform(-50, 50)
            st = lib.cylinder('estalactite', (x, rng.uniform(62, 80), rng.uniform(34, 44)), rng.uniform(0.6, 1.6), 0.05, rng.uniform(4, 12), 8, pedra, coll, rot=(math.pi, 0, 0))
        for i in range(20):
            lib.rock('pm', (rng.uniform(-60, 60), rng.uniform(60, 110), -0.3), (rng.uniform(1, 4), rng.uniform(1, 3), rng.uniform(0.6, 2)), pedra, coll, rough=0.5)
        lib.nevoa(coll, (0.8, 0.88, 0.95), 0.006, centro=(0, 120, 0), tam=(400, 120, 60), altura=40, aniso=0.8)
    else:
        for (x, y, s) in ((-17, 23, (3, 2.4, 3)), (-27, 24, (6, 4, 9)), (17, 23, (2.8, 2.2, 2.6)), (28, 24, (6.5, 4, 11))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, pedra, coll, rough=0.8)
        for i in range(22):
            x = rng.choice([-1, 1]) * rng.uniform(14, 36)
            lib.cylinder('estalagmite', (x, rng.uniform(21, 28), 0), rng.uniform(0.3, 0.8), 0.05, rng.uniform(1.5, 5), 8, pedra, coll)


@mundo('palafitas', nome='Vila de Palafitas', seed=121, sol=(0.62, 0.5, -0.6), expo=-0.9, ceu=0.2,
       chao=lambda t: lib.mat_tabuas('deck', (0.17, 0.12, 0.08), 0.2, tile=t, gasto=0.7, wet=0.4))
def _palafitas(parte, coll, kit, rng, cfg):
    madeira = lib.mat_tabuas('poste', (0.12, 0.09, 0.06), 0.35)
    if parte == 'far':
        agua = lib.mat_agua('rio', (0.03, 0.03, 0.02), 0.5, 0.5, 0.04)
        lib.chao(coll, agua, 58, 900, 400, 0.02)
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 58:
                v.co.y = 58
        cores = [(0.55, 0.15, 0.1), (0.1, 0.3, 0.45), (0.6, 0.55, 0.2), (0.2, 0.4, 0.25), (0.7, 0.65, 0.55)]
        for i in range(34):
            x = rng.uniform(-120, 120); y = rng.uniform(62, 130)
            if abs(x) < 10 and y < 80:
                continue
            w = rng.uniform(7, 11); d = rng.uniform(5, 7); hz = 2.5
            for px in (-w / 2, w / 2):
                for py in (-d / 2, d / 2):
                    lib.cylinder('estaca', (x + px, y + py, -1), 0.15, 0.13, hz + 1, 6, madeira, coll)
            lib.cube('assoalho', (x, y, hz), (w + 1, d + 1.5, 0.2), (0, 0, 0), madeira, coll, bevel=0)
            lib.casa(coll, (x, y, hz + 0.1), w, d, rng.uniform(2.6, 3.2), lib.mat_tabuas('parede', rng.choice(cores), 0.18, gasto=0.4),
                     lib.mat_simple('zinco', (0.3, 0.3, 0.3), 0.4), rng, telhado='duas', janelas=True, mat_janela=lib.mat_simple('vidro', (0.02, 0.02, 0.02), 0.2))
        for i in range(10):
            lib.barco(coll, (rng.uniform(-70, 70), rng.uniform(60, 120), 0.2), rng.uniform(0, 6.28), rng.uniform(4, 6), rng, mastro=False)
        kit.selva(coll, y0=135, x=260, dens=0.6)
        lib.nevoa(coll, (0.85, 0.85, 0.8), 0.003, altura=30)
    else:
        for side in (-1, 1):
            x = side * 26
            for px in (-4, 4):
                for py in (-2, 2):
                    lib.cylinder('estaca', (x + px, 25 + py, -1), 0.17, 0.15, 4, 8, madeira, coll)
            lib.casa(coll, (x, 25, 0.0), 9, 5, 3.4, lib.mat_tabuas('parede', (0.55, 0.15, 0.1) if side < 0 else (0.1, 0.3, 0.45), 0.18, gasto=0.4),
                     lib.mat_simple('zinco', (0.3, 0.3, 0.3), 0.4), rng, janelas=True, mat_janela=lib.mat_simple('vidro', (0.02, 0.02, 0.02), 0.2))
        for i in range(6):
            lib.cube('caixote', (rng.choice([-1, 1]) * rng.uniform(12, 20), rng.uniform(21, 24), 0.4), (0.8, 0.8, 0.8), (0, 0, rng.uniform(0, 1)), madeira, coll, bevel=0.03)
        rede = lib.mat_simple('rede', (0.15, 0.2, 0.25), 0.9)
        for i in range(3):
            lib.ico('rede', (rng.choice([-1, 1]) * rng.uniform(12, 18), rng.uniform(22, 24), 0.2), 1.0, 2, rede, coll, scale=(1.2, 0.9, 0.3))


# =========================================================================== BLOCO 3: MONTANHA E GELO
def _agulha(kit, cor=(0.025, 0.06, 0.03)):
    key = ('agulha', cor)
    if key not in kit._c:
        m = lib.mat_leaf('agulha', cor, 0.3)
        o = lib.leaf_mesh('agulha', 0.08, 0.7, 0.1, shape='long')
        o.data.materials.append(m); o.hide_render = True; o.location = (0, -500, -500)
        kit._c[key] = o
    return kit._c[key]


def _pinhal(kit, coll, n, xr, yr, hr, neve=None, vazio=None, z=0.0):
    rng = kit.rng
    for i in range(n):
        x = rng.uniform(*xr); y = rng.uniform(*yr)
        if vazio and vazio(x, y):
            continue
        lib.pinheiro('p', x, y, rng.uniform(*hr), rng, _agulha(kit), kit.casca((0.12, 0.09, 0.07)), coll, neve, z0=z)


@mundo('trilha_neblina', nome='Trilha da Neblina', seed=131, sol=(0.55, 0.6, -0.58), expo=-0.8, ceu=0.15, poeira=5.0, sol_e=3.5,
       chao=lambda t: lib.mat_terra('trilha', (0.12, 0.1, 0.075), (0.07, 0.06, 0.045), wet=0.4, folhas=0.3, folha_col=(0.12, 0.08, 0.03), pedrinhas=0.7, grama=0.5, tile=t))
def _trilha(parte, coll, kit, rng, cfg):
    rocha = lib.mat_rocha_neve('serra', (0.09, 0.085, 0.08), neve=0.0, verde=1.0)
    if parte == 'far':
        for i in range(8):
            lib.montanha(coll, (-280 + i * 80 + rng.uniform(-15, 15), rng.uniform(200, 320), -40), (rng.uniform(60, 90), 50, rng.uniform(110, 170)), rocha, seed=i, sub=5, forca=0.4)
        for i in range(5):
            lib.montanha(coll, (rng.choice([-1, 1]) * rng.uniform(60, 160), rng.uniform(100, 140), -30), (rng.uniform(40, 60), 35, rng.uniform(55, 80)), rocha, seed=40 + i, sub=5, forca=0.35)
        _pinhal(kit, coll, 140, (-200, 200), (60, 180), (14, 26), vazio=lambda x, y: abs(x) < 10 and y < 90)
        for i in range(30):
            lib.rock('pd', (rng.uniform(-90, 90), rng.uniform(56, 90), 0.2), (rng.uniform(0.8, 3), rng.uniform(0.8, 2.5), rng.uniform(0.6, 2)), kit.pedra((0.14, 0.13, 0.11), 0.7), coll, rough=0.5)
        lib.nevoa(coll, (0.85, 0.88, 0.9), 0.012, centro=(0, 300, 10), tam=(1000, 500, 50), altura=45, ruido=0.012)
    else:
        for (x, y, s) in ((-18, 23, (3, 2.4, 2.8)), (-28, 24, (5, 3.6, 6)), (18, 23, (2.6, 2.2, 2.2)), (29, 24.5, (5.5, 3.6, 5)) ):
            lib.rock('pg', (x, y, s[2] * 0.4), s, kit.pedra((0.14, 0.13, 0.11), 0.8), coll, rough=0.6)
        _pinhal(kit, coll, 6, (-38, -22), (25, 29), (14, 20))
        _pinhal(kit, coll, 6, (22, 38), (25, 29), (14, 20))
        kit.moitas(coll, 18, (-36, 36), (21, 27), (0.6, 1.3), vazio=lambda x, y: abs(x) < 9, dens=140, z=0.1)


@mundo('mosteiro_nuvens', nome='Mosteiro nas Nuvens', seed=141, sol=(0.6, 0.55, -0.58), expo=-1.0, ceu=0.25, poeira=1.5,
       chao=lambda t: lib.mat_ground('lajes', stone=(0.24, 0.22, 0.19), mud=(0.08, 0.07, 0.06), moss=(0.08, 0.1, 0.05), puddles=0.1, moss_amt=0.25, cobble=0.4, tile=t))
def _mosteiro(parte, coll, kit, rng, cfg):
    parede = lib.mat_simple('cal', (0.72, 0.68, 0.6), 0.85)
    telhado = lib.mat_simple('telhado', (0.45, 0.09, 0.05), 0.6)
    ouro = lib.mat_simple('ouro', (0.8, 0.55, 0.15), 0.3)
    ouro.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value = 1.0
    rocha = lib.mat_rocha_neve('pico', (0.1, 0.095, 0.09), neve=0.8, altura_neve=30)
    if parte == 'far':
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 62:
                v.co.y = 62
        # mar de nuvens embaixo e picos nevados furando
        lib.nevoa(coll, (0.95, 0.95, 0.97), 0.05, centro=(0, 500, -30), tam=(1600, 900, 30), altura=30, ruido=0.006, aniso=0.3)
        for i in range(9):
            lib.montanha(coll, (-350 + i * 90 + rng.uniform(-20, 20), rng.uniform(380, 600), -60), (rng.uniform(60, 90), 50, rng.uniform(120, 190)), rocha, seed=i, sub=5, forca=0.45)
        # o mosteiro num esporão de pedra ao lado
        lib.montanha(coll, (40, 130, -50), (45, 35, 62), lib.mat_rocha_neve('esporao', (0.1, 0.095, 0.09), neve=0.3, verde=0.4), seed=50, sub=5, forca=0.3)
        bx, by, bz = 40, 125, 8
        for k in range(5):
            w = 14 - k * 2.2
            lib.casa(coll, (bx + rng.uniform(-3, 3), by + k * 1.0, bz + k * 4.6), w, w * 0.7, 4.6, parede, telhado, rng, telhado='duas', janelas=True,
                     mat_janela=lib.mat_simple('janela', (0.15, 0.05, 0.03), 0.6), porta=(k == 0))
        for (dx, dy) in ((-18, 4), (16, 6), (-26, 14)):
            lib.casa(coll, (bx + dx, by + dy, bz - 3), 9, 7, 5, parede, telhado, rng, janelas=True, mat_janela=lib.mat_simple('janela', (0.15, 0.05, 0.03), 0.6))
        lib.cone_mesh('pinaculo', 1.6, 5, 12, coll).location = (bx, by + 4, bz + 23 + 2.8)
        bpy.data.objects['pinaculo'].data.materials.append(ouro)
        # bandeirinhas de oração em cordas
        cores = [(0.6, 0.05, 0.05), (0.9, 0.75, 0.1), (0.1, 0.5, 0.15), (0.1, 0.25, 0.7), (0.85, 0.85, 0.85)]
        for c in range(4):
            x0 = -40 + c * 22
            for k in range(14):
                t = k / 13
                lib.cube('band', (x0 + t * 18, 70 + c * 3, 9 - math.sin(t * math.pi) * 2.5), (0.6, 0.02, 0.8), (0, 0, 0), lib.mat_simple('b', cores[k % 5], 0.8), coll, bevel=0)
        lib.nevoa(coll, (0.9, 0.92, 0.95), 0.002, altura=60)
    else:
        for side in (-1, 1):
            x = side * 24
            lib.casa(coll, (x, 25, 0), 9, 6, 5, parede, telhado, rng, janelas=True, mat_janela=lib.mat_simple('janela', (0.15, 0.05, 0.03), 0.6))
            for k in range(3):
                lib.cylinder('roda', (x - side * 6 + k * 1.2 * side, 22, 0.6), 0.35, 0.35, 0.9, 16, ouro, coll)
            lib.cylinder('mastro', (side * 14, 22, 0), 0.08, 0.06, 7, 6, lib.mat_simple('m', (0.2, 0.15, 0.1), 0.7), coll)
            lib.cube('estandarte', (side * 14, 22, 6.2), (0.05, 1.0, 1.8), (0, 0, 0), telhado, coll, bevel=0)
        for side in (-1, 1):
            for k in range(6):
                lib.cylinder('mureta', (side * (10 + k * 4.5), 27, 0), 0.25, 0.25, 1.1, 8, kit.pedra((0.24, 0.22, 0.19), 0.4), coll)


@mundo('lago_congelado', nome='Lago Congelado', seed=151, sol=(0.6, 0.6, -0.5), expo=-1.2, ceu=0.25, sol_cor=(1.0, 0.95, 0.9),
       chao=lambda t: lib.mat_gelo('gelo', tile=t, neve=0.35))
def _lago(parte, coll, kit, rng, cfg):
    neve = lib.mat_neve('neve_m', pegadas=0.0)
    rocha = lib.mat_rocha_neve('alpes', (0.09, 0.085, 0.08), neve=0.9, altura_neve=10)
    if parte == 'far':
        # margem de neve, pinheiros nevados e montanhas
        lib.chao(coll, neve, 150, 900, 400, 0.4)
        for i in range(9):
            lib.montanha(coll, (-320 + i * 80 + rng.uniform(-15, 15), rng.uniform(300, 420), -40), (rng.uniform(60, 90), 50, rng.uniform(130, 200)), rocha, seed=i, sub=5, forca=0.45)
        _pinhal(kit, coll, 150, (-260, 260), (150, 260), (12, 24), neve=neve, z=0.4)
        for i in range(20):
            lib.ico('monte_neve', (rng.uniform(-120, 120), rng.uniform(60, 140), -0.5), 1.0, 2, neve, coll, scale=(rng.uniform(2, 6), rng.uniform(1.5, 4), rng.uniform(0.5, 1.2)))
        for i in range(5):
            lib.rock('pg', (rng.uniform(-100, 100), rng.uniform(80, 140), 0), (rng.uniform(2, 5), 2, rng.uniform(1.5, 3)), kit.pedra((0.1, 0.1, 0.1), 0.1), coll)
        lib.nevoa(coll, (0.88, 0.92, 1.0), 0.003, altura=50)
    else:
        for side in (-1, 1):
            _pinhal(kit, coll, 4, (side * 22, side * 38) if side > 0 else (-38, -22), (25, 29), (12, 18), neve=neve)
            lib.ico('banco', (side * 26, 24, -0.3), 1.0, 2, neve, coll, scale=(9, 3, 1.4))
        barco = lib.barco(coll, (-14, 23, 0.2), 0.4, 4.5, rng, cor=(0.45, 0.12, 0.08), mastro=False)
        for i in range(10):
            lib.ico('monte', (rng.choice([-1, 1]) * rng.uniform(10, 34), rng.uniform(20, 27), -0.2), 1.0, 2, neve, coll, scale=(rng.uniform(0.8, 2.2), rng.uniform(0.6, 1.5), rng.uniform(0.3, 0.7)))


@mundo('geleira_azul', nome='Geleira Azul', seed=161, sol=(0.65, 0.5, -0.57), expo=-1.2, ceu=0.25,
       chao=lambda t: lib.mat_neve('neve', tile=t, pegadas=0.4, sujo=0.05))
def _geleira(parte, coll, kit, rng, cfg):
    gelo = lib.mat_geleira('geleira')
    rocha = lib.mat_rocha_neve('alpes', (0.08, 0.075, 0.07), neve=0.9, altura_neve=5)
    if parte == 'far':
        # paredão de gelo azul cheio de fendas, montanhas atrás
        for i in range(24):
            x = -220 + i * 19 + rng.uniform(-4, 4)
            lib.rock('serac', (x, rng.uniform(95, 115), rng.uniform(6, 14)), (rng.uniform(8, 12), rng.uniform(8, 12), rng.uniform(16, 30)), gelo, coll, rough=3.5)
        for i in range(8):
            lib.montanha(coll, (-320 + i * 90, rng.uniform(280, 380), -40), (rng.uniform(60, 90), 50, rng.uniform(130, 190)), rocha, seed=30 + i, sub=5, forca=0.45)
        for i in range(30):
            lib.rock('bloco', (rng.uniform(-120, 120), rng.uniform(62, 90), 0.3), (rng.uniform(1.5, 4), rng.uniform(1.5, 3), rng.uniform(1, 3)), gelo, coll, rough=0.8)
        lib.nevoa(coll, (0.9, 0.94, 1.0), 0.003, altura=50, ruido=0.01)
    else:
        for (x, y, s) in ((-17, 23, (2.6, 2.2, 3.4)), (-26, 24.5, (4.5, 3, 6.5)), (-35, 24, (5, 4, 9)), (17, 23, (2.4, 2, 3)), (26, 24, (4.6, 3.2, 7)), (35, 23.5, (5.5, 4, 10))):
            lib.rock('serac', (x, y, s[2] * 0.4), s, gelo, coll, rough=0.9)
        neve = lib.mat_neve('nm', pegadas=0.0)
        for i in range(12):
            lib.ico('monte', (rng.choice([-1, 1]) * rng.uniform(10, 34), rng.uniform(20, 27), -0.2), 1.0, 2, neve, coll, scale=(rng.uniform(0.8, 2.2), rng.uniform(0.6, 1.5), rng.uniform(0.3, 0.7)))


@mundo('ponte_pedra', nome='Ponte de Pedra do Vale', seed=171, sol=(0.6, 0.5, -0.62), expo=-1.0, ceu=0.22,
       chao=lambda t: lib.mat_terra('relva', (0.09, 0.11, 0.05), (0.05, 0.065, 0.03), wet=0.2, folhas=0.0, pedrinhas=0.4, grama=1.0, grama_col=(0.08, 0.13, 0.03), tile=t))
def _ponte_pedra(parte, coll, kit, rng, cfg):
    arenito = lib.mat_rocha_neve('arenito', (0.22, 0.14, 0.09), neve=0.0, verde=0.6)
    if parte == 'far':
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 66:
                v.co.y = 66
        # o vale lá embaixo: rio e mata; a ponte natural de pedra cruzando de um lado ao outro
        vale = lib.mesh_obj('vale', [(-600, 66, -60), (600, 66, -60), (600, 900, -60), (-600, 900, -60)], [(0, 1, 2, 3)], coll)
        vale.data.materials.append(lib.mat_terra('vale', (0.06, 0.08, 0.03), (0.04, 0.05, 0.02), grama=1.0, folhas=0.0, pedrinhas=0.0))
        rio = lib.mesh_obj('rio', [(-15, 66, -59.8), (25, 66, -59.8), (60, 900, -59.8), (0, 900, -59.8)], [(0, 1, 2, 3)], coll)
        rio.data.materials.append(lib.mat_agua('rio', (0.02, 0.05, 0.05), 0.6, 0.5, 0.04))
        # paredões dos dois lados do vale
        for side in (-1, 1):
            for k in range(6):
                lib.montanha(coll, (side * rng.uniform(80, 180), 120 + k * 60, -60), (rng.uniform(45, 70), 40, rng.uniform(90, 120)), arenito, seed=k + (10 if side > 0 else 0), sub=5, forca=0.35)
        # arco natural de pedra
        cu = bpy.data.curves.new('arco', 'CURVE'); cu.dimensions = '3D'
        sp = cu.splines.new('BEZIER'); sp.bezier_points.add(2)
        for i, (x, z) in enumerate(((-75, -60), (0, 22), (75, -60))):
            bp = sp.bezier_points[i]; bp.co = (x, 150, z); bp.handle_left_type = bp.handle_right_type = 'AUTO'
        cu.bevel_depth = 9; cu.bevel_resolution = 4
        arco = bpy.data.objects.new('arco', cu); lib.link(arco, coll); arco.data.materials.append(arenito)
        arco.scale = (1, 0.6, 1)
        cu.resolution_u = 24; cu.bevel_resolution = 8
        dg = bpy.context.evaluated_depsgraph_get()
        me = bpy.data.meshes.new_from_object(arco.evaluated_get(dg))
        arco_m = bpy.data.objects.new('arco_m', me); lib.link(arco_m, coll); arco_m.matrix_world = arco.matrix_world.copy()
        bpy.data.objects.remove(arco)
        tx = bpy.data.textures.new('arco_t', 'VORONOI'); tx.noise_scale = 6.0
        dd = arco_m.modifiers.new('d', 'DISPLACE'); dd.texture = tx; dd.strength = 4.0
        tx2 = bpy.data.textures.new('arco_t2', 'CLOUDS'); tx2.noise_scale = 2.0
        dd2 = arco_m.modifiers.new('d2', 'DISPLACE'); dd2.texture = tx2; dd2.strength = 2.0
        for p in me.polygons: p.use_smooth = True
        kit.selva(coll, y0=180, x=300, dens=0.5)
        lib.nevoa(coll, (0.85, 0.88, 0.9), 0.006, centro=(0, 400, -40), tam=(1200, 700, 60), altura=60)
    else:
        for (x, y, s) in ((-18, 23, (3, 2.4, 2.4)), (-28, 24, (5, 3.6, 5)), (18, 23, (2.6, 2.2, 2.2)), (29, 24.5, (5.5, 3.6, 5.6))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, kit.pedra((0.22, 0.15, 0.1), 0.3), coll, rough=0.6)
        kit.moitas(coll, 18, (-36, 36), (21, 27), (0.6, 1.3), vazio=lambda x, y: abs(x) < 9, dens=140, z=0.1)
        lib.tree('tg', -35, 27, 14, rng, kit.folha('o'), kit.casca(), coll, 1.0, 600)


@mundo('mina', nome='Mina Abandonada', seed=181, sol=(0.6, 0.55, -0.58), expo=-0.9, ceu=0.18, poeira=4.0,
       chao=lambda t: lib.mat_terra('cascalho', (0.14, 0.12, 0.1), (0.08, 0.07, 0.06), wet=0.15, folhas=0.0, pedrinhas=1.0, grama=0.1, tile=t))
def _mina(parte, coll, kit, rng, cfg):
    rocha = lib.mat_rocha_neve('morro', (0.13, 0.1, 0.075), neve=0.0, verde=0.3)
    madeira = lib.mat_tabuas('escora', (0.15, 0.1, 0.06), 0.25, gasto=0.7)
    ferro = lib.mat_simple('ferro', (0.12, 0.07, 0.04), 0.6)
    lamp = lib.mat_emissivo('lamp', (1.0, 0.7, 0.35), 15.0)
    if parte == 'far':
        lib.montanha(coll, (0, 112, -30), (80, 40, 62), rocha, seed=1, sub=6, forca=0.5)
        for side in (-1, 1):
            lib.montanha(coll, (side * 150, 160, -40), (90, 60, 100), rocha, seed=2 + side, sub=5, forca=0.35)
        # boca da mina com escoras e trilhos saindo
        mx, my = 0, 68
        lib.cube('boca', (mx, my + 1.5, 3.5), (7, 3, 7), (0, 0, 0), lib.mat_simple('escuro', (0.003, 0.003, 0.003), 1.0), coll, bevel=0)
        for x in (-3.8, 3.8):
            lib.cube('pilar', (mx + x, my - 0.2, 3.6), (0.6, 0.6, 7.2), (0, 0, 0), madeira, coll, bevel=0.03)
        lib.cube('viga', (mx, my - 0.2, 7.4), (9, 0.7, 0.7), (0, 0, 0), madeira, coll, bevel=0.03)
        lib.cube('placa', (mx, my - 0.7, 8.4), (4, 0.15, 1.1), (0, 0, 0.03), madeira, coll, bevel=0.02)
        for x in (-0.75, 0.75):
            lib.cube('trilho', (mx + x, my - 12, 0.08), (0.12, 26, 0.12), (0, 0, 0), ferro, coll, bevel=0)
        for k in range(26):
            lib.cube('dormente', (mx, my - 24 + k, 0.03), (2.2, 0.25, 0.12), (0, 0, 0), madeira, coll, bevel=0)
        vag = lib.cube('vagonete', (mx + 0.0, my - 8, 1.0), (1.6, 2.4, 1.2), (0, 0, 0.05), ferro, coll, bevel=0.05)
        for k in range(5):
            lib.rock('min', (mx + rng.uniform(-0.5, 0.5), my - 8 + rng.uniform(-0.8, 0.8), 1.7), (0.4, 0.4, 0.3), kit.pedra((0.08, 0.07, 0.06), 0.0), coll, rough=0.1)
        for x in (-6, 6):
            lib.cylinder('poste', (mx + x, my - 3, 0), 0.12, 0.1, 4, 6, madeira, coll)
            lib.ico('lamp', (mx + x, my - 3.3, 3.6), 0.25, 2, lamp, coll)
        for i in range(40):
            lib.rock('ent', (rng.uniform(-80, 80), rng.uniform(56, 90), 0.1), (rng.uniform(0.6, 3), rng.uniform(0.6, 2.5), rng.uniform(0.4, 1.6)), kit.pedra((0.13, 0.11, 0.09), 0.1), coll, rough=0.5)
        _pinhal(kit, coll, 50, (-200, 200), (130, 220), (12, 20))
        lib.nevoa(coll, (0.75, 0.7, 0.65), 0.003, altura=30)
    else:
        for side in (-1, 1):
            x = side * 22
            lib.cube('barraco', (x, 25, 1.6), (6, 4, 3.2), (0, 0, side * 0.1), madeira, coll, bevel=0.03)
            lib.cube('teto', (x, 25, 3.35), (6.6, 4.6, 0.2), (0.08 * side, 0, side * 0.1), ferro, coll, bevel=0)
            for k in range(3):
                lib.cylinder('barril', (x - side * 5 + k * 1.1, 22, 0), 0.4, 0.4, 1.0, 12, madeira, coll)
            lib.cylinder('poste', (side * 13, 22.5, 0), 0.12, 0.1, 4, 6, madeira, coll)
            lib.ico('lamp', (side * 13, 22.2, 3.7), 0.22, 2, lamp, coll)
        for i in range(10):
            lib.rock('pd', (rng.choice([-1, 1]) * rng.uniform(10, 34), rng.uniform(20, 27), 0.1), (rng.uniform(0.5, 1.2), rng.uniform(0.4, 1.0), rng.uniform(0.3, 0.7)), kit.pedra((0.13, 0.11, 0.09), 0.1), coll, rough=0.3)


# =========================================================================== BLOCO 4: DESERTO
@mundo('canion', nome='Cânion Vermelho', seed=191, sol=(0.65, 0.4, -0.65), expo=-1.1, ceu=0.22, poeira=3.0, sol_cor=(1.0, 0.88, 0.72),
       chao=lambda t: lib.mat_terra('terra_verm', (0.32, 0.15, 0.08), (0.22, 0.1, 0.05), wet=0.0, folhas=0.0, pedrinhas=0.8, grama=0.05, grama_col=(0.15, 0.13, 0.06), tile=t, rough=0.95))
def _canion(parte, coll, kit, rng, cfg):
    arenito = lib.mat_rocha_neve('arenito', (0.36, 0.16, 0.08), neve=0.0, verde=0.0)
    if parte == 'far':
        for side in (-1, 1):
            for k in range(7):
                lib.montanha(coll, (side * rng.uniform(40, 70) - side * k * 4, 70 + k * 45, -25), (rng.uniform(30, 45), 28, rng.uniform(70, 95)), arenito, seed=k + (20 if side > 0 else 0), sub=6, forca=0.3)
        for k in range(4):
            lib.montanha(coll, (rng.uniform(-60, 60), 420 + k * 40, -40), (rng.uniform(60, 90), 40, rng.uniform(90, 130)), arenito, seed=50 + k, sub=6, forca=0.3)
        for i in range(50):
            lib.rock('pd', (rng.uniform(-90, 90), rng.uniform(56, 110), 0.2), (rng.uniform(0.8, 4), rng.uniform(0.8, 3), rng.uniform(0.6, 2.5)), kit.pedra((0.3, 0.14, 0.07), 0.0), coll, rough=0.6)
        seco = lib.mat_bark('seco', (0.25, 0.22, 0.18))
        for i in range(14):
            lib.tree('seco', rng.uniform(-70, 70), rng.uniform(58, 120), rng.uniform(3, 6), rng, kit.folha('o', (0.12, 0.13, 0.05)), seco, coll, 1.2, 120)
        lib.nevoa(coll, (1.0, 0.8, 0.6), 0.0025, altura=60)
    else:
        for (x, y, s) in ((-18, 23, (3, 2.4, 2.6)), (-28, 24, (5.5, 3.6, 8)), (18, 23, (2.8, 2.2, 2.2)), (30, 24, (6, 4, 10))):
            lib.montanha(coll, (x, y, -1), s, arenito, seed=int(abs(x)), sub=5, forca=0.25)
        for i in range(8):
            c = lib.cylinder('cacto', (rng.choice([-1, 1]) * rng.uniform(10, 34), rng.uniform(21, 27), 0), 0.25, 0.22, rng.uniform(1.5, 3.5), 10, lib.mat_simple('cacto', (0.1, 0.16, 0.06), 0.7), coll)


@mundo('dunas_entardecer', nome='Dunas ao Entardecer', seed=201, sol=(0.6, -0.75, -0.25), expo=-0.8, ceu=0.35, poeira=4.0, sol_cor=(1.0, 0.6, 0.32), sol_e=4.5,
       chao=lambda t: lib.mat_areia('areia', (0.48, 0.3, 0.16), (0.34, 0.2, 0.1), tile=t, ondas=1.0, pedrinhas=0.05))
def _dunas(parte, coll, kit, rng, cfg):
    areia = cfg['chao'](None)
    if parte == 'far':
        lib.dunas(coll, areia, 52, 900, 500, 16.0, seed=1, comp=70)
        for i in range(3):
            # caravana de camelos (silhuetas) na crista
            for k in range(6):
                lib.ico('camelo', (-40 + k * 4.5, 240, 22 + math.sin(k) * 0.3), 1.0, 2, lib.mat_simple('cam', (0.06, 0.04, 0.03), 0.9), coll, scale=(1.2, 0.5, 0.8))
        lib.nevoa(coll, (1.0, 0.7, 0.45), 0.002, altura=60, aniso=0.8)
    else:
        for i in range(6):
            lib.rock('pd', (rng.choice([-1, 1]) * rng.uniform(12, 34), rng.uniform(21, 27), 0.1), (rng.uniform(0.6, 1.6), rng.uniform(0.5, 1.3), rng.uniform(0.3, 0.8)), kit.pedra((0.3, 0.2, 0.12), 0.0), coll, rough=0.4)
        seco = lib.mat_bark('seco', (0.2, 0.17, 0.14))
        for side in (-1, 1):
            lib.tree('seca', side * 30, 26, 6, rng, kit.folha('o', (0.1, 0.1, 0.04)), seco, coll, 1.0, 60)


@mundo('oasis', nome='Oásis das Palmeiras', seed=211, sol=(0.6, 0.5, -0.62), expo=-1.1, ceu=0.25, poeira=2.5,
       chao=lambda t: lib.mat_areia('areia', (0.5, 0.36, 0.2), (0.38, 0.26, 0.14), tile=t, ondas=0.6, pedrinhas=0.2))
def _oasis(parte, coll, kit, rng, cfg):
    if parte == 'far':
        lib.dunas(coll, cfg['chao'](None), 150, 900, 500, 22.0, seed=2, comp=80)
        lago = lib.ico('lago', (0, 95, 0.05), 1.0, 3, lib.mat_agua('oasis', (0.01, 0.06, 0.06), 0.5, 0.5, 0.03), coll, scale=(40, 22, 0.02))
        for i in range(45):
            a = rng.uniform(0, 2 * math.pi); r = rng.uniform(1.0, 1.6)
            lib.palmeira('pal', math.cos(a) * 42 * r, 95 + math.sin(a) * 24 * r, rng.uniform(10, 18), rng, kit.folha('palm', (0.07, 0.14, 0.03)), kit.casca((0.24, 0.2, 0.15)), coll, incl=0.2)
        for i in range(30):
            a = rng.uniform(0, 2 * math.pi)
            b = lib.ico('capim', (math.cos(a) * 41, 95 + math.sin(a) * 23, 0.2), 1.0, 2, None, coll, scale=(2, 1.5, 0.8))
            lib.scatter_on(b, kit.folha('c', (0.1, 0.16, 0.04)), 160, size=1.0, seed=i)
        lib.nevoa(coll, (1.0, 0.9, 0.75), 0.0015, altura=60)
    else:
        for side in (-1, 1):
            for k in range(2):
                lib.palmeira('pal', side * (26 + k * 8), 26 + k, 13 + k * 2, rng, kit.folha('palm', (0.07, 0.14, 0.03)), kit.casca((0.24, 0.2, 0.15)), coll, incl=0.25)
        for i in range(12):
            b = lib.ico('capim', (rng.choice([-1, 1]) * rng.uniform(12, 34), rng.uniform(21, 27), 0.15), 1.0, 2, None, coll, scale=(1.2, 0.8, 0.5))
            lib.scatter_on(b, kit.folha('c', (0.1, 0.16, 0.04)), 90, size=0.9, seed=i)


@mundo('cidade_barro', nome='Cidade de Barro', seed=221, sol=(0.6, 0.5, -0.62), expo=-1.1, ceu=0.22, poeira=3.5,
       chao=lambda t: lib.mat_terra('batida', (0.36, 0.24, 0.14), (0.26, 0.17, 0.1), wet=0.0, folhas=0.0, pedrinhas=0.5, grama=0.0, tile=t, rough=0.95))
def _barro(parte, coll, kit, rng, cfg):
    def barro(seed):
        return lib.mat_terra('adobe', (0.42, 0.27, 0.15), (0.32, 0.2, 0.11), wet=0.0, folhas=0.0, pedrinhas=0.2, grama=0.0, scale=0.5, rough=0.95)
    adobe = barro(0)
    madeira = lib.mat_tabuas('vigas', (0.15, 0.1, 0.06), 0.2)
    if parte == 'far':
        # casario de barro em degraus subindo o morro, torres e vigas saindo das paredes
        lib.montanha(coll, (0, 160, -40), (180, 70, 70), lib.mat_rocha_neve('m', (0.3, 0.2, 0.12), neve=0.0), seed=3, sub=6, forca=0.25)
        for i in range(80):
            x = rng.uniform(-110, 110); y = rng.uniform(62, 140)
            if abs(x) < 9 and y < 75:
                continue
            base = max(0.0, (y - 70) * 0.3)
            w = rng.uniform(6, 12); d = rng.uniform(6, 10); h = rng.uniform(5, 11)
            lib.casa(coll, (x, y, base), w, d, h, adobe, adobe, rng, telhado='reto', janelas=True, mat_janela=lib.mat_simple('vao', (0.02, 0.015, 0.01), 1.0))
            for k in range(int(w / 1.5)):
                lib.cylinder('viga', (x - w / 2 + 0.7 + k * 1.5, y - d / 2 - 0.4, base + h - 0.6), 0.1, 0.1, 0.8, 6, madeira, coll, rot=(math.pi / 2, 0, 0))
        for (x, y) in ((-30, 90), (22, 84), (60, 110)):
            lib.cube('torre', (x, y, 11), (6, 6, 22), (0, 0, 0), adobe, coll, bevel=0.2)
            for k in range(4):
                lib.cube('ameia', (x - 2.2 + k * 1.45, y - 3, 22.6), (0.8, 0.5, 1.2), (0, 0, 0), adobe, coll, bevel=0.05)
        for i in range(14):
            lib.palmeira('pal', rng.uniform(-120, 120), rng.uniform(60, 90), rng.uniform(9, 14), rng, kit.folha('palm', (0.08, 0.14, 0.04)), kit.casca((0.24, 0.2, 0.15)), coll)
        lib.nevoa(coll, (1.0, 0.85, 0.7), 0.002, altura=50)
    else:
        for side in (-1, 1):
            x = side * 25
            lib.casa(coll, (x, 25, 0), 10, 6, 6.5, adobe, adobe, rng, telhado='reto', janelas=True, mat_janela=lib.mat_simple('vao', (0.02, 0.015, 0.01), 1.0))
            for k in range(5):
                lib.cylinder('jarro', (side * (13 + k * 1.3), 22.5, 0), 0.35, 0.25, 0.9, 12, lib.mat_simple('ceramica', (0.45, 0.22, 0.12), 0.7), coll)
            lib.cube('toldo', (side * 16, 23.5, 3.0), (5, 3, 0.05), (0.2 * side, 0, 0), lib.mat_simple('pano', (0.6, 0.15, 0.1) if side < 0 else (0.15, 0.3, 0.55), 0.9), coll, bevel=0)


@mundo('salinas', nome='Salinas Brancas', seed=231, sol=(0.6, 0.5, -0.62), expo=-1.5, ceu=0.3, poeira=1.2,
       chao=lambda t: lib.mat_sal('sal', tile=t))
def _salinas(parte, coll, kit, rng, cfg):
    rocha = lib.mat_rocha_neve('serra', (0.16, 0.12, 0.1), neve=0.5, altura_neve=60)
    if parte == 'far':
        for i in range(9):
            lib.montanha(coll, (-360 + i * 90 + rng.uniform(-20, 20), rng.uniform(450, 600), -40), (rng.uniform(70, 110), 50, rng.uniform(100, 160)), rocha, seed=i, sub=6, forca=0.4)
        # lâmina d'água fina refletindo (depois da chuva)
        for i in range(8):
            lib.ico('lamina', (rng.uniform(-200, 200), rng.uniform(120, 400), 0.02), 1.0, 2, lib.mat_agua('lam', (0.1, 0.12, 0.14), 0.1, 0.5, 0.02), coll, scale=(rng.uniform(30, 90), rng.uniform(20, 60), 0.01))
        for i in range(12):
            lib.cone_mesh('monte_sal', rng.uniform(1.0, 2.0), rng.uniform(1.2, 2.2), 10, coll).location = (rng.uniform(-60, 60), rng.uniform(60, 110), 0)
        for o in bpy.data.objects:
            if o.name.startswith('monte_sal'):
                o.data.materials.append(lib.mat_simple('salm', (0.85, 0.84, 0.82), 0.6))
        lib.nevoa(coll, (0.85, 0.9, 1.0), 0.0015, altura=60)
    else:
        for side in (-1, 1):
            for k in range(4):
                c = lib.cone_mesh('monte_sal', 0.9 + k * 0.2, 1.1 + k * 0.25, 10, coll); c.location = (side * (14 + k * 5), 23 + k * 0.7, 0)
                c.data.materials.append(lib.mat_simple('salm', (0.85, 0.84, 0.82), 0.6))
        lib.cube('carrinho', (-22, 24, 0.5), (1.4, 0.8, 0.6), (0, 0, 0.3), lib.mat_tabuas('c', (0.25, 0.18, 0.1), 0.2), coll, bevel=0.03)


@mundo('navio_areia', nome='Navio Encalhado na Areia', seed=241, sol=(0.6, 0.5, -0.62), expo=-1.1, ceu=0.22, poeira=4.0,
       chao=lambda t: lib.mat_areia('areia', (0.46, 0.33, 0.2), (0.34, 0.24, 0.14), tile=t, ondas=0.8, pedrinhas=0.15))
def _navio(parte, coll, kit, rng, cfg):
    ferr = lib.mat_ferrugem('ferrugem')
    if parte == 'far':
        lib.dunas(coll, cfg['chao'](None), 95, 900, 500, 14.0, seed=4, comp=70)
        lib.casca_navio(coll, (10, 88, 3.5), 0.35, 60, ferr, rng, incl=0.18)
        for i in range(25):
            lib.cube('destroco', (rng.uniform(-40, 50), rng.uniform(62, 95), 0.3), (rng.uniform(0.5, 3), rng.uniform(0.3, 2), rng.uniform(0.1, 0.8)),
                     (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.uniform(0, 3)), ferr, coll, bevel=0.02)
        lib.nevoa(coll, (1.0, 0.88, 0.72), 0.004, altura=50, ruido=0.01)
    else:
        for side in (-1, 1):
            lib.cube('chapa', (side * 24, 24, 1.2), (5, 0.3, 2.8), (0.15, 0.2 * side, side * 0.3), ferr, coll, bevel=0.02)
            lib.cylinder('ancora', (side * 16, 23, 0), 0.12, 0.12, 2.5, 8, ferr, coll, rot=(0.3, 0.4 * side, 0))
            for k in range(4):
                lib.cylinder('corrente', (side * (12 + k * 0.5), 22.5, 0.15), 0.12, 0.12, 0.3, 8, ferr, coll, rot=(math.pi / 2, 0, k))


# =========================================================================== BLOCO 5: CIDADE E GENTE
def paralelepipedo(t, cor=(0.2, 0.19, 0.17), poca=0.25):
    return lib.mat_ground('para', stone=cor, mud=(0.05, 0.045, 0.04), moss=(0.07, 0.08, 0.04), puddles=poca, moss_amt=0.08, cobble=3.0, tile=t)


def _plateia(coll, rng, xr, yr, n, z=0.0, braco=0.6, deg=None):
    for i in range(n):
        x = rng.uniform(*xr); y = rng.uniform(*yr)
        zz = z + (deg(y) if deg else 0.0)
        lib.pessoa(coll, (x, y, zz), rng, braco=braco)


@mundo('feira', nome='Feira do Mercado', seed=251, sol=(0.6, 0.5, -0.62), expo=-1.0, ceu=0.22,
       chao=lambda t: paralelepipedo(t))
def _feira(parte, coll, kit, rng, cfg):
    cores = [(0.6, 0.15, 0.1), (0.15, 0.3, 0.55), (0.7, 0.55, 0.15), (0.2, 0.45, 0.2), (0.65, 0.62, 0.55), (0.5, 0.25, 0.4)]
    if parte == 'far':
        # praça do mercado: casario colorido no fundo (de frente), barracas e gente
        for fila, (y0, hz) in enumerate(((76, 0.0), (96, 1.0))):
            x = -130
            while x < 130:
                w = rng.uniform(7, 11)
                lib.casa(coll, (x + w / 2, y0 + rng.uniform(-1, 1), hz), w, 8, rng.uniform(8, 13) + fila * 3, lib.mat_simple('pd', rng.choice(cores), 0.85),
                         lib.mat_simple('telha', (0.35, 0.12, 0.06), 0.7), rng, janelas=True, mat_janela=lib.mat_simple('jan', (0.03, 0.03, 0.03), 0.3))
                x += w + 0.2
        lib.casa(coll, (0, 110, 0), 18, 14, 18, lib.mat_simple('igreja', (0.8, 0.78, 0.7), 0.8), lib.mat_simple('telha', (0.35, 0.12, 0.06), 0.7), rng)
        for x in (-7, 7):
            lib.cube('torre', (x, 103, 13), (4, 4, 26), (0, 0, 0), lib.mat_simple('igreja', (0.8, 0.78, 0.7), 0.8), coll, bevel=0.1)
        for k in range(22):
            x = rng.uniform(-70, 70); y = rng.uniform(58, 72)
            if abs(x) < 5 and y < 62:
                continue
            lib.cube('banca', (x, y, 0.5), (3, 2, 1.0), (0, 0, 0), lib.mat_tabuas('b', (0.2, 0.14, 0.08), 0.2), coll, bevel=0.02)
            lib.cube('toldo', (x, y, 2.6), (3.6, 2.6, 0.06), (0.15, 0, 0), lib.mat_simple('tol', rng.choice(cores), 0.9), coll, bevel=0)
            for c in range(4):
                lib.cylinder('poste', (x + (c % 2 * 2 - 1) * 1.6, y + (c // 2 * 2 - 1) * 1.2, 0), 0.04, 0.04, 2.6, 6, lib.mat_simple('m', (0.1, 0.08, 0.05), 0.8), coll)
            for f in range(8):
                lib.ico('fruta', (x + rng.uniform(-1.3, 1.3), y + rng.uniform(-0.8, 0.8), 1.1), 0.12, 1, lib.mat_simple('fr', rng.choice([(0.6, 0.1, 0.05), (0.7, 0.45, 0.05), (0.2, 0.4, 0.1)]), 0.5), coll)
        _plateia(coll, rng, (-70, 70), (57, 74), 160, braco=0.1)
        for i in range(8):
            lib.palmeira('pal', rng.choice([-1, 1]) * rng.uniform(30, 90), rng.uniform(70, 74), rng.uniform(10, 15), rng, kit.folha('palm', (0.07, 0.14, 0.03)), kit.casca((0.24, 0.2, 0.15)), coll)
        lib.nevoa(coll, (0.9, 0.85, 0.8), 0.002, altura=40)
    else:
        for side in (-1, 1):
            x = side * 22
            lib.cube('banca', (x, 24, 0.5), (4, 2.2, 1.0), (0, 0, 0), lib.mat_tabuas('b', (0.2, 0.14, 0.08), 0.2), coll, bevel=0.02)
            lib.cube('toldo', (x, 24, 2.8), (4.6, 2.8, 0.06), (0.15, 0, 0), lib.mat_simple('tol', (0.6, 0.15, 0.1) if side < 0 else (0.15, 0.3, 0.55), 0.9), coll, bevel=0)
            for c in range(4):
                lib.cylinder('poste', (x + (c % 2 * 2 - 1) * 2.1, 24 + (c // 2 * 2 - 1) * 1.3, 0), 0.05, 0.05, 2.8, 6, lib.mat_simple('m', (0.1, 0.08, 0.05), 0.8), coll)
            for f in range(14):
                lib.ico('fruta', (x + rng.uniform(-1.7, 1.7), 24 + rng.uniform(-0.9, 0.9), 1.15), 0.13, 1, lib.mat_simple('fr', rng.choice([(0.6, 0.1, 0.05), (0.7, 0.45, 0.05), (0.2, 0.4, 0.1)]), 0.5), coll)
            for k in range(4):
                lib.cube('caixa', (side * (12 + k * 1.2), 22, 0.3), (0.9, 0.6, 0.6), (0, 0, k * 0.3), lib.mat_tabuas('cx', (0.25, 0.18, 0.1), 0.15), coll, bevel=0.02)
        _plateia(coll, rng, (-36, -14), (26, 29), 10, braco=0.1)
        _plateia(coll, rng, (14, 36), (26, 29), 10, braco=0.1)


@mundo('beco_neon', nome='Beco da Chuva Neon', seed=261, sol=(0.3, 0.6, -0.74), expo=0.4, ceu=0.01, sol_e=0.3, sol_cor=(0.6, 0.7, 1.0), ceu_cor=(0.15, 0.2, 0.35),
       chao=lambda t: lib.mat_terra('asfalto', (0.04, 0.04, 0.042), (0.025, 0.025, 0.027), wet=1.0, folhas=0.0, pedrinhas=0.3, grama=0.0, tile=t, poca=0.7, rough=0.6))
def _beco(parte, coll, kit, rng, cfg):
    parede = lib.mat_terra('concreto', (0.08, 0.075, 0.07), (0.05, 0.05, 0.05), wet=0.6, folhas=0.0, pedrinhas=0.1, rough=0.8, scale=0.5)
    jon = lib.mat_emissivo('jon', (1.0, 0.7, 0.4), 3.0)
    joff = lib.mat_simple('joff', (0.01, 0.012, 0.015), 0.2)
    neons = [(1.0, 0.1, 0.5), (0.1, 0.8, 1.0), (1.0, 0.5, 0.05), (0.5, 0.1, 1.0), (0.1, 1.0, 0.4)]
    if parte == 'far':
        for side in (-1, 1):
            for k in range(12):
                h = rng.uniform(18, 45)
                lib.predio(coll, (side * rng.uniform(14, 18), 58 + k * 14, 0), 12, 12, h, parede, rng, jon, joff, 0.35, rot=0)
                for j in range(2):
                    lib.letreiro(coll, (side * rng.uniform(7.5, 8.5), 58 + k * 14 + rng.uniform(-4, 4), rng.uniform(4, 12)), rng.uniform(1.5, 4), rng.uniform(0.6, 1.8), rng.choice(neons), 12, rot=side * math.pi / 2)
        for k in range(10):
            cu = bpy.data.curves.new('fio', 'CURVE'); cu.dimensions = '3D'; sp = cu.splines.new('POLY'); sp.points.add(8)
            y = 60 + k * 10; zz = rng.uniform(8, 16)
            for i in range(9):
                t = i / 8
                sp.points[i].co = (-10 + 20 * t, y, zz - math.sin(t * math.pi) * 1.5, 1)
            cu.bevel_depth = 0.03
            o = bpy.data.objects.new('fio', cu); lib.link(o, coll); o.data.materials.append(joff)
        lib.nevoa(coll, (0.5, 0.55, 0.7), 0.01, altura=40, ruido=0.02, aniso=0.6)
    else:
        for side in (-1, 1):
            x = side * 26
            lib.predio(coll, (x, 26, 0), 14, 6, 20, parede, rng, jon, joff, 0.3)
            lib.letreiro(coll, (side * 16, 23.5, 4.5), 3.5, 1.2, neons[0] if side < 0 else neons[1], 14)
            for k in range(3):
                lib.cube('lixeira', (side * (13 + k * 1.4), 22.5, 0.6), (1.0, 0.8, 1.2), (0, 0, 0.1 * k), lib.mat_simple('lx', (0.08, 0.15, 0.1), 0.5), coll, bevel=0.03)
            lib.cylinder('cano', (side * 18.5, 22.8, 0), 0.12, 0.12, 9, 8, lib.mat_simple('cano', (0.06, 0.06, 0.06), 0.4), coll)


@mundo('arena_terra', nome='Arena de Terra Batida', seed=271, sol=(0.6, 0.5, -0.62), expo=-1.0, ceu=0.22, poeira=3.5,
       chao=lambda t: lib.mat_terra('arena', (0.3, 0.2, 0.12), (0.2, 0.13, 0.08), wet=0.05, folhas=0.0, pedrinhas=0.4, grama=0.0, tile=t, rough=0.95))
def _arena(parte, coll, kit, rng, cfg):
    madeira = lib.mat_tabuas('cerca', (0.22, 0.15, 0.08), 0.25, gasto=0.6)
    if parte == 'far':
        # cerca de tábuas, arquibancada de madeira lotada e bandeirinhas
        for k in range(60):
            x = -90 + k * 3
            lib.cylinder('mourao', (x, 60, 0), 0.12, 0.1, 1.8, 6, madeira, coll)
        for z in (0.7, 1.4):
            lib.cube('tabua', (0, 60, z), (180, 0.1, 0.25), (0, 0, 0), madeira, coll, bevel=0)
        for k in range(6):
            yy = 66 + k * 2.2; zz = k * 1.0
            lib.cube('degrau', (0, yy, zz + 0.2), (160, 2.2, 0.4), (0, 0, 0), madeira, coll, bevel=0.02)
            _plateia(coll, rng, (-75, 75), (yy - 0.6, yy + 0.6), 130, z=zz + 0.4, braco=0.8)
        lib.cube('telhado', (0, 72, 9), (170, 10, 0.3), (-0.15, 0, 0), lib.mat_simple('zinco', (0.3, 0.3, 0.32), 0.4), coll, bevel=0)
        for k in range(10):
            lib.cylinder('poste', (-80 + k * 17.7, 77, 0), 0.15, 0.15, 9.5, 6, madeira, coll)
        cores = [(0.7, 0.1, 0.1), (0.9, 0.75, 0.1), (0.1, 0.5, 0.2), (0.1, 0.3, 0.7)]
        for k in range(50):
            t = k / 49
            lib.cube('band', (-80 + t * 160, 62, 7 - math.sin((t * 4 % 1) * math.pi) * 1.5), (0.6, 0.02, 0.7), (0, 0, 0), lib.mat_simple('b', cores[k % 4], 0.8), coll, bevel=0)
        for i in range(6):
            lib.cachorro(coll, (rng.uniform(-40, 40), rng.uniform(58, 59.5), 0), rng, rot=rng.uniform(0, 6.28))
        kit.selva(coll, y0=95, x=250, dens=0.4)
        lib.nevoa(coll, (0.95, 0.85, 0.7), 0.002, altura=40)
    else:
        for side in (-1, 1):
            for k in range(8):
                x = side * (11 + k * 3.2)
                lib.cylinder('mourao', (x, 23, 0), 0.12, 0.1, 1.6, 6, madeira, coll)
            lib.cube('tabua', (side * 22, 23, 0.6), (24, 0.1, 0.25), (0, 0, 0), madeira, coll, bevel=0)
            lib.cube('tabua', (side * 22, 23, 1.25), (24, 0.1, 0.25), (0, 0, 0), madeira, coll, bevel=0)
            _plateia(coll, rng, (side * 12, side * 34) if side > 0 else (-34, -12), (24.5, 27), 14, braco=1.0)
            for k in range(2):
                lib.cachorro(coll, (side * rng.uniform(12, 20), rng.uniform(21, 22.5), 0), rng, rot=rng.uniform(0, 6.28))


@mundo('estacao_trem', nome='Estação de Trem Velha', seed=281, sol=(0.6, 0.5, -0.62), expo=-0.9, ceu=0.18, poeira=4.0,
       chao=lambda t: lib.mat_ground('plataforma', stone=(0.22, 0.21, 0.19), mud=(0.07, 0.065, 0.06), moss=(0.07, 0.08, 0.04), puddles=0.15, moss_amt=0.1, cobble=0.8, tile=t))
def _estacao(parte, coll, kit, rng, cfg):
    ferro = lib.mat_simple('ferro', (0.06, 0.08, 0.07), 0.5)
    tijolo = lib.mat_terra('tijolo', (0.3, 0.12, 0.07), (0.22, 0.08, 0.05), wet=0.0, folhas=0.0, pedrinhas=0.0, scale=0.6)
    if parte == 'far':
        # trilhos atravessando a tela, trem parado, cobertura de ferro e o prédio da estação atrás
        for y in (63.0, 64.5, 70.0, 71.5):
            lib.cube('trilho', (0, y, 0.1), (600, 0.12, 0.15), (0, 0, 0), ferro, coll, bevel=0)
        for k in range(-30, 30):
            lib.cube('dorm', (k * 0.9 * 4, 67.2, 0.03), (0.3, 10, 0.1), (0, 0, 0), lib.mat_tabuas('d', (0.15, 0.1, 0.06), 0.2), coll, bevel=0)
        for k in range(7):
            cx = -70 + k * 17
            lib.cube('vagao', (cx, 70.75, 2.7), (16, 3.2, 3.6), (0, 0, 0), lib.mat_simple('vag', (0.3, 0.09, 0.05) if k < 6 else (0.04, 0.04, 0.04), 0.6), coll, bevel=0.2)
            lib.cube('teto_v', (cx, 70.75, 4.6), (16, 3.4, 0.3), (0, 0, 0), lib.mat_simple('tv', (0.12, 0.12, 0.12), 0.5), coll, bevel=0.1)
            for j in range(5):
                lib.cube('jan', (cx - 6 + j * 3, 69.1, 3.2), (1.4, 0.05, 1.0), (0, 0, 0), lib.mat_simple('vid', (0.03, 0.04, 0.05), 0.2), coll, bevel=0)
            for j in (-5, 5):
                lib.cylinder('roda', (cx + j, 69.3, 0.6), 0.55, 0.55, 0.15, 16, ferro, coll, rot=(math.pi / 2, 0, 0))
        lib.cylinder('chamine', (49, 70.75, 4.5), 0.5, 0.6, 2.0, 12, ferro, coll)
        lib.cube('plat', (0, 78, 0.5), (200, 9, 1.0), (0, 0, 0), lib.mat_simple('plat', (0.25, 0.24, 0.22), 0.8), coll, bevel=0.05)
        for k in range(16):
            lib.cylinder('coluna', (-75 + k * 10, 76, 1.0), 0.18, 0.18, 6.5, 10, ferro, coll)
        lib.cube('teto', (0, 77, 7.6), (160, 12, 0.2), (0.1, 0, 0), lib.mat_simple('zinco', (0.25, 0.27, 0.27), 0.4), coll, bevel=0)
        lib.casa(coll, (0, 92, 0.6), 60, 14, 10, tijolo, lib.mat_simple('telha', (0.2, 0.2, 0.22), 0.6), rng, janelas=True, mat_janela=lib.mat_simple('j', (0.05, 0.06, 0.05), 0.3))
        lib.cube('torre_rel', (0, 86, 13), (6, 4, 26), (0, 0, 0), tijolo, coll, bevel=0.1)
        lib.cube('relogio', (0, 83.9, 21), (2.4, 0.2, 2.4), (0, 0, 0), lib.mat_simple('rel', (0.85, 0.82, 0.7), 0.4), coll, bevel=0)
        _plateia(coll, rng, (-60, 60), (75, 80), 30, z=1.0, braco=0.0)
        kit.selva(coll, y0=105, x=260, dens=0.35)
        lib.nevoa(coll, (0.8, 0.78, 0.75), 0.006, altura=30, ruido=0.02)
    else:
        for side in (-1, 1):
            for k in range(3):
                lib.cylinder('coluna', (side * (12 + k * 9), 23, 0), 0.2, 0.2, 7.5, 10, ferro, coll)
            lib.cube('banco', (side * 18, 22.5, 0.45), (3, 0.6, 0.12), (0, 0, 0), lib.mat_tabuas('bc', (0.2, 0.13, 0.07), 0.15), coll, bevel=0.02)
            for k in range(3):
                lib.cube('mala', (side * (25 + k * 1.0), 22.5, 0.3), (0.8, 0.4, 0.6), (0, 0, k * 0.2), lib.mat_simple('mala', (0.3, 0.18, 0.08), 0.6), coll, bevel=0.05)
            lib.cube('lampiao', (side * 14, 22.8, 5.8), (0.4, 0.4, 0.6), (0, 0, 0), lib.mat_emissivo('lamp', (1.0, 0.75, 0.45), 6.0), coll, bevel=0.02)


@mundo('telhados_luar', nome='Telhados ao Luar', seed=291, sol=(0.4, -0.6, -0.7), expo=1.0, ceu=0.01, sol_e=0.9, sol_cor=(0.55, 0.65, 1.0), ceu_cor=(0.08, 0.12, 0.25),
       chao=lambda t: lib.mat_terra('laje', (0.12, 0.115, 0.11), (0.07, 0.07, 0.07), wet=0.2, folhas=0.0, pedrinhas=0.3, grama=0.0, tile=t, poca=0.2, rough=0.85))
def _telhados(parte, coll, kit, rng, cfg):
    jon = lib.mat_emissivo('jon', (1.0, 0.75, 0.45), 2.5)
    joff = lib.mat_simple('joff', (0.01, 0.012, 0.015), 0.3)
    paredes = [lib.mat_terra('p%d' % i, c, tuple(x * 0.7 for x in c), wet=0.0, folhas=0.0, pedrinhas=0.0, scale=0.5) for i, c in enumerate(((0.3, 0.27, 0.22), (0.25, 0.18, 0.14), (0.35, 0.33, 0.3)))]
    telha = lib.mat_simple('telha', (0.18, 0.07, 0.04), 0.7)
    if parte == 'far':
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 60:
                v.co.y = 60
        # mar de telhados da cidade, abaixo de nós, com a lua
        for i in range(220):
            x = rng.uniform(-260, 260); y = rng.uniform(62, 420)
            h = rng.uniform(8, 30)
            w_ = rng.uniform(8, 16); d_ = rng.uniform(8, 14)
            lib.predio(coll, (x, y, -30), w_, d_, h + 30 - 6, rng.choice(paredes), rng, jon, joff, 0.3)
            if rng.random() < 0.45:
                # telhado de duas águas, de telha
                lado = d_ / math.sqrt(2.0) * 0.9
                lib.cube('telhado', (x, y, h - 6 + 0.6), (w_ + 0.6, lado, lado), (math.pi / 4, 0, 0), telha, coll, bevel=0.02)
            if rng.random() < 0.5:
                lib.cylinder('chamine', (x + rng.uniform(-3, 3), y, h - 6 + 0.6), 0.4, 0.4, 2.0, 8, rng.choice(paredes), coll)
            if rng.random() < 0.15:
                lib.cylinder('caixa', (x, y, h - 6 + 0.6), 1.5, 1.5, 3.0, 12, lib.mat_simple('cx', (0.2, 0.2, 0.22), 0.5), coll)
        lib.cylinder('torre', (60, 300, -30), 6, 5, 90, 16, paredes[2], coll)
        lib.cone_mesh('agulha', 5, 20, 16, coll).location = (60, 300, 60)
        lua = lib.ico('lua', (-120, 700, 260), 22, 3, lib.mat_emissivo('lua', (0.85, 0.88, 1.0), 6.0), coll)
        lib.nevoa(coll, (0.3, 0.35, 0.5), 0.004, centro=(0, 400, -20), tam=(1000, 800, 50), altura=40)
        # brilho alaranjado das ruas subindo entre os prédios
        brilho = lib.cube('brilho_ruas', (0, 260, -26), (1000, 420, 14), mat=None, coll=coll, bevel=0)
        brilho.data.materials.append(lib.mat_volume('brilho_m', (1.0, 0.7, 0.4), 0.002, 14.0, -33.0, 0.02, 0.3, emis=((1.0, 0.55, 0.25), 0.05)))
    else:
        for side in (-1, 1):
            x = side * 25
            lib.cylinder('chamine', (x, 24, 0), 0.6, 0.6, 3.0, 8, paredes[1], coll)
            lib.cylinder('caixa', (side * 16, 25, 0.3), 1.6, 1.6, 2.6, 16, lib.mat_simple('cx', (0.2, 0.2, 0.22), 0.5), coll)
            for k in range(4):
                lib.cylinder('pe', (side * 16 + (k % 2 * 2 - 1) * 1.2, 25 + (k // 2 * 2 - 1) * 1.2, 0), 0.08, 0.08, 0.3, 6, joff, coll)
            lib.cube('antena', (side * 30, 26, 2.5), (0.06, 0.06, 5), (0, 0, 0), joff, coll, bevel=0)
            lib.cube('mureta', (side * 22, 21, 0.5), (26, 0.3, 1.0), (0, 0, 0), paredes[2], coll, bevel=0.02)


@mundo('porto_carga', nome='Porto de Carga', seed=301, sol=(0.6, 0.5, -0.62), expo=-1.0, ceu=0.2, poeira=4.0, corte=70,
       chao=lambda t: lib.mat_terra('concreto', (0.2, 0.195, 0.185), (0.14, 0.135, 0.13), wet=0.3, folhas=0.0, pedrinhas=0.2, grama=0.0, tile=t, poca=0.25, rough=0.85))
def _porto(parte, coll, kit, rng, cfg):
    cores = [(0.5, 0.08, 0.05), (0.05, 0.2, 0.45), (0.1, 0.35, 0.15), (0.6, 0.45, 0.08), (0.4, 0.4, 0.42), (0.6, 0.25, 0.08)]
    if parte == 'far':
        lib.mar(coll, 70, (0.01, 0.03, 0.04), 0.5, espuma=0.2, seed=12)
        for k in range(40):
            x = rng.choice([-1, 1]) * rng.uniform(16, 90); y = rng.uniform(58, 68)
            for s in range(rng.randint(1, 4)):
                lib.conteiner(coll, (x, y, 1.3 + s * 2.6), rng.choice([0, math.pi / 2]) if s == 0 else 0, rng.choice(cores), rng)
        for x in (-50, -10, 30, 70):
            lib.guindaste(coll, (x, 76, 0), 34)
        # navio porta-contêiner atracado
        lib.cube('navio', (0, 95, 4), (180, 24, 14), (0, 0, 0), lib.mat_simple('casco', (0.08, 0.1, 0.15), 0.5), coll, bevel=0.5)
        for k in range(60):
            lib.conteiner(coll, (-80 + (k % 12) * 13.5, 90 + (k // 12) * 2.6, 12.3 + (k % 3) * 2.6), 0, rng.choice(cores), rng)
        lib.cube('ponte_navio', (75, 95, 20), (10, 20, 14), (0, 0, 0), lib.mat_simple('branco', (0.75, 0.75, 0.72), 0.5), coll, bevel=0.2)
        lib.nevoa(coll, (0.8, 0.82, 0.85), 0.004, altura=40)
    else:
        for side in (-1, 1):
            for s in range(2):
                lib.conteiner(coll, (side * 25, 25, 1.3 + s * 2.6), 0, cores[(s + (0 if side < 0 else 2)) % 6], rng)
            lib.conteiner(coll, (side * 30, 28.5, 1.3), 0, cores[4], rng)
            for k in range(3):
                lib.cylinder('cabeco', (side * (12 + k * 3), 22, 0), 0.3, 0.25, 0.7, 10, lib.mat_simple('amarelo', (0.7, 0.5, 0.05), 0.5), coll)
            lib.cube('palete', (side * 15, 24, 0.15), (1.2, 1.0, 0.3), (0, 0, 0.2), lib.mat_tabuas('pl', (0.3, 0.22, 0.13), 0.1), coll, bevel=0.01)


# =========================================================================== BLOCO 6: FINAL
@mundo('vulcao', nome='Vulcão Desperto', seed=311, sol=(0.55, 0.55, -0.63), expo=-0.6, ceu=0.08, poeira=8.0, sol_e=2.5, sol_cor=(1.0, 0.75, 0.55), ceu_cor=(0.55, 0.4, 0.35),
       chao=lambda t: lib.mat_basalto_chao('basalto', tile=t, brasa=0.0, cinza=0.4))
def _vulcao(parte, coll, kit, rng, cfg):
    rocha = lib.mat_rocha_neve('vulc', (0.05, 0.045, 0.04), neve=0.0)
    lava = lib.mat_lava('lava', 8.0)
    if parte == 'far':
        v = lib.montanha(coll, (0, 330, -40), (170, 120, 210), rocha, seed=1, sub=6, forca=0.18)
        cr = lib.ico('cratera', (0, 330, 166), 1.0, 3, lava, coll, scale=(22, 16, 6))
        for k in range(7):
            a = rng.uniform(-0.6, 0.6)
            cu = bpy.data.curves.new('rio_lava', 'CURVE'); cu.dimensions = '3D'; sp = cu.splines.new('POLY'); sp.points.add(10)
            for i in range(11):
                t = i / 10
                sp.points[i].co = (math.sin(a) * 160 * t + rng.uniform(-6, 6), 330 - 120 * t, 166 - 196 * t ** 0.8, 1)
            cu.bevel_depth = 2.2
            o = bpy.data.objects.new('rio', cu); lib.link(o, coll); o.data.materials.append(lava)
        # coluna de fumaça e cinza subindo
        fum = lib.cube('fumaca', (0, 330, 330), (160, 160, 340), mat=None, coll=coll, bevel=0)
        fum.data.materials.append(lib.mat_volume('fumaca_m', (0.08, 0.07, 0.065), 0.04, 340, 160, 0.012, 0.0, emis=((1.0, 0.35, 0.08), 0.0)))
        for side in (-1, 1):
            for k in range(4):
                lib.montanha(coll, (side * rng.uniform(140, 260), rng.uniform(150, 260), -30), (rng.uniform(50, 80), 40, rng.uniform(60, 100)), rocha, seed=10 + k + side, sub=6, forca=0.35)
        for i in range(60):
            lib.rock('bloco', (rng.uniform(-100, 100), rng.uniform(56, 120), 0.2), (rng.uniform(0.8, 3.5), rng.uniform(0.8, 3), rng.uniform(0.6, 2.2)), kit.pedra((0.05, 0.045, 0.04), 0.0), coll, rough=0.7)
        L = bpy.data.lights.new('brilho', 'POINT'); L.energy = 4e7; L.color = (1.0, 0.4, 0.1)
        o = bpy.data.objects.new('brilho', L); lib.link(o, coll); o.location = (0, 320, 190)
        lib.nevoa(coll, (0.6, 0.45, 0.4), 0.006, altura=80, ruido=0.01)
    else:
        for (x, y, s) in ((-18, 23, (3, 2.4, 2.8)), (-28, 24, (5, 3.6, 6)), (18, 23, (2.6, 2.2, 2.4)), (29, 24.5, (5.5, 3.6, 7))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, kit.pedra((0.05, 0.045, 0.04), 0.0), coll, rough=0.8)
        for side in (-1, 1):
            c = lib.ico('poca_lava', (side * 20, 25.5, 0.02), 1.0, 2, lava, coll, scale=(3, 1.5, 0.05))
            L = bpy.data.lights.new('pl', 'POINT'); L.energy = 3000; L.color = (1.0, 0.4, 0.1)
            o = bpy.data.objects.new('pl', L); lib.link(o, coll); o.location = (side * 20, 25.5, 1.2)


@mundo('floresta_queimada', nome='Floresta Queimada', seed=321, sol=(0.6, 0.5, -0.62), expo=-0.6, ceu=0.1, poeira=8.0, sol_e=3.0, sol_cor=(1.0, 0.6, 0.35), ceu_cor=(0.75, 0.55, 0.45),
       chao=lambda t: lib.mat_terra('cinza', (0.09, 0.085, 0.08), (0.03, 0.028, 0.026), wet=0.0, folhas=0.3, folha_col=(0.04, 0.03, 0.02), pedrinhas=0.3, grama=0.0, tile=t, rough=0.95))
def _queimada(parte, coll, kit, rng, cfg):
    carvao = lib.mat_bark('carvao', (0.025, 0.022, 0.02))
    brasa = lib.mat_emissivo('brasa', (1.0, 0.35, 0.05), 6.0)
    def arvore_morta(x, y, h):
        lib.cylinder('tronco', (x, y, -0.3), 0.03 * h + 0.15, 0.05, h, 8, carvao, coll, rot=(rng.uniform(-0.08, 0.08), rng.uniform(-0.08, 0.08), 0))
        for k in range(rng.randint(2, 5)):
            a = rng.uniform(0, 6.28); z = h * rng.uniform(0.4, 0.85)
            g = lib.cylinder('galho', (x, y, z), 0.02 * h, 0.02, h * rng.uniform(0.2, 0.4), 6, carvao, coll)
            g.rotation_euler = (rng.uniform(0.5, 1.1), 0, a)
    if parte == 'far':
        for i in range(220):
            x = rng.uniform(-220, 220); y = rng.uniform(58, 260)
            if abs(x) < 8 and y < 80:
                continue
            arvore_morta(x, y, rng.uniform(8, 26))
        for i in range(30):
            lib.ico('brasa', (rng.uniform(-80, 80), rng.uniform(58, 140), 0.1), rng.uniform(0.3, 1.0), 1, brasa, coll, scale=(1, 1, 0.3))
        for i in range(10):
            lib.cylinder('caido', (rng.uniform(-80, 80), rng.uniform(58, 120), 0.3), 0.4, 0.3, rng.uniform(6, 12), 8, carvao, coll, rot=(math.pi / 2, 0, rng.uniform(0, 3)))
        lib.nevoa(coll, (0.45, 0.35, 0.3), 0.012, altura=50, ruido=0.015, aniso=0.6)
    else:
        for side in (-1, 1):
            for k in range(4):
                lib.cylinder('tronco', (side * rng.uniform(14, 36), rng.uniform(23, 28), -0.3), rng.uniform(0.3, 0.6), 0.08, rng.uniform(8, 18), 8, carvao, coll)
            lib.cylinder('toco', (side * 12, 22.5, 0), 0.5, 0.45, 1.0, 10, carvao, coll)
            lib.ico('brasa', (side * 12, 22.5, 1.0), 0.35, 1, brasa, coll, scale=(1, 1, 0.3))
        for i in range(6):
            lib.cylinder('caido', (rng.choice([-1, 1]) * rng.uniform(12, 32), rng.uniform(21, 26), 0.3), 0.3, 0.25, rng.uniform(3, 6), 8, carvao, coll, rot=(math.pi / 2, 0, rng.uniform(0, 3)))


@mundo('fortaleza', nome='Fortaleza em Ruínas', seed=331, sol=(0.6, 0.5, -0.62), expo=-0.8, ceu=0.12, poeira=5.0, sol_e=3.5, ceu_cor=(0.75, 0.77, 0.8),
       chao=lambda t: lib.mat_ground('lajes', stone=(0.2, 0.19, 0.17), mud=(0.06, 0.055, 0.045), moss=(0.07, 0.1, 0.04), puddles=0.3, moss_amt=0.5, cobble=0.6, tile=t))
def _fortaleza(parte, coll, kit, rng, cfg):
    p1 = kit.pedra((0.2, 0.19, 0.17), 0.5)
    p2 = kit.pedra((0.17, 0.16, 0.15), 0.4, seed=4.0)
    if parte == 'far':
        lib.montanha(coll, (0, 175, -30), (190, 50, 60), lib.mat_rocha_neve('m', (0.1, 0.1, 0.09), neve=0.0, verde=0.8), seed=5, sub=6, forca=0.25)
        # muralha com ameias e torres, partes caídas
        y = 92; z0 = 0
        for k in range(-12, 13):
            if k in (-4, 5) or rng.random() < 0.08:
                continue
            x = k * 6
            hh = 14 if rng.random() > 0.15 else rng.uniform(6, 10)
            lib.cube('muro', (x, y, z0 + hh / 2), (6.05, 4, hh), (0, 0, 0), p1, coll, bevel=0.15)
            if hh > 12:
                lib.cube('ameia', (x - 1.5, y - 1.5, z0 + hh + 0.8), (1.8, 1.0, 1.6), (0, 0, 0), p2, coll, bevel=0.08)
                lib.cube('ameia', (x + 1.5, y - 1.5, z0 + hh + 0.8), (1.8, 1.0, 1.6), (0, 0, 0), p2, coll, bevel=0.08)
        for x in (-48, -12, 24, 66):
            h = rng.uniform(26, 34)
            c = lib.cylinder('torre', (x, y, z0 - 4), 6, 5.5, h, 24, p1, coll)
            for k in range(10):
                a = 2 * math.pi * k / 10
                lib.cube('ameia_t', (x + math.cos(a) * 5.4, y + math.sin(a) * 5.4, z0 - 4 + h + 0.8), (1.6, 1.0, 1.6), (0, 0, a), p2, coll, bevel=0.06)
        lib.cube('portao', (0, y - 2.1, z0 + 4), (8, 0.8, 8), (0, 0, 0), lib.mat_simple('escuro', (0.01, 0.01, 0.01), 1.0), coll, bevel=0)
        for i in range(60):
            lib.cube('entulho', (rng.uniform(-80, 80), rng.uniform(58, 88), 0.3), (rng.uniform(0.8, 2.5), rng.uniform(0.6, 1.8), rng.uniform(0.5, 1.2)),
                     (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.uniform(0, 3)), p2, coll, bevel=0.1)
        cores = [(0.4, 0.05, 0.05), (0.08, 0.1, 0.25)]
        for x in (-30, 30):
            lib.cylinder('mastro', (x, y - 3, z0 + 14), 0.12, 0.1, 10, 6, lib.mat_simple('m', (0.1, 0.08, 0.06), 0.7), coll)
            lib.cube('bandeira', (x + 1.6, y - 3, z0 + 22.5), (3.2, 0.05, 2.0), (0, 0, 0.1), lib.mat_simple('b', cores[x > 0], 0.9), coll, bevel=0)
        lib.nevoa(coll, (0.7, 0.72, 0.75), 0.008, altura=60, ruido=0.01)
    else:
        for side in (-1, 1):
            x = side * 24
            lib.cube('muro', (x, 25, 3), (14, 3, 6), (0, 0, 0), p1, coll, bevel=0.15)
            lib.cube('quebra', (x - side * 4, 25, 6.8), (4, 3, 1.6), (0.2, 0, 0.3), p2, coll, bevel=0.15)
            for k in range(6):
                lib.cube('pedra', (side * rng.uniform(10, 18), rng.uniform(21, 24), 0.35), (rng.uniform(0.6, 1.4), rng.uniform(0.5, 1.0), rng.uniform(0.4, 0.8)),
                         (rng.uniform(-0.3, 0.3), 0, rng.uniform(0, 3)), p2, coll, bevel=0.08)
            lib.cylinder('tocha', (side * 15, 23, 0), 0.06, 0.06, 2.2, 6, lib.mat_simple('m', (0.1, 0.08, 0.06), 0.7), coll)
            lib.ico('fogo', (side * 15, 23, 2.4), 0.25, 2, lib.mat_emissivo('fogo', (1.0, 0.5, 0.1), 15.0), coll, scale=(1, 1, 1.6))


@mundo('campo_lava', nome='Campo de Lava', seed=341, sol=(0.6, 0.5, -0.62), expo=-0.3, ceu=0.04, poeira=8.0, sol_e=1.5, sol_cor=(1.0, 0.55, 0.35), ceu_cor=(0.45, 0.25, 0.2),
       chao=lambda t: lib.mat_basalto_chao('basalto', tile=t, brasa=0.0, cinza=0.15))
def _lava(parte, coll, kit, rng, cfg):
    lava = lib.mat_lava('lava', 9.0, 0.6)
    rocha = lib.mat_rocha_neve('vulc', (0.04, 0.036, 0.033), neve=0.0)
    if parte == 'far':
        # rios e lagos de lava entre blocos de rocha preta
        for k in range(6):
            cu = bpy.data.curves.new('rio', 'CURVE'); cu.dimensions = '3D'; sp = cu.splines.new('BEZIER'); sp.bezier_points.add(3)
            x0 = rng.uniform(-150, 150)
            for i in range(4):
                bp = sp.bezier_points[i]; bp.co = (x0 + rng.uniform(-40, 40), 60 + i * 80 + k * 8, 0.0); bp.handle_left_type = bp.handle_right_type = 'AUTO'
            cu.extrude = 0.0; cu.bevel_depth = rng.uniform(2.5, 5.0); cu.bevel_resolution = 2
            o = bpy.data.objects.new('rio', cu); lib.link(o, coll); o.data.materials.append(lava); o.scale = (1, 1, 0.12); o.location = (0, 0, 0.15)
        for i in range(8):
            lib.ico('lago_lava', (rng.uniform(-150, 150), rng.uniform(70, 300), 0.05), 1.0, 2, lava, coll, scale=(rng.uniform(8, 25), rng.uniform(6, 15), 0.02))
        for i in range(90):
            lib.rock('bloco', (rng.uniform(-150, 150), rng.uniform(56, 200), 0.2), (rng.uniform(1, 5), rng.uniform(1, 4), rng.uniform(0.8, 3.5)), kit.pedra((0.04, 0.036, 0.033), 0.0), coll, rough=0.8)
        for side in (-1, 1):
            for k in range(5):
                lib.montanha(coll, (side * rng.uniform(80, 260), rng.uniform(220, 360), -40), (rng.uniform(50, 80), 40, rng.uniform(80, 130)), rocha, seed=k + side * 7, sub=6, forca=0.4)
        lib.montanha(coll, (0, 450, -40), (120, 80, 170), rocha, seed=99, sub=6, forca=0.25)
        L = bpy.data.lights.new('brilho', 'AREA'); L.energy = 4e5; L.color = (1.0, 0.35, 0.08); L.size = 300
        o = bpy.data.objects.new('brilho', L); lib.link(o, coll); o.location = (0, 150, 3); o.rotation_euler = (math.pi, 0, 0)
        lib.nevoa(coll, (0.35, 0.2, 0.15), 0.006, altura=60, ruido=0.012)
    else:
        for (x, y, s) in ((-18, 23, (3, 2.4, 2.8)), (-28, 24, (5, 3.6, 6)), (18, 23, (2.6, 2.2, 2.4)), (29, 24.5, (5.5, 3.6, 7))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, kit.pedra((0.04, 0.036, 0.033), 0.0), coll, rough=0.8)
        for side in (-1, 1):
            lib.ico('poca_lava', (side * 14, 26, 0.02), 1.0, 2, lava, coll, scale=(4, 2, 0.05))
            L = bpy.data.lights.new('pl', 'POINT'); L.energy = 4000; L.color = (1.0, 0.4, 0.1)
            o = bpy.data.objects.new('pl', L); lib.link(o, coll); o.location = (side * 14, 26, 1.5)


def _ponte_alta(coll, mat, y=250.0, deck=44.0, meia=330.0, vao=40.0, centro=48.0):
    """27/12/2026: ponte de pedra em arcos cruzando o abismo de um lado ao outro, bem alta (a ponte do chão
    some no horizonte vista da altura da luta). O vão do meio é mais largo para não tapar o portal."""
    esp = 3.0
    lib.cube('ponte_alta', (0, y, deck), (meia * 2, 7.0, esp), (0, 0, 0), mat, coll, bevel=0.15)
    for x0 in (-1, 1):
        lib.cube('parapeito', (0, y + x0 * 3.2, deck + esp / 2 + 0.6), (meia * 2, 0.6, 1.2), (0, 0, 0), mat, coll, bevel=0.05)
    # pilares: vão do meio de "centro" metros; os outros de "vao" metros
    xs = []
    x = centro / 2
    while x < meia:
        xs += [x, -x]; x += vao
    xs.sort()
    base = -120.0
    for x in xs:
        lib.cube('pilar_alto', (x, y, (base + deck) / 2), (7.0, 8.0, deck - base), (0, 0, 0), mat, coll, bevel=0.2)
    # arcos: parede entre dois pilares, do tabuleiro até a curva do arco
    lim = [-meia] + xs + [meia]
    for a, b in zip(lim[:-1], lim[1:]):
        a2, b2 = a + 3.5, b - 3.5
        if b2 - a2 < 4:
            continue
        topo = deck - esp / 2
        r = (b2 - a2) / 2
        alto = min(r, 14.0)   # altura do arco (achatado nos vãos largos)
        pts = [(a2, topo), (b2, topo)]
        n_ = 16
        for k in range(n_ + 1):
            t = k / n_
            ang = math.pi * t
            xx = (a2 + b2) / 2 + r * math.cos(ang)
            zz = topo - 2.0 - alto + alto * math.sin(ang) - (0.0 if 0 < k < n_ else 0.0)
            pts.append((xx, zz))
        # contorno: canto direito de cima, curva da direita para a esquerda, canto esquerdo de cima
        cont = [(b2, topo)] + pts[2:] + [(a2, topo)]
        vs = [(px, y - 3.0, pz) for px, pz in cont]
        o = lib.mesh_obj('arco', vs, [tuple(range(len(vs)))], coll)
        so = o.modifiers.new('esp', 'SOLIDIFY'); so.thickness = 6.0; so.offset = 0.0
        o.location = (0, 3.0, 0)
        o.data.materials.append(mat)
    # lampiões em cima da ponte (a ponte aparece de longe, mesmo com névoa)
    fogo = lib.mat_emissivo('lampiao', (1.0, 0.55, 0.15), 30.0)
    x = -meia + 10
    while x < meia:
        for lado in (-1, 1):
            lib.ico('lampiao', (x, y + lado * 3.2, deck + esp / 2 + 2.2), 0.55, 2, fogo, coll, scale=(1, 1, 1.5))
        x += 24.0


@mundo('ponte_abismo', nome='Ponte sobre o Abismo', seed=351, sol=(0.5, 0.6, -0.62), expo=-0.6, ceu=0.08, poeira=6.0, sol_e=2.5, ceu_cor=(0.55, 0.55, 0.65),
       chao=lambda t: lib.mat_ground('ponte', stone=(0.16, 0.155, 0.15), mud=(0.04, 0.04, 0.04), moss=(0.06, 0.08, 0.04), puddles=0.25, moss_amt=0.25, cobble=1.4, tile=t))
def _abismo(parte, coll, kit, rng, cfg):
    p1 = kit.pedra((0.16, 0.155, 0.15), 0.3)
    rocha = lib.mat_rocha_neve('pico', (0.07, 0.066, 0.065), neve=0.4, altura_neve=40)
    if parte == 'far':
        # a ponte de pedra continua reta até um pico escuro; dos lados, o abismo
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 60:
                v.co.y = 60
        incl = math.atan2(14, 240)
        lib.cube('tabuleiro', (0, 180, 6.0), (12, 242, 2.0), (incl, 0, 0), p1, coll, bevel=0.1)
        for k in range(0, 240, 8):
            zz = 7.0 + 14 * k / 240 - 6.9
            for x in (-5.6, 5.6):
                lib.cube('mureta', (x, 62 + k, zz + 0.6), (0.8, 7.6, 1.2), (incl, 0, 0), p1, coll, bevel=0.05)
            if k % 32 == 0:
                for x in (-5.6, 5.6):
                    lib.cylinder('tocha', (x, 62 + k, zz + 1.2), 0.08, 0.08, 2.2, 6, p1, coll)
                    lib.ico('fogo', (x, 62 + k, zz + 3.5), 0.3, 2, lib.mat_emissivo('fogo', (1.0, 0.5, 0.1), 18.0), coll, scale=(1, 1, 1.6))
        for k in range(6):
            yy = 90 + k * 40
            zz = 14 * (yy - 62) / 240
            lib.cube('pilar', (0, yy, zz - 122), (14, 10, 236), (0, 0, 0), p1, coll, bevel=0.3)
        lib.montanha(coll, (0, 380, -100), (110, 80, 230), rocha, seed=1, sub=6, forca=0.3)
        lib.cube('portal', (0, 304, 22), (12, 6, 20), (0, 0, 0), lib.mat_simple('escuro', (0.005, 0.005, 0.005), 1.0), coll, bevel=0.2)
        for side in (-1, 1):
            for k in range(5):
                lib.montanha(coll, (side * rng.uniform(150, 300), rng.uniform(200, 500), -150), (rng.uniform(50, 80), 50, rng.uniform(180, 240)), rocha, seed=k + 10 * side, sub=6, forca=0.35)
        _ponte_alta(coll, p1)
        lib.nevoa(coll, (0.75, 0.78, 0.85), 0.012, centro=(0, 400, -150), tam=(1200, 800, 160), altura=150, ruido=0.006)
        lib.nevoa(coll, (0.7, 0.72, 0.8), 0.002, altura=60)
    else:
        for side in (-1, 1):
            for k in range(6):
                lib.cube('mureta', (side * (10 + k * 4.4), 22, 0.6), (4.3, 0.8, 1.2), (0, 0, 0), p1, coll, bevel=0.05)
            lib.cube('estatua_base', (side * 12, 23, 1.0), (2.4, 2.4, 2.0), (0, 0, 0), p1, coll, bevel=0.1)
            lib.ico('estatua', (side * 12, 23, 4.0), 1.0, 3, p1, coll, scale=(0.9, 0.7, 2.0))
            lib.cylinder('tocha', (side * 16, 22, 1.2), 0.06, 0.06, 1.8, 6, lib.mat_simple('m', (0.1, 0.08, 0.06), 0.7), coll)
            lib.ico('fogo', (side * 16, 22, 3.2), 0.22, 2, lib.mat_emissivo('fogo', (1.0, 0.5, 0.1), 15.0), coll, scale=(1, 1, 1.6))


@mundo('cume_tempestade', nome='Cume da Tempestade Final', seed=361, sol=(0.4, 0.6, -0.7), expo=-0.4, ceu=0.03, poeira=8.0, sol_e=1.2, sol_cor=(0.7, 0.75, 0.95), ceu_cor=(0.35, 0.37, 0.45),
       chao=lambda t: lib.mat_basalto_chao('queimado', tile=t, brasa=0.35, cinza=0.2))
def _cume(parte, coll, kit, rng, cfg):
    rocha = lib.mat_rocha_neve('pico', (0.06, 0.056, 0.055), neve=0.5, altura_neve=10)
    if parte == 'far':
        me = bpy.data.objects['chao'].data
        for v in me.vertices:
            if v.co.y > 64:
                v.co.y = 64
        # picos em volta, abaixo de nós; nuvens de tempestade em cima; raios
        for i in range(12):
            lib.montanha(coll, (-360 + i * 65 + rng.uniform(-15, 15), rng.uniform(160, 420), -160), (rng.uniform(40, 70), 40, rng.uniform(150, 210)), rocha, seed=i, sub=6, forca=0.45)
        for i in range(16):
            lib.rock('ponta', (rng.uniform(-60, 60), rng.uniform(62, 75), rng.uniform(-3, 1)), (rng.uniform(1.5, 4), rng.uniform(1.5, 3), rng.uniform(2, 6)), kit.pedra((0.05, 0.048, 0.045), 0.1), coll, rough=1.0)
        nuv = lib.cube('nuvens', (0, 420, 120), (1600, 900, 80), mat=None, coll=coll, bevel=0)
        nuv.data.materials.append(lib.mat_volume('nuv_m', (0.25, 0.26, 0.3), 0.05, 80, 80, 0.006, 0.2))
        lib.raio(coll, (-90, 300, 115), (-60, 290, -40), rng, 60.0, 3)
        lib.raio(coll, (130, 380, 115), (110, 360, -20), rng, 40.0, 2)
        L = bpy.data.lights.new('clarao', 'POINT'); L.energy = 2.5e6; L.color = (0.7, 0.8, 1.0)
        o = bpy.data.objects.new('clarao', L); lib.link(o, coll); o.location = (-80, 300, 90)
        lib.nevoa(coll, (0.35, 0.37, 0.45), 0.01, centro=(0, 400, -150), tam=(1200, 800, 160), altura=160, ruido=0.008)
    else:
        for (x, y, s) in ((-17, 23, (3, 2.4, 3.5)), (-27, 24, (5, 3.6, 8)), (17, 23, (2.6, 2.2, 3)), (28, 24.5, (5.5, 3.6, 9))):
            lib.rock('pg', (x, y, s[2] * 0.4), s, kit.pedra((0.05, 0.048, 0.045), 0.1), coll, rough=0.9)
        for side in (-1, 1):
            lib.cylinder('estandarte', (side * 13, 22.5, 0), 0.08, 0.06, 6, 6, lib.mat_simple('ferro', (0.04, 0.04, 0.04), 0.5), coll)
            lib.cube('pano', (side * 13 + 0.9 * side, 22.5, 5.2), (1.8, 0.04, 1.2), (0, 0, 0.2 * side), lib.mat_simple('pano', (0.35, 0.04, 0.04), 0.9), coll, bevel=0)


if __name__ == '__main__':
    mid_ = sys.argv[1]; parte = sys.argv[2]
    pct = int(sys.argv[3]) if len(sys.argv) > 3 else 25
    spp = int(sys.argv[4]) if len(sys.argv) > 4 else 16
    out = sys.argv[5] if len(sys.argv) > 5 else '/tmp/%s_%s.png' % (mid_, parte)
    rodar(mid_, parte, pct, spp, out)
