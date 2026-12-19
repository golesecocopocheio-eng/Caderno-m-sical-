"""Gera o "esqueleto 2D" de cada lutador a partir do recorte (assets/sprites/<id>.png).

11 ossos: 0 quadril, 1 tronco, 2 cabeça,
          3 braço frente, 4 antebraço frente, 5 braço trás, 6 antebraço trás,
          7 coxa frente, 8 canela frente, 9 coxa trás, 10 canela trás
Saídas em assets/rigs/:
  <id>_w0..w3.png  pesos (4 canais cada; 13 ossos, + 11 pé frente, 12 pé trás)
  <id>.json   juntas (coordenadas normalizadas da imagem, y para baixo)
Uso: python3 tools/make_rigs.py [ids...]   (sem ids = todos os sprites)
"""
import json, os, re, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
OUT = os.path.join(ROOT, "assets", "rigs")
WRES = 128
NAMES = ["hips", "torso", "head", "fua", "ffa", "bua", "bfa", "fth", "fsh", "bth", "bsh", "ffoot", "bfoot", "sec"]
# juntas manuais (frações da imagem, x da esquerda, y de cima)
OVERRIDE = {
    "fujango": {"neck": 0.20, "shoulder": 0.25, "hip": 0.51, "joints": {"fsh": (0.41, 0.24), "fel": (0.30, 0.32), "fhand": (0.24, 0.44),
                           "bsh": (0.66, 0.24), "bel": (0.80, 0.34), "bhand": (0.87, 0.17),
                           "fhip": (0.42, 0.53), "fknee": (0.33, 0.72), "fankle": (0.25, 0.88),
                           "bhip": (0.62, 0.53), "bknee": (0.77, 0.72), "bankle": (0.82, 0.87)}},
    "barolo": {"neck": 0.31, "shoulder": 0.33, "hip": 0.54, "joints": {"fsh": (0.36, 0.31), "fel": (0.27, 0.36), "fhand": (0.21, 0.43),
                          "bsh": (0.66, 0.32), "bel": (0.74, 0.42), "bhand": (0.84, 0.43),
                          "fhip": (0.45, 0.57), "fknee": (0.36, 0.72), "fankle": (0.27, 0.88),
                          "bhip": (0.66, 0.57), "bknee": (0.79, 0.70), "bankle": (0.85, 0.86)},
               # espaguete na mão da frente, rolo de massa na mão de trás
               "attach": {"ffa": [(0.0, 0.25, 0.31, 0.79), (0.31, 0.40, 0.41, 0.62)], "bfa": [(0.77, 0.0, 1.0, 0.56)]}},
    "curumim": {"neck": 0.22, "shoulder": 0.27, "hip": 0.60, "joints": {"fsh": (0.60, 0.28), "fel": (0.68, 0.38), "fhand": (0.78, 0.26),
                           "bsh": (0.33, 0.27), "bel": (0.22, 0.37), "bhand": (0.37, 0.45),
                           "fhip": (0.58, 0.62), "fknee": (0.68, 0.74), "fankle": (0.78, 0.86),
                           "bhip": (0.40, 0.62), "bknee": (0.27, 0.74), "bankle": (0.17, 0.85)},
               # a guitarra fica presa ao corpo (as mãos saem dela para golpear)
               "attach": {"torso": [(0.22, 0.44, 0.66, 0.66), (0.40, 0.33, 0.64, 0.44), (0.82, 0.12, 1.0, 0.24)]}},
    "leo": {"neck": 0.22, "shoulder": 0.25, "hip": 0.53, "joints": {"fsh": (0.45, 0.24), "fel": (0.28, 0.37), "fhand": (0.20, 0.52),
                       "bsh": (0.75, 0.27), "bel": (0.88, 0.42), "bhand": (0.88, 0.28),
                       "fhip": (0.42, 0.56), "fknee": (0.30, 0.70), "fankle": (0.17, 0.86),
                       "bhip": (0.68, 0.56), "bknee": (0.88, 0.66), "bankle": (0.82, 0.86)},
            "attach": {"hips": [(0.41, 0.62, 0.58, 0.95)]}},
    "mathias": {"neck": 0.18, "shoulder": 0.24, "hip": 0.52, "joints": {"fsh": (0.45, 0.24), "fel": (0.35, 0.31), "fhand": (0.27, 0.40),
                           "bsh": (0.73, 0.25), "bel": (0.80, 0.38), "bhand": (0.88, 0.48),
                           "fhip": (0.45, 0.55), "fknee": (0.33, 0.75), "fankle": (0.25, 0.88),
                           "bhip": (0.66, 0.55), "bknee": (0.80, 0.70), "bankle": (0.78, 0.88)},
                # pincel na mão da frente, paleta na mão de trás
                "attach": {"ffa": [(0.0, 0.42, 0.22, 0.68), (0.17, 0.40, 0.27, 0.47)], "bfa": [(0.77, 0.34, 1.0, 0.53)], "hips": [(0.53, 0.47, 0.66, 0.90)]}},
    "jurema": {"joints": {'fsh': (0.644, 0.296), 'fel': (0.798, 0.395), 'fhand': (0.74, 0.224), 'bsh': (0.269, 0.29), 'bel': (0.221, 0.395), 'bhand': (0.26, 0.501), 'fhip': (0.635, 0.599), 'fknee': (0.692, 0.771), 'fankle': (0.788, 0.922), 'bhip': (0.365, 0.599), 'bknee': (0.337, 0.777), 'bankle': (0.25, 0.938)}},
    "ze": {"joints": {'fsh': (0.737, 0.295), 'fel': (0.849, 0.443), 'fhand': (0.801, 0.487), 'bsh': (0.272, 0.295), 'bel': (0.071, 0.387), 'bhand': (0.218, 0.222)}},
    "ratoneon": {"joints": {'fsh': (0.731, 0.314), 'fel': (0.846, 0.479), 'fhand': (0.923, 0.622), 'bsh': (0.327, 0.314), 'bel': (0.231, 0.465), 'bhand': (0.188, 0.615), 'fhip': (0.635, 0.602), 'fknee': (0.76, 0.779), 'fankle': (0.76, 0.943), 'bhip': (0.452, 0.602), 'bknee': (0.433, 0.779), 'bankle': (0.427, 0.943)}},
}


