"""Completa os pedaços que faltavam nas artes dos lutadores (26/12/2026, autorizado pelo Sanka).
Pinta SÓ o que estava transparente (ou apaga sobra de fundo): nenhum pixel de rosto, cabelo ou roupa que já
existia é repintado. As artes de antes estão na branch backup-fudjango-5.10.25.
Uso (uma vez só, em cima das artes antigas): python3 tools/completar_artes.py [ids]   e depois tools/make_rigs.py [ids]
Coordenadas em % da imagem."""
import os, sys
import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(R, "assets", "sprites"); IMG = os.path.join(R, "assets", "img")


def masc(a, poly, f=4):
    H, W = a.shape[:2]
    m = np.zeros((H * f, W * f), np.uint8)
    cv2.fillPoly(m, [np.round(np.array(poly, float) * [W * f / 100, H * f / 100]).astype(np.int32)], 255)
    return cv2.resize(m, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def por_baixo(a, poly, cor, cor2=None, beira=0.45):
    """pinta um pano/couro POR BAIXO do desenho (só aparece onde era transparente)"""
    H, W = a.shape[:2]
    m = masc(a, poly); ys = np.where(m.max(1) > 0)[0]
    t = np.clip((np.arange(H)[:, None, None] - ys[0]) / max(ys[-1] - ys[0], 1), 0, 1)
    c = np.array(cor, float) * (1 - t) + np.array(cor2 or cor, float) * t
    g = cv2.GaussianBlur(np.random.default_rng(3).normal(0, 1, (H, W)).astype(np.float32), (0, 0), 1.1)
    c = c * (1 + 0.07 * g / g.std())[..., None]
    d = cv2.distanceTransform((m > 0.5).astype(np.uint8), cv2.DIST_L2, 5)
    c = c * (beira + (1 - beira) * np.clip(d / max(H * 0.006, 2), 0, 1))[..., None]   # contorno escuro
    return compoe(a, c, m)


def compoe(a, cor, m):
    al = a[..., 3:].astype(np.float32) / 255; m = m[..., None]
    tot = al + m * (1 - al)
    rgb = (a[..., :3] * al + cor * m * (1 - al)) / np.maximum(tot, 1e-4)
    o = np.dstack([np.where(tot > 0, rgb, a[..., :3]), tot * 255])
    return np.clip(o, 0, 255).astype(np.uint8)


def apaga(a, poly, cond=None):
    m = masc(a, poly)
    if cond is not None:
        m = m * cond
    a = a.copy(); a[..., 3] = (a[..., 3] * (1 - m)).astype(np.uint8)
    return a


def hsv(a):
    return cv2.cvtColor(a[..., :3], cv2.COLOR_RGB2HSV).astype(int)


def opaco(a, cor, fumaca=()):
    """partes do corpo que ficaram meio transparentes voltam a ser sólidas; fumaça de fundo sai"""
    for p in fumaca:
        a = apaga(a, p, (a[..., 3] < 185).astype(np.float32))
    dentro = ndimage.binary_erosion(ndimage.binary_fill_holes(a[..., 3] > 25) & ndimage.binary_closing(a[..., 3] > 25, iterations=2), iterations=2)
    return compoe(a, np.array(cor, float) * np.ones(a.shape[:2] + (3,)), (dentro & (a[..., 3] > 25)).astype(np.float32))


def leo(a):
    lona, lona2 = (44, 44, 50), (26, 26, 30)
    a = por_baixo(a, [(10.5, 89.6), (13.5, 87.6), (25.6, 88.2), (26, 92), (25.6, 96.2), (20, 98), (16, 97.5), (5.5, 97.3), (6.5, 94.5)], lona, lona2)
    a = por_baixo(a, [(65, 87.4), (75, 87.2), (80.5, 88.6), (84, 91.4), (90, 94.7), (83, 96.3), (76, 97.6), (63.5, 95.2), (64.3, 91)], lona, lona2)
    q = hsv(a); esc = ((q[..., 2] < 95) | ((q[..., 1] > 95) & (q[..., 2] < 170))).astype(np.float32)   # reflexo do chão embaixo da sola
    a = apaga(a, [(62, 97.3), (71, 98.2), (76, 99.3), (82.5, 99.5), (82.5, 100), (62, 100)], esc)
    return apaga(a, [(21, 98.2), (26.5, 98), (26.5, 100), (21, 100)], esc)


def jaguar(a):
    a = apaga(a, [(69.5, 12), (71, 12), (72.5, 20), (72.2, 23), (70.6, 22), (70, 17)], (hsv(a)[..., 2] < 70).astype(np.float32))
    a = opaco(a, (20, 18, 22), [[(69, 8), (83, 8), (83, 19.4), (73, 21.6), (70.2, 25), (69, 18)]])
    return por_baixo(a, [(45, 20), (52, 17), (68, 21), (66, 40), (60, 45), (46, 45), (47, 32)], (24, 22, 27), (14, 13, 17), 1.0)


def puma(a):
    return opaco(a, (22, 18, 22), [[(22, 12), (28.6, 12), (28.2, 20), (22, 20)], [(71.5, 10), (82, 10), (82, 20), (73, 20)]])


def macaco(a):
    a = por_baixo(a, [(8.5, 26), (14, 29), (31, 26), (35, 24), (33.5, 34), (30, 39), (25, 42), (19, 40), (18.4, 35.6), (10, 32.4)], (30, 34, 52), (16, 18, 30), 0.7)
    return apaga(a, [(100, 89), (97, 90.2), (99.3, 91.6), (99.8, 93.4), (99, 95), (96, 96.4), (100, 97)])


def touro(a):
    return apaga(a, [(71, 79.6), (74.4, 79.8), (75.4, 84), (75.2, 90), (74.2, 92.4), (73.6, 94.5), (74.4, 97), (71, 97)])


def nikoloco(a):
    # sandália da direita: quase transparente na arte; entra a da esquerda espelhada, no mesmo tornozelo
    H, W = a.shape[:2]
    y0, y1 = int(.934 * H), int(.994 * H); x0, x1 = 0, int(.243 * W)
    s = apaga(a, [(0, 96.6), (1.6, 96.6), (1.4, 98.4), (6, 99.1), (6, 100), (0, 100)])
    pe = s[y0:y1, x0:x1][:, ::-1].copy()
    a = s.copy(); dx = int(.578 * W); dy = int(.929 * H)
    velho = a.copy(); a[int(.938 * H):, int(.54 * W):] = 0
    base = np.zeros_like(a); h_, w_ = pe.shape[:2]; h_ = min(h_, H - dy); w_ = min(w_, W - dx)
    base[dy:dy + h_, dx:dx + w_] = pe[:h_, :w_]
    return compoe(a, base[..., :3].astype(float), base[..., 3] / 255.0)


def cranio(a, cx, cy, rx, ry, y_lim):
    """fecha o alto da cabeça careca (cortado em linha reta) com a própria pele em volta"""
    H, W = a.shape[:2]; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    q = np.hypot((xx - cx * W / 100) / (rx * W / 100), (yy - cy * H / 100) / (ry * H / 100))
    px = min(rx * W, ry * H) / 100
    m = np.clip((1 - q) * px + 0.5, 0, 1) * (yy < y_lim * H / 100) * (xx > (cx - rx * .35) * W / 100)
    solido = ndimage.binary_erosion(a[..., 3] > 250, iterations=5)
    falta = (m > 0) & ~solido
    y0, y1, x0, x1 = int((cy - ry - 2) * H / 100), int((y_lim + 3) * H / 100), int((cx - rx - 3) * W / 100), int((cx + rx + 3) * W / 100)
    y0 = max(y0, 0)
    pele = a[y0:y1, x0:x1, :3].copy(); buraco = (~solido[y0:y1, x0:x1]).astype(np.uint8)
    pele = cv2.inpaint(pele, buraco, 9, cv2.INPAINT_TELEA).astype(np.float32)
    liso = cv2.GaussianBlur(pele, (0, 0), 3.0)
    pele = np.where(buraco[..., None] > 0, liso, pele)
    cor = np.zeros((H, W, 3), np.float32); cor[y0:y1, x0:x1] = pele
    vol = 1.0 - 0.32 * np.clip((q - 0.72) / 0.28, 0, 1) ** 2 - 0.35 * np.clip((q - 0.965) / 0.035, 0, 1)
    g = cv2.GaussianBlur(np.random.default_rng(5).normal(0, 1, (H, W)).astype(np.float32), (0, 0), 0.8)
    cor = np.clip(cor * vol[..., None] * (1 + 0.012 * g / g.std())[..., None], 0, 255)
    b = a.copy(); b[falta, 3] = (b[falta, 3] * (a[falta, 3] > 250)).astype(np.uint8)   # a serrilha do corte sai
    k = cv2.GaussianBlur(falta.astype(np.float32), (0, 0), 1.2) * (m > 0)
    r = b.astype(np.float32)
    k = np.where(falta, 1.0, k * 0.8)[..., None]
    r[..., :3] = r[..., :3] * (1 - k) + cor * k
    r[..., 3] = np.maximum(b[..., 3], m * 255)
    return np.clip(r, 0, 255).astype(np.uint8)


def barolo(a):
    a = cranio(a, 61.4, 16.6, 7.25, 8.9, 15.4)
    a = por_baixo(a, [(50.6, 31), (55.5, 32), (59, 41), (59, 44), (53, 41), (50.4, 37)], (46, 42, 42), (28, 25, 26), 1.0)
    return por_baixo(a, [(63.4, 32.5), (68, 32.5), (67.4, 42), (62.4, 44)], (46, 42, 42), (28, 25, 26), 1.0)


def pantera(a):
    h = hsv(a)
    a = apaga(a, [(73.6, 23.6), (77.5, 24.5), (79.6, 27), (79.4, 31.4), (76.6, 31.6), (74.2, 29.6)], ndimage.binary_dilation((h[..., 0] < 14) & (h[..., 1] < 175) & (h[..., 2] < 205), iterations=1).astype(np.float32))
    a = apaga(a, [(70.6, 19.5), (77.5, 24.5), (79.8, 27), (79.6, 32.6), (77, 33), (74.2, 30.6), (73, 26)], ndimage.binary_dilation(ndimage.binary_opening(((h[..., 0] < 13) | (h[..., 0] > 172)) & (h[..., 1] < 150) & (h[..., 2] > 60) & (h[..., 2] < 200), iterations=1), iterations=1).astype(np.float32))
    return apaga(a, [(95.6, 91.5), (100, 91.5), (100, 98), (97, 98), (96.8, 95)], (h[..., 1] < 70).astype(np.float32))


def jurema(a):
    h = hsv(a)
    c = ndimage.binary_dilation((h[..., 1] < 42) & (h[..., 2] > 150), iterations=1).astype(np.float32)
    return apaga(a, [(66, 16.5), (70.5, 19), (77, 26.5), (76.6, 31), (71.3, 30), (70, 27.6), (66.2, 26.4), (65.6, 21)], c)


def focinho(a):
    """Jacaré: faltava o alto do focinho (do olho até a narina), cortado em linha reta. Pinta em 5x por baixo
    do desenho, no verde escamado da própria testa. Pontos no recorte (59,0) ampliado 5 vezes."""
    H, W = a.shape[:2]; k = 5; ox = int(.25 * W); w, h = 160, 100
    M = np.zeros((h * k, w * k, 3), np.float32); al = np.zeros((h * k, w * k), np.uint8)
    # contorno de cima em curva: pálpebra do segundo olho, descida do focinho e narina
    p = np.array([(396, 214), (440, 226), (478, 230), (497, 242), (500, 256), (490, 270), (489, 284), (500, 306), (516, 328), (536, 346), (556, 354), (575, 366), (588, 384), (592, 398),
                  (560, 392), (520, 380), (470, 356), (420, 326), (396, 306)], np.float32)
    d = np.linspace(0, 1, 12, endpoint=False)[:, None]
    n = len(p); cur = []
    for j in range(13):   # Catmull-Rom só na borda de cima
        a0, a1, a2, a3 = p[max(j - 1, 0)], p[j], p[j + 1], p[min(j + 2, n - 1)]
        cur.append(0.5 * (2 * a1 + (a2 - a0) * d + (2 * a0 - 5 * a1 + 4 * a2 - a3) * d ** 2 + (3 * a1 - a0 - 3 * a2 + a3) * d ** 3))
    c = np.vstack(cur + [p[13:]])
    cv2.fillPoly(al, [np.round(c).astype(np.int32)], 255, cv2.LINE_AA)
    dt = cv2.distanceTransform((al > 127).astype(np.uint8), cv2.DIST_L2, 5)
    yy, xx = np.mgrid[0:h * k, 0:w * k].astype(np.float32)
    # distância até a borda de cima: escuro no contorno, verde vivo, amarelado perto do lábio
    lab = np.interp(xx, [396, 420, 470, 520, 592], [306, 326, 356, 380, 398]); t = np.clip((lab - yy) / 70, 0, 1)
    baixo, meio, alto = np.array((186, 176, 74.)), np.array((122, 140, 40.)), np.array((64, 84, 24.))
    M = np.where(t[..., None] < .45, baixo + (meio - baixo) * (t / .45)[..., None], meio + (alto - meio) * ((t - .45) / .55)[..., None])
    rng = np.random.default_rng(11)
    for _ in range(150):   # escamas: gominhos com luz em cima e sombra embaixo
        cx, cy = rng.uniform(396, 590), rng.uniform(225, 395); r = rng.uniform(4, 8)
        g = np.exp(-(((xx - cx) / r) ** 2 + ((yy - cy) / (r * .75)) ** 2)); g2 = np.exp(-(((xx - cx - 2) / r) ** 2 + ((yy - cy - r * .8) / (r * .5)) ** 2))
        M = M + 26 * g[..., None] * np.array((1, 1, .5)) - 30 * g2[..., None]
    M *= (0.25 + 0.75 * np.clip(dt / 9, 0, 1))[..., None]
    ol = np.zeros_like(al)   # segundo olho, meio fechado na sombra do boné
    cv2.ellipse(ol, (462, 243), (21, 8), 8, 0, 360, 255, -1, cv2.LINE_AA)
    e = cv2.GaussianBlur(ol, (0, 0), 1.2)[..., None] / 255.0
    M = M * (1 - e) + np.array((26, 30, 12.)) * e
    cv2.ellipse(ol := np.zeros_like(al), (466, 244), (12, 5), 8, 0, 360, 255, -1, cv2.LINE_AA)
    e = cv2.GaussianBlur(ol, (0, 0), 1)[..., None] / 255.0; M = M * (1 - e) + np.array((190, 196, 60.)) * e
    cv2.ellipse(ol := np.zeros_like(al), (468, 244), (3, 5), 0, 0, 360, 255, -1, cv2.LINE_AA)
    e = ol[..., None] / 255.0; M = M * (1 - e)
    e = np.exp(-(((xx - 556) / 9) ** 2 + ((yy - 367) / 4) ** 2))[..., None]; M = M * (1 - .85 * e)   # narina
    M *= (0.45 + 0.55 * np.clip((yy - 226) / 34, 0, 1))[..., None]   # sombra da aba
    cor = np.zeros((H, W, 3), np.float32); m = np.zeros((H, W), np.float32)
    cor[:h, ox:ox + w] = cv2.resize(np.clip(M, 0, 255).astype(np.float32), (w, h), interpolation=cv2.INTER_AREA)
    m[:h, ox:ox + w] = cv2.resize(al, (w, h), interpolation=cv2.INTER_AREA) / 255.0
    # a beirada serrilhada do corte sai antes, só onde o pedaço novo cobre
    junto = cv2.GaussianBlur((a[..., 3] < 200).astype(np.float32), (0, 0), 1.3)
    zona = np.zeros((H, W), np.float32); zona[46:80, ox + 80:ox + 112] = 1
    k_ = np.clip(junto * 1.8, 0, 1) * m * zona
    b = a.astype(np.float32); b[..., :3] = b[..., :3] * (1 - k_[..., None]) + cor * k_[..., None]
    return compoe(np.clip(b, 0, 255).astype(np.uint8), cor, m)


def jacare(a):
    a = apaga(a, [(77.2, 12.6), (83, 12.6), (83, 16.8), (74.4, 16.8), (75.2, 15.2), (77.2, 15)])
    a = focinho(a)
    a = apaga(a, [(100.5, 28), (95.5, 29), (98.4, 31.6), (99.4, 33.6), (100, 36), (100.5, 36)])
    return apaga(a, [(100.5, 42), (94.6, 41.6), (98, 39.8), (99.4, 38.2), (100, 36), (100.5, 36)])


def sem_risco(a):
    """tira risquinhos soltos do recorte (pedaços pequenos sem cor, longe do corpo); pingos de tinta ficam"""
    l, n = ndimage.label(a[..., 3] > 3, structure=np.ones((3, 3)))
    tam = np.bincount(l.ravel()); s = hsv(a)[..., 1]; a = a.copy()
    for k in range(1, n + 1):
        if k != tam[1:].argmax() + 1 and tam[k] < l.size * 0.002:
            q = l == k
            if np.median(s[q]) < 120 or tam[k] < 60:
                a[q] = 0
    return a


def alexandre(a):
    return sem_risco(a)


def roqueiro(a):
    # sombra desenhada no chão: grudava no tênis quando ele levantava o pé
    for p in ([(38.6, 91), (56, 91), (63, 95.5), (65, 97.4), (65, 100), (39, 100), (39, 96)], [(60, 98.7), (100, 98.7), (100, 100), (60, 100)], [(0, 97.4), (32, 98), (32, 100), (0, 100)]):
        a = apaga(a, p)
    return a


def mathias(a):
    a = sem_risco(a)
    return por_baixo(a, [(57, 25.5), (67, 25.5), (67, 32), (57, 32)], (34, 32, 40), (26, 25, 32), 1.0)


FAZ = {f.__name__: f for f in (leo, jaguar, puma, macaco, touro, nikoloco, barolo, pantera, jurema, jacare, mathias, alexandre, roqueiro)}

if __name__ == "__main__":
    for i in (sys.argv[1:] or FAZ):
        p = os.path.join(SPR, i + ".png")
        Image.fromarray(FAZ[i](np.array(Image.open(p).convert("RGBA")))).save(p)
        print("completa:", i)
