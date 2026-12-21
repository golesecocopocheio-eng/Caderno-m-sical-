"""Cenários dos 21 países novos (lugares paradisíacos), no mesmo estilo dos 6 de tools/paint_arenas.py:
fundo (céu, mar, ilhas/montanhas) e meio (o cartão-postal de cada país, palmeiras, casas).
Saída: assets/arenas/<pais>_far.png e <pais>_mid.png.   Uso: python3 tools/paint_paraisos.py [paises...]"""
import math, random, sys
from paint_arenas import (FW, FH, MW, MH, HZ, rgb, mix, surf, vgrad, poly, rect, circle, ridge, peak, clouds,
                          sun, sky, ground_line, palm, windows, round_tree, save, curved_roof)
import cairocffi as cairo

SEA_Y = FH * 0.62


# ------------------------------------------------------------------ peças do fundo
def mar(cr, c1, c2, brilho=True, rng=None):
    vgrad(cr, 0, SEA_Y, FW, FH * HZ - SEA_Y + 4, [(0, c1), (1, c2)])
    if brilho:
        rng = rng or random.Random(1)
        for _ in range(140):
            x = rng.uniform(0, FW); y = rng.uniform(SEA_Y + 6, FH * HZ - 4)
            w = rng.uniform(10, 50) * (0.4 + (y - SEA_Y) / (FH * HZ - SEA_Y))
            rect(cr, x, y, w, 2, rgb("ffffff", 0.35))


def ilha(cr, x, w, h, col, base=None):
    base = base or SEA_Y + 2
    cr.move_to(x - w / 2, base)
    cr.curve_to(x - w * 0.3, base - h, x + w * 0.3, base - h, x + w / 2, base)
    cr.close_path(); cr.set_source_rgba(*col); cr.fill()


def torres_calcario(cr, rng, cols, n=9):
    """Pináculos de calcário saindo do mar (Tailândia, Vietnã, Filipinas)."""
    for i in range(n):
        x = rng.uniform(0, FW); w = rng.uniform(60, 150); h = rng.uniform(140, 320)
        c = cols[i % len(cols)]
        b = SEA_Y + rng.uniform(4, 40)
        cr.move_to(x - w / 2, b)
        cr.curve_to(x - w * 0.6, b - h * 0.6, x - w * 0.3, b - h, x, b - h)
        cr.curve_to(x + w * 0.35, b - h, x + w * 0.55, b - h * 0.5, x + w / 2, b)
        cr.close_path(); cr.set_source_rgba(*c); cr.fill()
        for k in range(4):
            circle(cr, x + rng.uniform(-0.3, 0.3) * w, b - h * rng.uniform(0.55, 0.95), w * 0.18, mix(c, rgb("2a7a3a"), 0.5))


def vulcao(cr, x, w, h, col, topo=None, fumaca=False):
    b = SEA_Y + 4
    poly(cr, [(x - w / 2, b), (x - w * 0.08, b - h), (x + w * 0.08, b - h), (x + w / 2, b)], col)
    if topo:
        poly(cr, [(x - w * 0.16, b - h * 0.8), (x - w * 0.08, b - h), (x + w * 0.08, b - h), (x + w * 0.16, b - h * 0.8)], topo)
    if fumaca:
        for k in range(5):
            circle(cr, x + k * 18, b - h - 30 - k * 28, 26 + k * 6, rgb("ffffff", 0.5 - k * 0.07))


def dunas(cr, rng, cols):
    for j, c in enumerate(cols):
        base = FH * (0.66 + j * 0.05)
        cr.move_to(0, FH)
        x = 0
        cr.line_to(0, base)
        while x < FW:
            w = rng.uniform(200, 420)
            cr.curve_to(x + w * 0.3, base - rng.uniform(40, 120), x + w * 0.7, base - rng.uniform(20, 90), x + w, base)
            x += w
        cr.line_to(FW, FH); cr.close_path(); cr.set_source_rgba(*c); cr.fill()


