"""Biblioteca de cenas realistas (Blender/Cycles, tudo procedural, sem textura de terceiros).
Coordenadas do Blender: x = x do jogo, y = -z do jogo, z = y do jogo.
A câmera fica onde fica a câmera da luta (x 0, altura 1,55, 6 m na frente dos lutadores)."""
import bpy, math, random
from mathutils import Vector

CAM = (0.0, -6.0, 1.55)


def reset(seed=1):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    random.seed(seed)
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    sc.cycles.max_bounces = 6
    sc.cycles.volume_bounces = 0
    sc.cycles.transparent_max_bounces = 16
    sc.render.image_settings.file_format = 'PNG'
    return sc


# ---------------------------------------------------------------- nós
class N:
    """Atalho para montar árvores de nós."""
    def __init__(self, tree):
        self.t = tree; self.n = tree.nodes; self.l = tree.links

    def __call__(self, kind, **kw):
        nd = self.n.new(kind)
        for k, v in kw.items():
            if hasattr(nd, k):
                setattr(nd, k, v); continue
            for s in nd.inputs:
                if s.name.lower() == k.lower():
                    s.default_value = v; break
            else:
                raise AttributeError(k)
        return nd

    def link(self, a, b):
        self.l.new(a, b)

    def math(self, op, a, b=None, c=None, clamp=False):
        m = self('ShaderNodeMath', operation=op)
        m.use_clamp = clamp
        for i, v in enumerate([a, b, c]):
            if v is None:
                continue
            if isinstance(v, (int, float)):
                m.inputs[i].default_value = v
            else:
                self.link(v, m.inputs[i])
        return m.outputs[0]

    def mixc(self, fac, a, b):
        m = self('ShaderNodeMix', data_type='RGBA')
        for sock, v in ((0, fac), (6, a), (7, b)):
            if isinstance(v, (int, float)):
                m.inputs[sock].default_value = v
            elif isinstance(v, tuple):
                m.inputs[sock].default_value = v
            else:
                self.link(v, m.inputs[sock])
        return m.outputs[2]

    def ramp(self, inp, stops):
        r = self('ShaderNodeValToRGB')
        el = r.color_ramp.elements
        while len(el) < len(stops):
            el.new(0.5)
        for e, (p, c) in zip(el, stops):
            e.position = p; e.color = c if len(c) == 4 else (*c, 1)
        self.link(inp, r.inputs[0])
        return r.outputs[0]

    W = None  # com textura que repete: 4ª dimensão

    def noise(self, vec, scale, detail=8, rough=0.6, dim='3D'):
        t = self('ShaderNodeTexNoise', noise_dimensions='4D' if self.W is not None else dim)
        if self.W is not None:
            self.link(self.W, t.inputs['W'])
        t.inputs['Scale'].default_value = scale
        t.inputs['Detail'].default_value = detail
        t.inputs['Roughness'].default_value = rough
        if vec is not None:
            self.link(vec, t.inputs['Vector'])
        return t

    def voronoi(self, vec, scale, feature='F1', dist='EUCLIDEAN'):
        t = self('ShaderNodeTexVoronoi', feature=feature, distance=dist, voronoi_dimensions='4D' if self.W is not None else '3D')
        if self.W is not None:
            self.link(self.W, t.inputs['W'])
        t.inputs['Scale'].default_value = scale
        if vec is not None:
            self.link(vec, t.inputs['Vector'])
        return t


