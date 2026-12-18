"""Gera os GLB dos personagens. Uso: python build_chars.py <saida_dir> [ids...]"""
import sys, math
sys.path.insert(0, "/home/claude/tools")
from charkit import *
from mathutils import Vector

OUT = sys.argv[1]
IDS = sys.argv[2:] or ["fujango", "carcara", "mathias", "curumim", "leo", "gastao"]


def limbs(M, J, arm_r=(0.085, 0.075), leg_r=(0.1, 0.085), paw=0.09, foot=True, hand_scale=1.0):
    for s in ("l", "r"):
        sh, el, _ = J["sh_" + s]
        _, hd, _ = J["el_" + s]
        M.capsule(sh, el, arm_r[0])
        M.capsule(el, hd, arm_r[1])
        M.ball(hd, paw * hand_scale)
        hp, kn, _ = J["hip_" + s]
        _, an, _ = J["kn_" + s]
        M.capsule(hp, kn, leg_r[0])
        M.capsule(kn, (an[0], an[1] + 0.05, an[2]), leg_r[1])
        if foot:
            M.ellip((an[0], an[1] + 0.02, an[2] + 0.06), 0.085, (1.0, 0.6, 1.5))


def tail_meta(M, pts, r0, r1, bushy=0.0):
    n = len(pts) - 1
    for i in range(n):
        t = i / max(1, n - 1)
        r = r0 + (r1 - r0) * t + bushy * math.sin(t * math.pi)
        M.capsule(pts[i], pts[i + 1], r)