def realce(nome, sol, tem_mar):
    """Passada de acabamento para ficar mais "pintado de verdade": névoa no horizonte, brilho do sol no
    mar, luz de cima e sombra de contato embaixo nas construções, textura de tinta e vinheta."""
    import numpy as np, cv2
    from paint_arenas import OUT
    import os
    rng = np.random.default_rng(abs(hash(nome)) % 9999)
    # ---- fundo
    pth = os.path.join(OUT, nome + "_far.png")
    a = cv2.imread(pth, cv2.IMREAD_UNCHANGED).astype(np.float32)
    H, W = a.shape[:2]
    hz = int(SEA_Y if tem_mar else FH * 0.66)
    cor_hz = a[max(hz - 6, 0), :, :3].mean(0)
    yy = np.arange(H, dtype=np.float32)[:, None]
    nev = np.clip(1.0 - np.abs(yy - hz) / (H * 0.18), 0, 1) ** 1.5 * 0.35   # névoa: o longe fica claro e azulado
    a[..., :3] = a[..., :3] * (1 - nev[..., None]) + (cor_hz * 0.6 + 255 * 0.4) * nev[..., None]
    if sol and tem_mar:
        sx = sol[0]
        for _ in range(260):   # rastro de brilho do sol na água
            y = rng.uniform(hz + 4, FH * HZ - 4)
            k = (y - hz) / (FH * HZ - hz)
            x = sx + rng.normal(0, 30 + 120 * k)
            if not (0 <= int(x) < W):
                continue
            px = a[int(y), int(x)]
            if px[0] < px[2] + 25:   # só brilha onde é água (azul), não em morro ou areia (BGR)
                continue
            cv2.ellipse(a, (int(x), int(y)), (int(rng.uniform(4, 18) * (0.5 + k)), 1), 0, 0, 360, (240, 250, 255, 255), -1, cv2.LINE_AA)
    a[..., :3] += rng.normal(0, 3.2, (H, W, 1)).astype(np.float32)   # grão de tinta
    xx = np.linspace(-1, 1, W, dtype=np.float32)[None, :]
    vy = np.linspace(-1, 1, H, dtype=np.float32)[:, None]
    a[..., :3] *= (1 - 0.12 * (xx ** 2 + vy ** 2) ** 1.3)[..., None]
    cv2.imwrite(pth, np.clip(a, 0, 255).astype(np.uint8))
    # ---- meio
    pth = os.path.join(OUT, nome + "_mid.png")
    m = cv2.imread(pth, cv2.IMREAD_UNCHANGED).astype(np.float32)
    H, W = m.shape[:2]
    yy = np.arange(H, dtype=np.float32)[:, None]
    luz = 1.06 - 0.22 * (yy / H) ** 1.6                       # luz de cima, mais escuro embaixo
    contato = 1 - 0.22 * np.clip((yy - (H - 46)) / 46, 0, 1)   # sombra onde encosta no chão
    m[..., :3] *= (luz * contato)[..., None]
    # sombra suave por dentro das bordas (dá volume às formas chapadas)
    al = m[..., 3] / 255.0
    borda = cv2.GaussianBlur(al, (0, 0), 6)
    m[..., :3] *= (0.86 + 0.14 * np.clip(borda * 1.4, 0, 1))[..., None]
    m[..., :3] += rng.normal(0, 4.0, (H, W, 1)).astype(np.float32) * (al[..., None] > 0)
    m[..., 3] = cv2.GaussianBlur(m[..., 3], (0, 0), 0.7)
    cv2.imwrite(pth, np.clip(m, 0, 255).astype(np.uint8))


def cartao(nome, ceu, sol, mar_c, feitio, chao, mid):
    """Monta e salva as duas camadas de um país."""
    rng = random.Random(hash(nome) & 0xffff)
    s, cr = surf(FW, FH)
    sky(cr, *ceu)
    if sol:
        sun(cr, sol[0], sol[1], sol[2], sol[3], sol[4])
    clouds(cr, rng, 7, 60, 260, rgb("ffffff", 0.75))
    if mar_c:
        mar(cr, mar_c[0], mar_c[1], rng=rng)
    feitio(cr, rng)
    ground_line(cr, chao)
    save(s, nome + "_far.png")
    s, cr = surf(MW, MH)
    mid(cr, rng, MH)
    save(s, nome + "_mid.png")
    realce(nome, sol, mar_c is not None)


# ------------------------------------------------------------------ peças do meio
def bangalo(cr, x, B, w, palha, parede, pilar=True):
    if pilar:
        for k in range(4):
            rect(cr, x + k * w / 3 - 3, B - 70, 6, 70, rgb("5a3a20"))
        y = B - 70
    else:
        y = B
    rect(cr, x - w * 0.05, y - 10, w * 1.1, 10, rgb("7a5030"))
    rect(cr, x, y - w * 0.45, w, w * 0.45, parede, rgb("3a2414"), 2)
    rect(cr, x + w * 0.4, y - w * 0.3, w * 0.2, w * 0.3, rgb("3a2414"))
    poly(cr, [(x - w * 0.18, y - w * 0.42), (x + w / 2, y - w * 0.95), (x + w * 1.18, y - w * 0.42)], palha, rgb("5a3a18"), 2)


def casa_branca(cr, x, B, w, h, cupula=None, porta=rgb("2a6ac0")):
    rect(cr, x, B - h, w, h, rgb("f8f8f4"), rgb("a0a8b0"), 2)
    rect(cr, x + w * 0.4, B - h * 0.45, w * 0.2, h * 0.45, porta)
    rect(cr, x + w * 0.12, B - h * 0.8, w * 0.18, h * 0.18, porta)
    if cupula:
        cr.arc(x + w / 2, B - h, w * 0.32, math.pi, 2 * math.pi); cr.close_path()
        cr.set_source_rgba(*cupula); cr.fill()
        rect(cr, x + w / 2 - 2, B - h - w * 0.32 - 22, 4, 22, rgb("f8f8f4"))
        rect(cr, x + w / 2 - 9, B - h - w * 0.32 - 15, 18, 4, rgb("f8f8f4"))


