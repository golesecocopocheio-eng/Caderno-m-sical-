"""Folha de 8 quadros de um macaco de verdade (figurante do fundo dos mundos da selva; não é lutador).
Visto de lado, olhando para a direita. Quadros: 0-3 andando de quatro, 4 sentado, 5 sentado coçando a cabeça,
6 pulando, 7 sentado comendo. Corpo feito com o modificador Skin do Blender sobre um esqueleto de pontos.
Uso: python3 macaco.py saida.png [amostras]"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib
from PIL import Image

out = sys.argv[1]
amostras = int(sys.argv[2]) if len(sys.argv) > 2 else 48
RES = 160                     # pixels por quadro
ORTHO = 1.25                  # metros de largura/altura do quadro
CX, CZ = -0.08, 0.575         # centro do quadro (o chão fica a 0,05 m da borda de baixo)

PELO = (0.07, 0.045, 0.028)
PELO_CLARO = (0.20, 0.135, 0.09)


def mat_pelo(nome, cor, claro=0.25):
    m, _, bsdf, _, tc = lib.new_mat(nome)
    nt = m.node_tree; n = nt.nodes; l = nt.links
    nz = n.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 90.0; nz.inputs['Detail'].default_value = 8.0
    l.new(tc.outputs['Object'], nz.inputs['Vector'])
    ramp = n.new('ShaderNodeValToRGB')
    ramp.color_ramp.elements[0].color = (cor[0] * 0.6, cor[1] * 0.6, cor[2] * 0.6, 1)
    ramp.color_ramp.elements[1].color = (cor[0] * (1 + claro), cor[1] * (1 + claro), cor[2] * (1 + claro), 1)
    l.new(nz.outputs['Fac'], ramp.inputs['Fac'])
    l.new(ramp.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.95
    bsdf.inputs['Specular IOR Level'].default_value = 0.08   # pelo quase não brilha
    bump = n.new('ShaderNodeBump'); bump.inputs['Strength'].default_value = 0.35
    l.new(nz.outputs['Fac'], bump.inputs['Height'])
    l.new(bump.outputs['Normal'], bsdf.inputs['Normal'])
    return m


def ik(raiz, alvo, l1, l2, dobra):
    """Junta do meio (cotovelo/joelho) de um membro de 2 partes no plano xz; dobra +1 para a frente, -1 para trás."""
    r = Vector(raiz); t = Vector(alvo)
    d = t - r
    dist = min(d.length, l1 + l2 - 1e-4)
    if d.length < 1e-6:
        return r
    a = (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
    h = math.sqrt(max(l1 * l1 - a * a, 0.0))
    dn = d.normalized()
    perp = Vector((-dn.z, 0.0, dn.x)) * dobra
    if perp.x * dobra < 0:
        perp = -perp
    return r + dn * a + perp * h


def corpo(cadeias, mat):
    """cadeias: listas de (ponto, raio). Junta tudo num só objeto com Skin + Subsurf."""
    verts, raios, arestas, raizes = [], [], [], []
    for cad in cadeias:
        base = len(verts); raizes.append(base)
        for k, (p, r) in enumerate(cad):
            verts.append(tuple(p)); raios.append(r)
            if k > 0:
                arestas.append((base + k - 1, base + k))
    me = bpy.data.meshes.new('macaco')
    me.from_pydata(verts, arestas, [])
    o = bpy.data.objects.new('macaco', me); lib.link(o)
    sk = o.modifiers.new('skin', 'SKIN'); sk.use_smooth_shade = True
    for v, r in zip(me.skin_vertices[0].data, raios):
        v.radius = (r, r)
    for r in raizes:                      # cada pedaço solto precisa de uma raiz
        me.skin_vertices[0].data[r].use_root = True
    ss = o.modifiers.new('ss', 'SUBSURF'); ss.levels = 2; ss.render_levels = 2
    me.materials.append(mat)
    return o


def cabeca(pos, olha, m_pelo, m_cara, m_olho, coca=False):
    """Cabeça redonda, focinho claro, orelhas e olhos. olha: direção (x, z) para onde a cara aponta."""
    h = Vector(pos); f = Vector((olha[0], 0, olha[1])).normalized()
    lib.ico('cab', h, 0.085, 3, m_pelo, scale=(1.0, 0.95, 0.98))
    lib.ico('cara', h + f * 0.055 + Vector((0, 0, -0.01)), 0.055, 3, m_cara, scale=(0.8, 1.0, 1.05))
    lib.ico('focinho', h + f * 0.085 + Vector((0, 0, -0.035)), 0.038, 3, m_cara, scale=(1.0, 1.2, 0.8))
    for lado in (-1, 1):
        lib.ico('orelha', h + Vector((-0.01, lado * 0.08, 0.01)), 0.028, 2, m_cara, scale=(0.6, 0.4, 1.0))
        lib.ico('olho', h + f * 0.095 + Vector((0, lado * 0.026, 0.015)), 0.011, 2, m_olho)
    # tufo de pelo escuro no alto da cabeça (macaco-prego)
    lib.ico('tufo', h + Vector((0.0, 0, 0.06)) - f * 0.01, 0.06, 2, m_pelo, scale=(1.1, 0.9, 0.55))


def pose(q):
    """Esqueleto de cada quadro. Retorna (cadeias, cabeça, direção do olhar)."""
    L1, L2 = 0.17, 0.16      # braço e antebraço
    P1, P2 = 0.16, 0.16      # coxa e canela
    if q <= 3 or q == 6:
        pulo = q == 6
        fase = q * math.pi / 2
        alt = 0.34 if not pulo else 0.42
        pel = Vector((-0.18, 0, alt)); pei = Vector((0.12, 0, alt + 0.04 + (0.01 * math.sin(fase * 2) if not pulo else 0.04)))
        pes = Vector((0.2, 0, pei.z + 0.05)); cab = Vector((0.27, 0, pei.z + 0.1))
        tronco = [(pel, 0.085), ((pel + pei) / 2 + Vector((0, 0, 0.015)), 0.095), (pei, 0.09), (pes, 0.05)]
        cad = [tronco]
        for lado, ph in ((-1, 0.0), (1, math.pi)):
            y = lado * 0.065
            if pulo:
                mao = Vector((0.42, y, alt - 0.08)); pe = Vector((-0.45, y, alt - 0.1))
            else:
                mao = Vector((0.13 + 0.09 * math.cos(fase + ph), y, 0.03 + 0.06 * max(0.0, math.sin(fase + ph))))
                pe = Vector((-0.17 + 0.09 * math.cos(fase + ph + math.pi), y, 0.03 + 0.06 * max(0.0, math.sin(fase + ph + math.pi))))
            omb = Vector((pei.x, y, pei.z - 0.02)); qua = Vector((pel.x, y, pel.z - 0.02))
            cot = ik(omb, mao, L1, L2, -1)
            joe = ik(qua, pe, P1, P2, 1)
            cad.append([(omb, 0.045), (cot, 0.034), (mao, 0.026), (mao + Vector((0.04, 0, -0.01)), 0.02)])
            cad.append([(qua, 0.055), (joe, 0.04), (pe, 0.028), (pe + Vector((0.06, 0, -0.01)), 0.022)])
        rab = [(pel + Vector((-0.06, 0, 0.02)), 0.03), (pel + Vector((-0.2, 0, 0.12)), 0.024),
               (pel + Vector((-0.3, 0, 0.26)), 0.02), (pel + Vector((-0.28, 0, 0.38)), 0.017), (pel + Vector((-0.2, 0, 0.4)), 0.014)]
        if pulo:
            rab = [(pel + Vector((-0.06, 0, 0.0)), 0.03), (pel + Vector((-0.22, 0, 0.05)), 0.024),
                   (pel + Vector((-0.38, 0, 0.14)), 0.02), (pel + Vector((-0.48, 0, 0.26)), 0.016)]
        cad.append(rab)
        return cad, cab, (1.0, 0.15 if not pulo else 0.3)
    # sentado (4, 5, 7)
    pel = Vector((-0.06, 0, 0.11)); pei = Vector((-0.01, 0, 0.33)); pes = Vector((0.02, 0, 0.42))
    cab = Vector((0.04, 0, 0.5))
    cad = [[(pel, 0.09), ((pel + pei) / 2, 0.095), (pei, 0.085), (pes, 0.05)]]
    for lado in (-1, 1):
        y = lado * 0.075
        qua = Vector((pel.x, y, pel.z)); pe = Vector((0.15, y, 0.025))
        joe = ik(qua, pe, P1, P2, 1)
        cad.append([(qua, 0.06), (joe, 0.042), (pe, 0.028), (pe + Vector((0.06, 0, 0.0)), 0.022)])
        omb = Vector((pei.x, y, pei.z - 0.02))
        mao = Vector((0.15, y, 0.19))           # mão no joelho
        if q == 5 and lado == -1:
            mao = Vector((0.0, y * 0.6, 0.56))  # coçando a cabeça
        if q == 7 and lado == -1:
            mao = Vector((0.13, y * 0.5, 0.45))  # levando a comida à boca
        cot = ik(omb, mao, L1, L2, -1 if mao.z < omb.z else 1)
        cad.append([(omb, 0.045), (cot, 0.034), (mao, 0.026), (mao + Vector((0.035, 0, 0.0)), 0.02)])
    cad.append([(pel + Vector((-0.07, 0, -0.06)), 0.03), (pel + Vector((-0.24, 0, -0.08)), 0.024),
                (pel + Vector((-0.4, 0, -0.08)), 0.02), (pel + Vector((-0.5, 0, -0.03)), 0.016), (pel + Vector((-0.52, 0, 0.05)), 0.013)])
    olha = (1.0, 0.0) if q != 5 else (0.7, 0.45)
    return cad, cab, olha


quadros = []
for q in range(8):
    sc = lib.reset(1)
    lib.sky(40, 200, 1.0)
    lib.sun_dir(None, 3.2)
    sc.view_settings.exposure = -1.0   # igual aos mundos
    m_pelo = mat_pelo('pelo', PELO)
    m_cara = mat_pelo('cara', PELO_CLARO, 0.15)
    m_olho = lib.mat_simple('olho', (0.01, 0.008, 0.006), 0.2)
    cad, cab, olha = pose(q)
    corpo(cad, m_pelo)
    cabeca(cab, olha, m_pelo, m_cara, m_olho)
    if q == 7:
        lib.ico('fruta', Vector((0.15, -0.035, 0.45)), 0.028, 2, lib.mat_simple('fruta', (0.55, 0.42, 0.06), 0.5), scale=(1.4, 1, 1))
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = ORTHO
    o = bpy.data.objects.new('c', c); lib.link(o)
    o.location = (CX, -6.0, CZ); o.rotation_euler = (math.radians(90), 0, 0); sc.camera = o
    sc.render.resolution_x = RES; sc.render.resolution_y = RES
    p = '/tmp/macaco_%d.png' % q
    lib.render(p, amostras, True)
    quadros.append(Image.open(p).convert('RGBA'))
sheet = Image.new('RGBA', (RES * 8, RES))
for i, im in enumerate(quadros):
    sheet.paste(im, (i * RES, 0))
sheet.save(out)
print('ok', out)
