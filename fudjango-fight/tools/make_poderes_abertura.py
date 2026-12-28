#!/usr/bin/env python3
"""Símbolos dos superpoderes que voam na abertura (27/12/2026). Tudo desenhado aqui, sem arte de fora.
Uso: python3 tools/make_poderes_abertura.py  -> assets/img/poder/*.png e ruido.png"""
import math, os, random
import cairocffi as cairo, cv2, numpy as np
S = 256; R = 3; N = S * R; F = np.float32
SAI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "img", "poder"); os.makedirs(SAI, exist_ok=True)

def masc(fn, traco=0):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, N, N); c = cairo.Context(s); c.scale(R, R); c.translate(S / 2, S / 2)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_source_rgba(1, 1, 1, 1); fn(c); s.flush()
    return np.frombuffer(bytes(s.get_data()), np.uint8).reshape(N, N, 4)[:, :, 3].astype(F) / 255

def pinta(nome, fn, claro, escuro, brilho=None, fundo=9.0, detalhe=None, contorno=(0.06, 0.01, 0.10)):
    """forma com volume (luz de cima à esquerda), degradê, contorno escuro e halo da cor do poder"""
    m = masc(fn); y = np.linspace(0, 1, N, dtype=F)[:, None, None]
    cor = np.repeat(np.array(claro, F) * (1 - y) + np.array(escuro, F) * y, N, 1)
    if detalhe is not None:
        for f2, c2 in detalhe: d2 = masc(f2)[..., None]; cor = cor * (1 - d2) + np.array(c2, F) * d2
    d = cv2.distanceTransform((m > .5).astype(np.uint8), cv2.DIST_L2, 5) / R
    h = cv2.GaussianBlur(np.sqrt(np.clip(d / fundo, 0, 1)) * fundo, (0, 0), 2.4)
    gx = cv2.Sobel(h, cv2.CV_32F, 1, 0, ksize=3) / 8 * R; gy = cv2.Sobel(h, cv2.CV_32F, 0, 1, ksize=3) / 8 * R
    b = gx * .5 + gy * .8
    cor = np.clip(cor + np.maximum(b, 0)[..., None] * .55 + np.minimum(b, 0)[..., None] * .45, 0, 1)
    dil = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (4 * R + 1, 4 * R + 1)))
    halo = np.clip(cv2.GaussianBlur(m, (0, 0), 9 * R) * .85 + cv2.GaussianBlur(m, (0, 0), 4 * R) * .4, 0, .85)
    hc = np.array(brilho or claro, F)
    a = halo; rgb = np.ones((N, N, 3), F) * hc
    for mm, cc in [(dil, np.array(contorno, F)), (m, cor)]:
        na = mm + a * (1 - mm); rgb = (cc * mm[..., None] + rgb * (a * (1 - mm))[..., None]) / np.maximum(na, 1e-4)[..., None]; a = na
    o = np.dstack([rgb[..., ::-1] * a[..., None], a]); o = cv2.resize(o, (S, S), interpolation=cv2.INTER_AREA)
    o[..., :3] /= np.maximum(o[..., 3:], 1e-4)
    cv2.imwrite(os.path.join(SAI, nome + ".png"), (np.clip(o, 0, 1) * 255 + .5).astype(np.uint8))

def poli(c, p): c.move_to(*p[0]); [c.line_to(*q) for q in p[1:]]; c.close_path()
def estrela(c, n, r1, r2, a0=-math.pi / 2):
    poli(c, [(math.cos(a0 + math.pi * i / n) * (r1 if i % 2 == 0 else r2), math.sin(a0 + math.pi * i / n) * (r1 if i % 2 == 0 else r2)) for i in range(2 * n)])

def f_estrela(c): c.set_line_width(12); estrela(c, 5, 84, 38); c.fill_preserve(); c.stroke()
def f_lua(c):
    c.arc(0, 0, 84, 0, 7); c.fill(); c.set_operator(cairo.OPERATOR_CLEAR); c.arc(36, -20, 70, 0, 7); c.fill()
def f_garra(c):
    for k in (-1, 0, 1):
        x = k * 46; t = 1 - .2 * abs(k)
        c.move_to(x + 44, -88 * t); c.curve_to(x + 6, -40, x - 22, 30, x - 42, 90 * t); c.curve_to(x + 6, 44, x + 32, -20, x + 44, -88 * t); c.fill()