def fachadas(cr, rng, B, cols, x0=0, x1=None, alt=(170, 250), telhado=rgb("b04a2a"), varanda=False):
    x1 = x1 or MW
    x = x0; i = 0
    while x < x1:
        w = rng.uniform(150, 210); h = rng.uniform(*alt)
        c = rgb(cols[i % len(cols)])
        rect(cr, x, B - h, w, h, c, rgb("2a2018"), 2)
        windows(cr, x + 10, B - h + 22, w - 20, h * 0.5, 3, 2, rgb("2a4a5a"), rgb("f8f4ea"))
        rect(cr, x + w / 2 - 20, B - 80, 40, 80, rgb("5a3018"), rgb("f8f4ea"), 2)
        if varanda:
            rect(cr, x + 6, B - h * 0.55, w - 12, 6, rgb("2a2018"))
        if telhado:
            rect(cr, x - 4, B - h - 12, w + 8, 12, telhado)
        x += w + 3; i += 1


def barco(cr, x, B, w, casco, vela=None, cauda=False):
    cr.move_to(x - w / 2, B - 30); cr.curve_to(x - w / 2, B, x + w / 2, B, x + w / 2 + (30 if cauda else 0), B - 46)
    cr.line_to(x - w / 2, B - 30); cr.close_path(); cr.set_source_rgba(*casco); cr.fill()
    if vela:
        rect(cr, x - 2, B - 150, 4, 120, rgb("3a2414"))
        poly(cr, [(x, B - 150), (x + w * 0.4, B - 60), (x, B - 50)], vela, rgb("5a3018"), 2)


def piramide(cr, x, B, w, h, col, degraus=0, templo=None):
    if degraus:
        for k in range(degraus):
            ww = w * (1 - k / degraus * 0.7); hh = h / degraus
            rect(cr, x - ww / 2, B - (k + 1) * hh, ww, hh, mix(col, rgb("000000"), 0.05 * (k % 2)), rgb("5a4a30"), 2)
        rect(cr, x - w * 0.05, B - h, w * 0.1, h, mix(col, rgb("000000"), 0.12))
        if templo:
            rect(cr, x - w * 0.12, B - h - h * 0.22, w * 0.24, h * 0.22, templo, rgb("5a4a30"), 2)
    else:
        poly(cr, [(x - w / 2, B), (x, B - h), (x + w / 2, B)], col)
        poly(cr, [(x, B - h), (x + w / 2, B), (x + w * 0.1, B)], mix(col, rgb("000000"), 0.18))


def cupula_mesquita(cr, x, B, w, h, col, topo=rgb("e0b030")):
    rect(cr, x - w / 2, B - h, w, h, col, rgb("8a7a60"), 2)
    cr.move_to(x - w * 0.42, B - h)
    cr.curve_to(x - w * 0.45, B - h - w * 0.55, x - w * 0.05, B - h - w * 0.6, x, B - h - w * 0.75)
    cr.curve_to(x + w * 0.05, B - h - w * 0.6, x + w * 0.45, B - h - w * 0.55, x + w * 0.42, B - h)
    cr.close_path(); cr.set_source_rgba(*col); cr.fill_preserve(); cr.set_source_rgba(*rgb("8a7a60")); cr.set_line_width(2); cr.stroke()
    rect(cr, x - 2, B - h - w * 0.75 - 30, 4, 30, topo)
    for k in (-1, 1):
        cr.move_to(x + k * w * 0.18, B - h * 0.25); cr.line_to(x + k * w * 0.18, B - h * 0.75)
        cr.arc(x + k * w * 0.18 + w * 0.06 * -k * 0 + 0, B - h * 0.75, w * 0.08, math.pi, 2 * math.pi)
    cr.set_source_rgba(*rgb("6a5a48", 0.6)); cr.set_line_width(3); cr.stroke()


def minarete(cr, x, B, h, col):
    rect(cr, x - 18, B - h, 36, h, col, rgb("8a7a60"), 2)
    rect(cr, x - 26, B - h * 0.7, 52, 10, col, rgb("8a7a60"), 2)
    poly(cr, [(x - 20, B - h), (x, B - h - 60), (x + 20, B - h)], col, rgb("8a7a60"), 2)


def palmeiras(cr, rng, B, xs, folha=rgb("2f8a3a")):
    for x in xs:
        palm(cr, x, B, rng.uniform(260, 380), rng.uniform(-60, 60), rgb("7a5a38"), folha)