# ====================================================================== FUDJANGO (v3, segue o pôster)
def fujango():
    reset()
    J, tp = skeleton_points(tail_a0=65, tail_a1=10)
    J = skeleton_full(J)
    arm = build_armature(J)
    M = Meta()
    # corpo atlético: peito largo, ombros e bíceps marcados
    M.ellip((0, 0.97, 0), 0.21, (1.25, 0.85, 0.95))
    M.ellip((0, 1.2, 0.02), 0.23, (1.0, 1.05, 0.85))
    M.ellip((0, 1.42, 0.02), 0.25, (1.35, 0.85, 0.88))
    for s in (1, -1):
        M.ball((s * 0.29, 1.5, 0), 0.11)                  # ombros
        M.ellip((s * 0.12, 1.43, 0.12), 0.11, (1.0, 0.8, 0.6))  # peitoral
    M.ball((0, 1.62, 0.0), 0.1)
    M.ellip((0, 1.88, 0.0), 0.245, (1.12, 0.95, 1.0))
    for s in (1, -1):
        M.ellip((s * 0.14, 1.79, 0.11), 0.1, (1.1, 0.85, 0.9))   # bochechas fofas
        M.ellip((s * 0.23, 1.77, -0.01), 0.075, (1.3, 0.9, 0.9)) # tufos laterais
    M.ellip((0, 1.79, 0.2), 0.085, (1.4, 0.85, 0.9))            # focinho
    M.ball((0, 1.72, 0.15), 0.06)                                # queixo
    for sd in ("l", "r"):
        sh, el, _ = J["sh_" + sd]; _, wr, _ = J["el_" + sd]
        M.capsule(sh, el, 0.095); M.capsule(el, wr, 0.085)
        hp, kn, _ = J["hip_" + sd]; _, an, _ = J["kn_" + sd]
        M.capsule(hp, kn, 0.125); M.capsule(kn, (an[0], an[1] + 0.06, an[2]), 0.11)
        # mão com dedos articulados (palma + 3 dedos + polegar)
        hw, hp2, _ = J["hand_" + sd]
        M.capsule(hw, hp2, 0.062)
        for fi in range(3):
            a0, a1, _ = J["f%d0_%s" % (fi, sd)]; _, a2, _ = J["f%d1_%s" % (fi, sd)]
            M.capsule(a0, a1, 0.03); M.capsule(a1, a2, 0.027)
        t0, t1, _ = J["th0_" + sd]; _, t2, _ = J["th1_" + sd]
        M.capsule(t0, t1, 0.031); M.capsule(t1, t2, 0.027)
    tail_meta(M, tp, 0.075, 0.07, bushy=0.04)                    # cauda bem peluda
    body = M.to_mesh(14000)

    gray = (0.55, 0.56, 0.59); light = (0.88, 0.87, 0.85); pink = (0.95, 0.55, 0.6)
    vest = (0.42, 0.22, 0.09); vest_dark = (0.26, 0.13, 0.05); pants = (0.11, 0.1, 0.11)

    def skin(p, n):
        ax = abs(p.x)
        # ---- cabeça
        if p.y > 1.6:
            c = gray; a = FUR_STRIPES
            face = smoothstep(0.1, 0.19, p.z) * smoothstep(1.67, 1.72, p.y) * smoothstep(1.88, 1.83, p.y) * smoothstep(0.22, 0.12, ax)
            if face > 0.5:
                c = light; a = FUR
            if (p - Vector((0, 1.81, 0.28))).length < 0.033:
                return pink + (SKIN,)
            # sorriso aberto
            my = 1.752 + (ax ** 2) * 6.0
            if p.z > 0.17 and ax < 0.085 and my - 0.012 < p.y < my + 0.012:
                return (0.25, 0.04, 0.05, SKIN)
            if p.z > 0.2 and ax < 0.007 and 1.765 < p.y < 1.795:
                return (0.12, 0.05, 0.05, SKIN)
            return c + (a,)
        # ---- cauda
        if p.z < -0.2 and p.y < 1.6 and ax < 0.3:
            tip = smoothstep(0.2, 0.1, (p - Vector(tp[-1])).length)
            if tip > 0.5: return (0.16, 0.16, 0.18, FUR)
            return gray + (FUR_STRIPES,)
        # ---- braços (pelo listrado, patas claras)
        if ax > 0.31 and p.y > 0.95:
            for sd in ("l", "r"):
                if (p - Vector(J["hand_" + sd][1])).length < 0.15:
                    return light + (FUR,)
            return gray + (FUR_STRIPES,)
        # ---- tronco: colete de couro aberto no peito
        if p.y > 1.02:
            open_w = 0.05 + (p.y - 1.02) * 0.22
            if p.z > 0.05 and ax < open_w:
                return mix(gray, light, 0.75) + (FUR,)
            if p.z > 0.05 and ax < open_w + 0.025:
                return vest_dark + (LEATHER,)
            if p.y > 1.58 and ax < 0.27:
                return mix(gray, light, 0.4) + (FUR,)
            return vest + (LEATHER,)
        # ---- calça preta
        return pants + (CLOTH,)
    paint(body, skin)

    parts = []
    leather = (0.45, 0.24, 0.1); dleather = (0.24, 0.12, 0.05); tan = (0.72, 0.5, 0.28)
    red = (0.88, 0.12, 0.05); gold = (0.95, 0.72, 0.25); silver = (0.86, 0.86, 0.9)
    # olhos verdes, sobrancelhas de valente, presas
    for s in (1, -1):
        parts += eye("eye%d" % s, (s * 0.1, 1.93, 0.2), 0.068, (0.3, 0.85, 0.25), "head",
                     look=(s * 0.1, 0.02, 1), scl=(1.05, 0.95, 0.7), pupil="slit")
        sd = "l" if s > 0 else "r"
        # pálpebra superior (pisca) presa ao osso lid_
        parts.append(hemi("lid%d" % s, (s * 0.1, 1.93, 0.2), 0.074, (0.5, 0.5, 0.53), "lid_" + sd, scl=(1.08, 1.0, 0.76), rot=(-62, 0, s * 12), mat=FUR))
        parts.append(box("brow%d" % s, (s * 0.11, 2.02, 0.23), (0.1, 0.02, 0.025), (0.12, 0.1, 0.1), "brow_" + sd, rot=(0, 0, s * 22), mat=FUR, bevel=0.007))
        parts.append(cyl("fang%d" % s, (s * 0.045, 1.745, 0.255), 0.013, 0.0, 0.035, (1, 1, 0.97), "head", rot=(180, 0, 0), mat=GLOSS, seg=8))
        parts.append(cyl("lfang%d" % s, (s * 0.03, 1.73, 0.245), 0.009, 0.0, 0.022, (1, 1, 0.97), "jaw", mat=GLOSS, seg=8))
        parts.append(cyl("ear%d" % s, (s * 0.2, 2.1, -0.03), 0.095, 0.005, 0.22, (lambda p, n: (0.55, 0.56, 0.59, FUR)), "ear_" + sd, rot=(-5, 0, -s * 24), scl=(1, 1, 0.55), seg=16))
        parts.append(cyl("earin%d" % s, (s * 0.195, 2.09, 0.0), 0.06, 0.004, 0.15, pink, "ear_" + sd, rot=(-5, 0, -s * 24), scl=(1, 1, 0.3), seg=12, mat=SKIN))
        for k in (-1, 0, 1):
            parts.append(cyl("wh%d%d" % (s, k), (s * 0.21, 1.79 + k * 0.016, 0.22), 0.004, 0.0015, 0.3, (0.97, 0.97, 0.97), "head", rot=(0, k * 6, 90 + s * k * 9), seg=4, mat=GLOSS))
    # chapéu de couro nordestino: aba virada com três estrelas prateadas
    hy = 2.1
    parts.append(cyl("brim", (0, hy, 0), 0.46, 0.44, 0.03, leather, "head", rot=(-8, 0, 0), mat=LEATHER, seg=48))
    parts.append(torus("brimEdge", (0, hy + 0.005, 0), 0.45, 0.018, dleather, "head", rot=(-8, 0, 0), mat=LEATHER, seg=48))
    parts.append(cyl("crown", (0, hy + 0.11, -0.02), 0.25, 0.2, 0.21, leather, "head", rot=(-8, 0, 0), mat=LEATHER, seg=32))
    parts.append(cyl("band", (0, hy + 0.04, -0.015), 0.255, 0.255, 0.05, dleather, "head", rot=(-8, 0, 0), mat=LEATHER, seg=32))
    parts.append(extrude("moonF", half_moon(0.36, 0.7), 0.03, (0, hy - 0.005, 0.22), leather, "head", rot=(-20, 0, 0), mat=LEATHER))
    parts.append(extrude("moonF2", half_moon(0.32, 0.7), 0.03, (0, hy, 0.238), tan, "head", rot=(-20, 0, 0), mat=LEATHER))
    for (sx, sy) in [(-0.17, 0.07), (0.0, 0.14), (0.17, 0.07)]:
        parts.append(cyl("medal", (sx, hy + sy, 0.262 - sy * 0.35), 0.055, 0.055, 0.018, silver, "head", rot=(70, 0, 0), mat=GLOSS, seg=24))
        parts.append(extrude("starM", star(0.045, 0.019), 0.02, (sx, hy + sy, 0.272 - sy * 0.35), (0.98, 0.98, 1.0), "head", rot=(-20, 0, 0), mat=GLOSS))
    parts.append(extrude("moonB", half_moon(0.33, 0.65), 0.03, (0, hy, -0.21), leather, "head", rot=(12, 0, 0), mat=LEATHER))
    for i in range(10):
        a = 2 * math.pi * i / 10
        parts.append(sphere("stud%d" % i, (math.sin(a) * 0.41, hy + 0.02, math.cos(a) * 0.41), 0.017, silver, "head", mat=GLOSS, seg=10))
    # lenço vermelho grande
    parts.append(torus("scarf", (0, 1.62, 0.0), 0.16, 0.05, red, "chest", rot=(10, 0, 0), scl=(1.08, 1, 0.98)))
    parts.append(extrude("scarfT", [(-0.2, 0.0), (0.2, 0.0), (0.03, -0.3)], 0.03, (0.0, 1.6, 0.19), red, "chest", rot=(-18, 0, 8)))
    parts.append(extrude("scarfT2", [(-0.12, 0.0), (0.12, 0.0), (-0.05, -0.2)], 0.03, (-0.06, 1.59, 0.205), (0.75, 0.08, 0.04), "chest", rot=(-14, 0, -10)))
    parts.append(sphere("knot", (0.0, 1.6, 0.2), 0.05, red, "chest", scl=(1.3, 1, 1)))
    # cinturão largo com fivela redonda de cacto
    parts.append(torus("belt", (0, 1.0, 0.0), 0.235, 0.045, dleather, "hips", scl=(1.1, 1.5, 0.95), mat=LEATHER))
    parts.append(cyl("buckle", (0, 1.0, 0.255), 0.085, 0.085, 0.025, gold, "hips", rot=(90, 0, 0), mat=GLOSS, seg=28))
    parts.append(torus("buckleR", (0, 1.0, 0.27), 0.075, 0.01, (0.75, 0.55, 0.15), "hips", rot=(90, 0, 0), mat=GLOSS))
    for (c, sz) in [((0, 1.0, 0.272), (0.024, 0.09, 0.012)), ((-0.028, 1.008, 0.272), (0.03, 0.013, 0.012)), ((0.028, 1.015, 0.272), (0.03, 0.013, 0.012)),
                    ((-0.04, 1.025, 0.272), (0.012, 0.035, 0.012)), ((0.04, 1.035, 0.272), (0.012, 0.03, 0.012))]:
        parts.append(box("cac", c, sz, (0.55, 0.38, 0.08), "hips", mat=GLOSS))
    for s in (1, -1):
        parts.append(box("pouch%d" % s, (s * 0.2, 0.94, 0.14), (0.08, 0.1, 0.05), leather, "hips", rot=(0, s * 30, 0), mat=LEATHER, bevel=0.01))
    # botas altas de couro com fivelas
    for side in ("l", "r"):
        sx = 1 if side == "l" else -1
        parts.append(cyl("boot" + side, (sx * 0.13, 0.27, 0.0), 0.125, 0.14, 0.42, leather, "kn_" + side, mat=LEATHER, seg=24))
        parts.append(torus("cuff" + side, (sx * 0.13, 0.48, 0.0), 0.14, 0.035, tan, "kn_" + side, mat=LEATHER))
        for k, yy in enumerate([0.22, 0.36]):
            parts.append(torus("strap%s%d" % (side, k), (sx * 0.13, yy, 0.0), 0.132, 0.012, dleather, "kn_" + side, mat=LEATHER))
            parts.append(box("bk%s%d" % (side, k), (sx * 0.13 + sx * 0.1, yy, 0.08), (0.035, 0.035, 0.012), silver, "kn_" + side, rot=(0, sx * 40, 0), mat=GLOSS))
        parts.append(sphere("foot" + side, (sx * 0.13, 0.085, 0.07), 0.105, leather, "foot_" + side, scl=(1.1, 0.75, 1.3), mat=LEATHER))
        parts.append(sphere("toe" + side, (sx * 0.13, 0.07, 0.19), 0.085, leather, "toe_" + side, scl=(1.25, 0.75, 1.2), mat=LEATHER))
        parts.append(box("sole" + side, (sx * 0.13, 0.02, 0.06), (0.22, 0.045, 0.3), dleather, "foot_" + side, mat=LEATHER, bevel=0.012))
        parts.append(box("soleT" + side, (sx * 0.13, 0.02, 0.215), (0.21, 0.045, 0.12), dleather, "toe_" + side, mat=LEATHER, bevel=0.012))
        parts.append(box("heel" + side, (sx * 0.13, 0.045, -0.08), (0.16, 0.06, 0.08), dleather, "foot_" + side, mat=LEATHER, bevel=0.01))
        el, hd, _ = J["el_" + side]
        mid = Vector(el).lerp(Vector(hd), 0.72)
        parts.append(torus("brac" + side, tuple(mid), 0.088, 0.03, leather, "el_" + side, rot=(0, 0, sx * 35), mat=LEATHER))
    assemble(body, parts, arm, OUT + "/fujango.glb")
    print("BONES", len(J))


