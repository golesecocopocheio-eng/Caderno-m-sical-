"""Kit de modelagem procedural (Blender/bpy) para os personagens do FUJANGO FIGHT 3D.

Coordenadas de entrada no espaço do jogo: (x = direita, y = cima, z = frente).
O Blender usa Z para cima e -Y para frente; g2b() converte.
Cada personagem vira um GLB com: corpo orgânico (metaballs) com pele (skinning)
num esqueleto de articulações, acessórios rígidos presos aos ossos, cores por vértice
(RGB = cor, A = tipo de material) e a posição de repouso gravada nos UVs
(para o pelo e as listras ficarem presos ao corpo durante a animação).
"""
import bpy, bmesh, math
from mathutils import Vector, Quaternion, Matrix

# Tipos de material (canal alfa da cor do vértice)
FUR_STRIPES = 1.0   # pelo com listras (shader)
FUR = 0.85          # pelo sem listras
CLOTH_STRIPES = 0.7 # tecido listrado (shader)
CLOTH = 0.55
LEATHER = 0.4       # couro brilhante
SKIN = 0.25
GLOSS = 0.1         # olhos, metal, bico

ARM_OUT = 35.0      # pose A: braços abertos 35° (o jogo compensa)


def g2b(p):
    return Vector((p[0], -p[2], p[1]))


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


# ------------------------------------------------------------------ esqueleto
def skeleton_points(shoulder_y=1.55, shoulder_x=0.3, upper=0.32, fore=0.3, hip_x=0.13,
                    hip_y=0.95, head_y=1.71, tail_n=8, tail_len=0.1, tail_start=(0, 0.97, -0.2),
                    tail_a0=55.0, tail_a1=15.0):
    a = math.radians(ARM_OUT)
    J = {}
    J["hips"] = ((0, hip_y, 0), (0, hip_y + 0.1, 0), None)
    J["spine"] = ((0, hip_y + 0.1, 0), (0, head_y, 0), "hips")
    J["head"] = ((0, head_y, 0), (0, head_y + 0.4, 0), "spine")
    for s, side in ((1, "l"), (-1, "r")):
        sh = (s * shoulder_x, shoulder_y, 0)
        el = (sh[0] + s * upper * math.sin(a), sh[1] - upper * math.cos(a), 0)
        hd = (el[0] + s * fore * math.sin(a), el[1] - fore * math.cos(a), 0)
        J["sh_" + side] = (sh, el, "spine")
        J["el_" + side] = (el, hd, "sh_" + side)
        hp = (s * hip_x, hip_y - 0.04, 0)
        kn = (s * hip_x, hip_y - 0.46, 0)
        an = (s * hip_x, 0.06, 0)
        J["hip_" + side] = (hp, kn, "hips")
        J["kn_" + side] = (kn, an, "hip_" + side)
    p = Vector(tail_start)
    parent = "hips"
    pts = [tuple(p)]
    for i in range(tail_n):
        ang = math.radians(tail_a0 + (tail_a1 - tail_a0) * i / max(1, tail_n - 1))
        d = Vector((0, math.cos(ang), -math.sin(ang)))
        q = p + d * tail_len
        J["tail%d" % i] = (tuple(p), tuple(q), parent)
        parent = "tail%d" % i
        p = q
        pts.append(tuple(p))
    return J, pts


