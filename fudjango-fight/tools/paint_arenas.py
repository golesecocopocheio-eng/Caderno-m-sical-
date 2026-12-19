"""Pinta os cenários 2D (estilo arcade) em camadas: fundo (céu e montanhas) e meio (construções).
Saída: assets/arenas/<tema>_far.png (opaco) e <tema>_mid.png (transparente).
Uso: python3 tools/paint_arenas.py [temas...]"""
import math, os, random, sys
import cairocffi as cairo

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "arenas")
FW, FH = 2048, 768      # camada de fundo
MW, MH = 2048, 640      # camada do meio
HZ = 0.80               # horizonte no fundo (fração da altura)


def rgb(h, a=1.0):
    h = h.lstrip("#")
    return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)


def mix(c1, c2, t):
    return tuple(c1[i] + (c2[i] - c1[i]) * t for i in range(4))


def surf(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    return s, cairo.Context(s)


def vgrad(cr, x, y, w, h, stops):
    g = cairo.LinearGradient(0, y, 0, y + h)
    for p, c in stops:
        g.add_color_stop_rgba(p, *c)
    cr.set_source(g); cr.rectangle(x, y, w, h); cr.fill()


def poly(cr, pts, col, stroke=None, lw=3):
    cr.move_to(*pts[0])
    for p in pts[1:]:
        cr.line_to(*p)
    cr.close_path()
    cr.set_source_rgba(*col)
    if stroke:
        cr.fill_preserve(); cr.set_source_rgba(*stroke); cr.set_line_width(lw); cr.stroke()
    else:
        cr.fill()


def rect(cr, x, y, w, h, col, stroke=None, lw=3):
    poly(cr, [(x, y), (x + w, y), (x + w, y + h), (x, y + h)], col, stroke, lw)


def circle(cr, x, y, r, col):
    cr.arc(x, y, r, 0, 2 * math.pi); cr.set_source_rgba(*col); cr.fill()


def ridge(cr, rng, base, amp, rough, col, w=FW, steps=9, top=None):
    """Montanhas: linha recortada (deslocamento do ponto médio)."""
    pts = [0.0, 0.0]
    for _ in range(steps):
        np_ = []
        n = len(pts)
        for i in range(n - 1):
            np_.append(pts[i])
            np_.append((pts[i] + pts[i + 1]) / 2 + rng.uniform(-1, 1) * rough)
        np_.append(pts[-1]); pts = np_; rough *= 0.55
    xs = [i * w / (len(pts) - 1) for i in range(len(pts))]
    cr.move_to(0, FH)
    for x, p in zip(xs, pts):
        cr.line_to(x, base - amp * 0.5 - p * amp)
    cr.line_to(w, FH); cr.close_path()
    if top:
        g = cairo.LinearGradient(0, base - amp * 1.3, 0, base)
        g.add_color_stop_rgba(0, *top); g.add_color_stop_rgba(1, *col); cr.set_source(g)
    else:
        cr.set_source_rgba(*col)
    cr.fill()


def peak(cr, x, base, w, h, col, snow=None, shade=None):
    poly(cr, [(x - w / 2, base), (x, base - h), (x + w / 2, base)], col)
    if shade:
        poly(cr, [(x, base - h), (x + w / 2, base), (x + w * 0.08, base)], shade)
    if snow:
        sh = h * 0.28
        poly(cr, [(x - w / 2 * sh / h, base - h + sh), (x, base - h), (x + w / 2 * sh / h, base - h + sh),
                  (x + w * 0.06, base - h + sh * 0.75), (x - w * 0.02, base - h + sh * 1.05), (x - w * 0.1, base - h + sh * 0.8)], snow)


def clouds(cr, rng, n, y0, y1, col, w=FW):
    for _ in range(n):
        x = rng.uniform(0, w); y = rng.uniform(y0, y1); s = rng.uniform(40, 110)
        for k in range(5):
            circle(cr, x + (k - 2) * s * 0.45, y + rng.uniform(-0.2, 0.15) * s, s * rng.uniform(0.35, 0.6), col)


def sun(cr, x, y, r, col, glow):
    g = cairo.RadialGradient(x, y, r * 0.5, x, y, r * 4)
    g.add_color_stop_rgba(0, *glow); g.add_color_stop_rgba(1, glow[0], glow[1], glow[2], 0)
    cr.set_source(g); cr.arc(x, y, r * 4, 0, 2 * math.pi); cr.fill()
    circle(cr, x, y, r, col)


def sky(cr, top, mid, hor):
    vgrad(cr, 0, 0, FW, FH, [(0, top), (0.55, mid), (HZ, hor), (1, hor)])


def ground_line(cr, col):
    vgrad(cr, 0, FH * HZ - 2, FW, FH * (1 - HZ) + 2, [(0, col), (1, mix(col, rgb("000000"), 0.15))])


# ---------------------------------------------------------------- telhados e casas
def curved_roof(cr, x, y, w, h, col, edge, lift=0.35):
    """Telhado oriental: abas curvadas para cima."""
    cr.move_to(x - w * 0.12, y - h * lift)
    cr.curve_to(x + w * 0.1, y, x + w * 0.25, y - h * 0.2, x + w * 0.5, y - h)
    cr.curve_to(x + w * 0.75, y - h * 0.2, x + w * 0.9, y, x + w * 1.12, y - h * lift)
    cr.line_to(x + w * 1.0, y + h * 0.05); cr.line_to(x, y + h * 0.05); cr.close_path()
    cr.set_source_rgba(*col); cr.fill_preserve(); cr.set_source_rgba(*edge); cr.set_line_width(3); cr.stroke()


def pagoda(cr, x, base, w, floors, wall, roof, edge, trim):
    y = base
    fw = w
    for i in range(floors):
        fh = w * 0.32 * (0.92 ** i)
        rect(cr, x - fw * 0.38, y - fh, fw * 0.76, fh, wall, edge, 2)
        for k in range(3):
            rect(cr, x - fw * 0.3 + k * fw * 0.22, y - fh * 0.8, fw * 0.12, fh * 0.6, trim)
        y -= fh
        curved_roof(cr, x - fw * 0.55, y, fw * 1.1, fw * 0.22, roof, edge)
        y -= fw * 0.12
        fw *= 0.82
    rect(cr, x - 3, y - w * 0.35, 6, w * 0.35, edge)
    circle(cr, x, y - w * 0.35, 7, trim)


def lantern(cr, x, y, r, col):
    cr.move_to(x, y - r * 2.2); cr.line_to(x, y - r * 1.2); cr.set_source_rgba(0.1, 0.05, 0.05, 1); cr.set_line_width(2); cr.stroke()
    cr.save(); cr.translate(x, y); cr.scale(1, 1.25); cr.arc(0, 0, r, 0, 2 * math.pi); cr.restore()
    cr.set_source_rgba(*col); cr.fill()
    g = cairo.RadialGradient(x, y, 0, x, y, r * 3)
    g.add_color_stop_rgba(0, col[0], col[1], col[2], 0.35); g.add_color_stop_rgba(1, col[0], col[1], col[2], 0)
    cr.set_source(g); cr.arc(x, y, r * 3, 0, 2 * math.pi); cr.fill()
    rect(cr, x - r * 0.6, y - r * 1.3, r * 1.2, r * 0.25, rgb("2a1208"))
    rect(cr, x - r * 0.6, y + r * 1.05, r * 1.2, r * 0.25, rgb("2a1208"))


def pine(cr, x, base, h, col, snow=None):
    rect(cr, x - h * 0.03, base - h * 0.15, h * 0.06, h * 0.15, rgb("3b2414"))
    for i in range(4):
        t = i / 4
        y = base - h * 0.12 - t * h * 0.8
        w = h * (0.42 - t * 0.28)
        poly(cr, [(x - w, y), (x, y - h * 0.35), (x + w, y)], col)
        if snow:
            poly(cr, [(x - w * 0.5, y - h * 0.17), (x, y - h * 0.35), (x + w * 0.5, y - h * 0.17), (x, y - h * 0.22)], snow)


def round_tree(cr, x, base, h, trunk, leaves, rng, blossoms=None):
    rect(cr, x - h * 0.05, base - h * 0.45, h * 0.1, h * 0.45, trunk)
    for k in range(7):
        circle(cr, x + rng.uniform(-0.3, 0.3) * h, base - h * 0.55 - rng.uniform(0, 0.4) * h, h * rng.uniform(0.18, 0.28), leaves)
    if blossoms:
        for k in range(40):
            circle(cr, x + rng.uniform(-0.45, 0.45) * h, base - h * 0.5 - rng.uniform(0, 0.55) * h, rng.uniform(3, 7), blossoms)


def palm(cr, x, base, h, lean, trunk, leaf):
    cr.move_to(x, base)
    cr.curve_to(x + lean * 0.3, base - h * 0.4, x + lean * 0.8, base - h * 0.75, x + lean, base - h)
    cr.set_source_rgba(*trunk); cr.set_line_width(h * 0.05); cr.stroke()
    tx, ty = x + lean, base - h
    for a in range(-80, 260, 40):
        ra = math.radians(a)
        ex, ey = tx + math.cos(ra) * h * 0.38, ty + math.sin(ra) * h * 0.18 + h * 0.1
        cr.move_to(tx, ty); cr.curve_to(tx + math.cos(ra) * h * 0.2, ty - h * 0.12, ex, ey - h * 0.05, ex, ey)
        cr.set_source_rgba(*leaf); cr.set_line_width(h * 0.045); cr.stroke()


def windows(cr, x, y, w, h, nx, ny, col, frame=None):
    for i in range(nx):
        for j in range(ny):
            wx = x + (i + 0.5) * w / nx - w / nx * 0.22
            wy = y + (j + 0.5) * h / ny - h / ny * 0.28
            rect(cr, wx, wy, w / nx * 0.44, h / ny * 0.5, col, frame, 2)


def bricks(cr, x, y, w, h, col, rng):
    for j in range(int(h // 18)):
        off = 0 if j % 2 == 0 else 22
        for i in range(int(w // 44) + 1):
            bx = x + i * 44 - off
            if bx < x or bx + 40 > x + w:
                continue
            rect(cr, bx, y + j * 18 + 2, 40, 14, mix(col, rgb("000000"), rng.uniform(0.02, 0.12)))


def save(s, name):
    os.makedirs(OUT, exist_ok=True)
    s.write_to_png(os.path.join(OUT, name))


# ================================================================ CHINA (dinastia antiga)
def china():
    rng = random.Random(1)
    s, cr = surf(FW, FH)
    sky(cr, rgb("3a2c6b"), rgb("c8607a"), rgb("ffb46a"))
    sun(cr, 1350, FH * 0.55, 70, rgb("fff0c0"), rgb("ffd28a", 0.8))
    clouds(cr, rng, 7, 90, 260, rgb("ffd9c8", 0.35))
    # montanhas cársticas (picos altos e arredondados), em camadas de névoa
    for layer, (col, base, hmax) in enumerate([(rgb("8a7aa8"), FH * 0.78, 330), (rgb("6c6090"), FH * 0.8, 260), (rgb("4d4470"), FH * 0.82, 190)]):
        x = -60
        while x < FW + 60:
            w = rng.uniform(110, 200); h = rng.uniform(0.5, 1.0) * hmax
            cr.move_to(x - w / 2, base)
            cr.curve_to(x - w / 2, base - h * 0.9, x - w * 0.25, base - h, x, base - h)
            cr.curve_to(x + w * 0.25, base - h, x + w / 2, base - h * 0.9, x + w / 2, base)
            cr.close_path(); cr.set_source_rgba(*col); cr.fill()
            x += w * rng.uniform(0.55, 0.8)
        vgrad(cr, 0, base - 60, FW, 70, [(0, rgb("ffb46a", 0)), (1, rgb("ffc890", 0.45))])
    # Grande Muralha serpenteando no morro
    cr.move_to(0, FH * 0.74)
    pts = [(0, 0.74), (300, 0.7), (520, 0.76), (800, 0.71), (1100, 0.77), (1400, 0.72), (1700, 0.75), (2048, 0.7)]
    for x, y in pts[1:]:
        cr.line_to(x, FH * y)
    cr.set_source_rgba(*rgb("5a3e3a")); cr.set_line_width(14); cr.stroke()
    for x, y in pts[1:-1]:
        rect(cr, x - 14, FH * y - 34, 28, 34, rgb("5a3e3a"))
        poly(cr, [(x - 20, FH * y - 34), (x, FH * y - 50), (x + 20, FH * y - 34)], rgb("3a2626"))
    ground_line(cr, rgb("a07850"))
    save(s, "china_far.png")
    # meio: templo, portal vermelho, lanternas, pinheiros
    s, cr = surf(MW, MH)
    B = MH
    for x in (120, 1880):
        pine(cr, x, B, 330, rgb("2f4a30"))
    pagoda(cr, 420, B, 300, 4, rgb("e8dcc0"), rgb("2b6a5a"), rgb("1c1410"), rgb("b02020"))
    # portal (paifang)
    gx = 1024
    for px in (gx - 230, gx - 90, gx + 90, gx + 230):
        rect(cr, px - 14, B - 300, 28, 300, rgb("c0281e"), rgb("1c1410"), 2)
        rect(cr, px - 24, B - 20, 48, 20, rgb("6a5040"))
    rect(cr, gx - 270, B - 300, 540, 34, rgb("c0281e"), rgb("1c1410"), 2)
    rect(cr, gx - 60, B - 290, 120, 70, rgb("1a2a50"), rgb("e0b030"), 3)
    curved_roof(cr, gx - 290, B - 300, 580, 70, rgb("2b6a5a"), rgb("1c1410"))
    curved_roof(cr, gx - 150, B - 352, 300, 55, rgb("2b6a5a"), rgb("1c1410"))
    for px in range(gx - 260, gx + 280, 104):
        lantern(cr, px, B - 230, 16, rgb("ff3a2a"))
    # casa com muro branco e telhado
    rect(cr, 1380, B - 210, 420, 210, rgb("ece2cc"), rgb("1c1410"), 2)
    windows(cr, 1400, B - 190, 380, 120, 4, 1, rgb("8a1c1c"), rgb("1c1410"))
    rect(cr, 1550, B - 120, 80, 120, rgb("6a2a1a"), rgb("1c1410"), 2)
    curved_roof(cr, 1360, B - 210, 460, 80, rgb("3a3a44"), rgb("1c1410"))
    for x in (1440, 1740):
        lantern(cr, x, B - 150, 14, rgb("ff4a2a"))
    save(s, "china_mid.png")


# ================================================================ JAPÃO (era feudal)
def japao():
    rng = random.Random(2)
    s, cr = surf(FW, FH)
    sky(cr, rgb("2e3f7a"), rgb("e07a8a"), rgb("ffd0a0"))
    sun(cr, 560, FH * 0.42, 85, rgb("ff4a3a"), rgb("ff8a6a", 0.5))
    clouds(cr, rng, 6, 80, 230, rgb("ffe0e8", 0.3))
    peak(cr, 1250, FH * 0.8, 1100, 420, rgb("6a6aa0"), snow=rgb("f4f4ff"), shade=rgb("55558a"))  # monte Fuji
    ridge(cr, rng, FH * 0.84, 120, 0.6, rgb("3f4a6a"), top=rgb("5a6488"))
    ridge(cr, rng, FH * 0.88, 70, 0.5, rgb("2c3a50"))
    ground_line(cr, rgb("8a7050"))
    save(s, "japao_far.png")
    s, cr = surf(MW, MH)
    B = MH
    # castelo japonês
    cx = 1500
    poly(cr, [(cx - 260, B), (cx - 220, B - 120), (cx + 220, B - 120), (cx + 260, B)], rgb("8a8478"), rgb("2a2620"), 2)
    y = B - 120
    w = 380
    for i in range(4):
        h = 70 - i * 6
        rect(cr, cx - w / 2, y - h, w, h, rgb("f2eee4"), rgb("2a2620"), 2)
        windows(cr, cx - w / 2 + 10, y - h + 8, w - 20, h - 16, 5 - i, 1, rgb("2a2620"))
        y -= h
        curved_roof(cr, cx - w / 2 - 40, y, w + 80, 50, rgb("3a4a50"), rgb("1a1a1a"))
        y -= 18; w *= 0.78
    # torii
    tx = 640
    for px in (tx - 170, tx + 170):
        poly(cr, [(px - 16, B), (px - 11, B - 330), (px + 11, B - 330), (px + 16, B)], rgb("e0301c"), rgb("1a1a1a"), 2)
    rect(cr, tx - 210, B - 290, 420, 24, rgb("e0301c"), rgb("1a1a1a"), 2)
    cr.move_to(tx - 260, B - 340); cr.curve_to(tx - 100, B - 325, tx + 100, B - 325, tx + 260, B - 340)
    cr.line_to(tx + 240, B - 315); cr.curve_to(tx + 100, B - 305, tx - 100, B - 305, tx - 240, B - 315); cr.close_path()
    cr.set_source_rgba(*rgb("1a1a1a")); cr.fill()
    rect(cr, tx - 22, B - 325, 44, 50, rgb("e0301c"), rgb("1a1a1a"), 2)
    # cerejeiras
    for x, h in ((140, 300), (330, 230), (1000, 260), (1900, 300)):
        round_tree(cr, x, B, h, rgb("3a2418"), rgb("f2a6c0"), rng, blossoms=rgb("fff0f6"))
    # lanternas de pedra
    for x in (860, 1180):
        rect(cr, x - 10, B - 90, 20, 90, rgb("8a8a82"))
        rect(cr, x - 30, B - 120, 60, 30, rgb("9a9a92"))
        poly(cr, [(x - 40, B - 120), (x, B - 150), (x + 40, B - 120)], rgb("6a6a62"))
    save(s, "japao_mid.png")


# ================================================================ BRASIL (colonial)
def brasil():
    rng = random.Random(3)
    s, cr = surf(FW, FH)
    sky(cr, rgb("2a78d0"), rgb("6ab4f0"), rgb("d8f0ff"))
    sun(cr, 1650, 150, 60, rgb("fffbe0"), rgb("fff4b0", 0.6))
    clouds(cr, rng, 9, 70, 300, rgb("ffffff", 0.85))
    # morros arredondados (tipo Pão de Açúcar) e mar
    vgrad(cr, 0, FH * 0.7, FW, FH * 0.12, [(0, rgb("2a8ac0")), (1, rgb("1a6aa0"))])
    for x, w, h in ((300, 260, 300), (520, 180, 190), (1450, 320, 240), (1800, 260, 330)):
        cr.move_to(x - w / 2, FH * 0.76)
        cr.curve_to(x - w * 0.45, FH * 0.76 - h * 1.1, x + w * 0.2, FH * 0.76 - h * 1.15, x + w / 2, FH * 0.76)
        cr.close_path(); cr.set_source_rgba(*rgb("3a7a48")); cr.fill()
    ridge(cr, rng, FH * 0.84, 90, 0.5, rgb("2f6a3a"), top=rgb("4a9a52"))
    ground_line(cr, rgb("9a8a70"))
    save(s, "brasil_far.png")
    s, cr = surf(MW, MH)
    B = MH
    # casario colonial colorido (Pelourinho / Ouro Preto)
    cols = ["f2c84a", "3a8ad0", "e86a5a", "f2f0e6", "6ac08a", "f29a3a", "c86ab0"]
    x = 0
    i = 0
    while x < MW:
        w = rng.uniform(170, 230); h = rng.uniform(190, 260)
        c = rgb(cols[i % len(cols)])
        if 880 < x < 1300:
            x = 1300; continue
        rect(cr, x, B - h, w, h, c, rgb("2a2018"), 2)
        rect(cr, x, B - h, w, 14, rgb("f8f4ea"))
        windows(cr, x + 10, B - h + 26, w - 20, h * 0.45, 3, 2 if h > 220 else 1, rgb("2a6a5a"), rgb("f8f4ea"))
        rect(cr, x + w / 2 - 24, B - 90, 48, 90, rgb("6a3a1a"), rgb("f8f4ea"), 3)
        poly(cr, [(x - 8, B - h), (x + w / 2, B - h - 50), (x + w + 8, B - h)], rgb("b04a2a"), rgb("2a2018"), 2)
        x += w + 4; i += 1
    # igreja barroca branca com azul
    cx = 1090
    rect(cr, cx - 190, B - 330, 380, 330, rgb("f8f6ee"), rgb("2a2018"), 2)
    for tx in (cx - 190, cx + 110):
        rect(cr, tx, B - 450, 80, 450, rgb("f8f6ee"), rgb("2a2018"), 2)
        poly(cr, [(tx - 6, B - 450), (tx + 40, B - 520), (tx + 86, B - 450)], rgb("2a6ac0"), rgb("2a2018"), 2)
        rect(cr, tx + 25, B - 420, 30, 46, rgb("2a2018"))
        rect(cr, tx + 38, B - 545, 4, 30, rgb("e0b030")); rect(cr, tx + 30, B - 535, 20, 4, rgb("e0b030"))
    cr.move_to(cx - 110, B - 330); cr.curve_to(cx - 60, B - 400, cx + 60, B - 400, cx + 110, B - 330); cr.close_path()
    cr.set_source_rgba(*rgb("f8f6ee")); cr.fill_preserve(); cr.set_source_rgba(*rgb("2a2018")); cr.set_line_width(2); cr.stroke()
    circle(cr, cx, B - 300, 34, rgb("2a6ac0"))
    cr.move_to(cx - 60, B); cr.line_to(cx - 60, B - 140); cr.curve_to(cx - 60, B - 200, cx + 60, B - 200, cx + 60, B - 140); cr.line_to(cx + 60, B)
    cr.close_path(); cr.set_source_rgba(*rgb("6a3a1a")); cr.fill()
    for x, h, l in ((60, 360, 40), (1990, 380, -50), (1320, 300, 30)):
        palm(cr, x, B, h, l, rgb("7a5a38"), rgb("2f8a3a"))
    save(s, "brasil_mid.png")


# ================================================================ EUA (Velho Oeste)
def eua():
    rng = random.Random(4)
    s, cr = surf(FW, FH)
    sky(cr, rgb("3a3a8a"), rgb("e86a4a"), rgb("ffc060"))
    sun(cr, 1024, FH * 0.66, 110, rgb("ffe08a"), rgb("ffb050", 0.6))
    clouds(cr, rng, 5, 100, 250, rgb("ffb090", 0.4))
    # mesas (planaltos de topo reto)
    for x, w, h, col in ((260, 420, 230, "a04a2a"), (900, 300, 170, "8a3a22"), (1500, 520, 260, "a04a2a"), (1950, 300, 190, "8a3a22")):
        poly(cr, [(x - w / 2 - 50, FH * 0.8), (x - w / 2, FH * 0.8 - h), (x + w / 2, FH * 0.8 - h), (x + w / 2 + 50, FH * 0.8)], rgb(col))
        for k in range(3):
            rect(cr, x - w / 2 + 10, FH * 0.8 - h + 30 + k * 50, w - 20, 6, rgb("6a2a18", 0.6))
    ridge(cr, rng, FH * 0.86, 50, 0.4, rgb("b06a38"))
    ground_line(cr, rgb("c88a50"))
    save(s, "eua_far.png")
    s, cr = surf(MW, MH)
    B = MH
    wood = [rgb("8a5a30"), rgb("6a4224"), rgb("9a6a3a"), rgb("7a4a28")]
    signs = ["SALOON", "BANK", "HOTEL", "SHERIFF", "STORE"]
    x = 30
    for i, sg in enumerate(signs):
        w = rng.uniform(260, 330); h = rng.uniform(250, 320)
        c = wood[i % len(wood)]
        rect(cr, x, B - h, w, h, c, rgb("2a1a0c"), 3)
        for k in range(int(h // 22)):
            rect(cr, x, B - h + k * 22, w, 2, rgb("2a1a0c", 0.45))
        rect(cr, x + 20, B - h - 30, w - 40, 30, c, rgb("2a1a0c"), 3)   # fachada falsa
        rect(cr, x + 30, B - h + 16, w - 60, 44, rgb("f0e0b0"), rgb("2a1a0c"), 3)
        cr.select_font_face("Serif", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
        fs = min(36, (w - 80) / max(len(sg), 1) * 1.6)
        cr.set_font_size(fs)
        ext = cr.text_extents(sg)
        cr.move_to(x + w / 2 - ext[4] / 2, B - h + 50); cr.set_source_rgba(*rgb("5a1a0a")); cr.show_text(sg)
        windows(cr, x + 20, B - h + 80, w - 40, 70, 3, 1, rgb("f0c060"), rgb("2a1a0c"))
        rect(cr, x - 10, B - 130, w + 20, 12, rgb("5a3a1c"))   # varanda
        for px in (x, x + w):
            rect(cr, px - 5, B - 130, 10, 130, rgb("5a3a1c"))
        rect(cr, x + w / 2 - 34, B - 110, 68, 110, rgb("3a2414"), rgb("2a1a0c"), 2)
        x += w + 110
    # caixa d'água e cactos
    wx = 1880
    for px in (wx - 60, wx + 60):
        rect(cr, px - 5, B - 260, 10, 260, rgb("5a3a1c"))
    rect(cr, wx - 90, B - 380, 180, 130, rgb("8a5a30"), rgb("2a1a0c"), 3)
    poly(cr, [(wx - 100, B - 380), (wx, B - 430), (wx + 100, B - 380)], rgb("6a4224"))
    for cx, h in ((350, 160), (1450, 200)):
        rect(cr, cx - 16, B - h, 32, h, rgb("3a7a3a"))
        rect(cr, cx - 55, B - h * 0.7, 18, h * 0.35, rgb("3a7a3a")); rect(cr, cx - 55, B - h * 0.7, 45, 16, rgb("3a7a3a"))
        rect(cr, cx + 37, B - h * 0.85, 18, h * 0.35, rgb("3a7a3a")); rect(cr, cx + 16, B - h * 0.55, 39, 16, rgb("3a7a3a"))
    save(s, "eua_mid.png")


# ================================================================ CANADÁ (fronteira, neve)
def canada():
    rng = random.Random(5)
    s, cr = surf(FW, FH)
    sky(cr, rgb("0e1a3a"), rgb("2a4a7a"), rgb("a8c8e8"))
    # aurora boreal
    for k in range(3):
        cr.move_to(0, 200 + k * 40)
        for x in range(0, FW + 1, 64):
            cr.line_to(x, 180 + k * 40 + math.sin(x / 260 + k) * 60)
        cr.set_source_rgba(0.3, 1.0, 0.6, 0.12 + k * 0.04); cr.set_line_width(60 - k * 14); cr.stroke()
    for _ in range(120):
        circle(cr, rng.uniform(0, FW), rng.uniform(0, 300), rng.uniform(1, 2.2), rgb("ffffff", rng.uniform(0.4, 0.9)))
    for x, w, h in ((200, 700, 380), (800, 600, 300), (1300, 800, 420), (1900, 600, 330)):
        peak(cr, x, FH * 0.8, w, h, rgb("4a5a7a"), snow=rgb("eef4ff"), shade=rgb("3a4868"))
    vgrad(cr, 0, FH * 0.72, FW, FH * 0.1, [(0, rgb("8aa8c8", 0)), (1, rgb("aac4e0", 0.6))])
    for x in range(0, FW, 26):
        pine(cr, x + rng.uniform(-8, 8), FH * 0.82, rng.uniform(70, 120), rgb("1a3a34"), snow=rgb("dde8f0"))
    ground_line(cr, rgb("dce8f2"))
    save(s, "canada_far.png")
    s, cr = surf(MW, MH)
    B = MH
    for cx, w, h in ((420, 420, 200), (1500, 480, 230)):
        for k in range(int(h // 26)):
            yy = B - 26 * (k + 1)
            cr.save(); cr.translate(cx - w / 2 - 12, yy); cr.rectangle(0, 0, w + 24, 24); cr.restore()
            g = cairo.LinearGradient(0, yy, 0, yy + 24); g.add_color_stop_rgba(0, *rgb("9a6a3a")); g.add_color_stop_rgba(1, *rgb("6a4224"))
            cr.set_source(g); cr.fill()
            circle(cr, cx - w / 2 - 10, yy + 12, 12, rgb("c89a6a")); circle(cr, cx + w / 2 + 10, yy + 12, 12, rgb("c89a6a"))
        poly(cr, [(cx - w / 2 - 40, B - h), (cx, B - h - 130), (cx + w / 2 + 40, B - h)], rgb("5a3a24"), rgb("2a1a0c"), 2)
        poly(cr, [(cx - w / 2 - 40, B - h), (cx, B - h - 130), (cx + w / 2 + 40, B - h), (cx + w / 2 + 20, B - h + 8), (cx, B - h - 108), (cx - w / 2 - 20, B - h + 8)], rgb("f4f8ff"))
        rect(cr, cx - 40, B - 130, 80, 130, rgb("4a2a14"), rgb("2a1a0c"), 2)
        for wx in (cx - w * 0.32, cx + w * 0.2):
            rect(cr, wx, B - 150, 70, 60, rgb("ffd27a"), rgb("2a1a0c"), 4)
        rect(cr, cx + w * 0.25, B - h - 110, 40, 90, rgb("6a6a6a"))
    for x in (60, 860, 1050, 1980):
        pine(cr, x, B, rng.uniform(320, 400), rgb("1f4a3a"), snow=rgb("eef4ff"))
    # canoa e lenha
    cr.move_to(1050 - 140, B - 30); cr.curve_to(1050 - 60, B, 1050 + 60, B, 1050 + 140, B - 30); cr.close_path()
    cr.set_source_rgba(*rgb("b04a2a")); cr.fill()
    save(s, "canada_mid.png")


# ================================================================ ALEMANHA (medieval)
def alemanha():
    rng = random.Random(6)
    s, cr = surf(FW, FH)
    sky(cr, rgb("3a5a9a"), rgb("8ab0d8"), rgb("f0e0c0"))
    clouds(cr, rng, 8, 60, 280, rgb("ffffff", 0.7))
    ridge(cr, rng, FH * 0.72, 220, 0.7, rgb("5a7a6a"), top=rgb("7a9a88"))
    # castelo no alto do morro
    cx, cy = 1450, FH * 0.5
    poly(cr, [(cx - 360, FH * 0.78), (cx - 120, cy + 30), (cx + 160, cy + 30), (cx + 380, FH * 0.78)], rgb("4a6a50"))
    rect(cr, cx - 150, cy - 70, 300, 100, rgb("d8d2c4"), rgb("3a3a3a"), 2)
    for tx, th in ((cx - 170, 190), (cx - 30, 240), (cx + 120, 170)):
        rect(cr, tx, cy + 30 - th, 56, th, rgb("e4ded0"), rgb("3a3a3a"), 2)
        poly(cr, [(tx - 8, cy + 30 - th), (tx + 28, cy + 30 - th - 90), (tx + 64, cy + 30 - th)], rgb("3a5a8a"), rgb("2a2a2a"), 2)
        windows(cr, tx + 8, cy + 50 - th, 40, th * 0.5, 1, 3, rgb("2a2a3a"))
    ridge(cr, rng, FH * 0.84, 110, 0.5, rgb("2f4a3a"), top=rgb("4a6a50"))
    ground_line(cr, rgb("8a8070"))
    save(s, "alemanha_far.png")
    s, cr = surf(MW, MH)
    B = MH
    # casas enxaimel (madeira aparente)
    x = 20
    i = 0
    plaster = ["f4ecd8", "f0e2c0", "f6f0e4", "ecd8b8"]
    while x < MW - 100:
        w = rng.uniform(200, 260); h = rng.uniform(230, 300)
        if 900 < x < 1150:
            x = 1150; continue
        rect(cr, x, B - h, w, h, rgb(plaster[i % 4]), rgb("2a1a10"), 3)
        dk = rgb("4a2a18")
        for k in range(4):
            rect(cr, x + k * w / 3 - 5, B - h, 10, h, dk)
        for yy in (B - h + 6, B - h * 0.55, B - 10):
            rect(cr, x, yy, w, 10, dk)
        for k in range(3):
            cr.move_to(x + k * w / 3, B - h * 0.55); cr.line_to(x + (k + 1) * w / 3, B - h + 6)
            cr.set_source_rgba(*dk); cr.set_line_width(8); cr.stroke()
        windows(cr, x + 14, B - h * 0.5, w - 28, h * 0.3, 3, 1, rgb("4a7aa0"), dk)
        poly(cr, [(x - 14, B - h), (x + w / 2, B - h - 140), (x + w + 14, B - h)], rgb("a03a28"), rgb("2a1a10"), 3)
        x += w + 6; i += 1
    # torre da igreja
    cx = 1020
    rect(cr, cx - 60, B - 420, 120, 420, rgb("d0c8b4"), rgb("2a2a2a"), 2)
    poly(cr, [(cx - 70, B - 420), (cx, B - 600), (cx + 70, B - 420)], rgb("3a6a5a"), rgb("2a2a2a"), 2)
    circle(cr, cx, B - 340, 34, rgb("f4ecd8")); circle(cr, cx, B - 340, 30, rgb("2a2a2a", 0.0))
    cr.arc(cx, B - 340, 32, 0, 2 * math.pi); cr.set_source_rgba(*rgb("2a2a2a")); cr.set_line_width(3); cr.stroke()
    cr.move_to(cx, B - 340); cr.line_to(cx, B - 362); cr.move_to(cx, B - 340); cr.line_to(cx + 16, B - 340); cr.stroke()
    rect(cr, cx - 40, B - 120, 80, 120, rgb("5a3a20"), rgb("2a2a2a"), 2)
    for x in (130, 1960):
        round_tree(cr, x, B, 280, rgb("4a3020"), rgb("3a6a3a"), rng)
    save(s, "alemanha_mid.png")


ALL = {"china": china, "japao": japao, "brasil": brasil, "eua": eua, "canada": canada, "alemanha": alemanha}

if __name__ == "__main__":
    for n in (sys.argv[1:] or ALL.keys()):
        ALL[n]()
        print(n)