def seg_dist(xx, yy, p, q):
    px, py = p; qx, qy = q
    vx, vy = qx - px, qy - py
    L = max(vx * vx + vy * vy, 1e-6)
    t = np.clip(((xx - px) * vx + (yy - py) * vy) / L, 0, 1)
    return np.hypot(xx - (px + t * vx), yy - (py + t * vy))


def faces():
    src = open(os.path.join(ROOT, "scripts", "char_db.gd"), encoding="utf-8").read()
    res = {}
    for m in re.finditer(r'^\t"(\w+)": \{(.*?)^\t\},', src, re.S | re.M):
        f = re.search(r'"face": (-?\d)', m.group(2))
        if f: res[m.group(1)] = int(f.group(1))
    return res


def track_leg(a, side_mask, y0, y1, x_start):
    """Segue a perna linha a linha (ignora rabo e outros pedaços)."""
    H, W = a.shape
    leg = np.zeros_like(a)
    cx = x_start
    centers = {}
    for y in range(int(y0), int(y1) + 1):
        row = a[y] & side_mask[y]
        xs = np.where(row)[0]
        if len(xs) == 0:
            continue
        # quebra em trechos contínuos
        splits = np.where(np.diff(xs) > 2)[0]
        runs = np.split(xs, splits + 1)
        best = min(runs, key=lambda r: abs((r[0] + r[-1]) / 2 - cx))
        if abs((best[0] + best[-1]) / 2 - cx) > W * 0.18:
            continue
        leg[y, best[0]:best[-1] + 1] = True
        cx = 0.7 * cx + 0.3 * (best[0] + best[-1]) / 2
        centers[y] = (best[0] + best[-1]) / 2
    return leg, centers


