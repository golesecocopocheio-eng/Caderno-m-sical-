"""Efeitos do LUCAS CURUMIM (A Maré Tá Cheia): onda e peixes recortados dos pôsteres do Sanka, rede desenhada
e sons (onda quebrando e violão reggae).
Uso: python3 tools/make_fx_lucas.py <poster_1.png> <poster_2.png>
"""
import os, sys, wave
import cv2
import numpy as np

AQUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
FX = os.path.join(AQUI, "img", "fx")


def corta(o):
    ys, xs = np.where(o[..., 3] > 12)
    return o[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def poli(pts, sh, b):
    m = np.zeros(sh, "f4"); cv2.fillPoly(m, [np.array(pts, "i4")], 1.0)
    return cv2.GaussianBlur(m, (0, 0), b)


def peixes(p1):
    S = 2.4
    a = cv2.resize(p1[0:305, 1040:1536], None, fx=S, fy=S, interpolation=cv2.INTER_CUBIC)
    for nome, pts in (
        ("peixe_1", [(1004, 132), (1018, 150), (1000, 168), (1012, 178), (990, 210), (945, 262), (892, 312), (884, 352), (868, 330), (820, 350),
                     (765, 385), (735, 435), (722, 400), (690, 408), (662, 432), (655, 480), (642, 532), (634, 505), (642, 450), (650, 400), (672, 345),
                     (708, 280), (752, 224), (810, 172), (880, 138), (950, 126)]),
        ("peixe_2", [(1088, 364), (1102, 376), (1086, 398), (1098, 408), (1066, 452), (1030, 492), (1024, 522), (1008, 508), (955, 535), (940, 560),
                     (925, 548), (892, 560), (872, 594), (866, 570), (850, 548), (872, 540), (888, 500), (920, 448), (966, 400), (1020, 370)])):
        al = poli(pts, a.shape[:2], 1.0)
        o = corta(np.dstack([a, (al * 255).astype("u1")]))
        h, w = o.shape[:2]
        # deita o peixe: cabeça para a direita
        M = cv2.getRotationMatrix2D((w / 2, h / 2), -44 if nome == "peixe_1" else -42, 1.0); L = int(np.hypot(w, h)) + 4
        M[0, 2] += L / 2 - w / 2; M[1, 2] += L / 2 - h / 2
        pm = o.astype("f4"); pm[..., :3] *= pm[..., 3:] / 255
        r = cv2.warpAffine(pm, M, (L, L), flags=cv2.INTER_CUBIC)
        r[..., :3] /= np.maximum(r[..., 3:] / 255, 1e-3)
        r = corta(r.clip(0, 255).astype("u1"))
        r = cv2.resize(r, (260, int(r.shape[0] * 260 / r.shape[1])), interpolation=cv2.INTER_AREA)
        cv2.imwrite(os.path.join(FX, nome + ".png"), r); print(nome, r.shape)


def onda(p2):
    b = p2[768:993, 205:398]                     # a crista enrolada, sem o personagem
    S = 3.2
    b = cv2.resize(b, None, fx=S, fy=S, interpolation=cv2.INTER_LANCZOS4)
    b = cv2.addWeighted(b, 1.45, cv2.GaussianBlur(b, (0, 0), 2.2), -0.45, 0)
    H, W = b.shape[:2]
    f = lambda q: [(x * W, y * H) for x, y in q]
    m = poli(f([(.10, .16), (.24, .05), (.45, .02), (.66, .07), (.84, .19), (.95, .38), (.97, .60), (.95, .80), (.99, .99), (0.0, .99), (.03, .90),
                (.22, .84), (.40, .74), (.50, .60), (.52, .44), (.44, .32), (.30, .25), (.16, .25)]), (H, W), 9)
    lum = b.max(2).astype("f4") / 255 * .4 + b.min(2).astype("f4") / 255 * .6
    al = np.clip((m - .5) * 2.2 + .5 + (lum - .42) * 1.5 * (1 - np.abs(m * 2 - 1)), 0, 1)
    # tira as faixas pretas da borda do quadro
    al *= np.clip((b.max(2).astype("f4") - 60) / 50, 0, 1)
    o = corta(np.dstack([b, (cv2.GaussianBlur(al, (0, 0), .8) * 255).astype("u1")]))[:-14, ::-1]   # abre para a direita
    cv2.imwrite(os.path.join(FX, "onda.png"), o); print("onda", o.shape)


def vacas(p2):
    """Vaca Preta: as duas vacas inteiras do pôster 2, em disparada. A mancha branca da testa vira pelo preto."""
    S = 5.1
    b = cv2.resize(p2[770:985, 420:830], None, fx=S, fy=S, interpolation=cv2.INTER_LANCZOS4)
    b = cv2.addWeighted(b, 1.4, cv2.GaussianBlur(b, (0, 0), 3), -0.4, 0)
    k = S / 3.4                                    # medidas tiradas da ampliação de 3,4x
    for nome, corpo, pernas, x0, x1 in (
        ("vaca_1",
         [(112, 58), (124, 54), (133, 60), (128, 76), (136, 98), (166, 112), (190, 106), (215, 88), (240, 82), (270, 88), (300, 106), (318, 112),
          (346, 98), (356, 80), (340, 66), (346, 56), (360, 62), (370, 84), (362, 110), (338, 128), (332, 134), (388, 122), (390, 134), (372, 168), (340, 182),
          (322, 182), (345, 215), (372, 262), (388, 320), (390, 385), (376, 440), (366, 470), (90, 470), (92, 430), (66, 385), (56, 335), (66, 280), (100, 225),
          (138, 188), (112, 176), (84, 152), (72, 124), (130, 126), (164, 134), (158, 122), (128, 112), (112, 92), (108, 72)],
         [(88, 425), (380, 425), (380, 560), (345, 600), (215, 632), (125, 632), (100, 560)], 40, 400),
        ("vaca_2",
         [(418, 170), (428, 166), (430, 186), (444, 202), (470, 206), (490, 190), (528, 180), (562, 188), (580, 206), (602, 202), (615, 184), (612, 166),
          (622, 168), (626, 190), (612, 212), (604, 220), (662, 222), (664, 236), (640, 262), (606, 272), (588, 270), (620, 300), (650, 330), (654, 345), (642, 380), (638, 420),
          (640, 470), (405, 470), (396, 420), (394, 370), (412, 318), (440, 284), (462, 268), (430, 268), (396, 250), (378, 226), (430, 220), (450, 214), (430, 204), (418, 188)],
         [(425, 430), (640, 430), (652, 500), (640, 545), (560, 600), (480, 622), (455, 560)], 365, 672)):
        esc = lambda q: [(x * k, y * k) for x, y in q]
        m = poli(esc(corpo), b.shape[:2], 1.3)
        esq = np.clip((118 - cv2.GaussianBlur(b, (0, 0), 1.5).max(2).astype("f4")) / 30, 0, 1)   # pernas: só o que é escuro (fora o fogo)
        a = np.maximum(m * (np.arange(b.shape[0])[:, None] < 440 * k), m * esq)
        a = np.maximum(a, poli(esc(pernas), b.shape[:2], 1.3) * esq)
        n, l, st, _ = cv2.connectedComponentsWithStats((a > .35).astype("u1")); a = a * cv2.GaussianBlur(cv2.dilate((l == 1 + np.argmax(st[1:, 4])).astype("f4"), np.ones((5, 5))), (0, 0), 1)
        c = b.astype("f4")
        if nome == "vaca_1":
            # testa: a pelagem preta da testa da vaca_2, esticada por cima da mancha branca
            X, Y, W, H = [int(v * k) for v in (180, 84, 136, 122)]
            tst = cv2.resize(b[int(182 * k):int(292 * k), int(484 * k):int(588 * k)], (W, H), interpolation=cv2.INTER_CUBIC).astype("f4")
            br = cv2.dilate((b.mean(2) > 62).astype("u1"), np.ones((13, 13))).astype("f4") * poli(esc([(184, 90), (312, 90), (312, 150), (285, 202), (212, 202), (186, 150)]), b.shape[:2], 1)
            br = cv2.GaussianBlur(br, (0, 0), 5)[Y:Y + H, X:X + W, None].clip(0, 1)
            c[Y:Y + H, X:X + W] = c[Y:Y + H, X:X + W] * (1 - br) + tst * br
        # brilhos do fogo dentro das patas: fecha o furo e escurece
        ab = (a > .4).astype("u1"); nf, lf, sf, _ = cv2.connectedComponentsWithStats(1 - ab, connectivity=4)
        fu = np.isin(lf, [q for q in range(1, nf) if sf[q, 4] < 900 * k * k and sf[q, 0] > 0 and sf[q, 1] > 0 and sf[q, 1] + sf[q, 3] < b.shape[0]]).astype("f4")
        fu = cv2.GaussianBlur(cv2.dilate(fu, np.ones((7, 7))), (0, 0), 1.5)[..., None]
        c = c * (1 - fu) + np.array([22, 24, 34], "f4") * fu + c * fu * .12; a = np.maximum(a, fu[..., 0])
        # céu azul e roxo que sobrou em volta dos chifres e das orelhas
        hv = cv2.cvtColor(b, cv2.COLOR_BGR2HSV); borda = cv2.erode((a > .5).astype("u1"), np.ones((25, 25))) == 0
        ceu = (hv[..., 0] > 108) & (hv[..., 0] < 160) & (hv[..., 1] > 70) & (hv[..., 2] > 88) & borda & (np.arange(b.shape[0])[:, None] < (175 if nome == "vaca_1" else 268) * k)
        cr = (184, 312) if nome == "vaca_1" else (474, 592)
        ceu[:, int(cr[0] * k):int(cr[1] * k)] = False                                         # o topo da cabeça fica
        a = a * (1 - cv2.GaussianBlur(ceu.astype("f4"), (0, 0), 1))
        n, l, st, _ = cv2.connectedComponentsWithStats((a > .35).astype("u1")); a = a * cv2.dilate((l == 1 + np.argmax(st[1:, 4])).astype("u1"), np.ones((3, 3)))
        o = np.dstack([c.clip(0, 255), a * 255]).astype("u1")[:, int(x0 * k):int(x1 * k)]
        if nome == "vaca_2": continue   # só empresta a pelagem da testa
        o = corta(o); o = cv2.resize(o, None, fx=.72, fy=.72, interpolation=cv2.INTER_AREA); cv2.imwrite(os.path.join(FX, nome + ".png"), o); print(nome, o.shape)


def farol(p2):
    """O Farol: a torre do pôster 2 (só o cenário), a explosão de raios e o facho de luz (desenhados)."""
    Z = 900 / 265.; S = 5
    b = cv2.resize(p2[735:1000, 1040:1215], None, fx=S, fy=S, interpolation=cv2.INTER_LANCZOS4)
    b = cv2.addWeighted(b, 1.4, cv2.GaussianBlur(b, (0, 0), 3), -0.4, 0)
    q = [(357, 32), (363, 32), (364, 54), (372, 62), (371, 70), (392, 82), (405, 98), (405, 108), (400, 112), (403, 146), (428, 152), (435, 160), (434, 192), (436, 206), (432, 214),
         (412, 232), (413, 250), (420, 330), (428, 440), (432, 560), (436, 660), (437, 726), (212, 726), (222, 660), (238, 560), (256, 440), (276, 330), (288, 250), (288, 232),
         (270, 214), (268, 206), (275, 192), (274, 158), (281, 150), (309, 146), (312, 112), (308, 108), (309, 98), (322, 82), (349, 70), (348, 62), (356, 54)]
    k = S / Z
    m = poli([(x * k, y * k) for x, y in q], b.shape[:2], 1.6)
    o = corta(np.dstack([b, (m * 255).astype("u1")])); cv2.imwrite(os.path.join(FX, "farol.png"), o); print("farol", o.shape)
    # explosão de raios
    N = 640; yy, xx = np.mgrid[:N, :N].astype("f4"); dx, dy = xx - N / 2, yy - N / 2; r = np.hypot(dx, dy) / (N / 2); an = np.arctan2(dy, dx)
    g = np.random.default_rng(5); raio = np.zeros((N, N), "f4")
    for i in range(26):
        c0 = i * 2 * np.pi / 26 + g.uniform(-.08, .08); w = g.uniform(.018, .05); L = g.uniform(.6, 1.0)
        d = np.abs(np.angle(np.exp(1j * (an - c0)))); raio = np.maximum(raio, np.exp(-(d / w) ** 2) * np.clip(1 - r / L, 0, 1) ** .8 * g.uniform(.6, 1))
    a = np.clip(raio * .85 + np.exp(-(r / .2) ** 2) * 1.1 + .35 * np.exp(-(r / .45) ** 2), 0, 1) * np.clip((1 - r) * 6, 0, 1)
    br = np.exp(-(r / .3) ** 2)[..., None]; c = np.array([70, 205, 255], "f4") * (1 - br) + np.array([225, 252, 255], "f4") * br
    cv2.imwrite(os.path.join(FX, "farol_raios.png"), np.dstack([c, a * 255]).clip(0, 255).astype("u1"))
    # céu de pôr do sol atrás do farol (some para os lados e para cima)
    W, H = 640, 360; yy, xx = np.mgrid[:H, :W].astype("f4"); v = yy / H
    ps = [0, .35, .62, .82, 1]; cs = np.array([[92, 34, 40], [140, 52, 104], [96, 92, 226], [70, 160, 255], [120, 215, 255]], "f4")
    c = np.stack([np.interp(v, ps, cs[:, i]) for i in range(3)], -1)
    n = cv2.resize(g.standard_normal((14, 5)).astype("f4"), (W, H), interpolation=cv2.INTER_CUBIC); c = c * (1 + .1 * n[..., None] * (1 - v[..., None]))
    a = np.clip(np.minimum(xx, W - xx) / (W * .06), 0, 1)
    cv2.imwrite(os.path.join(FX, "farol_ceu.png"), np.dstack([c, a * 255]).clip(0, 255).astype("u1"))
    # facho: nasce estreito na esquerda e abre para a direita
    W, H = 768, 256; yy, xx = np.mgrid[:H, :W].astype("f4"); u = xx / W; larg = 6 + u * (H / 2 - 14); v = np.abs(yy - H / 2) / larg
    a = np.clip(1 - v ** 2, 0, 1) ** 1.2 * (1 - .55 * u) * np.clip((1 - u) * 7, 0, 1)
    br = (np.exp(-(v / .4) ** 2) * (1 - .5 * u))[..., None]; c = np.array([110, 220, 255], "f4") * (1 - br) + np.array([235, 254, 255], "f4") * br
    cv2.imwrite(os.path.join(FX, "farol_facho.png"), np.dstack([c, a * 235]).clip(0, 255).astype("u1"))


def rugido():
    """onda de som do rugido: arcos que abrem para a direita"""
    W, H = 300, 420; yy, xx = np.mgrid[:H, :W].astype("f4"); dx, dy = xx + 40, yy - H / 2; r = np.hypot(dx, dy); an = np.abs(np.arctan2(dy, dx))
    a = np.zeros((H, W), "f4"); br = a.copy()
    for r0, w, f in ((120, 9, .75), (185, 13, .9), (262, 19, 1.0)):
        q = r0 + 5 * np.sin(np.arctan2(dy, dx) * 17 + r0); e = np.exp(-((r - q) / w) ** 2) * f; a = np.maximum(a, e); br = np.maximum(br, np.exp(-((r - q) / (w * .45)) ** 2))
    a = np.maximum(a, .22 * np.clip(1 - r / 280, 0, 1)) * np.clip((.78 - an) / .22, 0, 1)
    br = br[..., None]; c = np.array([50, 165, 255], "f4") * (1 - br) + np.array([205, 245, 255], "f4") * br
    cv2.imwrite(os.path.join(FX, "rugido.png"), np.dstack([c, a * 255]).clip(0, 255).astype("u1"))


def rede():
    W, H, k = 440, 560, 2
    a = np.zeros((H * k, W * k), "u1"); e = a.copy()
    cx, cy, rx, ry = W * k / 2, H * k * .53, W * k * .45, H * k * .44
    def P(u, v):                                  # bojo da rede: u, v de -1 a 1
        r = np.sqrt(max(0.0, 1 - (v * .97) ** 2))
        x = np.sin(u * np.pi / 2) * r
        return (cx + rx * x + 6 * np.sin(v * 9 + u * 4), cy + ry * v - 12 * k * (1 - u * u) * .4)
    linhas = []
    n = 7
    for s in (1, -1):
        for i in range(-n, n + 1):
            linhas.append([P(np.clip(i / n * 1.35 + s * v * .85, -1, 1), v) for v in np.linspace(-1, 1, 60)])
    linhas.append([P(-1, v) for v in np.linspace(-1, 1, 60)]); linhas.append([P(1, v) for v in np.linspace(-1, 1, 60)])
    for l in linhas:
        q = [np.array(l, "i4")]
        cv2.polylines(e, q, False, 255, 4 * k, cv2.LINE_AA); cv2.polylines(a, q, False, 255, 2 * k, cv2.LINE_AA)
    # corda que fecha a boca da rede
    q = [np.array([(cx + t * 26 * k, cy - ry - 4 * k - 7 * k * np.sin((t + 1) * np.pi / 2)) for t in np.linspace(-1, 1, 20)], "i4")]
    cv2.polylines(e, q, False, 255, 11 * k, cv2.LINE_AA); cv2.polylines(a, q, False, 255, 7 * k, cv2.LINE_AA)
    yy = np.linspace(1.05, .72, H * k)[:, None, None]
    c = np.array([40, 62, 96], "f4") * np.ones((H * k, W * k, 1), "f4"); t = a[..., None] / 255.
    c = (c * (1 - t) + np.array([150, 192, 226], "f4") * t) * yy
    pm = np.dstack([c * (e[..., None] / 255.), e.astype("f4")]); pm = cv2.resize(pm, (W, H), interpolation=cv2.INTER_AREA)
    pm[..., :3] /= np.maximum(pm[..., 3:] / 255, 1e-3)
    cv2.imwrite(os.path.join(FX, "rede.png"), corta(pm.clip(0, 255).astype("u1"))); print("rede")


def grava(nome, x, sr):
    x = np.tanh(x / np.abs(x).max() * 1.1) * .86
    with wave.open(os.path.join(AQUI, "audio", nome + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((x * 32767).astype("<i2").tobytes())


def sons(sr=22050):
    g = np.random.default_rng(7)
    def banda(x, lo, hi):
        F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / sr)
        return np.fft.irfft(F * np.exp(-(np.maximum(0, lo - f) / lo * 3) ** 2) / (1 + (f / hi) ** 4), len(x))
    n = int(1.5 * sr); t = np.arange(n) / sr; r = g.standard_normal(n)
    grave = banda(r, 40, 260); chia = banda(g.standard_normal(n), 700, 5200)
    grava("onda", 2.6 * grave * np.interp(t, [0, .35, .6, 1.5], [0, 1, .8, 0]) + chia * np.interp(t, [0, .3, .5, .8, 1.5], [0, .25, 1, .5, 0]), sr)
    # violão: corda dedilhada (Karplus-Strong), levada reggae no contratempo, Lá menor e Sol
    n = int(1.5 * sr); y = np.zeros(n + sr)
    def corda(f, em, dur, vol):
        N = int(sr / f); b = g.uniform(-1, 1, N); b = (b + np.roll(b, 1)) / 2; o = np.empty(int(dur * sr))
        for i in range(len(o)):
            o[i] = b[i % N]; b[i % N] = .4985 * (b[i % N] + b[(i + 1) % N])
        o *= np.minimum(1, np.linspace(dur * 25, 0, len(o))); i0 = int(em * sr); y[i0:i0 + len(o)] += o * vol
    lam = [220, 261.6, 329.6, 440]; sol = [196, 246.9, 293.7, 392]
    for em, ac, dur in ((.0, lam, .16), (.13, lam, .3), (.5, lam, .16), (.63, sol, .3), (1.0, lam, .5)):
        for j, f in enumerate(ac): corda(f, em + j * .008, dur, .8)
    for em, f in ((0, 110), (.38, 110), (.5, 98), (1.0, 110)): corda(f, em, .35, 1.2)
    grava("violao", y[:n], sr)
    # rugido da vaca preta: mugido grave e rasgado, forte
    n = int(1.2 * sr); t = np.arange(n) / sr
    f = np.interp(t, [0, .1, .45, 1.2], [92, 132, 118, 62]) * (1 + .02 * np.sin(t * 40)); ph = np.cumsum(f) / sr
    w = (2 * (ph % 1) - 1) + .7 * (2 * ((ph * .5) % 1) - 1) + .35 * g.standard_normal(n) * (.6 + .4 * np.sin(2 * np.pi * 31 * t))
    abre = np.interp(t, [0, .08, .6, 1.2], [.2, 1, .8, .3])
    mu = banda(w, 55, 300) * 1.7 + abre * banda(w, 420, 800) * 2.0 + abre * banda(w, 1000, 2200) * .8
    grava("rugido", np.tanh(mu / np.abs(mu).max() * 3.2) * np.interp(t, [0, .04, .6, 1.2], [0, 1, .85, 0]), sr)

if __name__ == "__main__":
    peixes(cv2.imread(sys.argv[1])); onda(cv2.imread(sys.argv[2])); vacas(cv2.imread(sys.argv[2])); farol(cv2.imread(sys.argv[2])); rugido(); rede(); sons()