# ====================================================================== CARCARÁ
def carcara():
    reset()
    J, tp = skeleton_points(tail_n=3, tail_len=0.12, tail_a0=70, tail_a1=60)
    arm = build_armature(J)
    M = Meta()
    M.ellip((0, 0.98, 0), 0.21, (1.2, 0.85, 0.95))
    M.ellip((0, 1.25, 0.03), 0.26, (1.05, 1.15, 0.9))
    M.ellip((0, 1.45, 0), 0.25, (1.25, 0.8, 0.85))
    M.ball((0, 1.63, 0), 0.1)
    M.ellip((0, 1.88, 0), 0.24, (1.0, 1.0, 1.08))
    limbs(M, J, arm_r=(0.09, 0.08), leg_r=(0.105, 0.05), paw=0.075, foot=False)
    body = M.to_mesh(12000)
    brown = (0.4, 0.24, 0.12); cream = (0.92, 0.86, 0.72); black = (0.07, 0.06, 0.05)
    gibao = (0.36, 0.19, 0.08); jeans = (0.17, 0.24, 0.42); yellow = (0.95, 0.75, 0.2); face = (0.95, 0.4, 0.12)

    def skin(p, n):
        if p.y > 1.66:   # cabeça
            if p.y > 1.95 - max(0, p.z) * 0.35 and p.z < 0.2:
                return black + (FUR,)
            if p.z > 0.1 and 1.78 < p.y < 1.95 and abs(p.x) > 0.04:
                return face + (SKIN,)
            return cream + (FUR,)
        if p.y > 0.92 and abs(p.x) < 0.32:
            chest = smoothstep(0.1, 0.2, p.z) * smoothstep(0.17, 0.12, abs(p.x))
            c = mix(gibao, cream, chest)
            trim = abs(abs(p.x) - 0.15) < 0.02 and p.z > 0.12
            if trim: return (0.8, 0.6, 0.32, LEATHER)
            return c + ((FUR if chest > 0.5 else LEATHER),)
        if p.y > 0.4 and abs(p.x) < 0.3:
            return jeans + (CLOTH,)
        if abs(p.x) > 0.3 and p.y > 0.9:
            # braços: manga de couro em cima, penas embaixo, garras amarelas
            ax = abs(p.x)
            if ax > 0.62: return yellow + (SKIN,)
            if p.y > 1.32: return gibao + (LEATHER,)
            return brown + (FUR_STRIPES,)
        return yellow + (SKIN,)
    paint(body, skin)
    parts = []
    beak_c = (0.8, 0.76, 0.62)
    parts.append(cyl("beak", (0, 1.84, 0.33), 0.075, 0.0, 0.24, beak_c, "head", rot=(80, 0, 0), mat=GLOSS))
    parts.append(sphere("beakb", (0, 1.86, 0.22), 0.065, (0.97, 0.62, 0.12), "head", scl=(1.4, 1, 1), mat=SKIN))
    parts.append(sphere("hook", (0, 1.78, 0.42), 0.03, (0.15, 0.13, 0.12), "head", mat=GLOSS))
    for i in range(5):
        parts.append(cyl("crest%d" % i, (0, 2.06 - i * 0.03, -0.12 - i * 0.05), 0.06, 0.0, 0.24, black, "head", rot=(-115 + i * 10, 0, 0), scl=(0.55, 1, 1.4), mat=FUR, seg=8))
    for s in (1, -1):
        parts += (eye("eye%d" % s, (s * 0.11, 1.93, 0.19), 0.06, (0.95, 0.65, 0.1), "head", look=(s * 0.3, 0, 1), scl=(1, 1, 0.65)))
        parts.append(box("brow%d" % s, (s * 0.11, 2.0, 0.2), (0.13, 0.035, 0.04), black, "head", rot=(0, 0, -s * 22), mat=FUR, bevel=0.01))
        side = "l" if s > 0 else "r"
        el, hd, _ = J["el_" + side]
        for k in range(4):
            mid = Vector(el).lerp(Vector(hd), 0.15 + k * 0.2)
            parts.append(sphere("feather%s%d" % (side, k), (mid.x + s * 0.02, mid.y - 0.04, -0.07), 0.11, (0.33 - k * 0.03, 0.2, 0.09), "el_" + side, scl=(0.35, 1.0, 0.55), rot=(12, 0, s * 35), mat=FUR, seg=16))
        for k in range(3):
            parts.append(cyl("claw%s%d" % (side, k), (hd[0] + (k - 1) * 0.03, hd[1] - 0.07, 0.03), 0.018, 0.0, 0.09, (0.12, 0.1, 0.08), "el_" + side, rot=(10, 0, s * 35), mat=GLOSS, seg=8))
        kn, an, _ = J["kn_" + side]
        for k in range(3):
            parts.append(cyl("toe%s%d" % (side, k), (s * 0.13 + (k - 1) * 0.06, 0.05, 0.1), 0.03, 0.025, 0.2, yellow, "kn_" + side, rot=(80, (k - 1) * 18, 0), mat=SKIN, seg=8))
            parts.append(cyl("tal%s%d" % (side, k), (s * 0.13 + (k - 1) * 0.085, 0.04, 0.21), 0.024, 0.0, 0.07, (0.12, 0.1, 0.08), "kn_" + side, rot=(110, 0, 0), mat=GLOSS, seg=8))
        parts.append(cyl("cuffj" + side, (s * 0.13, 0.5, 0), 0.115, 0.11, 0.1, jeans, "kn_" + side, mat=CLOTH))
    parts.append(torus("belt", (0, 1.02, 0.0), 0.23, 0.035, (0.05, 0.05, 0.05), "hips", scl=(1.08, 1.2, 0.92), mat=LEATHER))
    parts.append(extrude("buckle", star(0.06, 0.03, 4), 0.02, (0, 1.02, 0.25), (0.85, 0.85, 0.9), "hips", mat=GLOSS))
    for k in range(5):
        a = (k - 2) * 14.0
        parts.append(box("tailf%d" % k, (math.sin(math.radians(a)) * 0.1, 1.0, -0.35), (0.1, 0.5, 0.025), (0.38, 0.22, 0.1), "tail0", rot=(-65, 0, -a), mat=FUR, bevel=0.01))
    assemble(body, parts, arm, OUT + "/carcara.glb")


