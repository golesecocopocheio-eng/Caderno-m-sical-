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


# ---------------------------------------------------------------- mais peças (mundos 3 a 36)
def _tile_coords(n, tc, tile):
    """Coordenadas num toro (4D) a partir do UV, para a textura repetir sem emenda a cada 'tile' metros."""
    if not tile:
        return tc.outputs['Object']
    R = tile / (2 * math.pi)
    sxy = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['UV'], sxy.inputs[0])
    au = n.math('MULTIPLY', sxy.outputs['X'], 2 * math.pi); av = n.math('MULTIPLY', sxy.outputs['Y'], 2 * math.pi)
    cmb = n('ShaderNodeCombineXYZ')
    n.link(n.math('MULTIPLY', n.math('COSINE', au), R), cmb.inputs[0])
    n.link(n.math('MULTIPLY', n.math('SINE', au), R), cmb.inputs[1])
    n.link(n.math('MULTIPLY', n.math('COSINE', av), R), cmb.inputs[2])
    n.W = n.math('MULTIPLY', n.math('SINE', av), R)
    return cmb.outputs[0]


def mat_terra(name='terra', base=(0.12, 0.09, 0.06), base2=(0.07, 0.05, 0.035), wet=0.4, folhas=0.5, folha_col=(0.16, 0.09, 0.03),
              pedrinhas=0.3, grama=0.0, grama_col=(0.08, 0.12, 0.03), tile=None, poca=0.0, scale=1.0, rough=0.85):
    """Chão de terra: lama/areia/cascalho com folhas caídas, pedrinhas, tufos de grama e poças. Serve para quase todo mundo."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile)
    if scale != 1.0:
        sv = n('ShaderNodeVectorMath', operation='SCALE'); n.link(p, sv.inputs[0]); sv.inputs['Scale'].default_value = scale; p = sv.outputs[0]
    big = n.noise(p, 0.5, 6, 0.6)
    mid = n.noise(p, 3.0, 8, 0.65)
    fine = n.noise(p, 25.0, 6, 0.7)
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', big.outputs['Fac'], 0.3), 2.0, clamp=True), (*base2, 1), (*base, 1))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', mid.outputs['Fac'], 0.4), 1.2, clamp=True), col, (*[x * 0.7 for x in base2], 1))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', fine.outputs['Fac'], 0.35), 1.0, clamp=True), col, (*[min(1, x * 1.35) for x in base], 1))
    h = n.math('ADD', n.math('MULTIPLY', mid.outputs['Fac'], 0.4), n.math('MULTIPLY', fine.outputs['Fac'], 0.3))
    rgh = n.math('ADD', rough, 0.0)
    if pedrinhas:
        pv = n.voronoi(p, 14.0, 'F1')
        pm = n.math('MULTIPLY', n.math('LESS_THAN', pv.outputs['Distance'], 0.32 * pedrinhas), n.math('GREATER_THAN', mid.outputs['Fac'], 0.42))
        pc = n('ShaderNodeSeparateColor'); n.link(pv.outputs['Color'], pc.inputs[0])
        pcol = n.mixc(pc.outputs['Red'], (0.18, 0.17, 0.15, 1), (0.36, 0.34, 0.3, 1))
        col = n.mixc(pm, col, pcol)
        h = n.math('ADD', h, n.math('MULTIPLY', pm, n.math('MULTIPLY', n.math('SUBTRACT', 0.32, pv.outputs['Distance']), 3.0)))
    if folhas:
        fv = n.voronoi(p, 7.0, 'F1')
        fd = n('ShaderNodeSeparateColor'); n.link(fv.outputs['Color'], fd.inputs[0])
        fm = n.math('MULTIPLY', n.math('LESS_THAN', fv.outputs['Distance'], 0.3), n.math('LESS_THAN', fd.outputs['Green'], folhas * 0.8))
        fcol = n.mixc(fd.outputs['Blue'], (*[x * 0.55 for x in folha_col], 1), (*[min(1, x * 1.4) for x in folha_col], 1))
        col = n.mixc(fm, col, fcol)
        h = n.math('ADD', h, n.math('MULTIPLY', fm, 0.15))
    if grama:
        gn = n.noise(p, 1.3, 5, 0.6)
        gt = n.noise(p, 90.0, 3, 0.7)
        gm = n.math('MULTIPLY', n.math('MULTIPLY', n.math('SUBTRACT', gn.outputs['Fac'], 0.55 - grama * 0.3), 4.0, clamp=True), n.math('GREATER_THAN', gt.outputs['Fac'], 0.45))
        col = n.mixc(gm, col, n.mixc(gt.outputs['Fac'], (*[x * 0.5 for x in grama_col], 1), (*[min(1, x * 1.5) for x in grama_col], 1)))
        h = n.math('ADD', h, n.math('MULTIPLY', gm, 0.2))
    pud = None
    if poca:
        pn = n.noise(p, 0.35, 4, 0.5)
        pud = n.math('MULTIPLY', n.math('SUBTRACT', pn.outputs['Fac'], 1.0 - poca * 0.7), 20.0, clamp=True)
        wc = n('ShaderNodeMix', data_type='RGBA', blend_type='MULTIPLY'); wc.inputs[0].default_value = 1.0
        n.link(col, wc.inputs[6]); wc.inputs[7].default_value = (0.45, 0.45, 0.45, 1)
        col = n.mixc(pud, col, wc.outputs[2])
        h = n.math('MULTIPLY', h, n.math('SUBTRACT', 1.0, n.math('MULTIPLY', pud, 0.95)))
    wetv = n.math('MULTIPLY', n.math('SUBTRACT', 1.0, mid.outputs['Fac']), wet)
    rgh = n.math('SUBTRACT', rough, n.math('MULTIPLY', wetv, 0.6))
    if pud is not None:
        rgh = n.math('MINIMUM', rgh, n.math('SUBTRACT', 1.0, n.math('MULTIPLY', pud, 0.95)))
    n.link(col, b.inputs['Base Color'])
    n.link(n.math('MAXIMUM', rgh, 0.04), b.inputs['Roughness'])
    b.inputs['Specular IOR Level'].default_value = 0.3
    bump = n('ShaderNodeBump', strength=0.7, distance=0.04); n.link(h, bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_tabuas(name='tabuas', base=(0.18, 0.12, 0.07), largura=0.22, tile=None, gasto=0.5, wet=0.3):
    """Madeira de tábuas (píer, ponte, palafita)."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile) if tile else tc.outputs['Object']
    sep = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['UV'] if tile else tc.outputs['Object'], sep.inputs[0])
    eixo = sep.outputs['Y']
    if tile:
        eixo = n.math('MULTIPLY', sep.outputs['Y'], tile)
    k = n.math('DIVIDE', eixo, largura)
    fr = n.math('FRACT', k)
    gap = n.math('LESS_THAN', fr, 0.05)
    tabua = n.math('FLOOR', k)
    rnd = n('ShaderNodeTexWhiteNoise', noise_dimensions='1D'); n.link(tabua, rnd.inputs['W'])
    st = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, st.inputs[0]); st.inputs[1].default_value = (0.15, 8.0, 8.0)
    veio = n.noise(st.outputs[0], 3.0, 6, 0.6)
    col = n.mixc(veio.outputs['Fac'], (*[x * 0.55 for x in base], 1), (*base, 1))
    col = n.mixc(n.math('MULTIPLY', rnd.outputs['Value'], 0.6), col, (*[x * 0.7 for x in base], 1))
    gn = n.noise(p, 1.5, 4, 0.5)
    col = n.mixc(n.math('MULTIPLY', gn.outputs['Fac'], gasto), col, (0.25, 0.24, 0.22, 1))
    col = n.mixc(gap, col, (0.02, 0.015, 0.01, 1))
    n.link(col, b.inputs['Base Color'])
    n.link(n.math('SUBTRACT', 0.75, n.math('MULTIPLY', gn.outputs['Fac'], wet)), b.inputs['Roughness'])
    bump = n('ShaderNodeBump', strength=0.5, distance=0.03)
    n.link(n.math('SUBTRACT', n.math('MULTIPLY', veio.outputs['Fac'], 0.3), n.math('MULTIPLY', gap, 0.6)), bump.inputs['Height'])
    n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_agua(name='agua', cor=(0.01, 0.025, 0.03), ondas=1.0, escala=0.6, rough=0.05, espuma=0.0):
    """Água (lago, mar, pântano): escura, lisa e com ondinhas que refletem o céu."""
    m, n, b, out, tc = new_mat(name)
    p = tc.outputs['Object']
    b.inputs['Base Color'].default_value = (*cor, 1)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Specular IOR Level'].default_value = 0.6
    w1 = n.noise(p, escala, 6, 0.55)
    st = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, st.inputs[0]); st.inputs[1].default_value = (1.0, 3.0, 1.0)
    w2 = n.noise(st.outputs[0], escala * 3, 4, 0.5)
    h = n.math('ADD', w1.outputs['Fac'], n.math('MULTIPLY', w2.outputs['Fac'], 0.5))
    if espuma:
        fm = n.math('MULTIPLY', n.math('SUBTRACT', w2.outputs['Fac'], 0.68 - espuma * 0.15), 6.0, clamp=True)
        n.link(n.mixc(fm, (*cor, 1), (0.85, 0.88, 0.9, 1)), b.inputs['Base Color'])
        n.link(n.math('ADD', rough, n.math('MULTIPLY', fm, 0.7)), b.inputs['Roughness'])
    bump = n('ShaderNodeBump', strength=0.35 * ondas, distance=0.1); n.link(h, bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_emissivo(name, cor, forca=5.0):
    m, n, b, out, tc = new_mat(name)
    em = n('ShaderNodeEmission'); em.inputs['Color'].default_value = (*cor, 1); em.inputs['Strength'].default_value = forca
    n.link(em.outputs[0], out.inputs['Surface'])
    return m


def mat_volume(name, cor=(0.8, 0.85, 0.85), dens=0.005, altura=30.0, base=-18.0, ruido=0.0, aniso=0.5, emis=None):
    """Névoa (fica mais fina para cima). ruido > 0 deixa em flocos."""
    m, n, b, out, tc = new_mat(name)
    m.node_tree.nodes.remove(b)
    vs = n('ShaderNodeVolumePrincipled'); vs.inputs['Color'].default_value = (*cor, 1); vs.inputs['Anisotropy'].default_value = aniso
    sep = n('ShaderNodeSeparateXYZ'); geo = n('ShaderNodeNewGeometry'); n.link(geo.outputs['Position'], sep.inputs[0])
    d = n.math('MULTIPLY', n.math('SUBTRACT', 1.0, n.math('MULTIPLY', n.math('SUBTRACT', sep.outputs['Z'], base), 1.0 / altura, clamp=True)), dens)
    if ruido:
        nn = n.noise(geo.outputs['Position'], ruido, 3, 0.5)
        d = n.math('MULTIPLY', d, n.math('MULTIPLY_ADD', nn.outputs['Fac'], 1.6, -0.2))
        d = n.math('MAXIMUM', d, 0.0)
    n.link(d, vs.inputs['Density'])
    if emis:
        vs.inputs['Emission Color'].default_value = (*emis[0], 1); vs.inputs['Emission Strength'].default_value = emis[1]
    n.link(vs.outputs[0], out.inputs['Volume'])
    return m


def nevoa(coll, cor=(0.8, 0.85, 0.85), dens=0.004, centro=(0, 260, 0), tam=(900, 440, 60), altura=30.0, ruido=0.0, aniso=0.5):
    o = cube('nevoa', (centro[0], centro[1], centro[2] + tam[2] / 2 - 18), tam, mat=None, coll=coll, bevel=0)
    o.data.materials.append(mat_volume('nevoa_m', cor, dens, altura, -18.0, ruido, aniso))
    return o


def chao(coll, mat, y0=-6, y1=900, x=400, z=0.0):
    o = mesh_obj('chao', [(-x, y0, z), (x, y0, z), (x, y1, z), (-x, y1, z)], [(0, 1, 2, 3)], coll)
    o.data.materials.append(mat)
    return o


def morros(coll, folhas, n_=8, y=(300, 460), alt=(45, 80), larg=(60, 110), seed=0, dens=26000, cor_terra=None, mat=None):
    rr = random.Random(seed)
    out = []
    for i in range(n_):
        h = ico('morro', (rr.uniform(-260, 260), rr.uniform(*y), -20), 1.0, 3, mat, coll, scale=(rr.uniform(*larg), 50, rr.uniform(*alt)))
        if folhas:
            scatter_on(h, folhas[i % len(folhas)], dens, size=11.0, size_rand=0.6, seed=seed * 10 + i)
        out.append(h)
    return out


def montanha(coll, loc, escala, mat, seed=0, sub=6, forca=0.35, neve=None):
    """Montanha de verdade: malha deformada por ruído em várias escalas (pico, cristas e vales)."""
    import bmesh
    me = bpy.data.meshes.new('mont')
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('mont', me); link(o, coll)
    o.location = loc; o.scale = escala
    for k, (tipo, sc_, st) in enumerate((('CLOUDS', 0.6, forca), ('VORONOI', 0.35, forca * 0.6), ('CLOUDS', 0.15, forca * 0.25), ('VORONOI', 0.07, forca * 0.12), ('CLOUDS', 0.03, forca * 0.05))):
        tex = bpy.data.textures.new('mt%d_%d' % (seed, k), tipo); tex.noise_scale = sc_
        if tipo == 'VORONOI':
            tex.distance_metric = 'DISTANCE'
        d = o.modifiers.new('d%d' % k, 'DISPLACE'); d.texture = tex; d.strength = st; d.texture_coords = 'OBJECT'
    for p in o.data.polygons:
        p.use_smooth = True
    if mat:
        o.data.materials.append(mat)
    return o


def mat_rocha_neve(name='rocha_neve', rocha=(0.09, 0.085, 0.08), neve=0.7, altura_neve=0.0, verde=0.0):
    """Rocha de montanha com neve por cima (pela inclinação e pela altura) e capim embaixo."""
    m, n, b, out, tc = new_mat(name)
    geo = n('ShaderNodeNewGeometry')
    p = geo.outputs['Position']
    nz = n('ShaderNodeSeparateXYZ'); n.link(geo.outputs['Normal'], nz.inputs[0])
    pz = n('ShaderNodeSeparateXYZ'); n.link(p, pz.inputs[0])
    rn = n.noise(p, 0.08, 8, 0.65)
    rf = n.noise(p, 0.6, 8, 0.7)
    col = n.mixc(rn.outputs['Fac'], (*[x * 0.6 for x in rocha], 1), (*[min(1, x * 1.6) for x in rocha], 1))
    col = n.mixc(n.math('MULTIPLY', rf.outputs['Fac'], 0.4), col, (0.03, 0.03, 0.03, 1))
    # sulcos de erosão (descendo a encosta) e camadas de rocha
    gv = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, gv.inputs[0]); gv.inputs[1].default_value = (1.0, 1.0, 0.12)
    gully = n.noise(gv.outputs[0], 0.25, 8, 0.7)
    gm = n.math('MULTIPLY', n.math('SUBTRACT', gully.outputs['Fac'], 0.45), 3.0, clamp=True)
    col = n.mixc(n.math('MULTIPLY', gm, 0.7), col, (*[x * 0.45 for x in rocha], 1))
    camada = n.math('SINE', n.math('MULTIPLY', n.math('ADD', pz.outputs['Z'], n.math('MULTIPLY', rn.outputs['Fac'], 6.0)), 1.3))
    col = n.mixc(n.math('MULTIPLY', n.math('ADD', camada, 1.0), 0.12), col, (*[min(1, x * 1.4) for x in rocha], 1))
    if verde:
        vm = n.math('MULTIPLY', n.math('MULTIPLY', n.math('SUBTRACT', nz.outputs['Z'], 0.55), 4.0, clamp=True), n.math('SUBTRACT', 1.0, n.math('MULTIPLY', n.math('SUBTRACT', pz.outputs['Z'], 5.0), 0.03, clamp=True)))
        col = n.mixc(n.math('MULTIPLY', vm, verde), col, (0.07, 0.1, 0.03, 1))
    if neve:
        sm = n.math('MULTIPLY', n.math('SUBTRACT', n.math('ADD', nz.outputs['Z'], n.math('MULTIPLY', rf.outputs['Fac'], 0.4)), 0.75 - neve * 0.35), 5.0, clamp=True)
        hm = n.math('MULTIPLY', n.math('SUBTRACT', pz.outputs['Z'], altura_neve), 0.08, clamp=True)
        sm = n.math('MULTIPLY', sm, hm)
        col = n.mixc(sm, col, (0.82, 0.85, 0.9, 1))
        n.link(n.math('SUBTRACT', 0.9, n.math('MULTIPLY', sm, 0.4)), b.inputs['Roughness'])
    n.link(col, b.inputs['Base Color'])
    if not neve:
        b.inputs['Roughness'].default_value = 0.92
    b.inputs['Specular IOR Level'].default_value = 0.25
    bump = n('ShaderNodeBump', strength=0.9, distance=0.8); n.link(n.math('ADD', n.math('ADD', rn.outputs['Fac'], n.math('MULTIPLY', rf.outputs['Fac'], 0.5)), n.math('MULTIPLY', gm, -0.6)), bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def palmeira(name, x, y, h, rng, folha_m, casca_m, coll=None, incl=0.15, z0=0.0):
    """Coqueiro: tronco curvo em gomos e folhas compridas penduradas."""
    seg = 10
    ang = rng.uniform(0, 2 * math.pi)
    px, py, pz = x, y, z0
    topo = None
    for i in range(seg):
        t = (i + 1) / seg
        dx = math.cos(ang) * incl * h / seg * (0.5 + t); dy = math.sin(ang) * incl * h / seg * (0.5 + t)
        nx, ny, nz = px + dx, py + dy, pz + h / seg
        c = cylinder(name + '_g%d' % i, (px, py, pz), 0.22 - 0.06 * t, 0.2 - 0.06 * t, Vector((dx, dy, h / seg)).length * 1.02, 10, casca_m, coll)
        c.rotation_euler = Vector((dx, dy, h / seg)).to_track_quat('Z', 'Y').to_euler()
        px, py, pz = nx, ny, nz
    for k in range(14):
        a = 2 * math.pi * k / 14 + rng.uniform(-0.15, 0.15)
        f = bpy.data.objects.new(name + '_f%d' % k, folha_m.data); link(f, coll)
        f.location = (px, py, pz)
        f.rotation_euler = (rng.uniform(-0.6, 0.1), 0, a - math.pi / 2)
        s = rng.uniform(3.2, 4.2) * h / 12
        f.scale = (s * 0.9, s, s)
    return (px, py, pz)


def folha_palmeira(name='folha_palm', mat=None, coll=None):
    """Folha de coqueiro: talo arqueado com folíolos dos dois lados."""
    v = []; f = []
    nseg = 12
    for i in range(nseg + 1):
        t = i / nseg
        y = t * 1.0; z = -0.55 * t * t + 0.12 * t
        w = 0.16 * math.sin(math.pi * min(1, t * 1.1)) + 0.02
        base = len(v)
        v += [(-w, y, z - w * 0.6), (0, y, z), (w, y, z - w * 0.6)]
        if i:
            a = base - 3
            f.append((a, a + 1, base + 1, base)); f.append((a + 1, a + 2, base + 2, base + 1))
    o = mesh_obj(name, v, f, coll)
    if mat:
        o.data.materials.append(mat)
    o.hide_render = True; o.location = (0, -500, -500)
    return o


def casa(coll, loc, w, d, h, mat_parede, mat_telhado, rng, rot=0.0, telhado='duas', janelas=None, mat_janela=None, porta=True):
    """Casa simples: paredes, telhado de duas águas ou reto, janelas e porta."""
    x, y, z = loc
    c = cube('parede', (x, y, z + h / 2), (w, d, h), (0, 0, rot), mat_parede, coll, bevel=0.04)
    if telhado == 'duas':
        rh = min(w, d) * 0.35
        v = [(-w / 2 - 0.3, -d / 2 - 0.3, 0), (w / 2 + 0.3, -d / 2 - 0.3, 0), (w / 2 + 0.3, d / 2 + 0.3, 0), (-w / 2 - 0.3, d / 2 + 0.3, 0),
             (-w / 2 - 0.3, 0, rh), (w / 2 + 0.3, 0, rh)]
        fc = [(0, 1, 5, 4), (2, 3, 4, 5), (0, 4, 3), (1, 2, 5)]
        t = mesh_obj('telhado', v, fc, coll); t.location = (x, y, z + h); t.rotation_euler = (0, 0, rot)
        t.data.materials.append(mat_telhado)
    elif telhado == 'reto':
        cube('laje', (x, y, z + h + 0.15), (w + 0.3, d + 0.3, 0.3), (0, 0, rot), mat_telhado, coll, bevel=0.03)
    if janelas and mat_janela:
        cr, sr = math.cos(rot), math.sin(rot)
        for andar in range(max(1, int(h / 3.0))):
            for k in range(max(1, int(w / 2.5))):
                if rng.random() < 0.25:
                    continue
                lx = -w / 2 + (k + 0.5) * w / max(1, int(w / 2.5))
                lz = z + 1.4 + andar * 3.0
                if porta and andar == 0 and k == int(w / 2.5) // 2:
                    continue
                ly = -d / 2 - 0.03
                cube('jan', (x + lx * cr - ly * sr, y + lx * sr + ly * cr, lz), (0.9, 0.08, 1.2), (0, 0, rot), mat_janela, coll, bevel=0)
    if porta:
        cr, sr = math.cos(rot), math.sin(rot)
        ly = -d / 2 - 0.03
        cube('porta', (x - ly * sr, y + ly * cr, z + 1.1), (1.1, 0.1, 2.2), (0, 0, rot), mat_simple('porta', (0.06, 0.04, 0.03), 0.8), coll, bevel=0)
    return c


def pessoa(coll, loc, rng, mat_roupa=None, h=1.75, braco=0.0):
    """Gente de longe (plateia): corpo simples com cabeça, braços e pernas. Fica bem a mais de 15 m."""
    x, y, z = loc
    pele = mat_simple('pele', rng.choice([(0.25, 0.14, 0.08), (0.45, 0.3, 0.2), (0.15, 0.08, 0.05), (0.55, 0.38, 0.28)]), 0.6)
    roupa = mat_roupa or mat_simple('roupa', (rng.random() * 0.5, rng.random() * 0.4, rng.random() * 0.4), 0.8)
    calca = mat_simple('calca', rng.choice([(0.05, 0.06, 0.1), (0.15, 0.12, 0.08), (0.03, 0.03, 0.03)]), 0.85)
    s = h / 1.75
    for lx in (-0.1, 0.1):
        cylinder('perna', (x + lx * s, y, z), 0.075 * s, 0.065 * s, 0.85 * s, 8, calca, coll)
    tr = ico('tronco', (x, y, z + 1.2 * s), 1.0, 2, roupa, coll, scale=(0.2 * s, 0.13 * s, 0.33 * s))
    ico('cabeca', (x, y, z + 1.63 * s), 0.11 * s, 2, pele, coll)
    for lx in (-1, 1):
        a = cylinder('braco', (x + lx * 0.22 * s, y, z + 1.42 * s), 0.05 * s, 0.045 * s, 0.6 * s, 8, roupa, coll)
        a.rotation_euler = (0, math.pi + lx * (0.15 + braco * rng.uniform(0.5, 2.6)), 0)
    return tr


def cachorro(coll, loc, rng, rot=0.0, cor=None):
    x, y, z = loc
    m = mat_simple('cao', cor or rng.choice([(0.25, 0.16, 0.08), (0.05, 0.04, 0.03), (0.4, 0.32, 0.2), (0.6, 0.55, 0.45)]), 0.8)
    cr, sr = math.cos(rot), math.sin(rot)
    def P(dx, dy, dz):
        return (x + dx * cr - dy * sr, y + dx * sr + dy * cr, z + dz)
    ico('corpo', P(0, 0, 0.45), 1.0, 2, m, coll, scale=(0.4, 0.15, 0.16)).rotation_euler = (0, 0, rot)
    ico('cab', P(0.42, 0, 0.62), 1.0, 2, m, coll, scale=(0.15, 0.1, 0.1)).rotation_euler = (0, 0, rot)
    ico('foc', P(0.56, 0, 0.58), 1.0, 2, m, coll, scale=(0.08, 0.05, 0.05)).rotation_euler = (0, 0, rot)
    for dx in (-0.28, 0.28):
        for dy in (-0.08, 0.08):
            cylinder('pata', P(dx, dy, 0), 0.035, 0.03, 0.4, 6, m, coll)
    c = cylinder('rabo', P(-0.38, 0, 0.5), 0.03, 0.015, 0.35, 6, m, coll); c.rotation_euler = (0, -0.8, rot)


def jacare(coll, loc, rot, mat, comp=3.5):
    """Jacaré meio dentro da água (corpo com escamas em crista)."""
    x, y, z = loc
    cr, sr = math.cos(rot), math.sin(rot)
    o = ico('jac', (x, y, z), 1.0, 3, mat, coll, scale=(comp * 0.5, comp * 0.11, comp * 0.06)); o.rotation_euler = (0, 0, rot)
    o2 = ico('foc', (x + cr * comp * 0.52, y + sr * comp * 0.52, z + 0.02), 1.0, 2, mat, coll, scale=(comp * 0.16, comp * 0.05, comp * 0.03)); o2.rotation_euler = (0, 0, rot)
    for k in range(9):
        t = -0.4 + k * 0.1
        cube('crista', (x + cr * comp * t, y + sr * comp * t, z + comp * 0.055), (0.12, 0.06, 0.1), (0, 0, rot), mat, coll, bevel=0.02)
    for s in (-1, 1):
        ico('olho', (x + cr * comp * 0.4 - sr * s * 0.1, y + sr * comp * 0.4 + cr * s * 0.1, z + comp * 0.05), 0.06, 1, mat, coll)


def mar(coll, y0=58, cor=(0.008, 0.035, 0.05), altura=1.0, escala=60.0, espuma=0.6, seed=0, z=0.0, tam=1000):
    """Mar de verdade com o modificador de oceano do Blender (ondas e espuma)."""
    o = mesh_obj('mar', [(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0)], [(0, 1, 2, 3)], coll)
    oc = o.modifiers.new('oceano', 'OCEAN')
    oc.geometry_mode = 'GENERATE'; oc.size = 1.0; oc.spatial_size = int(escala); oc.resolution = 12
    oc.repeat_x = int(tam / escala); oc.repeat_y = int(tam / escala)
    oc.wave_scale = altura; oc.choppiness = 1.2; oc.wind_velocity = 12 * altura + 4; oc.random_seed = seed
    oc.use_foam = True; oc.foam_layer_name = 'espuma'; oc.foam_coverage = 0.3 * espuma
    o.location = (-tam / 2, y0, z)
    fundo = mesh_obj('fundo_mar', [(-tam, y0, z - 2.5), (tam, y0, z - 2.5), (tam, y0 + tam, z - 2.5), (-tam, y0 + tam, z - 2.5)], [(0, 1, 2, 3)], coll)
    fundo.data.materials.append(mat_simple('fundo', tuple(c * 0.6 for c in cor), 0.9))
    m, n, b, out, tc = new_mat('mar_m')
    b.inputs['Base Color'].default_value = (*cor, 1)
    b.inputs['Roughness'].default_value = 0.04
    b.inputs['Specular IOR Level'].default_value = 0.7
    at = n('ShaderNodeAttribute'); at.attribute_name = 'espuma'
    fm = n.math('MULTIPLY', at.outputs['Fac'], 2.5, clamp=True)
    n.link(n.mixc(fm, (*cor, 1), (0.85, 0.9, 0.92, 1)), b.inputs['Base Color'])
    n.link(n.math('ADD', 0.04, n.math('MULTIPLY', fm, 0.7)), b.inputs['Roughness'])
    sss = b.inputs.get('Subsurface Weight')
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def barco(coll, loc, rot, comp, rng, cor=None, mastro=True):
    x, y, z = loc
    madeira = mat_tabuas('casco', cor or rng.choice([(0.35, 0.08, 0.05), (0.05, 0.18, 0.3), (0.5, 0.45, 0.35), (0.08, 0.25, 0.12)]), 0.15)
    h = comp * 0.18
    v = []
    for t, w in ((-0.5, 0.05), (-0.35, 0.3), (0.0, 0.36), (0.3, 0.28), (0.5, 0.0)):
        v += [(t * comp, -w * comp * 0.3, h), (t * comp, w * comp * 0.3, h), (t * comp * 0.9, 0, -h * 0.4)]
    f = []
    for i in range(4):
        a = i * 3
        f += [(a, a + 3, a + 5, a + 2), (a + 1, a + 2, a + 5, a + 4), (a, a + 1, a + 4, a + 3)]
    o = mesh_obj('barco', v, f, coll); o.location = loc; o.rotation_euler = (0, 0, rot)
    o.data.materials.append(madeira)
    o.modifiers.new('s', 'SUBSURF').levels = 1
    if mastro:
        c = cylinder('mastro', (x, y, z), 0.06, 0.05, comp * 0.8, 6, madeira, coll)
    return o


def farol(coll, loc, h, rng):
    x, y, z = loc
    branco = mat_simple('farol_b', (0.75, 0.74, 0.7), 0.6)
    verm = mat_simple('farol_v', (0.5, 0.05, 0.04), 0.6)
    seg = 8
    for i in range(seg):
        r0 = 3.2 - i * 0.18; r1 = 3.2 - (i + 1) * 0.18
        cylinder('torre', (x, y, z + i * h / seg), r0, r1, h / seg, 24, branco if i % 2 == 0 else verm, coll)
    cylinder('varanda', (x, y, z + h), 2.2, 2.2, 0.4, 24, mat_simple('ferro', (0.04, 0.04, 0.04), 0.5), coll)
    cylinder('lanterna', (x, y, z + h + 0.4), 1.3, 1.3, 2.6, 16, mat_emissivo('luz', (1.0, 0.85, 0.5), 8.0), coll)
    cylinder('cupula', (x, y, z + h + 3.0), 1.6, 0.2, 1.8, 16, verm, coll)
    casa(coll, (x - 7, y + 2, z), 7, 5, 3.5, branco, verm, rng)


def mat_neve(name='neve', tile=None, pegadas=0.3, sujo=0.15, cor=(0.82, 0.85, 0.9)):
    """Neve: branca azulada, fofa, com marcas e um pouco de terra aparecendo."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile)
    big = n.noise(p, 0.4, 5, 0.6); mid = n.noise(p, 3.0, 8, 0.6); fine = n.noise(p, 40.0, 5, 0.7)
    col = n.mixc(n.math('MULTIPLY', mid.outputs['Fac'], 0.5), (*cor, 1), (cor[0] * 0.85, cor[1] * 0.88, cor[2] * 0.95, 1))
    dm = n.math('MULTIPLY', n.math('SUBTRACT', big.outputs['Fac'], 0.68 - sujo * 0.3), 8.0, clamp=True)
    col = n.mixc(dm, col, (0.12, 0.11, 0.1, 1))
    if pegadas:
        pv = n.voronoi(p, 2.5, 'F1')
        pg = n.math('MULTIPLY', n.math('LESS_THAN', pv.outputs['Distance'], 0.12), n.math('GREATER_THAN', mid.outputs['Fac'], 1.0 - pegadas))
        col = n.mixc(n.math('MULTIPLY', pg, 0.3), col, (0.6, 0.65, 0.75, 1))
    n.link(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.6
    b.inputs['Specular IOR Level'].default_value = 0.4
    if 'Subsurface Weight' in b.inputs:
        b.inputs['Subsurface Weight'].default_value = 0.15
    bump = n('ShaderNodeBump', strength=0.5, distance=0.05)
    n.link(n.math('ADD', n.math('MULTIPLY', mid.outputs['Fac'], 0.6), n.math('MULTIPLY', fine.outputs['Fac'], 0.2)), bump.inputs['Height'])
    n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_gelo(name='gelo', tile=None, cor=(0.35, 0.5, 0.6), neve=0.3):
    """Gelo de lago: liso, escuro-azulado, com rachaduras brancas e pó de neve."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile)
    vor = n.voronoi(p, 0.9, 'DISTANCE_TO_EDGE')
    vor2 = n.voronoi(p, 3.5, 'DISTANCE_TO_EDGE')
    crack = n.math('MAXIMUM', n.math('LESS_THAN', vor.outputs['Distance'], 0.012), n.math('MULTIPLY', n.math('LESS_THAN', vor2.outputs['Distance'], 0.01), 0.6))
    big = n.noise(p, 0.5, 5, 0.6); fine = n.noise(p, 20.0, 5, 0.6)
    col = n.mixc(n.math('MULTIPLY', big.outputs['Fac'], 0.8), (*[c * 0.25 for c in cor], 1), (*cor, 1))
    col = n.mixc(crack, col, (0.8, 0.85, 0.9, 1))
    sm = n.math('MULTIPLY', n.math('SUBTRACT', fine.outputs['Fac'], 1.0 - neve * 0.8), 4.0, clamp=True)
    sm = n.math('MAXIMUM', sm, n.math('MULTIPLY', n.math('SUBTRACT', big.outputs['Fac'], 0.62), 6.0, clamp=True))
    col = n.mixc(sm, col, (0.8, 0.84, 0.9, 1))
    n.link(col, b.inputs['Base Color'])
    n.link(n.math('ADD', 0.03, n.math('MULTIPLY', n.math('MAXIMUM', sm, crack), 0.55)), b.inputs['Roughness'])
    b.inputs['Specular IOR Level'].default_value = 0.6
    bump = n('ShaderNodeBump', strength=0.3, distance=0.02)
    n.link(n.math('ADD', n.math('MULTIPLY', crack, -0.5), n.math('MULTIPLY', sm, 0.3)), bump.inputs['Height'])
    n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_geleira(name='geleira'):
    """Paredão de geleira: gelo azul que deixa a luz passar, com faixas e neve por cima."""
    m, n, b, out, tc = new_mat(name)
    geo = n('ShaderNodeNewGeometry')
    p = geo.outputs['Position']
    nz = n('ShaderNodeSeparateXYZ'); n.link(geo.outputs['Normal'], nz.inputs[0])
    pz = n('ShaderNodeSeparateXYZ'); n.link(p, pz.inputs[0])
    st = n('ShaderNodeVectorMath', operation='MULTIPLY'); n.link(p, st.inputs[0]); st.inputs[1].default_value = (0.3, 0.3, 2.0)
    faixas = n.noise(st.outputs[0], 0.8, 4, 0.5)
    rn = n.noise(p, 0.3, 6, 0.6)
    col = n.mixc(faixas.outputs['Fac'], (0.12, 0.35, 0.55, 1), (0.55, 0.75, 0.88, 1))
    sm = n.math('MULTIPLY', n.math('SUBTRACT', nz.outputs['Z'], 0.55), 5.0, clamp=True)
    col = n.mixc(sm, col, (0.85, 0.88, 0.92, 1))
    n.link(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.25
    if 'Subsurface Weight' in b.inputs:
        b.inputs['Subsurface Weight'].default_value = 0.6
        b.inputs['Subsurface Radius'].default_value = (0.5, 1.2, 2.0)
    bump = n('ShaderNodeBump', strength=0.5, distance=0.4); n.link(rn.outputs['Fac'], bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def cone_mesh(name, r, h, seg=12, coll=None):
    v = [(math.cos(2 * math.pi * i / seg) * r, math.sin(2 * math.pi * i / seg) * r, 0) for i in range(seg)] + [(0, 0, h)]
    f = [(i, (i + 1) % seg, seg) for i in range(seg)] + [tuple(range(seg - 1, -1, -1))]
    return mesh_obj(name, v, f, coll)


def pinheiro(name, x, y, h, rng, folha_m, casca_m, coll=None, neve_m=None, z0=0.0, dens=1.0):
    """Pinheiro (conífera): tronco reto e andares de galhos em cone, cheios de agulhas."""
    cylinder(name + '_t', (x, y, z0 - 0.5), 0.03 * h + 0.1, 0.03, h + 0.5, 8, casca_m, coll)
    k = 6
    for i in range(k):
        t = i / k
        r = h * 0.24 * (1 - t * 0.85) * rng.uniform(0.9, 1.1)
        zb = z0 + h * (0.18 + t * 0.72)
        c = cone_mesh(name + '_c%d' % i, r, h * 0.22, 10, coll)
        c.location = (x, y, zb)
        s = scatter_on(c, folha_m, int(700 * dens * (1 - t * 0.6)), size=2.6 * (h / 15) ** 0.5, size_rand=0.4, seed=rng.randint(0, 9999))
        if neve_m:
            nc = cone_mesh(name + '_n%d' % i, r * 0.85, h * 0.12, 10, coll); nc.location = (x, y, zb + h * 0.09)
            nc.data.materials.append(neve_m)


def mat_areia(name='areia', cor=(0.45, 0.3, 0.17), cor2=(0.32, 0.2, 0.1), tile=None, ondas=1.0, pedrinhas=0.15):
    """Areia de deserto com marquinhas do vento (ondulações) e grãos."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile)
    warp = n.noise(p, 0.6, 3, 0.5)
    sxy = n('ShaderNodeSeparateXYZ'); n.link(tc.outputs['UV'] if tile else p, sxy.inputs[0])
    eixo = sxy.outputs['X']
    if tile:
        eixo = n.math('MULTIPLY', sxy.outputs['X'], tile)
    k = n.math('ADD', n.math('MULTIPLY', eixo, 9.0 if not tile else round(9.0 * tile / (2 * math.pi)) * 2 * math.pi / tile), n.math('MULTIPLY', warp.outputs['Fac'], 6.0))
    rip = n.math('MULTIPLY', n.math('ADD', n.math('SINE', k), 1.0), 0.5)
    big = n.noise(p, 0.5, 5, 0.6); fine = n.noise(p, 60.0, 4, 0.8)
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', big.outputs['Fac'], 0.3), 2.0, clamp=True), (*cor2, 1), (*cor, 1))
    col = n.mixc(n.math('MULTIPLY', rip, 0.25 * ondas), col, (*[min(1, x * 1.2) for x in cor], 1))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', fine.outputs['Fac'], 0.4), 0.8, clamp=True), col, (*[x * 0.8 for x in cor2], 1))
    h = n.math('ADD', n.math('MULTIPLY', rip, 0.5 * ondas), n.math('MULTIPLY', fine.outputs['Fac'], 0.2))
    if pedrinhas:
        pv = n.voronoi(p, 10.0, 'F1')
        pm = n.math('MULTIPLY', n.math('LESS_THAN', pv.outputs['Distance'], 0.25 * pedrinhas), n.math('GREATER_THAN', big.outputs['Fac'], 0.55))
        col = n.mixc(pm, col, (0.2, 0.15, 0.1, 1))
        h = n.math('ADD', h, n.math('MULTIPLY', pm, 0.5))
    n.link(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.95
    b.inputs['Specular IOR Level'].default_value = 0.2
    bump = n('ShaderNodeBump', strength=0.45, distance=0.03); n.link(h, bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def mat_sal(name='sal', tile=None):
    """Crosta de sal: placas claras em favos, bordas levantadas, um pouco úmida."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile)
    vor = n.voronoi(p, 1.1, 'DISTANCE_TO_EDGE')
    borda = n.math('SUBTRACT', 1.0, n.math('MULTIPLY', vor.outputs['Distance'], 14.0, clamp=True))
    fine = n.noise(p, 30.0, 5, 0.7); big = n.noise(p, 0.5, 4, 0.6)
    col = n.mixc(n.math('MULTIPLY', big.outputs['Fac'], 0.6), (0.62, 0.6, 0.56, 1), (0.8, 0.79, 0.76, 1))
    col = n.mixc(n.math('MULTIPLY', borda, 0.6), col, (0.92, 0.92, 0.9, 1))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', fine.outputs['Fac'], 0.45), 1.2, clamp=True), col, (0.5, 0.47, 0.42, 1))
    n.link(col, b.inputs['Base Color'])
    n.link(n.math('ADD', 0.45, n.math('MULTIPLY', borda, 0.4)), b.inputs['Roughness'])
    bump = n('ShaderNodeBump', strength=0.6, distance=0.03); n.link(n.math('ADD', n.math('MULTIPLY', borda, 0.8), n.math('MULTIPLY', fine.outputs['Fac'], 0.2)), bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def dunas(coll, mat, y0=55, y1=900, x=500, alt=12.0, seed=0, res=220, comp=60.0):
    """Campo de dunas: malha com cristas suaves (vento de um lado só)."""
    import numpy as np
    rr = np.random.default_rng(seed)
    xs = np.linspace(-x, x, res); ys = np.linspace(y0, y1, res)
    X, Y = np.meshgrid(xs, ys)
    Z = np.zeros_like(X)
    for k in range(6):
        ang = rr.uniform(-0.5, 0.5); f = 2 * np.pi / (comp * rr.uniform(0.6, 1.6)); ph = rr.uniform(0, 6.28)
        u = (X * np.cos(ang) + Y * np.sin(ang)) * f + ph
        w = np.mod(u, 2 * np.pi) / (2 * np.pi)
        crista = np.where(w < 0.75, w / 0.75, (1 - w) / 0.25)   # subida longa, descida curta
        Z += crista ** 1.6 * alt * rr.uniform(0.4, 1.0) / 3
    fade = np.clip((Y - y0) / 25.0, 0, 1)
    Z = Z * fade
    v = [(float(X[j, i]), float(Y[j, i]), float(Z[j, i])) for j in range(res) for i in range(res)]
    f = [(j * res + i, j * res + i + 1, (j + 1) * res + i + 1, (j + 1) * res + i) for j in range(res - 1) for i in range(res - 1)]
    o = mesh_obj('dunas', v, f, coll)
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.materials.append(mat)
    return o


def casca_navio(coll, loc, rot, comp, mat, rng, incl=0.25):
    """Casco de navio velho meio enterrado (costelas aparecendo onde o casco furou)."""
    x, y, z = loc
    v = []; f = []
    nseg = 14
    for i in range(nseg + 1):
        t = i / nseg - 0.5
        w = comp * 0.12 * (1 - (2 * abs(t)) ** 2.2)
        hh = comp * 0.1
        v += [(t * comp, -w, hh), (t * comp, -w * 0.9, 0), (t * comp, 0, -hh * 0.8), (t * comp, w * 0.9, 0), (t * comp, w, hh)]
    for i in range(nseg):
        a = i * 5
        for k in range(4):
            if rng.random() < 0.12 and 2 < i < nseg - 2:
                continue
            f.append((a + k, a + k + 1, a + 5 + k + 1, a + 5 + k))
    o = mesh_obj('casco', v, f, coll); o.location = loc; o.rotation_euler = (incl, 0.08, rot)
    o.data.materials.append(mat)
    s = o.modifiers.new('sol', 'SOLIDIFY'); s.thickness = 0.25
    for i in range(1, nseg, 2):
        t = i / nseg - 0.5
        c = cylinder('mastro', (x + t * comp * math.cos(rot), y + t * comp * math.sin(rot), z), 0.3, 0.25, comp * 0.35 * (0.5 if i % 4 else 1.0), 8, mat, coll) if i in (5, 9) else None
    return o


def mat_ferrugem(name='ferrugem'):
    m, n, b, out, tc = new_mat(name)
    p = tc.outputs['Object']
    big = n.noise(p, 0.8, 6, 0.6); fine = n.noise(p, 12.0, 8, 0.7)
    col = n.mixc(big.outputs['Fac'], (0.12, 0.05, 0.02, 1), (0.35, 0.14, 0.05, 1))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', fine.outputs['Fac'], 0.5), 2.0, clamp=True), col, (0.05, 0.04, 0.035, 1))
    n.link(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.85
    bump = n('ShaderNodeBump', strength=0.6, distance=0.05); n.link(fine.outputs['Fac'], bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def predio(coll, loc, w, d, h, mat_parede, rng, mat_janela_on=None, mat_janela_off=None, acesas=0.3, rot=0.0, andar=3.2):
    """Prédio de cidade: bloco com janelas (algumas acesas à noite) e platibanda."""
    x, y, z = loc
    cube('predio', (x, y, z + h / 2), (w, d, h), (0, 0, rot), mat_parede, coll, bevel=0.05)
    cube('topo', (x, y, z + h + 0.3), (w + 0.2, d + 0.2, 0.6), (0, 0, rot), mat_parede, coll, bevel=0.03)
    if mat_janela_off:
        cr, sr = math.cos(rot), math.sin(rot)
        nx = max(1, int(w / 2.2)); nz = max(1, int((h - 1) / andar))
        for j in range(nz):
            for i in range(nx):
                lx = -w / 2 + (i + 0.5) * w / nx; lz = z + 1.6 + j * andar; ly = -d / 2 - 0.04
                m = mat_janela_on if (mat_janela_on and rng.random() < acesas) else mat_janela_off
                cube('jan', (x + lx * cr - ly * sr, y + lx * sr + ly * cr, lz), (1.0, 0.08, 1.4), (0, 0, rot), m, coll, bevel=0)


def letreiro(coll, loc, w, h, cor, forca=8.0, rot=0.0):
    m = mat_emissivo('neon', cor, forca)
    cube('letreiro', loc, (w, 0.12, h), (0, 0, rot), m, coll, bevel=0)
    L = bpy.data.lights.new('neonL', 'AREA'); L.energy = forca * w * h * 40; L.color = cor; L.size = max(w, h)
    o = bpy.data.objects.new('neonL', L); link(o, coll); o.location = (loc[0], loc[1] - 0.5, loc[2]); o.rotation_euler = (math.pi / 2, 0, 0)


def conteiner(coll, loc, rot, cor, rng):
    m, n, b, out, tc = new_mat('cont')
    p = tc.outputs['Object']
    sx = n('ShaderNodeSeparateXYZ'); n.link(p, sx.inputs[0])
    rib = n.math('MULTIPLY', n.math('ADD', n.math('SINE', n.math('MULTIPLY', sx.outputs['X'], 20.0)), 1.0), 0.5)
    rn = n.noise(p, 2.0, 6, 0.6)
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', rn.outputs['Fac'], 0.55), 3.0, clamp=True), (*cor, 1), (0.2, 0.1, 0.05, 1))
    n.link(col, b.inputs['Base Color']); b.inputs['Roughness'].default_value = 0.6
    bump = n('ShaderNodeBump', strength=0.5, distance=0.04); n.link(rib, bump.inputs['Height']); n.link(bump.outputs[0], b.inputs['Normal'])
    return cube('conteiner', loc, (12.2, 2.45, 2.6), (0, 0, rot), m, coll, bevel=0.03)


def guindaste(coll, loc, h, cor=(0.7, 0.45, 0.05)):
    x, y, z = loc
    m = mat_simple('guindaste', cor, 0.5)
    for dx in (-5, 5):
        for dy in (-4, 4):
            cube('perna', (x + dx, y + dy, z + h / 2), (0.8, 0.8, h), (0, 0, 0), m, coll, bevel=0)
    cube('viga', (x, y - 10, z + h), (2.2, 50, 2.2), (0, 0, 0), m, coll, bevel=0)
    cube('cabine', (x, y + 2, z + h - 2.2), (4, 4, 2.6), (0, 0, 0), m, coll, bevel=0.1)
    cube('cabo', (x, y - 20, z + h - 10), (0.08, 0.08, 20), (0, 0, 0), mat_simple('cabo', (0.05, 0.05, 0.05), 0.5), coll, bevel=0)


def mat_lava(name='lava', forca=6.0, crosta=0.55):
    """Lava: rio brilhante laranja com crosta preta rachada boiando."""
    m, n, b, out, tc = new_mat(name)
    p = tc.outputs['Object']
    vor = n.voronoi(p, 0.35, 'DISTANCE_TO_EDGE')
    nn = n.noise(p, 0.15, 5, 0.6)
    quente = n.math('MAXIMUM', n.math('SUBTRACT', 1.0, n.math('MULTIPLY', vor.outputs['Distance'], 8.0, clamp=True)),
                    n.math('MULTIPLY', n.math('SUBTRACT', nn.outputs['Fac'], crosta), 5.0, clamp=True))
    em = n('ShaderNodeEmission'); em.inputs['Strength'].default_value = forca
    cor = n.ramp(quente, [(0.0, (0.3, 0.02, 0.0)), (0.5, (1.0, 0.25, 0.02)), (1.0, (1.0, 0.7, 0.2))])
    n.link(cor, em.inputs['Color'])
    b.inputs['Base Color'].default_value = (0.02, 0.018, 0.016, 1); b.inputs['Roughness'].default_value = 0.9
    mix = n('ShaderNodeMixShader'); n.link(quente, mix.inputs[0]); n.link(b.outputs[0], mix.inputs[1]); n.link(em.outputs[0], mix.inputs[2])
    n.link(mix.outputs[0], out.inputs['Surface'])
    return m


def mat_basalto_chao(name='basalto', tile=None, brasa=0.0, cinza=0.3):
    """Chão de rocha vulcânica: escura, porosa, com cinza clara e (opcional) rachaduras com brasa."""
    m, n, b, out, tc = new_mat(name)
    p = _tile_coords(n, tc, tile)
    big = n.noise(p, 0.6, 6, 0.6); mid = n.noise(p, 4.0, 8, 0.7); fine = n.noise(p, 40.0, 6, 0.8)
    vor = n.voronoi(p, 1.2, 'DISTANCE_TO_EDGE')
    crack = n.math('SUBTRACT', 1.0, n.math('MULTIPLY', vor.outputs['Distance'], 25.0, clamp=True))
    col = n.mixc(n.math('MULTIPLY', mid.outputs['Fac'], 0.8), (0.025, 0.023, 0.022, 1), (0.08, 0.075, 0.07, 1))
    col = n.mixc(n.math('MULTIPLY', n.math('SUBTRACT', big.outputs['Fac'], 0.6 - cinza * 0.3), 5.0, clamp=True), col, (0.3, 0.29, 0.28, 1))
    col = n.mixc(n.math('MULTIPLY', crack, 0.8), col, (0.01, 0.01, 0.01, 1))
    if brasa:
        bm = n.math('MULTIPLY', crack, n.math('GREATER_THAN', big.outputs['Fac'], 0.52 - brasa * 0.1))
        col = n.mixc(bm, col, (0.9, 0.25, 0.03, 1))
        b.inputs['Emission Color'].default_value = (1.0, 0.3, 0.04, 1)
        n.link(n.math('MULTIPLY', bm, 3.0 * brasa), b.inputs['Emission Strength'])
    n.link(col, b.inputs['Base Color'])
    b.inputs['Roughness'].default_value = 0.9
    bump = n('ShaderNodeBump', strength=0.8, distance=0.05)
    n.link(n.math('SUBTRACT', n.math('ADD', n.math('MULTIPLY', mid.outputs['Fac'], 0.5), n.math('MULTIPLY', fine.outputs['Fac'], 0.3)), n.math('MULTIPLY', crack, 0.4)), bump.inputs['Height'])
    n.link(bump.outputs[0], b.inputs['Normal'])
    return m


def raio(coll, ini, fim, rng, forca=40.0, galhos=3):
    """Relâmpago: linha quebrada brilhante com galhos."""
    m = mat_emissivo('raio', (0.75, 0.82, 1.0), forca)
    def risco(a, b_, n_=14, w=0.35):
        cu = bpy.data.curves.new('raio', 'CURVE'); cu.dimensions = '3D'; sp = cu.splines.new('POLY'); sp.points.add(n_)
        a = Vector(a); b_ = Vector(b_)
        for i in range(n_ + 1):
            t = i / n_
            pt = a.lerp(b_, t) + (Vector((rng.uniform(-1, 1), rng.uniform(-0.3, 0.3), rng.uniform(-0.5, 0.5))) * (b_ - a).length * 0.06 if 0 < i < n_ else Vector())
            sp.points[i].co = (*pt, 1)
        cu.bevel_depth = w
        o = bpy.data.objects.new('raio', cu); link(o, coll); o.data.materials.append(m)
        return [Vector(p.co[:3]) for p in sp.points]
    pts = risco(ini, fim)
    for g in range(galhos):
        p0 = pts[rng.randint(3, len(pts) - 4)]
        risco(p0, p0 + Vector((rng.uniform(-30, 30), rng.uniform(-5, 5), -rng.uniform(15, 40))), 8, 0.15)