def skeleton_full(J, head_y=1.71, eye=(0.1, 1.93, 0.2), brow=(0.11, 2.02, 0.23), ear=(0.2, 2.06, -0.03), jaw=((0, 1.8, 0.06), (0, 1.73, 0.21))):
    """Esqueleto completo: coluna em 2 partes, pescoço, clavículas, mãos com dedos,
    pés com dedos e ossos faciais (mandíbula, pálpebras, sobrancelhas, orelhas)."""
    a = math.radians(ARM_OUT)
    sp_h, sp_t, _ = J["spine"]
    J["spine"] = (sp_h, (0, 1.36, 0), "hips")
    J["chest"] = ((0, 1.36, 0), (0, 1.6, 0), "spine")
    J["neck"] = ((0, 1.6, 0), (0, head_y, 0), "chest")
    h, t, _ = J["head"]
    J["head"] = (h, t, "neck")
    for s, side in ((1, "l"), (-1, "r")):
        sh, el, _ = J["sh_" + side]
        J["cl_" + side] = ((s * 0.06, 1.53, 0), sh, "chest")
        J["sh_" + side] = (sh, el, "cl_" + side)
        el0, wr, _ = J["el_" + side]
        d = Vector((s * math.sin(a), -math.cos(a), 0))
        W = Vector(wr)
        P = W + d * 0.09
        J["hand_" + side] = (tuple(W), tuple(P), "el_" + side)
        for fi, zo in enumerate((-0.042, 0.0, 0.042)):
            b0 = P + Vector((0, 0, zo))
            b1 = b0 + d * 0.045
            b2 = b1 + d * 0.04
            J["f%d0_%s" % (fi, side)] = (tuple(b0), tuple(b1), "hand_" + side)
            J["f%d1_%s" % (fi, side)] = (tuple(b1), tuple(b2), "f%d0_%s" % (fi, side))
        tdir = (d + Vector((0, 0, 0.9))).normalized()
        t0 = W + d * 0.03 + Vector((0, 0, 0.055))
        J["th0_" + side] = (tuple(t0), tuple(t0 + tdir * 0.04), "hand_" + side)
        J["th1_" + side] = (tuple(t0 + tdir * 0.04), tuple(t0 + tdir * 0.075), "th0_" + side)
        kn, an, _ = J["kn_" + side]
        an2 = (an[0], 0.09, 0)
        J["kn_" + side] = (kn, an2, "hip_" + side)
        J["foot_" + side] = (an2, (an[0], 0.045, 0.12), "kn_" + side)
        J["toe_" + side] = ((an[0], 0.045, 0.12), (an[0], 0.04, 0.22), "foot_" + side)
        J["lid_" + side] = ((s * eye[0], eye[1], eye[2]), (s * eye[0], eye[1], eye[2] + 0.06), "head")
        J["brow_" + side] = ((s * (brow[0] - 0.05), brow[1], brow[2]), (s * (brow[0] + 0.05), brow[1] + 0.01, brow[2]), "head")
        J["ear_" + side] = ((s * ear[0], ear[1], ear[2]), (s * (ear[0] + 0.04), ear[1] + 0.16, ear[2]), "head")
    J["jaw"] = (jaw[0], jaw[1], "head")
    return J