def new_mat(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n = N(nt)
    bsdf = nt.nodes['Principled BSDF']
    out = nt.nodes['Material Output']
    tc = n('ShaderNodeTexCoord')
    return m, n, bsdf, out, tc


def mat_stone(name='pedra', base=(0.34, 0.33, 0.30), moss=0.55, wet=0.0, seed=0.0, moss_col=(0.07, 0.10, 0.025), dark=1.0, juntas=0.0):
    """Pedra velha: cor manchada em várias escalas, poucas rachaduras finas, escorridos de umidade,
    musgo em manchas (mais no alto e perto do chão) e relevo forte."""
    m, n, b, out, tc = new_mat(name)
    obj = tc.outputs['Object']
    v = n('ShaderNodeVectorMath', operation='ADD'); n.link(obj, v.inputs[0]); v.inputs[1].default_value = (seed, seed * 1.7, seed * 0.3)
    p = v.outputs[0]
    wpos = tc.outputs['Generated']
    geo = n('ShaderNodeNewGeometry')
    big = n.noise(p, 0.9, 6, 0.6)
    midn = n.noise(p, 4.0, 8, 0.65)
    fine = n.noise(p, 22.0, 10, 0.75)
    base = tuple(x * dark for x in base)
    col = n.ramp(big.outputs['Fac'], [(0.25, tuple(x * 0.55 for x in base)), (0.5, base), (0.78, tuple(min(1, x * 1.35) for x in base))])
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', midn.outputs['Fac'], 0.3), 0.8, clamp=True), col, tuple(x * 0.6 for x in base) + (1,))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', fine.outputs['Fac'], 0.4), 1.2, clamp=True), col, tuple(min(1, x * 1.3) for x in base) + (1,))
    # rachaduras finas, só em parte da pedra
    vor = n.voronoi(p, 1.6, 'DISTANCE_TO_EDGE')
    cm = n.noise(p, 1.3, 3, 0.5)
    crack = n.math('MULTIPLY', n.math('LESS_THAN', vor.outputs['Distance'], 0.007), n.math('GREATER_THAN', cm.outputs['Fac'], 0.52))
    col = n.mixc(n.math('MULTIPLY', crack, 0.85), col, (0.02, 0.02, 0.018, 1))
    if juntas:
        # fraturas horizontais das colunas de basalto (a cada 'juntas' metros, deslocadas por coluna)
        oi = n('ShaderNodeObjectInfo')
        pzz = n('ShaderNodeSeparateXYZ'); n.link(obj, pzz.inputs[0])
        zz = n.math('ADD', n.math('DIVIDE', pzz.outputs['Z'], juntas), n.math('MULTIPLY', oi.outputs['Random'], 7.0))
        wob = n.noise(p, 2.0, 2, 0.5)
        zz = n.math('ADD', zz, n.math('MULTIPLY', wob.outputs['Fac'], 0.3))
        fz = n.math('FRACT', zz)
        jl = n.math('LESS_THAN', n.math('MINIMUM', fz, n.math('SUBTRACT', 1.0, fz)), 0.035)
        crack = n.math('MAXIMUM', crack, jl)
        col = n.mixc(n.math('MULTIPLY', jl, 0.9), col, (0.01, 0.01, 0.01, 1))
    # escorridos escuros de umidade
    stv = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, stv.inputs[0]); stv.inputs[1].default_value = (6.0, 6.0, 0.25)
    stn = n.noise(stv.outputs[0], 1.4, 6, 0.6)
    streak = n.math('MULTIPLY', n.math('SUBTRACT', stn.outputs['Fac'], 0.47), 2.5, clamp=True)
    col = n.mixc(n.math('MULTIPLY', streak, 0.7), col, (0.03, 0.033, 0.022, 1))
    # musgo em manchas: em cima, perto do chão e nas frestas
    nz = n('ShaderNodeSeparateXYZ'); n.link(geo.outputs['Normal'], nz.inputs[0])
    pz = n('ShaderNodeSeparateXYZ'); n.link(geo.outputs['Position'], pz.inputs[0])
    up = n.math('MULTIPLY', n.math('ADD', nz.outputs['Z'], 0.2), 1.0, clamp=True)
    low = n.math('SUBTRACT', 1.0, n.math('MULTIPLY', pz.outputs['Z'], 0.45, clamp=True))
    mn = n.noise(p, 1.8, 8, 0.7)
    patch = n.math('MULTIPLY', n.math('SUBTRACT', mn.outputs['Fac'], 0.47), 5.0, clamp=True)
    where = n.math('MAXIMUM', n.math('MAXIMUM', up, n.math('MULTIPLY', low, 0.8)), n.math('MULTIPLY', streak, 0.6))
    mm = n.math('MULTIPLY', n.math('MULTIPLY', patch, where), moss * 2.4, clamp=True)
    mt = n.noise(p, 60.0, 6, 0.75)
    edge = n.math('MULTIPLY', n.math('SUBTRACT', mt.outputs['Fac'], 0.3), 2.5, clamp=True)
    mm = n.math('MULTIPLY', mm, n.math('ADD', n.math('MULTIPLY', edge, 0.6), 0.4))
    mcol = n.ramp(mt.outputs['Fac'], [(0.3, tuple(x * 0.45 for x in moss_col)), (0.55, moss_col), (0.8, tuple(min(1, x * 1.9) for x in moss_col))])
    col = n.mixc(mm, col, mcol)
    n.link(col, b.inputs['Base Color'])
    n.link(n.math('ADD', n.math('SUBTRACT', 0.85, wet * 0.45), n.math('MULTIPLY', mm, 0.1)), b.inputs['Roughness'])
    b.inputs['Specular IOR Level'].default_value = 0.35
    bump = n('ShaderNodeBump', strength=0.9, distance=0.08)
    h = n.math('ADD', n.math('MULTIPLY', midn.outputs['Fac'], 0.5), n.math('MULTIPLY', fine.outputs['Fac'], 0.25))
    h = n.math('SUBTRACT', h, n.math('MULTIPLY', crack, 0.4))
    h = n.math('ADD', h, n.math('MULTIPLY', mm, n.math('MULTIPLY', mt.outputs['Fac'], 0.5)))
    n.link(h, bump.inputs['Height'])
    n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_ground(name='chao', stone=(0.30, 0.29, 0.26), mud=(0.13, 0.10, 0.07), moss=(0.09, 0.14, 0.04), puddles=0.45, cobble=1.0, scale=1.0, moss_amt=0.5, tile=None):
    """Chão de pedra molhada: lajes irregulares, lama e musgo nas juntas, poças que refletem.
    tile=S: coordenadas num toro (4D) a partir do UV, para a textura repetir sem emenda a cada S metros."""
    m, n, b, out, tc = new_mat(name)
    p = tc.outputs['Object']
    if tile:
        R = tile / (2 * math.pi)
        sxy = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['UV'], sxy.inputs[0])
        au = n.math('MULTIPLY', sxy.outputs['X'], 2 * math.pi); av = n.math('MULTIPLY', sxy.outputs['Y'], 2 * math.pi)
        cmb = n('ShaderNodeCombineXYZ')
        n.link(n.math('MULTIPLY', n.math('COSINE', au), R), cmb.inputs[0])
        n.link(n.math('MULTIPLY', n.math('SINE', au), R), cmb.inputs[1])
        n.link(n.math('MULTIPLY', n.math('COSINE', av), R), cmb.inputs[2])
        n.W = n.math('MULTIPLY', n.math('SINE', av), R)
        p = cmb.outputs[0]
    sc = n('ShaderNodeVectorMath', operation='SCALE'); n.link(p, sc.inputs[0]); sc.inputs['Scale'].default_value = scale
    p = sc.outputs[0]
    warp = n.noise(p, 0.8, 3, 0.5)
    wv = n('ShaderNodeVectorMath', operation='ADD'); n.link(p, wv.inputs[0])
    wsc = n('ShaderNodeVectorMath', operation='SCALE'); n.link(warp.outputs['Color'], wsc.inputs[0]); wsc.inputs['Scale'].default_value = 0.35
    n.link(wsc.outputs[0], wv.inputs[1])
    pw = wv.outputs[0]
    vor = n.voronoi(pw, 1.3 * cobble, 'DISTANCE_TO_EDGE')
    vorc = n.voronoi(pw, 1.3 * cobble, 'F1')
    jn = n.noise(p, 2.0, 4, 0.5)
    jwid = n.math('MULTIPLY_ADD', jn.outputs['Fac'], 14.0, 3.0)
    joint = n.math('SUBTRACT', 1.0, n.math('MULTIPLY', vor.outputs['Distance'], jwid, clamp=True))
    fine = n.noise(p, 14.0, 10, 0.7)
    mid = n.noise(p, 3.0, 8, 0.6)
    tint = n('ShaderNodeSeparateColor'); n.link(vorc.outputs['Color'], tint.inputs[0])
    sv = n.math('MULTIPLY_ADD', tint.outputs['Red'], 0.5, 0.75)
    scol = n.mixc(n.math('MULTIPLY', mid.outputs['Fac'], 0.8), (*[x * 0.75 for x in stone], 1), (*[min(1, x * 1.2) for x in stone], 1))
    scol2 = n('ShaderNodeMix', data_type='RGBA', blend_type='MULTIPLY'); scol2.inputs[0].default_value = 1.0
    n.link(scol, scol2.inputs[6]); cv = n('ShaderNodeCombineColor'); n.link(sv, cv.inputs[0]); n.link(sv, cv.inputs[1]); n.link(sv, cv.inputs[2]); n.link(cv.outputs[0], scol2.inputs[7])
    col = scol2.outputs[2]
    col = n.mixc(n.math('MULTIPLY', fine.outputs['Fac'], 0.55), col, (0.07, 0.065, 0.055, 1))
    grain = n.noise(p, 70.0, 4, 0.8)
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', grain.outputs['Fac'], 0.35), 0.9, clamp=True), col, (*[x * 0.55 for x in stone], 1))
    hue = n.noise(p, 0.6, 3, 0.5)
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', hue.outputs['Fac'], 0.45), 1.5, clamp=True), col, (stone[0] * 1.15, stone[1] * 0.95, stone[2] * 0.75, 1))
    # líquen claro em pintinhas
    lv = n.voronoi(p, 9.0, 'F1'); ln = n.noise(p, 2.5, 4, 0.5)
    lich = n.math('MULTIPLY', n.math('LESS_THAN', lv.outputs['Distance'], 0.12), n.math('GREATER_THAN', ln.outputs['Fac'], 0.56))
    col = n.mixc(n.math('MULTIPLY', lich, 0.18), col, (0.30, 0.30, 0.24, 1))
    jw = n.math('POWER', joint, 1.5)
    col = n.mixc(jw, col, (*mud, 1))
    mn = n.noise(p, 1.1, 6, 0.6)
    patch = n.math('MULTIPLY', n.math('SUBTRACT', mn.outputs['Fac'], 0.5), 5.0, clamp=True)
    mt = n.noise(p, 45.0, 5, 0.7)
    speck = n.math('MULTIPLY', n.math('SUBTRACT', mt.outputs['Fac'], 0.35), 3.0, clamp=True)
    mossm = n.math('MULTIPLY', n.math('MULTIPLY', n.math('ADD', n.math('MULTIPLY', joint, n.math('MULTIPLY', patch, 1.2)), n.math('MULTIPLY', patch, 0.5)), speck), moss_amt * 1.4, clamp=True)
    col = n.mixc(mossm, col, n.mixc(mt.outputs['Fac'], (*[x * 0.45 for x in moss], 1), (*[min(1, x * 1.3) for x in moss], 1)))
    # poças
    pn = n.noise(p, 0.35, 4, 0.5)
    pud = n.math('MULTIPLY', n.math('SUBTRACT', n.math('SUBTRACT', pn.outputs['Fac'], n.math('MULTIPLY', joint, -0.08)), 1.0 - puddles * 0.75), 25.0, clamp=True)
    pud = n.math('MAXIMUM', pud, n.math('MULTIPLY', joint, 0.6))
    wetc = n('ShaderNodeMix', data_type='RGBA', blend_type='MULTIPLY'); wetc.inputs[0].default_value = 1.0
    n.link(col, wetc.inputs[6]); wetc.inputs[7].default_value = (0.55, 0.55, 0.55, 1)
    col = n.mixc(pud, col, wetc.outputs[2])
    n.link(col, b.inputs['Base Color'])
    rough = n.math('ADD', n.math('MULTIPLY', n.math('SUBTRACT', 1.0, pud), 0.75), 0.06)
    rough = n.math('ADD', rough, n.math('MULTIPLY', mossm, 0.25))
    n.link(rough, b.inputs['Roughness'])
    n.link(n.math('ADD', n.math('MULTIPLY', pud, 0.7), 0.25), b.inputs['Specular IOR Level'])
    bump = n('ShaderNodeBump', strength=0.7, distance=0.04)
    h = n.math('SUBTRACT', n.math('ADD', n.math('MULTIPLY', mid.outputs['Fac'], 0.3), n.math('MULTIPLY', fine.outputs['Fac'], 0.25)), n.math('MULTIPLY', joint, 0.6))
    h = n.math('MULTIPLY', h, n.math('SUBTRACT', 1.0, n.math('MULTIPLY', pud, 0.95)))
    n.link(h, bump.inputs['Height'])
    n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_leaf(name='folha', col=(0.06, 0.16, 0.03), var=0.5):
    m, n, b, out, tc = new_mat(name)
    info = n('ShaderNodeObjectInfo')
    r = n.ramp(info.outputs['Random'], [(0.0, tuple(x * (1 - var * 0.5) for x in col)), (0.5, col), (1.0, (min(1, col[0] * 1.6 + 0.03), min(1, col[1] * 1.5), col[2] * 1.2))])
    n.link(r, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.5
    # folha deixa passar luz
    tr = n('ShaderNodeBsdfTranslucent'); n.link(r, tr.inputs['Color'])
    mix = n('ShaderNodeMixShader'); mix.inputs[0].default_value = 0.35
    n.link(b.outputs[0], mix.inputs[1]); n.link(tr.outputs[0], mix.inputs[2])
    n.link(mix.outputs[0], out.inputs['Surface'])
    return m


def mat_bark(name='casca', col=(0.16, 0.13, 0.10)):
    m, n, b, out, tc = new_mat(name)
    p = tc.outputs['Object']
    st = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, st.inputs[0]); st.inputs[1].default_value = (6, 6, 0.8)
    nn = n.noise(st.outputs[0], 3.0, 8, 0.6)
    c = n.ramp(nn.outputs['Fac'], [(0.3, tuple(x * 0.5 for x in col)), (0.7, col)])
    mn = n.noise(p, 2.0, 5, 0.6)
    c = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', mn.outputs['Fac'], 0.4), 2.0, clamp=True), c, (0.08, 0.13, 0.04, 1))
    n.link(c, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.9
    bump = n('ShaderNodeBump', strength=0.8, distance=0.05); n.link(nn.outputs['Fac'], bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_simple(name, col, rough=0.6, emit=None, alpha=None):
    m, n, b, out, tc = new_mat(name)
    b.inputs['Base Color'].default_value = (*col, 1)
    b.inputs['Roughness'].default_value = rough
    if emit:
        b.inputs['Emission Color'].default_value = (*emit[0], 1)
        b.inputs['Emission Strength'].default_value = emit[1]
    if alpha is not None:
        b.inputs['Alpha'].default_value = alpha
    return m


# ---------------------------------------------------------------- objetos
def link(obj, coll=None):
    (coll or bpy.context.scene.collection).objects.link(obj)
    return obj


def collection(name):
    c = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(c)
    return c


def mesh_obj(name, verts, faces, coll=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new(name, me)
    return link(o, coll)


def cube(name, loc, size, rot=(0, 0, 0), mat=None, coll=None, bevel=0.06, sub=0, disp=0.0, disp_scale=1.5):
    me = bpy.data.meshes.new(name)
    sx, sy, sz = size
    v = [(x * sx / 2, y * sy / 2, z * sz / 2) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    me.from_pydata(v, [], f)
    o = bpy.data.objects.new(name, me)
    link(o, coll)
    o.location = loc; o.rotation_euler = rot
    if bevel:
        bm = o.modifiers.new('bev', 'BEVEL'); bm.width = bevel; bm.segments = 2
    if sub:
        s = o.modifiers.new('sub', 'SUBSURF'); s.levels = sub; s.render_levels = sub; s.subdivision_type = 'SIMPLE'
    if disp:
        tex = bpy.data.textures.new(name + '_t', 'CLOUDS'); tex.noise_scale = disp_scale; tex.noise_depth = 3
        d = o.modifiers.new('disp', 'DISPLACE'); d.texture = tex; d.strength = disp; d.texture_coords = 'GLOBAL'; d.mid_level = 0.5
    if mat:
        o.data.materials.append(mat)
    return o


def cylinder(name, loc, r1, r2, h, seg=16, mat=None, coll=None, rot=(0, 0, 0)):
    me = bpy.data.meshes.new(name)
    v = []
    for k, (r, z) in enumerate(((r1, 0), (r2, h))):
        for i in range(seg):
            a = 2 * math.pi * i / seg
            v.append((math.cos(a) * r, math.sin(a) * r, z))
    f = [(i, (i + 1) % seg, seg + (i + 1) % seg, seg + i) for i in range(seg)]
    f.append(tuple(range(seg - 1, -1, -1))); f.append(tuple(range(seg, 2 * seg)))
    me.from_pydata(v, [], f)
    o = bpy.data.objects.new(name, me); link(o, coll)
    o.location = loc; o.rotation_euler = rot
    if mat:
        o.data.materials.append(mat)
    return o


def leaf_mesh(name='folha_m', w=0.18, l=0.42, bend=0.08, coll=None, shape='oval'):
    """Folha simples em leque (malha, sem textura de transparência)."""
    v = [(0, 0, 0)]
    seg = 7
    for i in range(1, seg + 1):
        t = i / seg
        if shape == 'oval':
            ww = w * math.sin(math.pi * min(1, t * 1.05)) * 0.5
        else:  # folha comprida de palmeira/samambaia
            ww = w * (1 - t) * 0.5
        z = -bend * t * t
        v.append((-ww, l * t, z)); v.append((ww, l * t, z))
    f = [(0, 2, 1)]
    for i in range(seg - 1):
        a = 1 + i * 2
        f.append((a, a + 1, a + 3, a + 2))
    o = mesh_obj(name, v, f, coll)
    return o


def scatter_on(emitter, inst, count, size=1.0, size_rand=0.5, seed=0, rot_rand=1.0, hide_emitter=True, normal_align=True):
    ps = emitter.modifiers.new('ps', 'PARTICLE_SYSTEM')
    s = ps.particle_system.settings
    ps.particle_system.seed = seed
    s.type = 'HAIR'; s.count = count; s.hair_length = 1.0
    s.render_type = 'OBJECT'; s.instance_object = inst
    s.particle_size = size; s.size_random = size_rand
    s.use_advanced_hair = True
    s.use_rotations = True; s.rotation_mode = 'NOR' if normal_align else 'GLOB_Z'
    s.rotation_factor_random = rot_rand; s.phase_factor_random = 2.0
    s.emit_from = 'FACE'; s.use_emit_random = True; s.use_even_distribution = True
    emitter.show_instancer_for_render = not hide_emitter
    return s


def ico(name, loc, r, sub=2, mat=None, coll=None, scale=(1, 1, 1)):
    import bmesh
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); link(o, coll)
    o.location = loc; o.scale = scale
    if mat:
        o.data.materials.append(mat)
    return o


def rock(name, loc, size, mat, coll=None, seed=0, rot=None, rough=0.35):
    o = ico(name, loc, 1.0, 3, mat, coll)
    o.scale = size
    o.rotation_euler = rot or (random.uniform(0, 3), random.uniform(0, 3), random.uniform(0, 3))
    tex = bpy.data.textures.new(name + '_t', 'VORONOI'); tex.noise_scale = 0.7; tex.distance_metric = 'DISTANCE'
    d = o.modifiers.new('d', 'DISPLACE'); d.texture = tex; d.strength = rough; d.texture_coords = 'OBJECT'
    tex2 = bpy.data.textures.new(name + '_t2', 'CLOUDS'); tex2.noise_scale = 0.35
    d2 = o.modifiers.new('d2', 'DISPLACE'); d2.texture = tex2; d2.strength = rough * 0.4
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def tree(name, x, y, h, rng, leaf_m, bark_m, coll=None, crown=1.0, leaf_count=900, leaf_size=1.0, z0=0.0):
    """Árvore de floresta: tronco, alguns galhos e copa feita de milhares de folhas de verdade."""
    tr = cylinder(name + '_tronco', (x, y, z0 - 0.5), 0.35 * h / 14 + 0.12, 0.12 * h / 14 + 0.05, h + 0.5, 12, bark_m, coll,
                  rot=(rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), 0))
    for p in tr.data.polygons:
        p.use_smooth = True
    blobs = []
    nb = rng.randint(4, 7)
    for i in range(nb):
        a = rng.uniform(0, 2 * math.pi)
        rr = rng.uniform(0.2, 1.0) * h * 0.24 * crown
        bz = z0 + h * rng.uniform(0.62, 1.0)
        c = (x + math.cos(a) * rr, y + math.sin(a) * rr * 0.7, bz)
        br = cylinder(name + '_galho%d' % i, (x, y, z0 + h * 0.6), 0.09 * h / 14 + 0.03, 0.03, Vector(c).__sub__(Vector((x, y, z0 + h * 0.6))).length, 6, bark_m, coll)
        dvec = Vector(c) - Vector((x, y, z0 + h * 0.6))
        br.rotation_euler = dvec.to_track_quat('Z', 'Y').to_euler()
        e = ico(name + '_copa%d' % i, c, 1.0, 2, None, coll, scale=(h * 0.2 * crown * rng.uniform(0.8, 1.3), h * 0.2 * crown * rng.uniform(0.8, 1.3), h * 0.12 * crown * rng.uniform(0.8, 1.2)))
        s = scatter_on(e, leaf_m, leaf_count, size=leaf_size * (h / 14) ** 0.5 * 2.2, size_rand=0.5, seed=rng.randint(0, 9999))
        blobs.append(e)
    return tr, blobs


def vine(name, start, length, rng, mat, coll=None, sway=0.4):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'
    sp = cu.splines.new('POLY'); npt = 8
    sp.points.add(npt - 1)
    x, y, z = start
    for i in range(npt):
        t = i / (npt - 1)
        sp.points[i].co = (x + math.sin(t * 3 + rng.random()) * sway * t, y + rng.uniform(-0.1, 0.1), z - length * t, 1)
    cu.bevel_depth = 0.025; cu.bevel_resolution = 1
    o = bpy.data.objects.new(name, cu); link(o, coll)
    o.data.materials.append(mat)
    return o


# ---------------------------------------------------------------- céu e luz
def sky(sun_elev=35, sun_rot=200, strength=1.0, air=1.0, dust=1.0, ozone=1.0, haze=None, haze_col=(0.8, 0.85, 0.9)):
    sc = bpy.context.scene
    w = bpy.data.worlds.new('mundo'); sc.world = w; w.use_nodes = True
    nt = w.node_tree; n = N(nt)
    sk = n('ShaderNodeTexSky', sky_type='MULTIPLE_SCATTERING')
    sk.sun_elevation = math.radians(sun_elev); sk.sun_rotation = math.radians(sun_rot)
    sk.sun_disc = False; sk.air_density = air; sk.aerosol_density = dust; sk.ozone_density = ozone
    bg = nt.nodes['Background']; bg.inputs['Strength'].default_value = strength
    n.link(sk.outputs[0], bg.inputs[0])
    if haze:
        vs = n('ShaderNodeVolumePrincipled'); vs.inputs['Density'].default_value = haze; vs.inputs['Color'].default_value = (*haze_col, 1)
        vs.inputs['Anisotropy'].default_value = 0.6
        n.link(vs.outputs[0], nt.nodes['World Output'].inputs['Volume'])
    return w


def sun_light(elev, rot, energy=4.0, col=(1.0, 0.95, 0.85), angle=1.5):
    d = bpy.data.lights.new('sol', 'SUN'); d.energy = energy; d.color = col; d.angle = math.radians(angle)
    o = bpy.data.objects.new('sol', d); link(o)
    # mesma direção do sol do céu
    o.rotation_euler = (math.radians(90 - elev), 0, math.radians(rot) + math.pi / 2)
    return o


def camera_for_plane(dist_y, width, height, center_z, res_x, res_y, cam=CAM, name='cam'):
    """Câmera que projeta exatamente sobre o quadro do jogo (plano a dist_y metros, largura width, centro em altura center_z)."""
    sc = bpy.context.scene
    c = bpy.data.cameras.new(name)
    d = dist_y - cam[1]
    c.sensor_fit = 'HORIZONTAL'; c.sensor_width = 36.0
    hfov = 2 * math.atan(width / 2 / d)
    c.angle = hfov
    c.shift_x = 0.0
    c.shift_y = (center_z - cam[2]) / width
    c.clip_end = 2000
    o = bpy.data.objects.new(name, c); link(o)
    o.location = cam; o.rotation_euler = (math.pi / 2, 0, 0)
    sc.camera = o
    sc.render.resolution_x = res_x; sc.render.resolution_y = res_y; sc.render.resolution_percentage = 100
    return o


def render(path, samples=64, transparent=False, pct=100):
    sc = bpy.context.scene
    sc.cycles.samples = samples
    sc.render.film_transparent = transparent
    sc.render.resolution_percentage = pct
    sc.render.image_settings.color_mode = 'RGBA' if transparent else 'RGB'
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


SUN_DIR = Vector((0.627, 0.527, -0.574)).normalized()   # luz vem da frente-esquerda (igual ao sol do jogo)


def sun_dir(d=None, energy=4.0, col=(1.0, 0.95, 0.85), angle=1.5):
    d = Vector(d or SUN_DIR).normalized()
    L = bpy.data.lights.new('sol', 'SUN'); L.energy = energy; L.color = col; L.angle = math.radians(angle)
    o = bpy.data.objects.new('sol', L); link(o)
    o.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    return o


def sun_angles(d=None):
    d = -Vector(d or SUN_DIR).normalized()
    elev = math.degrees(math.asin(d.z))
    rot = math.degrees(math.atan2(d.x, d.y))
    return elev, rot
