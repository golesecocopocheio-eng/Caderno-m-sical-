#!/usr/bin/env python3
"""Logo de luta do jogo, só com letra e impacto (sem personagem), pedido do Sanka em 27/12/2026.

Uso: python3 tools/make_logo.py Anton-Regular.ttf      (fonte livre, licença OFL: github.com/google/fonts)
Gera em assets/img: logo_impacto.png (estouro de trás), logo_fudjango.png, logo_fight.png (as três do mesmo
tamanho: é só empilhar), logo.png (tudo junto) e splash.png (imagem de carregamento, 1280x720).
"""
import math, os, random, sys
import cairocffi as cairo
import cv2
import numpy as np
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.ttLib import TTFont

W, H = 1600, 800
AQUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "img")
fonte = TTFont(sys.argv[1]); GS = fonte.getGlyphSet(); CMAP = fonte.getBestCmap()
CAP = fonte["OS/2"].sCapHeight


def letra(ctx, ch, x, base, alt, larg, incl):
    """contorno de uma letra: base inclinada para a direita, altura e largura próprias; devolve o avanço"""
    g = CMAP[ord(ch)]; pen = DecomposingRecordingPen(GS); GS[g].draw(pen)
    s = alt / CAP; sx = s * larg
    f = lambda p: (x + p[0] * sx + p[1] * s * incl, base - p[1] * s)
    cur = (0, 0)
    for op, a in pen.value:
        if op == "moveTo": cur = a[0]; ctx.move_to(*f(cur))
        elif op == "lineTo": cur = a[0]; ctx.line_to(*f(cur))
        elif op == "curveTo": ctx.curve_to(*f(a[0]), *f(a[1]), *f(a[2])); cur = a[2]
        elif op == "qCurveTo":
            pts = list(a)
            for i in range(len(pts) - 1):
                c = pts[i]
                e = pts[i + 1] if i == len(pts) - 2 else ((c[0] + pts[i + 1][0]) / 2, (c[1] + pts[i + 1][1]) / 2)
                c1 = (cur[0] + 2 / 3 * (c[0] - cur[0]), cur[1] + 2 / 3 * (c[1] - cur[1]))
                c2 = (e[0] + 2 / 3 * (c[0] - e[0]), e[1] + 2 / 3 * (c[1] - e[1]))
                ctx.curve_to(*f(c1), *f(c2), *f(e)); cur = e
        elif op == "closePath": ctx.close_path()
    return GS[g].width * sx


def palavra(ctx, txt, cx, base, alts, larg, incl, esp):
    ls = [GS[CMAP[ord(c)]].width * a / CAP * larg + esp if c != " " else a * 0.28 for c, a in zip(txt, alts)]
    x = cx - sum(ls) / 2 - max(alts) * incl / 2
    for c, a, l, b in zip(txt, alts, ls, base):
        if c != " ": letra(ctx, c, x, b, a, larg, incl)
        x += l


def nova():
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H); c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_MITER); c.set_miter_limit(3)
    return s, c


def mascara(caminho, traco=0.0):
    s, c = nova(); c.set_source_rgba(1, 1, 1, 1); caminho(c)
    if traco: c.set_line_width(traco); c.stroke_preserve()
    c.fill(); s.flush()
    return np.frombuffer(bytes(s.get_data()), np.uint8).reshape(H, W, 4)[:, :, 3].astype(np.float32) / 255


def poe(img, m, cor):
    """pinta cor (h,w,3 ou tripla RGB) pela máscara, por cima; img = RGBA float premultiplicado"""
    m3 = m[:, :, None]
    img[:, :, :3] = img[:, :, :3] * (1 - m3) + np.asarray(cor, np.float32) * m3
    img[:, :, 3] = img[:, :, 3] * (1 - m) + m


def degrade(y0, y1, paradas):
    y = np.clip((np.arange(H, dtype=np.float32) - y0) / (y1 - y0), 0, 1)
    p = [a for a, _ in paradas]
    col = np.stack([np.interp(y, p, [c[k] for _, c in paradas]) for k in range(3)], 1)
    return np.repeat(col[:, None, :], W, 1).astype(np.float32)