def hemi(name, c, r, col, bone, scl=(1, 1, 1), rot=(0, 0, 0), mat=FUR, seg=28):
    """Meia esfera (metade de cima), usada como pálpebra."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2, radius=r)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -1e-4], context="VERTS")
    xform(bm, c, rot, scl)
    return _finish(bm, name, col, bone, mat)


def build_armature(J):
    arm_data = bpy.data.armatures.new("Armature")
    arm = bpy.data.objects.new("Armature", arm_data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones
    for name, (h, t, par) in J.items():
        b = eb.new(name)
        b.head = g2b(h)
        b.tail = g2b(t)
        b.roll = 0
    for name, (h, t, par) in J.items():
        if par:
            eb[name].parent = eb[par]
            eb[name].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    arm.select_set(False)
    return arm


# ------------------------------------------------------------------ metaballs
class Meta:
    """Corpo orgânico: elementos que se fundem de forma suave."""
    K = 0.672  # raio visível / raio do elemento (rigidez 2, limiar 0.6)

    def __init__(self, name="Body", res=0.022):
        self.mb = bpy.data.metaballs.new(name)
        self.mb.resolution = res
        self.mb.render_resolution = res
        self.mb.threshold = 0.6
        self.obj = bpy.data.objects.new(name, self.mb)
        bpy.context.collection.objects.link(self.obj)

    def ball(self, c, r, stiff=2.0):
        e = self.mb.elements.new(type="BALL")
        e.co = g2b(c)
        e.radius = r / self.K
        e.stiffness = stiff
        return e

    def ellip(self, c, r, scl=(1, 1, 1), rot=(0, 0, 0), stiff=2.0):
        e = self.mb.elements.new(type="ELLIPSOID")
        e.co = g2b(c)
        e.radius = r / self.K
        # escala no espaço do jogo -> Blender (x, z->-y, y->z)
        e.size_x, e.size_y, e.size_z = scl[0], scl[2], scl[1]
        e.rotation = euler_g(rot)
        e.stiffness = stiff
        return e

    def capsule(self, a, b, r, stiff=2.0):
        a, b = g2b(a), g2b(b)
        d = b - a
        e = self.mb.elements.new(type="CAPSULE")
        e.co = (a + b) / 2
        e.radius = r / self.K
        e.size_x = d.length / 2
        e.rotation = Vector((1, 0, 0)).rotation_difference(d.normalized())
        e.stiffness = stiff
        return e

    def to_mesh(self, target_tris=11000):
        bpy.context.view_layer.objects.active = self.obj
        for o in bpy.context.selected_objects:
            o.select_set(False)
        self.obj.select_set(True)
        bpy.ops.object.convert(target="MESH")
        obj = bpy.context.view_layer.objects.active
        n = len(obj.data.polygons)
        tri = sum(len(p.vertices) - 2 for p in obj.data.polygons)
        if tri > target_tris:
            m = obj.modifiers.new("dec", "DECIMATE")
            m.ratio = target_tris / tri
            bpy.ops.object.modifier_apply(modifier="dec")
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.object.mode_set(mode="OBJECT")
        for p in obj.data.polygons:
            p.use_smooth = True
        obj.name = "Body"
        return obj


def euler_g(rot):
    # rotação em graus no espaço do jogo -> quaternion no Blender
    rx, ry, rz = [math.radians(v) for v in rot]
    m = Matrix.Rotation(rz, 3, "Z") @ Matrix.Rotation(ry, 3, "Y") @ Matrix.Rotation(rx, 3, "X")
    C = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # jogo -> blender
    return (C @ m @ C.transposed()).to_quaternion()


# ------------------------------------------------------------------ pintura
def paint(obj, fn):
    """fn(p_jogo: Vector, n_jogo: Vector) -> (r, g, b, a)"""
    me = obj.data
    if "Col" not in me.color_attributes:
        me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    ca = me.color_attributes["Col"]
    mw = obj.matrix_world
    for v in me.vertices:
        w = mw @ v.co
        n = (mw.to_3x3() @ v.normal).normalized()
        pg = Vector((w.x, w.z, -w.y))
        ng = Vector((n.x, n.z, -n.y))
        ca.data[v.index].color = fn(pg, ng)
    me.color_attributes.active_color = ca


def smoothstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def mix(c1, c2, t):
    return tuple(c1[i] + (c2[i] - c1[i]) * t for i in range(len(c1)))


# ------------------------------------------------------------------ peças rígidas
def _finish(bm, name, col, bone, mat=CLOTH, smooth=True, subsurf=0):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(obj)
    if subsurf:
        bpy.context.view_layer.objects.active = obj
        m = obj.modifiers.new("ss", "SUBSURF")
        m.levels = subsurf
        bpy.ops.object.modifier_apply(modifier="ss")
    for p in obj.data.polygons:
        p.use_smooth = smooth
    c = col if callable(col) else (lambda p, n, cc=col: (cc[0], cc[1], cc[2], mat))
    paint(obj, c)
    vg = obj.vertex_groups.new(name=bone)
    vg.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
    return obj


def xform(bm, loc=(0, 0, 0), rot=(0, 0, 0), scl=(1, 1, 1)):
    S = Matrix.Diagonal((scl[0], scl[2], scl[1], 1.0))  # jogo -> blender (y<->z)
    R = euler_g(rot).to_matrix().to_4x4()
    T = Matrix.Translation(g2b(loc))
    bmesh.ops.transform(bm, matrix=T @ R @ S, verts=bm.verts)


def sphere(name, c, r, col, bone, scl=(1, 1, 1), rot=(0, 0, 0), mat=CLOTH, seg=24):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2, radius=r)
    xform(bm, c, rot, scl)
    return _finish(bm, name, col, bone, mat)


def cyl(name, c, r1, r2, h, col, bone, rot=(0, 0, 0), scl=(1, 1, 1), mat=CLOTH, seg=24, smooth=True, cap=True):
    """Cilindro/cone ao longo do eixo Y do jogo, centrado em c. r1 = raio de baixo, r2 = de cima."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=cap, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=h)
    # create_cone cria ao longo de Z do Blender = Y do jogo: já está certo
    S = Matrix.Diagonal((scl[0], scl[2], scl[1], 1.0))
    R = euler_g(rot).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(g2b(c)) @ R @ S, verts=bm.verts)
    return _finish(bm, name, col, bone, mat, smooth)