# ------------------------------------------------------------------ os 21 países
def maldivas():
    def far(cr, rng):
        for x, w in ((300, 300), (1200, 220), (1700, 360)):
            ilha(cr, x, w, 26, rgb("f0e0b0"))
            for k in range(4):
                palm(cr, x + rng.uniform(-0.3, 0.3) * w, SEA_Y + 2, rng.uniform(60, 90), rng.uniform(-15, 15), rgb("7a5a38"), rgb("2f8a3a"))
    def mid(cr, rng, B):
        for x in (60, 330, 600, 1380, 1650, 1920):
            bangalo(cr, x, B, 170, rgb("c8a060"), rgb("f2e6c8"))
        rect(cr, 0, B - 76, MW, 8, rgb("8a6040"))
        palmeiras(cr, rng, B, (1180, 2000))
    cartao("maldivas", (rgb("1a7ad8"), rgb("5ac0f0"), rgb("e0f8ff")), (1700, 140, 55, rgb("fffbe0"), rgb("fff4b0", 0.6)),
           (rgb("2ad8d0"), rgb("10a8c0")), far, rgb("f0e4c0"), mid)


def grecia():
    def far(cr, rng):
        ridge(cr, rng, FH * 0.74, 200, 0.45, rgb("8a6a58"), top=rgb("a88a70"))
    def mid(cr, rng, B):
        x = 0; i = 0
        while x < MW:
            w = rng.uniform(140, 200); h = rng.uniform(160, 260)
            casa_branca(cr, x, B, w, h, cupula=rgb("2a6ac0") if i % 3 == 1 else None)
            x += w + 6; i += 1
        for x in (500, 1500):
            round_tree(cr, x, B, 170, rgb("6a4a2a"), rgb("c8509a"), rng, blossoms=rgb("f08ac8"))
    cartao("grecia", (rgb("1a5ab0"), rgb("4a9ae0"), rgb("f8f0e0")), (1500, 130, 50, rgb("fffbe0"), rgb("ffe0a0", 0.5)),
           (rgb("1a6ac8"), rgb("0a4a98")), far, rgb("e8e2d6"), mid)


def tailandia():
    def far(cr, rng):
        torres_calcario(cr, rng, [rgb("4a7a5a"), rgb("5a8a6a"), rgb("3a6a4a")])
    def mid(cr, rng, B):
        for x in (250, 700, 1500, 1850):
            barco(cr, x, B, 260, rgb("8a4a20"), cauda=True)
            rect(cr, x + 40, B - 60, 6, 40, rgb("e0b030"))
        # templo com stupa dourada
        cx = 1100
        rect(cr, cx - 160, B - 160, 320, 160, rgb("f8f0e0"), rgb("8a6a40"), 2)
        curved_roof(cr, cx - 200, B - 160, 400, 90, rgb("c83a2a"), rgb("e0b030"))
        poly(cr, [(cx - 60, B - 240), (cx, B - 470), (cx + 60, B - 240)], rgb("e8c040"), rgb("b08a20"), 2)
        palmeiras(cr, rng, B, (60, 1350, 2000))
    cartao("tailandia", (rgb("2a70c8"), rgb("6ab8e8"), rgb("ffe8c8")), (1650, 170, 52, rgb("fff0c0"), rgb("ffd080", 0.55)),
           (rgb("20b8c0"), rgb("108a98")), far, rgb("e8d8b0"), mid)


def bali():
    def far(cr, rng):
        vulcao(cr, 1400, 900, 360, rgb("4a6a6a"), fumaca=False)
        for j in range(6):   # terraços de arroz
            y = SEA_Y + 20 + j * 14
            cr.move_to(0, y); cr.curve_to(FW * 0.3, y - 20, FW * 0.6, y + 20, FW, y - 8)
            cr.set_source_rgba(*rgb("7ac04a", 0.8)); cr.set_line_width(10); cr.stroke()
    def mid(cr, rng, B):
        cx = 1090
        for k in (-1, 1):   # portão partido (candi bentar)
            x = cx + k * 150
            for j in range(6):
                w = 150 - j * 18
                rect(cr, x - w / 2 if k > 0 else x - w / 2, B - (j + 1) * 70, w, 70, rgb("8a5a3a") if j % 2 else rgb("a8704a"), rgb("4a2a18"), 2)
        for x in (300, 600, 1500, 1800):
            round_tree(cr, x, B, 220, rgb("5a3a20"), rgb("2f7a3a"), rng, blossoms=rgb("f8e0f0"))
        palmeiras(cr, rng, B, (60, 2000))
    cartao("bali", (rgb("2a68b0"), rgb("70b0d8"), rgb("f8e0c0")), (1700, 160, 50, rgb("fff4d0"), rgb("ffd8a0", 0.5)),
           (rgb("2a9ac0"), rgb("1a7aa0")), far, rgb("9ac060"), mid)


def mexico():
    def far(cr, rng):
        for x in (200, 700, 1900):
            ilha(cr, x, 500, 60, rgb("3a8a4a"))
    def mid(cr, rng, B):
        piramide(cr, 1100, B, 620, 380, rgb("c8b890"), degraus=9, templo=rgb("b8a880"))
        palmeiras(cr, rng, B, (100, 380, 650, 1550, 1800, 2000))
    cartao("mexico", (rgb("1a78d8"), rgb("4ab8f0"), rgb("e8fbff")), (300, 150, 55, rgb("fffbe0"), rgb("fff0a0", 0.6)),
           (rgb("30d8d0"), rgb("10a8b8")), far, rgb("f2ead2"), mid)