# ====================================================================== MATHIAS
def mathias():
    reset()
    J, tp = skeleton_points(tail_n=1, tail_len=0.05)
    arm = build_armature(J)
    M = Meta()
    M.ellip((0, 0.98, 0), 0.21, (1.2, 0.85, 0.95))
    M.ellip((0, 1.24, 0.04), 0.26, (1.05, 1.15, 0.95))   # barriguinha de artista
    M.ellip((0, 1.45, 0), 0.24, (1.25, 0.8, 0.85))
    M.capsule((0, 1.58, 0), (0, 1.68, 0), 0.08)
    M.ellip((0, 1.9, 0), 0.22, (0.95, 1.12, 1.0))
    M.ellip((0, 1.8, 0.1), 0.17, (1.1, 0.95, 0.9))       # barba
    M.ball((0, 1.9, 0.21), 0.045)                         # nariz
    for s in (1, -1):
        M.ellip((s * 0.21, 1.9, 0), 0.045, (0.5, 1, 0.8))
    limbs(M, J, arm_r=(0.085, 0.072), leg_r=(0.11, 0.095), paw=0.075)
    body = M.to_mesh(12000)
    skin_c = (0.88, 0.66, 0.5); beard = (0.42, 0.26, 0.13); pants = (0.3, 0.22, 0.16); shoe = (0.1, 0.07, 0.05)
    white = (0.95, 0.95, 0.95)

    def skin(p, n):
        if p.y > 1.6:
            beardr = p.y < 1.83 - abs(p.x) * 0.25 and p.z > 0.02 and abs(p.x) < 0.2
            mouth = abs(p.x) < 0.05 and 1.8 < p.y < 1.83 and p.z > 0.18
            if mouth:
                return (0.55, 0.25, 0.2, SKIN)
            if beardr or (p.y > 2.02 and p.z < 0.1) or (p.y > 1.86 and p.z < -0.1):
                return beard + (FUR,)
            return skin_c + (SKIN,)
        if p.y > 0.92 and abs(p.x) < 0.33:
            return white + (CLOTH_STRIPES,)
        if abs(p.x) > 0.3 and p.y > 0.9:
            if abs(p.x) > 0.52: return skin_c + (SKIN,)
            return white + (CLOTH_STRIPES,)
        if p.y < 0.13: return shoe + (LEATHER,)
        return pants + (CLOTH,)
    paint(body, skin)
    parts = []
    paints = [(0.95, 0.15, 0.15), (0.15, 0.45, 0.95), (1.0, 0.85, 0.1), (0.15, 0.75, 0.3), (0.7, 0.2, 0.8)]
    for s in (1, -1):
        parts += (eye("eye%d" % s, (s * 0.08, 1.96, 0.18), 0.05, (0.35, 0.22, 0.1), "head", look=(0, 0, 1), scl=(1, 0.9, 0.7)))
        parts.append(box("brow%d" % s, (s * 0.08, 2.02, 0.2), (0.09, 0.025, 0.03), beard, "head", rot=(0, 0, s * 8), mat=FUR, bevel=0.008))
    parts.append(box("mustache", (0, 1.87, 0.215), (0.17, 0.035, 0.04), beard, "head", mat=FUR, bevel=0.015))
    parts.append(sphere("beret", (0.03, 2.1, -0.01), 0.24, (0.75, 0.08, 0.12), "head", scl=(1.12, 0.35, 1.05), rot=(0, 0, -10)))
    parts.append(cyl("beretp", (0.03, 2.18, 0), 0.012, 0.008, 0.06, (0.75, 0.08, 0.12), "head"))

    def apron_col(p, n):
        base = (0.92, 0.86, 0.72)
        for i, (cx, cy, cr) in enumerate([(-0.1, 1.33, 0.05), (0.12, 1.18, 0.06), (0.04, 1.42, 0.04), (-0.07, 1.1, 0.05), (0.09, 0.82, 0.06), (-0.12, 0.9, 0.04)]):
            if ((p.x - cx) ** 2 + (p.y - cy) ** 2) ** 0.5 < cr:
                c = paints[i % 5]; return c + (GLOSS,)
        return base + (CLOTH,)
    parts.append(panel("apronT", (0, 1.27, 0.245), (0.38, 0.5), apron_col, "spine", rot=(-4, 0, 0)))
    parts.append(panel("apronB", (0, 0.86, 0.255), (0.42, 0.36), apron_col, "hips"))
    # pincel gigante na mão direita
    el, hd, _ = J["el_r"]
    hv = Vector(hd)
    parts.append(cyl("handle", (hv.x, hv.y, 0.25), 0.03, 0.025, 0.85, (0.6, 0.38, 0.18), "el_r", rot=(90, 0, 0), mat=LEATHER, seg=12))
    parts.append(cyl("ferr", (hv.x, hv.y, 0.7), 0.045, 0.04, 0.1, (0.85, 0.85, 0.9), "el_r", rot=(90, 0, 0), mat=GLOSS, seg=16))
    parts.append(cyl("bristle", (hv.x, hv.y, 0.82), 0.05, 0.07, 0.16, (0.92, 0.88, 0.75), "el_r", rot=(90, 0, 0), mat=CLOTH, seg=16))
    parts.append(cyl("tip", (hv.x, hv.y, 0.94), 0.07, 0.0, 0.1, paints[1], "el_r", rot=(90, 0, 0), mat=GLOSS, seg=16))
    assemble(body, parts, arm, OUT + "/mathias.glb")