def rig(id_, face):
    im = Image.open(os.path.join(SPR, id_ + ".png")).convert("RGBA")
    a = np.array(im)[..., 3] > 60
    H, W = a.shape
    ys = np.where(a.any(1))[0]; top, bot = ys[0], ys[-1]; h = bot - top
    o = OVERRIDE.get(id_, {})
    Y = lambda f: top + h * f
    neck_y = Y(o.get("neck", 0.21)); sh_y = Y(o.get("shoulder", 0.29)); hip_y = Y(o.get("hip", 0.56))
    rows = []
    for r in range(int(sh_y + (hip_y - sh_y) * 0.55), int(hip_y)):
        xs = np.where(a[r])[0]
        if len(xs): rows.append((xs[0], xs[-1]))
    ws = np.array(rows)
    cx = float(np.median((ws[:, 0] + ws[:, 1]) / 2)) + o.get("cx", 0.0) * h
    hw = min(float(np.median(ws[:, 1] - ws[:, 0])) / 2, h * 0.16)
    head_cols = np.where(a[top:int(neck_y)].any(0))[0]
    hx = float(np.mean(head_cols)) if len(head_cols) else cx
    fs = face
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    rel = (xx - cx) * fs
    J = {}
    # ---------------- pernas
    leg_y0 = hip_y + h * 0.02
    legs = {}
    for name, sgn in (("f", 1), ("b", -1)):
        side = (rel * sgn) >= -hw * 0.1
        start = cx + fs * sgn * hw * 0.45
        leg, cen = track_leg(a, side, leg_y0, bot, start)
        legs[name] = leg
        ky = hip_y + (bot - hip_y) * 0.5
        ay = bot - (bot - hip_y) * 0.1
        def cy(y):
            ks = [k for k in cen if abs(k - y) < h * 0.03]
            return float(np.mean([cen[k] for k in ks])) if ks else start
        J[name + "hip"] = (cy(leg_y0 + h * 0.03), hip_y + h * 0.04)
        J[name + "knee"] = (cy(ky), ky)
        J[name + "ankle"] = (cy(ay), ay)
    # ---------------- braços
    arm_band = (yy > sh_y - h * 0.08) & (yy < hip_y + h * 0.04)
    arms = {}
    manual = o.get("joints", {})
    R = h * 0.075
    for name, sgn in (("f", 1), ("b", -1)):
        sh = (cx + fs * sgn * hw * 0.85, sh_y)
        reg = arm_band & a & ((rel * sgn) > hw * 0.6)
        py, px = np.where(reg)
        if len(px) >= 30:
            # punho = ponto mais para fora na altura do peito
            score = (px - cx) * fs * sgn - 0.6 * np.abs(py - (sh_y + h * 0.1))
            sel = score >= np.percentile(score, 98)
            hand = (float(px[sel].mean()), float(py[sel].mean()))
        else:
            hand = (sh[0] + fs * sgn * h * 0.08, sh[1] + h * 0.18)
        el = (sh[0] * 0.45 + hand[0] * 0.55 + fs * sgn * h * 0.02, max(sh[1], hand[1]) + h * 0.07)
        if name + "sh" in manual: sh = tuple(np.array(manual[name + "sh"]) * [W, H])
        if name + "el" in manual: el = tuple(np.array(manual[name + "el"]) * [W, H])
        if name + "hand" in manual: hand = tuple(np.array(manual[name + "hand"]) * [W, H])
        J[name + "sh"] = sh; J[name + "el"] = el; J[name + "hand"] = hand
        d1 = seg_dist(xx, yy, sh, el); d2 = seg_dist(xx, yy, el, hand)
        near = a & (np.minimum(d1, d2) < R) & (yy > neck_y)
        dh = np.hypot(xx - hand[0], yy - hand[1])
        near |= a & (dh < R * 1.4) & (yy > neck_y - h * 0.03)
        arms[name] = (near & (d1 < d2), near & (d1 >= d2))
    for key in ("fhip", "fknee", "fankle", "bhip", "bknee", "bankle"):
        if key in manual:
            J[key] = tuple(np.array(manual[key]) * [W, H])
    J["neck"] = (hx, neck_y); J["hip"] = (cx, hip_y)
    # ---------------- máscaras
    m = {}
    m["fua"], m["ffa"] = arms["f"]; m["bua"], m["bfa"] = arms["b"]
    armall = m["fua"] | m["ffa"] | m["bua"] | m["bfa"]
    # pernas: cada pixel abaixo do quadril vai para o osso de perna mais próximo
    below = a & (yy > hip_y - h * 0.02) & ~armall
    segs = {}
    for name in ("f", "b"):
        segs[name + "th"] = seg_dist(xx, yy, J[name + "hip"], J[name + "knee"])
        segs[name + "sh"] = seg_dist(xx, yy, J[name + "knee"], J[name + "ankle"])
        # pé: região em volta do tornozelo até a sola
        fa = J[name + "ankle"]
        segs[name + "sh"] = np.minimum(segs[name + "sh"], np.hypot((xx - fa[0]) * 0.6, np.maximum(yy - fa[1], 0) * 0.3 + np.maximum(fa[1] - yy, 0)))
    keys = ["fth", "fsh", "bth", "bsh"]
    stack = np.stack([segs[k] for k in keys])
    nearest = np.argmin(stack, 0); dmin = stack.min(0)
    tracked = legs["f"] | legs["b"]
    legzone = below & ((dmin < h * 0.11) | tracked | (yy > bot - h * 0.15))
    for i, k in enumerate(keys):
        m[k] = legzone & (nearest == i)
    # pé (abaixo do tornozelo) fica com o osso do pé, que não gira com a canela
    for name in ("f", "b"):
        ay = J[name + "ankle"][1] - h * 0.015
        m[name + "foot"] = m[name + "sh"] & (yy > ay)
        m[name + "sh"] = m[name + "sh"] & ~m[name + "foot"]
    legall = legzone
    m["head"] = (yy < neck_y) & ~armall
    m["hips"] = (yy >= hip_y - h * 0.06) & ~armall & ~legall & (yy >= neck_y)
    m["torso"] = (yy >= neck_y) & (yy < hip_y - h * 0.06) & ~armall
    # movimento secundário: partes soltas fora da coluna do corpo (rabo, saia, acessórios)
    out_col = np.abs(xx - cx) > hw * 1.15
    loose = a & (yy > neck_y + h * 0.1) & ~armall & ~legall
    sec = loose & out_col
    lab, n = ndimage.label(sec)
    if n:
        sz = ndimage.sum(sec, lab, range(1, n + 1))
        sec = np.isin(lab, 1 + np.where(sz > h * h * 0.002)[0])
    m["sec"] = sec
    m["hips"] = m["hips"] & ~sec
    m["torso"] = m["torso"] & ~sec
    if sec.any():
        py, px = np.where(sec)
        side = np.sign(np.mean(px) - cx) or -fs
        J["sec"] = (cx + side * hw * 0.95, float(np.clip(np.mean(py), hip_y - h * 0.1, hip_y + h * 0.08)))
    else:
        J["sec"] = (cx - fs * hw, hip_y)
    # objetos presos a um osso (armas, instrumentos): caixas em frações da imagem
    for bone, boxes in o.get("attach", {}).items():
        for (x0, y0, x1, y1) in boxes:
            bx = a & (xx >= x0 * W) & (xx <= x1 * W) & (yy >= y0 * H) & (yy <= y1 * H)
            for k in NAMES:
                m[k] = m[k] & ~bx
            m[bone] = m[bone] | bx
    sig = h * 0.025
    wl = [ndimage.gaussian_filter(m[k].astype(float), sig) for k in NAMES]
    # pixels sem dono (rabo, saia larga...) seguem o quadril
    tot = sum(wl)
    wl[0] = wl[0] + np.where(tot < 0.05, 0.2, 0.0)
    tot = np.maximum(sum(wl), 1e-4)
    wl = [w / tot for w in wl]
    os.makedirs(OUT, exist_ok=True)
    rw = max(8, int(round(WRES * W / H)))
    for t in range(4):
        ch = [np.clip(w * 255, 0, 255).astype(np.uint8) for w in wl[t * 4:t * 4 + 4]]
        while len(ch) < 4: ch.append(np.zeros_like(ch[0]))
        Image.fromarray(np.dstack(ch), "RGBA").resize((rw, WRES), Image.BILINEAR).save(os.path.join(OUT, "%s_w%d.png" % (id_, t)))
        open(os.path.join(OUT, "%s_w%d.png.import" % (id_, t)), "w").write(
            '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/rigs/%s_w%d.png"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=false\nprocess/fix_alpha_border=false\nprocess/premult_alpha=false\n' % (id_, t))
    piv = {k: [float(v[0]) / W, float(v[1]) / H] for k, v in J.items()}
    piv["body_h"] = h / H; piv["bottom"] = bot / H
    json.dump(piv, open(os.path.join(OUT, id_ + ".json"), "w"), indent=1)
    for old in (id_ + "_w0.png",):
        pass
    return im, wl, J