def f_coracao(c):
    c.move_to(0, 80); c.curve_to(-120, -4, -84, -92, -38, -80); c.curve_to(-14, -76, 0, -50, 0, -40); c.curve_to(0, -50, 14, -76, 38, -80); c.curve_to(84, -92, 120, -4, 0, 80); c.fill()
def f_gota(c): c.move_to(0, -92); c.curve_to(24, -40, 62, 0, 58, 40); c.curve_to(54, 100, -54, 100, -58, 40); c.curve_to(-62, 0, -24, -40, 0, -92); c.fill()
def f_nota(c):
    for x, y in ((-44, 58), (48, 40)):
        c.save(); c.translate(x, y); c.rotate(-.4); c.scale(1.35, 1); c.arc(0, 0, 25, 0, 7); c.restore(); c.fill()
    c.set_line_width(13); c.move_to(-18, 50); c.line_to(-18, -56); c.stroke(); c.move_to(74, 32); c.line_to(74, -76); c.stroke()
    poli(c, [(-24, -62), (80, -84), (80, -48), (-24, -26)]); c.fill()
def f_banana(c): c.move_to(-82, -52); c.curve_to(-66, 60, 30, 96, 90, 26); c.line_to(94, 8); c.line_to(78, 6); c.curve_to(26, 40, -36, 6, -62, -62); c.close_path(); c.fill()
def f_chama(c):
    c.move_to(6, -98); c.curve_to(14, -46, 70, -26, 62, 36); c.curve_to(56, 96, -56, 98, -62, 36); c.curve_to(-64, 2, -40, -14, -38, -46); c.curve_to(-20, -30, -14, -22, -12, -8); c.curve_to(12, -36, 0, -64, 6, -98); c.fill()
def f_chama2(c): c.move_to(4, -18); c.curve_to(10, 10, 36, 22, 30, 52); c.curve_to(24, 82, -26, 82, -30, 50); c.curve_to(-32, 28, -4, 16, 4, -18); c.fill()
def f_paz(c):
    c.set_line_width(20); c.arc(0, 0, 74, 0, 7); c.stroke()
    for a in (-math.pi / 2, math.pi / 2, math.pi * .25, math.pi * .75): c.move_to(0, 0); c.line_to(math.cos(a) * 74, math.sin(a) * 74); c.stroke()
def f_moeda(c): c.arc(0, 0, 80, 0, 7); c.fill()
def f_moeda2(c): c.set_line_width(8); c.arc(0, 0, 62, 0, 7); c.stroke(); c.set_line_width(9); estrela(c, 5, 38, 17); c.fill()
def f_espiral(c):
    c.set_line_width(19)
    for i in range(260):
        a = i * .068; r = 5 + i * .31; (c.move_to if i == 0 else c.line_to)(math.cos(a) * r, math.sin(a) * r)
    c.stroke()
def f_tinta(c):
    r = random.Random(3); pts = []
    for i in range(22):
        a = math.tau * i / 22; pts.append((math.cos(a) * (r.uniform(66, 92) if i % 2 == 0 else r.uniform(36, 48)), math.sin(a) * (r.uniform(66, 92) if i % 2 == 0 else r.uniform(36, 48))))
    m = lambda p, q: ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
    c.move_to(*m(pts[-1], pts[0]))
    for i in range(22): e = m(pts[i], pts[(i + 1) % 22]); p = pts[i]; c.curve_to(p[0] * 1.12, p[1] * 1.12, p[0] * 1.12, p[1] * 1.12, *e)
    c.fill()
    for i in range(6): a = r.uniform(0, 6.3); c.arc(math.cos(a) * 94, math.sin(a) * 94, r.uniform(5, 11), 0, 7); c.fill()
def f_serra(c):
    n = 14; p = []
    for i in range(n): a = math.tau * i / n; p += [(math.cos(a) * 92, math.sin(a) * 92), (math.cos(a + .10) * 70, math.sin(a + .10) * 70), (math.cos(a + .36) * 72, math.sin(a + .36) * 72)]
    poli(c, p); c.fill(); c.set_operator(cairo.OPERATOR_CLEAR); c.arc(0, 0, 13, 0, 7); c.fill()
def f_serra2(c): c.set_line_width(6); c.arc(0, 0, 32, 0, 7); c.stroke(); c.arc(0, 0, 54, 0, 7); c.stroke()
def f_raio(c): poli(c, [(20, -98), (-58, 14), (-8, 14), (-26, 98), (60, -22), (10, -22), (38, -98)]); c.fill()
def f_som(c):
    c.set_line_width(17); c.arc(0, 0, 16, 0, 7); c.fill()
    for r in (44, 78): c.arc(0, 0, r, 0, 7); c.stroke()