# ====================================================================== RATOS
def rat(name, fur_c, belly_c, shirt, shorts, extra):
    reset()
    J, tp = skeleton_points(tail_n=10, tail_len=0.1, tail_a0=75, tail_a1=20)
    arm = build_armature(J)
    M = Meta()
    M.ellip((0, 0.98, 0), 0.2, (1.15, 0.85, 0.95))
    M.ellip((0, 1.24, 0.02), 0.23, (1.0, 1.15, 0.85))
    M.ellip((0, 1.44, 0), 0.22, (1.2, 0.8, 0.85))
    M.ball((0, 1.62, 0), 0.09)
    M.ellip((0, 1.86, -0.02), 0.23, (1.0, 0.95, 1.05))
    M.capsule((0, 1.82, 0.1), (0, 1.79, 0.36), 0.075)   # focinho comprido
    for s in (1, -1):
        M.ellip((s * 0.1, 1.8, 0.12), 0.09, (1, 0.85, 1))
    limbs(M, J, arm_r=(0.075, 0.065), leg_r=(0.095, 0.08), paw=0.07)
    tail_meta(M, tp, 0.03, 0.012)
    body = M.to_mesh(12000)
    pink = (0.95, 0.6, 0.65)

    def skin(p, n):
        if p.y > 1.6:
            if p.z > 0.38: return pink + (SKIN,)
            if p.z > 0.12 and p.y < 1.8: return belly_c + (FUR,)
            return fur_c + (FUR,)
        if p.z < -0.2 and p.y < 1.0: return pink + (SKIN,)   # cauda
        if p.y > 1.0 and abs(p.x) < 0.3:
            return shirt(p)
        if abs(p.x) > 0.3 and p.y > 0.9:
            if abs(p.x) > 0.58: return pink + (SKIN,)
            return fur_c + (FUR,)
        if 0.62 < p.y <= 1.0:
            return shorts + (CLOTH,)
        if p.y < 0.12: return pink + (SKIN,)
        return fur_c + (FUR,)
    paint(body, skin)
    parts = []
    for s in (1, -1):
        parts += (eye("eye%d" % s, (s * 0.1, 1.93, 0.17), 0.055, (0.15, 0.1, 0.08), "head", look=(s * 0.25, 0, 1), scl=(1, 1.15, 0.75)))
        parts.append(cyl("ear%d" % s, (s * 0.21, 2.06, -0.05), 0.17, 0.17, 0.035, fur_c + (FUR,) if False else (lambda p, n, c=fur_c: c + (FUR,)), "head", rot=(90, s * -28, 0), seg=28))
        parts.append(cyl("earin%d" % s, (s * 0.215, 2.06, -0.035), 0.12, 0.12, 0.036, pink, "head", rot=(90, s * -28, 0), seg=28, mat=SKIN))
        for k in (-1, 1):
            parts.append(cyl("wh%d%d" % (s, k), (s * 0.14, 1.8 + k * 0.02, 0.36), 0.004, 0.002, 0.3, (0.1, 0.1, 0.1), "head", rot=(0, k * 8, 90 + s * k * 10), seg=4, mat=GLOSS))
        parts.append(box("tooth%d" % s, (s * 0.018, 1.71, 0.4), (0.03, 0.06, 0.02), (1.0, 0.98, 0.85), "head", mat=GLOSS, bevel=0.005))
    parts.append(sphere("nose", (0, 1.8, 0.46), 0.04, (0.2, 0.08, 0.1), "head", mat=GLOSS))
    parts += extra(J)
    assemble(body, parts, arm, OUT + "/%s.glb" % name)