def taiti():
    def far(cr, rng):
        for x, w, h in ((500, 700, 330), (1500, 900, 400)):
            cr.move_to(x - w / 2, SEA_Y + 4)
            for k in range(7):
                cr.line_to(x - w / 2 + (k + 0.5) * w / 7, SEA_Y - h * (0.6 + 0.4 * math.sin(k * 1.3) ** 2))
            cr.line_to(x + w / 2, SEA_Y + 4); cr.close_path(); cr.set_source_rgba(*rgb("2a6a3a")); cr.fill()
    def mid(cr, rng, B):
        for x in (80, 420, 1450, 1780):
            bangalo(cr, x, B, 190, rgb("b8904a"), rgb("e8d8b0"))
        palmeiras(cr, rng, B, (330, 760, 1300, 1680, 2010))
    cartao("taiti", (rgb("e8784a"), rgb("f8b070"), rgb("ffe8c0")), (1030, 470, 70, rgb("fff0c0"), rgb("ffb060", 0.7)),
           (rgb("2a9ac0"), rgb("1a6a98")), far, rgb("f0dcb0"), mid)


def fiji():
    def far(cr, rng):
        for x in (300, 900, 1500, 1950):
            ilha(cr, x, rng.uniform(260, 420), rng.uniform(40, 90), rgb("2f7a3a"))
    def mid(cr, rng, B):
        for x in (150, 600, 1450, 1850):
            bangalo(cr, x, B, 180, rgb("a8803a"), rgb("d8c090"), pilar=False)
        palmeiras(cr, rng, B, (40, 420, 820, 1300, 1700, 2030))
    cartao("fiji", (rgb("1a80e0"), rgb("5ac8f8"), rgb("e8fcff")), (400, 140, 55, rgb("fffbe0"), rgb("fff0b0", 0.6)),
           (rgb("38e0d8"), rgb("12a8c8")), far, rgb("f6eccc"), mid)


def seychelles():
    def far(cr, rng):
        for x in (500, 1600):
            ilha(cr, x, 700, 260, rgb("2f6a3a"))
    def mid(cr, rng, B):
        for x, r in ((200, 150), (420, 110), (1500, 170), (1760, 130), (1950, 100)):   # rochas de granito
            cr.save(); cr.translate(x, B - r * 0.7); cr.scale(1.3, 1.0); cr.arc(0, 0, r, 0, 2 * math.pi); cr.restore()
            g = cairo.LinearGradient(x - r, B - r * 1.6, x + r, B)
            g.add_color_stop_rgba(0, *rgb("d8b8a0")); g.add_color_stop_rgba(1, *rgb("8a6a5a"))
            cr.set_source(g); cr.fill()
        palmeiras(cr, rng, B, (100, 650, 900, 1300, 1650))
    cartao("seychelles", (rgb("1a7ad8"), rgb("5ac0f0"), rgb("eafcff")), (1200, 130, 52, rgb("fffbe0"), rgb("fff4b0", 0.6)),
           (rgb("30d8c8"), rgb("10a0b8")), far, rgb("f8f0d8"), mid)


def jamaica():
    def far(cr, rng):
        ridge(cr, rng, SEA_Y + 4, 240, 0.5, rgb("2a6a3a"), top=rgb("3a8a4a"))
    def mid(cr, rng, B):
        fachadas(cr, rng, B, ["e8c020", "2a9a4a", "e84a3a", "f8f0e0", "3a8ad0"], alt=(150, 210), telhado=rgb("7a5a38"), varanda=True)
        palmeiras(cr, rng, B, (200, 1000, 1700))
    cartao("jamaica", (rgb("1a78d8"), rgb("50b8f0"), rgb("e8f8ff")), (1500, 150, 55, rgb("fffbe0"), rgb("fff0b0", 0.6)),
           (rgb("28c8d0"), rgb("1098b0")), far, rgb("eee0c0"), mid)


def cuba():
    def far(cr, rng):
        rect(cr, 0, SEA_Y - 30, FW, 30, rgb("c8b8a0"))   # o Malecón
    def mid(cr, rng, B):
        fachadas(cr, rng, B, ["f2a6a0", "7ac8d8", "f2d060", "a8d890", "f0f0e8", "e88a50"], alt=(200, 290), telhado=None, varanda=True)
        for x, c in ((400, rgb("e84a3a")), (1500, rgb("3a8ad0"))):   # carro antigo
            cr.save(); cr.translate(x, B - 40)
            rect(cr, -110, -40, 220, 40, c, rgb("2a2018"), 2); rect(cr, -60, -75, 110, 38, c, rgb("2a2018"), 2)
            circle(cr, -65, 0, 24, rgb("1a1a1a")); circle(cr, 65, 0, 24, rgb("1a1a1a"))
            cr.restore()
        palmeiras(cr, rng, B, (1100,))
    cartao("cuba", (rgb("1a70d0"), rgb("4ab0f0"), rgb("f0f8ff")), (300, 140, 55, rgb("fffbe0"), rgb("fff0b0", 0.6)),
           (rgb("2aa8d0"), rgb("1a78b0")), far, rgb("d8ccb8"), mid)