def f_macarrao(c):
    c.set_line_width(13)
    for k in range(4):
        for i in range(60):
            t = i / 59; x = -86 + 172 * t; y = (k - 1.5) * 26 + math.sin(t * 9 + k * 1.3) * 24; (c.move_to if i == 0 else c.line_to)(x, y)
        c.stroke()
def f_folha(c): c.move_to(-78, 70); c.curve_to(-90, -30, 0, -90, 84, -82); c.curve_to(88, 10, 20, 88, -78, 70); c.fill()

O = (1.0, .92, .45), (1.0, .48, .08)
pinta("estrela", f_estrela, *O); pinta("lua", f_lua, (.95, .98, 1), (.45, .62, 1), (.55, .75, 1))
pinta("garra_ouro", f_garra, (1, .96, .6), (1, .6, .05), (1, .7, .1)); pinta("garra_fogo", f_garra, (1, .8, .5), (1, .25, .05), (1, .4, .1)); pinta("garra_azul", f_garra, (.95, .98, 1), (.4, .6, 1), (.5, .7, 1))
pinta("coracao", f_coracao, (1, .5, .65), (.9, .05, .25), (1, .2, .4), 14); pinta("agua", f_gota, (.75, .96, 1), (.1, .45, 1), (.3, .75, 1), 14)
pinta("pantano", f_gota, (.75, 1, .7), (.08, .55, .32), (.3, .9, .5), 14); pinta("nota", f_nota, (1, .75, 1), (.75, .15, .95), (.9, .35, 1), 7)
pinta("nota_verde", f_nota, (.95, 1, .5), (.2, .75, .25), (.5, 1, .3), 7); pinta("nota_azul", f_nota, (.8, .97, 1), (.1, .55, 1), (.3, .8, 1), 7)
pinta("banana", f_banana, (1, .97, .45), (1, .7, .05), (1, .9, .2), 12)
pinta("fogo", f_chama, (1, .62, .1), (.95, .1, .02), (1, .35, .05), 12, [(f_chama2, (1, .95, .5))]); pinta("fogo_azul", f_chama, (.55, .85, 1), (.12, .25, 1), (.3, .6, 1), 12, [(f_chama2, (.93, 1, 1))])
pinta("paz", f_paz, (1, .95, .3), (.15, .75, .25), (.4, 1, .4), 8); pinta("moeda", f_moeda, (1, .95, .55), (.95, .6, .05), (1, .8, .2), 10, [(f_moeda2, (.80, .45, .02))])
pinta("hipnose", f_espiral, (1, .6, 1), (.55, .1, .95), (.85, .3, 1), 7); pinta("raio", f_raio, (1, 1, .7), (.8, .3, 1), (.85, .4, 1), 9)
for n, a, b in [("tinta_azul", (.45, .75, 1), (.05, .2, .95)), ("tinta_rosa", (1, .6, .85), (.95, .05, .5)), ("tinta_verde", (.7, 1, .5), (.05, .7, .3)), ("tinta_amarela", (1, .98, .5), (1, .65, .02))]: pinta(n, f_tinta, a, b, None, 13)
pinta("serra", f_serra, (.95, .97, 1), (.42, .46, .55), (1, .6, .2), 7, [(f_serra2, (.55, .58, .66))]); pinta("som", f_som, (1, .95, .5), (1, .6, .05), (1, .8, .25), 8)
pinta("macarrao", f_macarrao, (1, .95, .65), (.95, .68, .25), (1, .8, .35), 7); pinta("folha", f_folha, (.8, 1, .45), (.12, .6, .18), (.4, .95, .3), 14)
# ruído que emenda nas bordas, para a energia do fundo
rng = np.random.default_rng(5); t = np.zeros((256, 256), F)
for o in (4, 8, 16, 32, 64):
    g = np.tile(rng.random((o, o)).astype(F), (3, 3)); t += cv2.resize(g, (768, 768), interpolation=cv2.INTER_CUBIC)[256:512, 256:512] * (4 / o) ** .8
t = (t - t.min()) / (t.max() - t.min()); cv2.imwrite(os.path.join(SAI, "ruido.png"), (t * 255).astype(np.uint8))