def curumim():
    def shirt(p):
        vest = abs(p.x) > 0.07 or p.z < 0.05
        return ((0.15, 0.6, 0.3) if vest else (0.95, 0.92, 0.85)) + (CLOTH,)

    def extra(J):
        cap = (0.95, 0.85, 0.15)
        return [sphere("cap", (0, 2.08, -0.04), 0.2, cap, "head", scl=(1.05, 0.48, 1.05)),
                cyl("visor", (0, 2.04, -0.24), 0.15, 0.15, 0.02, cap, "head", rot=(5, 0, 0), scl=(1, 1, 0.7)),
                cyl("sling1", (0.1, 1.1, -0.22), 0.015, 0.015, 0.18, (0.55, 0.35, 0.16), "hips", rot=(-20, 0, 15), mat=LEATHER, seg=8),
                cyl("sling2", (0.06, 1.22, -0.25), 0.012, 0.012, 0.12, (0.55, 0.35, 0.16), "hips", rot=(-20, 0, 40), mat=LEATHER, seg=8),
                cyl("sling3", (0.15, 1.21, -0.24), 0.012, 0.012, 0.12, (0.55, 0.35, 0.16), "hips", rot=(-20, 0, -10), mat=LEATHER, seg=8)]
    rat("curumim", (0.5, 0.4, 0.34), (0.85, 0.78, 0.7), shirt, (0.95, 0.5, 0.12), extra)