def egito():
    def far(cr, rng):
        dunas(cr, rng, [rgb("e8b870"), rgb("d8a060")])
        for x, w, h in ((500, 420, 260), (820, 300, 190), (1600, 360, 220)):
            piramide(cr, x, FH * 0.72, w, h, rgb("e0b070"))
    def mid(cr, rng, B):
        rect(cr, 0, B - 40, MW, 40, rgb("2a8ac0"))   # o rio Nilo
        for x in (150, 450, 1450, 1800):
            barco(cr, x, B - 20, 220, rgb("7a5030"), vela=rgb("f8f0e0"))
        rect(cr, 1060, B - 420, 60, 380, rgb("d8b878"), rgb("8a6a40"), 2)   # obelisco
        poly(cr, [(1060, B - 420), (1090, B - 470), (1120, B - 420)], rgb("e0c040"))
        palmeiras(cr, rng, B, (300, 900, 1300, 2000))
    cartao("egito", (rgb("2a68c0"), rgb("70b0e0"), rgb("ffe8c0")), (1700, 150, 60, rgb("fff4c0"), rgb("ffd080", 0.6)),
           None, far, rgb("e0c08a"), mid)


def marrocos():
    def far(cr, rng):
        dunas(cr, rng, [rgb("e8904a"), rgb("d07840")])
    def mid(cr, rng, B):
        x = 0; i = 0
        while x < MW:
            w = rng.uniform(170, 230); h = rng.uniform(180, 260)
            rect(cr, x, B - h, w, h, rgb("d88a5a"), rgb("8a4a2a"), 2)
            for k in range(2):   # arcos de ferradura
                ax = x + w * (0.28 + k * 0.44)
                cr.move_to(ax - 22, B - 30); cr.line_to(ax - 22, B - 90); cr.arc(ax, B - 90, 22, math.pi, 2 * math.pi); cr.line_to(ax + 22, B - 30)
                cr.set_source_rgba(*rgb("2a6a8a")); cr.fill()
            x += w + 4; i += 1
        minarete(cr, 1100, B, 480, rgb("e0a070"))
        palmeiras(cr, rng, B, (300, 1600))
    cartao("marrocos", (rgb("3a60b0"), rgb("80a8d8"), rgb("ffd8a8")), (400, 170, 56, rgb("fff0c0"), rgb("ffc070", 0.6)),
           None, far, rgb("e0a060"), mid)


def india():
    def far(cr, rng):
        ridge(cr, rng, FH * 0.72, 100, 0.4, rgb("8a9aa0"), top=rgb("aab8c0"))
    def mid(cr, rng, B):
        cx = 1100
        rect(cr, cx - 300, B - 70, 600, 70, rgb("f4f0ea"), rgb("a8a098"), 2)
        cupula_mesquita(cr, cx, B - 70, 300, 200, rgb("f8f6f2"))
        for k in (-1, 1):
            minarete(cr, cx + k * 380, B, 420, rgb("f8f6f2"))
            cupula_mesquita(cr, cx + k * 210, B - 70, 110, 90, rgb("f8f6f2"))
        rect(cr, cx - 30, B - 70, 60, 70, rgb("6ab0d0"))   # espelho d'água
        palmeiras(cr, rng, B, (200, 500, 1700, 2000), folha=rgb("3a7a3a"))
    cartao("india", (rgb("e88a5a"), rgb("f8b880"), rgb("ffe0c0")), (1700, 300, 58, rgb("fff0c8"), rgb("ffb070", 0.7)),
           None, far, rgb("d8c0a0"), mid)


def peru():
    def far(cr, rng):
        for x, w, h in ((300, 500, 420), (900, 600, 500), (1500, 500, 460), (1900, 400, 380)):
            peak(cr, x, FH * 0.8, w, h, rgb("3a6a4a"), shade=rgb("2a5a3a"))
        peak(cr, 1250, FH * 0.8, 300, 560, rgb("4a7a5a"), snow=None, shade=rgb("2a5a3a"))   # Huayna Picchu
    def mid(cr, rng, B):
        for j in range(5):   # terraços
            rect(cr, 0, B - (j + 1) * 46, MW, 46, rgb("6a9a4a") if j % 2 else rgb("7aa85a"), rgb("6a5a48"), 2)
        x = 200
        while x < MW - 100:   # casas de pedra
            if 900 < x < 1300:
                x = 1300
            rect(cr, x, B - 330, 120, 100, rgb("a8a090"), rgb("6a6050"), 2)
            poly(cr, [(x - 10, B - 330), (x + 60, B - 380), (x + 130, B - 330)], rgb("8a6a30"))
            x += 220
    cartao("peru", (rgb("2a60b0"), rgb("70a8e0"), rgb("e8f0f8")), (1600, 130, 50, rgb("fffbe0"), rgb("fff0b0", 0.5)),
           None, far, rgb("7aa060"), mid)