def debug_sheet(items, path, tw=190, th=300):
    cols = [(255, 160, 0), (60, 140, 255), (255, 255, 255), (255, 40, 40), (255, 150, 150), (180, 0, 200), (230, 140, 255),
            (40, 220, 40), (170, 255, 120), (0, 120, 60), (90, 170, 120), (255, 255, 0), (0, 255, 255), (255, 0, 255)]
    tiles = []
    for id_, im, wl, J in items:
        arr = np.array(im).astype(float)
        over = sum(w[..., None] * np.array(c) for w, c in zip(wl, cols))
        base = np.where(arr[..., 3:4] > 60, arr[..., :3] * 0.4 + over * 0.6, 30)
        t = Image.fromarray(base.astype(np.uint8)); d = ImageDraw.Draw(t)
        for chain in (("fsh", "fel", "fhand"), ("bsh", "bel", "bhand"), ("fhip", "fknee", "fankle"), ("bhip", "bknee", "bankle")):
            pts = [J[k] for k in chain]
            d.line(pts, fill=(255, 255, 0), width=5)
            for x, y in pts:
                d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=(255, 255, 0), outline=(0, 0, 0))
        d.text((6, 6), id_, fill=(255, 255, 255))
        t.thumbnail((tw, th)); tiles.append(t)
    c = 8; r = (len(tiles) + c - 1) // c
    c = min(c, len(tiles)); sheet = Image.new("RGB", (c * tw, r * th), (20, 20, 20))
    for i, t in enumerate(tiles):
        sheet.paste(t, ((i % c) * tw, (i // c) * th))
    sheet.save(path)


if __name__ == "__main__":
    fc = faces()
    ids = sys.argv[1:] or sorted(f[:-4] for f in os.listdir(SPR) if f.endswith(".png"))
    items = [(i,) + rig(i, fc.get(i, 1)) for i in ids]
    big = len(items) <= 2
    debug_sheet(items, "/home/claude/shots/rigs.jpg", 520 if big else 190, 800 if big else 300)
    print(len(items), "rigs")