def gastao():
    def shirt(p):
        return (1.0, 0.8, 0.1, CLOTH)

    def extra(J):
        red = (0.88, 0.1, 0.1)
        ps = [torus("band", (0, 2.05, -0.03), 0.2, 0.028, red, "head", rot=(-12, 0, 0), scl=(1.05, 1.2, 1.05)),
              box("knot1", (0.05, 2.0, -0.26), (0.04, 0.2, 0.02), red, "head", rot=(30, 0, 20), bevel=0.005),
              box("knot2", (-0.02, 2.0, -0.26), (0.04, 0.2, 0.02), red, "head", rot=(30, 0, -20), bevel=0.005),
              extrude("seven", [(-0.07, 0.08), (0.07, 0.08), (0.07, 0.05), (-0.01, -0.09), (-0.045, -0.09), (0.03, 0.05), (-0.07, 0.05)], 0.02, (0, 1.33, 0.2), red, "spine")]
        for s in ("l", "r"):
            sx = 1 if s == "l" else -1
            ps.append(cyl("sock" + s, (sx * 0.13, 0.17, 0), 0.085, 0.085, 0.1, (0.97, 0.97, 0.97), "kn_" + s))
            ps.append(sphere("shoe" + s, (sx * 0.13, 0.08, 0.08), 0.11, (0.97, 0.97, 0.97), "kn_" + s, scl=(1.05, 0.7, 1.7), mat=LEATHER))
            ps.append(box("sole" + s, (sx * 0.13, 0.02, 0.07), (0.21, 0.04, 0.38), red, "kn_" + s, bevel=0.012))
            ps.append(box("stripe" + s, (sx * 0.24, 0.09, 0.07), (0.01, 0.04, 0.2), red, "kn_" + s, rot=(0, 0, 0), bevel=0.003))
            el, hd, _ = J["el_" + s]
            mid = Vector(el).lerp(Vector(hd), 0.7)
            ps.append(torus("wb" + s, tuple(mid), 0.07, 0.025, red, "el_" + s, rot=(0, 0, sx * 35)))
        return ps
    rat("gastao", (0.78, 0.78, 0.8), (0.96, 0.96, 0.96), shirt, (0.1, 0.25, 0.75), extra)