def torus(name, c, R, r, col, bone, rot=(0, 0, 0), scl=(1, 1, 1), mat=CLOTH, seg=32, seg2=10):
    bm = bmesh.new()
    verts = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        row = []
        for j in range(seg2):
            b = 2 * math.pi * j / seg2
            x = (R + r * math.cos(b)) * math.cos(a)
            z = (R + r * math.cos(b)) * math.sin(a)
            y = r * math.sin(b)
            row.append(bm.verts.new(g2b((x, y, z))))  # anel no plano XZ do jogo
        verts.append(row)
    for i in range(seg):
        for j in range(seg2):
            a = verts[i][j]; b = verts[(i + 1) % seg][j]; c2 = verts[(i + 1) % seg][(j + 1) % seg2]; d = verts[i][(j + 1) % seg2]
            bm.faces.new((a, d, c2, b))
    # mover de volta para a origem do jogo antes de transformar
    for v in bm.verts:
        p = v.co
        v.co = Vector((p.x, p.y, p.z))
    S = Matrix.Diagonal((scl[0], scl[2], scl[1], 1.0))
    R4 = euler_g(rot).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(g2b(c)) @ R4 @ S, verts=bm.verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _finish(bm, name, col, bone, mat)


def box(name, c, size, col, bone, rot=(0, 0, 0), mat=CLOTH, bevel=0.0, subsurf=0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges) + list(bm.verts), offset=bevel, segments=2, affect="EDGES")
    xform(bm, c, rot, size)
    return _finish(bm, name, col, bone, mat, smooth=bevel > 0 or subsurf > 0, subsurf=subsurf)


def panel(name, c, size, col, bone, rot=(0, 0, 0), mat=CLOTH, seg=24, depth=0.02):
    """Placa fina subdividida (para pintura detalhada), no plano XY do jogo."""
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=seg, y_segments=seg, size=0.5)
    bmesh.ops.transform(bm, matrix=Matrix.Rotation(math.radians(90), 4, "X"), verts=bm.verts)  # plano XZ_b = XY_jogo
    r = bmesh.ops.extrude_face_region(bm, geom=list(bm.faces))
    nv = [e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=Vector((0, -1.0, 0)), verts=nv)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    xform(bm, c, rot, (size[0], size[1], depth))
    return _finish(bm, name, col, bone, mat, smooth=False)


def extrude(name, pts2d, depth, c, col, bone, rot=(0, 0, 0), scl=(1, 1, 1), mat=CLOTH, bevel=0.006):
    """Polígono 2D no plano XY do jogo, extrudado em Z (frente)."""
    bm = bmesh.new()
    vs = [bm.verts.new(g2b((x, y, -depth / 2))) for x, y in pts2d]
    f = bm.faces.new(vs)
    bmesh.ops.recalc_face_normals(bm, faces=[f])
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    nv = [e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=g2b((0, 0, depth)) - g2b((0, 0, 0)), verts=nv)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=2, affect="EDGES", clamp_overlap=True)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    S = Matrix.Diagonal((scl[0], scl[2], scl[1], 1.0))
    R4 = euler_g(rot).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(g2b(c)) @ R4 @ S, verts=bm.verts)
    return _finish(bm, name, col, bone, mat, smooth=False)


def star(r_out, r_in, n=5):
    pts = []
    for i in range(n * 2):
        a = math.pi / 2 + i * math.pi / n
        r = r_out if i % 2 == 0 else r_in
        pts.append((math.cos(a) * r, math.sin(a) * r))
    return pts


def half_moon(r, k=0.75, n=20):
    return [(math.cos(math.pi * i / n) * r, math.sin(math.pi * i / n) * r * k) for i in range(n + 1)]