def australia():
    def far(cr, rng):
        cr.move_to(500, FH * 0.8)   # Uluru
        cr.curve_to(560, FH * 0.55, 1300, FH * 0.53, 1400, FH * 0.8); cr.close_path()
        g = cairo.LinearGradient(0, FH * 0.53, 0, FH * 0.8)
        g.add_color_stop_rgba(0, *rgb("e0704a")); g.add_color_stop_rgba(1, *rgb("a84a2a")); cr.set_source(g); cr.fill()
    def mid(cr, rng, B):
        cx = 1500   # velas da ópera (casa de ópera de Sydney, estilizada)
        for k, (w, h) in enumerate(((260, 260), (220, 220), (180, 180), (140, 140))):
            x = cx - 300 + k * 140
            cr.move_to(x, B - 60); cr.curve_to(x + w * 0.1, B - 60 - h, x + w * 0.6, B - 60 - h * 1.05, x + w, B - 60 - h * 0.2)
            cr.close_path(); cr.set_source_rgba(*rgb("f8f6f0")); cr.fill_preserve(); cr.set_source_rgba(*rgb("a8a8a0")); cr.set_line_width(2); cr.stroke()
        rect(cr, cx - 340, B - 60, 720, 60, rgb("c8a888"))
        for x in (150, 420, 700):   # eucaliptos
            round_tree(cr, x, B, 260, rgb("d8d0c0"), rgb("6a8a5a"), rng)
    cartao("australia", (rgb("1a68c8"), rgb("60b0e8"), rgb("ffe0b0")), (1800, 150, 58, rgb("fff8d0"), rgb("ffd890", 0.6)),
           None, far, rgb("d0884a"), mid)


def africa_sul():
    def far(cr, rng):
        poly(cr, [(200, SEA_Y + 4), (450, SEA_Y - 300), (1500, SEA_Y - 300), (1800, SEA_Y + 4)], rgb("5a6a6a"))   # Table Mountain
        rect(cr, 450, SEA_Y - 312, 1050, 18, rgb("ffffff", 0.85))   # "toalha" de nuvem
    def mid(cr, rng, B):
        rect(cr, 1200, B - 420, 70, 420, rgb("f8f8f4"), rgb("2a2018"), 2)   # farol
        for k in range(4):
            rect(cr, 1200, B - 400 + k * 100, 70, 30, rgb("d83a2a"))
        rect(cr, 1185, B - 460, 100, 40, rgb("e0c040"), rgb("2a2018"), 2)
        fachadas(cr, rng, B, ["f2d040", "e84a8a", "3ab0d0", "8ad05a", "f08a3a"], x0=0, x1=900, alt=(150, 200), telhado=rgb("2a2018"))
        palmeiras(cr, rng, B, (1500, 1800, 2000))
    cartao("africa_sul", (rgb("1a68c0"), rgb("5aa8e0"), rgb("e8f4ff")), (1900, 140, 52, rgb("fffbe0"), rgb("fff0b0", 0.6)),
           (rgb("2a8ac0"), rgb("1a5a98")), far, rgb("e0d0b0"), mid)


def italia():
    def far(cr, rng):
        ridge(cr, rng, SEA_Y + 4, 330, 0.5, rgb("4a6a4a"), top=rgb("6a8a5a"))
    def mid(cr, rng, B):
        x = 0; j = 0
        while x < MW:   # casas coloridas em degraus na encosta (Costa Amalfitana)
            for k in range(3):
                w = rng.uniform(110, 160); h = rng.uniform(90, 130)
                y = B - k * 120
                c = rgb(["f2c060", "f29070", "f8f0e0", "e8a8b0", "a8d0e8"][(j + k) % 5])
                rect(cr, x + k * 20, y - h, w, h, c, rgb("6a4a30"), 2)
                windows(cr, x + k * 20 + 8, y - h + 14, w - 16, h * 0.5, 2, 1, rgb("3a6a8a"), rgb("f8f0e0"))
            x += 180; j += 1
        for x in (400, 1300, 1900):   # limoeiros
            round_tree(cr, x, B, 150, rgb("6a4a2a"), rgb("3a7a3a"), rng, blossoms=rgb("f8e040"))
    cartao("italia", (rgb("2a6ac8"), rgb("6ab0e8"), rgb("fff0d8")), (1700, 160, 54, rgb("fff8d0"), rgb("ffe0a0", 0.6)),
           (rgb("1a7ac8"), rgb("0a4a98")), far, rgb("d8c8a8"), mid)