# ====================================================================== LÉO
def leo():
    reset()
    J, tp = skeleton_points(tail_n=5, tail_len=0.11, tail_a0=40, tail_a1=60)
    arm = build_armature(J)
    M = Meta()
    M.ellip((0, 0.98, 0), 0.22, (1.2, 0.85, 0.95))
    M.ellip((0, 1.24, 0.02), 0.26, (1.08, 1.15, 0.9))
    M.ellip((0, 1.46, 0), 0.27, (1.35, 0.85, 0.9))     # peitoral largo
    M.ball((0, 1.64, 0.0), 0.11)
    M.ellip((0, 1.88, -0.01), 0.24, (1.08, 0.95, 1.0))
    M.capsule((0, 1.83, 0.12), (0, 1.8, 0.33), 0.085)   # focinho
    for s in (1, -1):
        M.ellip((s * 0.16, 1.8, 0.08), 0.1, (1.1, 0.9, 0.9))
    limbs(M, J, arm_r=(0.1, 0.09), leg_r=(0.115, 0.1), paw=0.1)
    tail_meta(M, tp, 0.07, 0.06, bushy=0.05)
    body = M.to_mesh(12000)
    fur = (0.4, 0.43, 0.5); light = (0.88, 0.88, 0.9); jacket = (0.07, 0.07, 0.08); shirt = (0.6, 0.1, 0.1); jeans = (0.2, 0.27, 0.45)

    def skin(p, n):
        if p.y > 1.6:
            if p.z > 0.36: return (0.05, 0.05, 0.05, GLOSS)
            if (p.z > 0.12 and p.y < 1.83) or (abs(p.x) > 0.15 and p.y < 1.83 and p.z > 0.0): return light + (FUR,)
            return fur + (FUR_STRIPES,)
        if p.z < -0.2 and p.y < 1.1 and abs(p.x) < 0.2:
            t = smoothstep(0.3, 0.5, -p.z + (p.y - 1.0))
            return mix(fur, light, t) + (FUR,)
        if p.y > 0.95 and abs(p.x) < 0.36:
            front = p.z > 0.1 and abs(p.x) < 0.11
            return (shirt + (CLOTH,)) if front else (jacket + (LEATHER,))
        if abs(p.x) > 0.36 and p.y > 0.9:
            return (light + (FUR,)) if abs(p.x) > 0.6 else (fur + (FUR_STRIPES,))
        return jeans + (CLOTH,)
    paint(body, skin)
    parts = []
    for s in (1, -1):
        parts += (eye("eye%d" % s, (s * 0.11, 1.93, 0.18), 0.055, (1.0, 0.8, 0.1), "head", look=(s * 0.2, 0, 1), scl=(1.1, 0.8, 0.65)))
        parts.append(box("brow%d" % s, (s * 0.11, 1.99, 0.2), (0.13, 0.035, 0.04), (0.05, 0.05, 0.06), "head", rot=(0, 0, -s * 22), mat=FUR, bevel=0.01))
        parts.append(cyl("ear%d" % s, (s * 0.15, 2.13, -0.04), 0.11, 0.0, 0.28, (lambda p, n: (0.4, 0.43, 0.5, FUR)), "head", rot=(-8, 0, -s * 14), scl=(1, 1, 0.5), seg=4))
        parts.append(cyl("tooth%d" % s, (s * 0.04, 1.75, 0.37), 0.012, 0.0, 0.05, (1, 1, 1), "head", rot=(180, 0, 0), mat=GLOSS, seg=6))
        side = "l" if s > 0 else "r"
        el, hd, _ = J["el_" + side]
        mid = Vector(el).lerp(Vector(hd), 0.6)
        parts.append(torus("bracelet" + side, tuple(mid), 0.1, 0.022, (0.85, 0.85, 0.9), "el_" + side, rot=(0, 0, s * 35), mat=GLOSS))
        for k in range(3):
            parts.append(cyl("cl%s%d" % (side, k), (hd[0] + (k - 1) * 0.04, hd[1] - 0.09, 0.05), 0.016, 0.0, 0.08, (0.05, 0.05, 0.05), "el_" + side, rot=(20, 0, s * 35), mat=GLOSS, seg=6))
        parts.append(cyl("boot" + side, (s * 0.13, 0.2, 0), 0.12, 0.125, 0.28, (0.15, 0.1, 0.07), "kn_" + side, mat=LEATHER))
        parts.append(sphere("toe" + side, (s * 0.13, 0.07, 0.1), 0.11, (0.15, 0.1, 0.07), "kn_" + side, scl=(1.1, 0.7, 1.6), mat=LEATHER))
    parts.append(torus("chain", (0, 1.55, 0.04), 0.13, 0.012, (0.85, 0.85, 0.9), "spine", rot=(70, 0, 0), scl=(1, 1, 1.25), mat=GLOSS, seg2=6))
    parts.append(torus("belt", (0, 1.0, 0), 0.235, 0.035, (0.05, 0.05, 0.05), "hips", scl=(1.1, 1.2, 0.92), mat=LEATHER))
    parts.append(box("buckle", (0, 1.0, 0.25), (0.12, 0.09, 0.03), (0.85, 0.85, 0.9), "hips", mat=GLOSS, bevel=0.01))
    parts.append(sphere("nose", (0, 1.83, 0.42), 0.045, (0.03, 0.03, 0.03), "head", scl=(1.2, 0.9, 1), mat=GLOSS))
    assemble(body, parts, arm, OUT + "/leo.glb")


BUILD = {"fujango": fujango, "carcara": carcara, "mathias": mathias, "curumim": curumim, "leo": leo, "gastao": gastao}
for i in IDS:
    print("=== construindo", i)
    BUILD[i]()