def eye(name, c, r, iris, bone, look=(0, 0, 1), scl=(1, 1, 1), pupil="round", rot=(0, 0, 0)):
    """Olho em camadas (bordas nítidas): esclera, íris, pupila e brilho."""
    L = Vector(look).normalized()
    yaw = math.degrees(math.atan2(L.x, L.z))
    pitch = -math.degrees(math.atan2(L.y, math.hypot(L.x, L.z)))
    C = Vector(c)
    S = Vector(scl)
    def at(k):
        d = L * k
        return tuple(C + Vector((d.x * r * S.x, d.y * r * S.y, d.z * r * S.z)))
    ps = [sphere(name, c, r, (0.97, 0.96, 0.93), bone, scl=scl, mat=GLOSS, seg=32)]
    ps.append(sphere(name + "_ir", at(0.8), r * 0.6, tuple(x * 1.1 for x in iris), bone, scl=(1, 1, 0.38), rot=(pitch, yaw, 0), mat=GLOSS, seg=28))
    ps.append(sphere(name + "_ir2", at(0.86), r * 0.4, tuple(min(1.0, x * 1.5 + 0.1) for x in iris), bone, scl=(1, 1, 0.3), rot=(pitch, yaw, 0), mat=GLOSS, seg=24))
    if pupil == "slit":
        ps.append(sphere(name + "_pu", at(0.93), r * 0.4, (0.01, 0.01, 0.01), bone, scl=(0.3, 1.25, 0.3), rot=(pitch, yaw, 0), mat=GLOSS, seg=20))
    else:
        ps.append(sphere(name + "_pu", at(0.92), r * 0.27, (0.01, 0.01, 0.01), bone, scl=(1, 1, 0.35), rot=(pitch, yaw, 0), mat=GLOSS, seg=20))
    hl = C + Vector((r * S.x * (L.x * 0.8 + 0.3), r * S.y * (L.y * 0.8 + 0.38), r * S.z * (L.z * 0.95)))
    ps.append(sphere(name + "_hl", tuple(hl), r * 0.16, (1.5, 1.5, 1.5), bone, mat=GLOSS, seg=12))
    return ps


# ------------------------------------------------------------------ montagem final
def assemble(body, parts, arm, out_path, rest_uv=True):
    # pesos automáticos só no corpo orgânico
    for o in bpy.context.selected_objects:
        o.select_set(False)
    body.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    body.select_set(False)
    if len(body.vertex_groups) == 0 or all(not any(g for g in v.groups) for v in body.data.vertices[:50]):
        print("AVISO: pesos automáticos vazios, usando envelopes")
    # juntar peças
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for p in parts:
        p.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    # garantir modificador de armadura
    if not any(m.type == "ARMATURE" for m in obj.modifiers):
        m = obj.modifiers.new("Armature", "ARMATURE"); m.object = arm
    # UVs com a posição de repouso (para pelo/listras estáveis na animação)
    me = obj.data
    while len(me.uv_layers):
        me.uv_layers.remove(me.uv_layers[0])
    uv0 = me.uv_layers.new(name="RestXZ")
    uv1 = me.uv_layers.new(name="RestY")
    for loop in me.loops:
        co = me.vertices[loop.vertex_index].co
        # jogo: x = x, y = z_b, z = -y_b
        uv0.data[loop.index].uv = (co.x, -co.y)
        uv1.data[loop.index].uv = (co.z, 0.0)
    # limpar pesos minúsculos e normalizar
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="WEIGHT_PAINT")
    bpy.ops.object.vertex_group_clean(group_select_mode="ALL", limit=0.02)
    bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    for o in bpy.context.selected_objects:
        o.select_set(False)
    obj.select_set(True); arm.select_set(True)
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    print("TRIS", tris, "VERTS", len(me.vertices))
    bpy.ops.export_scene.gltf(filepath=out_path, export_format="GLB", use_selection=True,
                              export_skins=True, export_animations=False, export_materials="NONE",
                              export_vertex_color="ACTIVE", export_yup=True, export_texcoords=True,
                              export_normals=True, export_apply=False)
    return obj