def metal(caminho, y0, y1, paradas, borda, fundo, fundo_px, luz=1.0):
    """letra de metal: volume para baixo, contorno escuro, filete colorido, degradê e chanfro com luz"""
    img = np.zeros((H, W, 4), np.float32)
    cheia = mascara(caminho); m1 = mascara(caminho, 16); m2 = mascara(caminho, 34)
    for i in range(fundo_px, 0, -1):          # volume
        M = np.float32([[1, 0, -i * 0.55], [0, 1, i]])
        poe(img, cv2.warpAffine(m2, M, (W, H)), np.array(fundo) * (0.35 + 0.65 * (1 - i / fundo_px)))
    poe(img, m2, (0.05, 0.01, 0.02)); poe(img, mascara(caminho, 26), borda); poe(img, m1, (0.07, 0.01, 0.01))
    d = cv2.distanceTransform((cheia > 0.5).astype(np.uint8), cv2.DIST_L2, 5)
    alt = np.minimum(d, 11.0); alt = cv2.GaussianBlur(alt, (0, 0), 1.4)
    gx = cv2.Sobel(alt, cv2.CV_32F, 1, 0, ksize=3) / 8; gy = cv2.Sobel(alt, cv2.CV_32F, 0, 1, ksize=3) / 8
    b = (gx * 0.55 + gy * 0.85) * luz          # luz de cima, à esquerda
    cor = degrade(y0, y1, paradas)
    cor = np.clip(cor + np.maximum(b, 0)[:, :, None] * 0.55 + np.minimum(b, 0)[:, :, None] * 0.6, 0, 1)
    poe(img, cheia, cor)
    return img, cheia


def poli(ctx, pts):
    ctx.move_to(*pts[0]); [ctx.line_to(*p) for p in pts[1:]]; ctx.close_path()


def corte(img, a, b, larg):
    """rasgo de golpe atravessando a palavra: fenda transparente com fio de luz"""
    n = np.array([-(b[1] - a[1]), b[0] - a[0]], np.float32); n /= np.hypot(*n)
    def lam(w):
        mx = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        return lambda c: poli(c, [a, tuple(mx + n * w), b, tuple(mx - n * w)])
    dentro = img[:, :, 3].copy()
    fio = mascara(lam(larg + 5)) * dentro; poe(img, fio, (1.0, 0.97, 0.8))
    fenda = 1 - mascara(lam(larg))
    img *= fenda[:, :, None]


def cola(baixo, cima):
    return cima + baixo * (1 - cima[:, :, 3:4])


def salva(nome, img, tam=None):
    a = np.clip(img[:, :, 3:4], 1e-4, 1); r = np.concatenate([np.clip(img[:, :, :3] / a, 0, 1), np.clip(img[:, :, 3:4], 0, 1)], 2)
    o = (r[:, :, [2, 1, 0, 3]] * 255 + 0.5).astype(np.uint8)
    if tam: o = cv2.resize(o, tam, interpolation=cv2.INTER_AREA)
    cv2.imwrite(os.path.join(AQUI, nome), o)


# ---- estouro de trás: pontas de impacto, em três camadas
random.seed(27)
def estouro(raio, n, dente):
    pts = []
    for i in range(n * 2):
        a = math.tau * i / (n * 2) + random.uniform(-0.04, 0.04)
        k = random.uniform(0.86, 1.1) if i % 2 == 0 else dente * random.uniform(0.9, 1.08)
        pts.append((W / 2 + math.cos(a) * raio * 1.95 * k, 395 + math.sin(a) * raio * k))
    return lambda c: poli(c, pts)