def portugal():
    def far(cr, rng):
        for x, w, h in ((200, 300, 240), (600, 220, 180), (1700, 380, 260)):   # falésias douradas do Algarve
            poly(cr, [(x - w / 2, SEA_Y + 4), (x - w * 0.4, SEA_Y - h), (x + w * 0.35, SEA_Y - h * 0.9), (x + w / 2, SEA_Y + 4)], rgb("d89a50"))
    def mid(cr, rng, B):
        fachadas(cr, rng, B, ["f8f8f4", "f2d070", "e88a6a", "a8c8e8"], alt=(180, 260), telhado=rgb("c85a30"))
        for k in range(60):   # azulejos azuis
            rect(cr, rng.uniform(0, MW), B - rng.uniform(20, 160), 14, 14, rgb("2a5ab0", 0.6))
        cr.save(); cr.translate(1100, B - 60)   # bonde amarelo
        rect(cr, -150, -110, 300, 110, rgb("f2c020"), rgb("2a2018"), 2)
        windows(cr, -140, -100, 280, 50, 5, 1, rgb("3a5a6a"), rgb("f8f0e0"))
        rect(cr, -150, -10, 300, 12, rgb("8a2a1a"))
        cr.restore()
    cartao("portugal", (rgb("2a6ac8"), rgb("6ab4ea"), rgb("f0f8ff")), (300, 150, 54, rgb("fffbe0"), rgb("fff0b0", 0.6)),
           (rgb("2aa0d0"), rgb("1a6aa8")), far, rgb("e8d8b0"), mid)


def filipinas():
    def far(cr, rng):
        torres_calcario(cr, rng, [rgb("3a7a4a"), rgb("4a8a5a")], n=7)
    def mid(cr, rng, B):
        for x in (120, 480, 1500, 1840):
            bangalo(cr, x, B, 170, rgb("b89a5a"), rgb("c8a878"))
        for x in (800, 1250):
            barco(cr, x, B, 240, rgb("2a8ac0"))
            rect(cr, x - 160, B - 26, 320, 5, rgb("f8f0e0"))   # flutuadores (banca)
        palmeiras(cr, rng, B, (330, 1050, 1700, 2010))
    cartao("filipinas", (rgb("1a78d8"), rgb("5ac0f0"), rgb("eafcff")), (1600, 140, 55, rgb("fffbe0"), rgb("fff4b0", 0.6)),
           (rgb("30d8d0"), rgb("10a8c0")), far, rgb("f2e6c8"), mid)


def vietna():
    def far(cr, rng):
        torres_calcario(cr, rng, [rgb("6a8a8a"), rgb("5a7a7a"), rgb("7a9a9a")], n=11)
    def mid(cr, rng, B):
        for x in (200, 700, 1450, 1900):   # juncos de vela vermelha (Baía de Ha Long)
            barco(cr, x, B, 300, rgb("6a3a1a"), vela=rgb("c84a2a"))
        cx = 1100
        rect(cr, cx - 120, B - 150, 240, 150, rgb("e8d8b0"), rgb("6a4a2a"), 2)
        curved_roof(cr, cx - 160, B - 150, 320, 80, rgb("a83a2a"), rgb("4a2a18"))
    cartao("vietna", (rgb("6a8ab8"), rgb("a8c0d8"), rgb("f0e8d8")), (1600, 200, 50, rgb("fff4e0"), rgb("ffe0b0", 0.5)),
           (rgb("4a9aa0"), rgb("2a7a80")), far, rgb("d8d0b8"), mid)


def costa_rica():
    def far(cr, rng):
        vulcao(cr, 1100, 1000, 460, rgb("3a5a4a"), topo=rgb("6a6a6a"), fumaca=True)
        ridge(cr, rng, SEA_Y + 40, 120, 0.5, rgb("1f5a2a"), top=rgb("2f7a3a"))
    def mid(cr, rng, B):
        for x in range(0, MW, 130):   # floresta tropical
            round_tree(cr, x + rng.uniform(-30, 30), B, rng.uniform(220, 340), rgb("4a3a20"), rgb(["2f7a3a", "3a8a3a", "1f6a2a"][x % 3]), rng)
        for x in (500, 1600):   # tucano
            cr.save(); cr.translate(x, B - 330)
            cr.scale(1.4, 1); cr.arc(0, 0, 22, 0, 2 * math.pi); cr.restore()
            cr.set_source_rgba(*rgb("1a1a1a")); cr.fill()
            poly(cr, [(x + 20, B - 340), (x + 75, B - 335), (x + 22, B - 322)], rgb("f2a020"))
            circle(cr, x + 14, B - 334, 9, rgb("f8f0a0"))
    cartao("costa_rica", (rgb("2a70c0"), rgb("70b8e0"), rgb("e8f8f0")), (300, 150, 52, rgb("fffbe0"), rgb("fff0b0", 0.6)),
           None, far, rgb("6a9a4a"), mid)


ALL = {f.__name__: f for f in (maldivas, grecia, tailandia, bali, mexico, taiti, fiji, seychelles, jamaica, cuba, egito,
                               marrocos, india, peru, australia, africa_sul, italia, portugal, filipinas, vietna, costa_rica)}

if __name__ == "__main__":
    for n in (sys.argv[1:] or ALL):
        ALL[n]()
        print(n)