imp = np.zeros((H, W, 4), np.float32)
e1, e2, e3 = estouro(375, 21, 0.66), estouro(335, 21, 0.62), estouro(285, 19, 0.6)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
dist = np.sqrt(((xx - W / 2) / 1.95) ** 2 + (yy - 395) ** 2)[:, :, None]
mist = lambda a, b, r0, r1: np.array(a, np.float32) + (np.array(b, np.float32) - np.array(a, np.float32)) * np.clip((dist - r0) / (r1 - r0), 0, 1)
poe(imp, mascara(e1), (0.05, 0.0, 0.02))
poe(imp, mascara(e2), mist((1.0, 0.36, 0.02), (0.62, 0.0, 0.05), 120, 340))
poe(imp, mascara(e3), mist((1.0, 0.86, 0.25), (1.0, 0.28, 0.02), 60, 290))

# ---- FUDJANGO: letras maiores nas pontas, base em arco
txt = "FUDJANGO"
alts = [330, 268, 244, 232, 232, 244, 268, 330]
base = [452, 414, 398, 390, 390, 398, 414, 452]
cam = lambda c: palavra(c, txt, W / 2 + 4, base, alts, 1.16, 0.2, 12)
fud, _ = metal(cam, 140, 440, [(0, (1.0, 1.0, 0.9)), (0.3, (1.0, 0.86, 0.22)), (0.53, (1.0, 0.56, 0.04)),
    (0.56, (0.62, 0.08, 0.02)), (0.8, (0.98, 0.3, 0.03)), (1, (1.0, 0.76, 0.2))], (1.0, 0.8, 0.25), (0.5, 0.02, 0.03), 26)
corte(fud, (110, 382), (1500, 196), 7)

# ---- FIGHT 3D: aço com fio azul, em cima de uma lâmina
fig = np.zeros((H, W, 4), np.float32)
lam = lambda c: poli(c, [(238, 640), (330, 508), (1392, 470), (1300, 628), (1000, 648)])
poe(fig, mascara(lam, 26), (0.04, 0.0, 0.02)); poe(fig, mascara(lam, 10), (1.0, 0.8, 0.25))
poe(fig, mascara(lam), degrade(470, 650, [(0, (0.86, 0.03, 0.06)), (1, (0.36, 0.0, 0.05))]))
b2 = [668, 664, 660, 656, 652, 0, 644, 640]
cam2 = lambda c: palavra(c, "FIGHT 3D", W / 2 + 6, b2, [206] * 8, 1.18, 0.2, 14)
aco, _ = metal(cam2, 455, 665, [(0, (1, 1, 1)), (0.42, (0.76, 0.86, 0.97)), (0.5, (0.2, 0.3, 0.46)),
    (0.72, (0.56, 0.7, 0.86)), (1, (0.97, 0.99, 1.0))], (0.95, 0.98, 1.0), (0.1, 0.12, 0.24), 20)
fig = cola(fig, aco)

salva("logo_impacto.png", imp); salva("logo_fudjango.png", fud); salva("logo_fight.png", fig)
tudo = cola(cola(imp, fud), fig)
salva("logo.png", tudo, (1000, 500))

# ---- imagem de carregamento: só o logo no escuro
SW, SH = 1280, 720
y, x = np.mgrid[0:SH, 0:SW].astype(np.float32)
d = np.sqrt(((x - SW / 2) / 1.6) ** 2 + (y - SH / 2) ** 2) / 420
fundo = np.array([0.26, 0.05, 0.03], np.float32) * np.clip(1 - d, 0, 1)[:, :, None] ** 1.3 + np.array([0.035, 0.01, 0.02], np.float32)
l = cv2.resize(tudo, (1120, 560), interpolation=cv2.INTER_AREA)
ox, oy = 80, 82
fundo[oy:oy + 560, ox:ox + 1120] = l[:, :, :3] + fundo[oy:oy + 560, ox:ox + 1120] * (1 - l[:, :, 3:4])
cv2.imwrite(os.path.join(AQUI, "splash.png"), (np.clip(fundo, 0, 1)[:, :, ::-1] * 255 + 0.5).astype(np.uint8))
