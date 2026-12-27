#!/usr/bin/env python3
"""Paisagem do menu e da tela de título (pedido do Sanka, 27/12/2026): praia no pôr do sol, com farol, morros,
mar e areia molhada refletindo o céu. Tudo calculado aqui, sem foto nem arte de fora.
Uso: python3 tools/make_paisagem.py   -> assets/img/paisagem.jpg, coqueiro.png
"""
import math, os, random
import cairocffi as cairo
import cv2
import numpy as np

W, H = 2200, 990
HZ = int(H * 0.45)                 # horizonte
PRAIA = int(H * 0.615)             # onde o mar encontra a areia
SX, SY = 0.735 * W, HZ - 62        # sol
AQUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "img")
rng = np.random.default_rng(11)
F = np.float32


def ruido(u, v, oit=5, semente=0, ganho=0.5):
    """ruído suave (fbm) nas coordenadas u, v"""
    r = np.random.default_rng(semente); tot = np.zeros(u.shape, F); a = 1.0; s = 0.0
    for _ in range(oit):
        g = r.random((256, 256)).astype(F); g = np.pad(g, ((0, 1), (0, 1)), mode="wrap")
        x = np.mod(u, 256).astype(F); y = np.mod(v, 256).astype(F)
        x0 = np.floor(x); y0 = np.floor(y); fx = x - x0; fy = y - y0
        fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
        xi = np.clip(x0.astype(int), 0, 255); yi = np.clip(y0.astype(int), 0, 255)
        tot += a * ((g[yi, xi] * (1 - fx) + g[yi, xi + 1] * fx) * (1 - fy) + (g[yi + 1, xi] * (1 - fx) + g[yi + 1, xi + 1] * fx) * fy)
        s += a; a *= ganho; u = u * 2.03 + 17.1; v = v * 2.03 + 9.7
    return tot / s


def rampa(t, ps):
    p = [a for a, _ in ps]
    return np.stack([np.interp(t, p, [c[k] for _, c in ps]) for k in range(3)], -1).astype(F)


def mix(a, b, m):
    return a + (np.asarray(b, F) - a) * m[..., None]


def liso(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


yy, xx = np.mgrid[0:H, 0:W].astype(F)

# ---------------- céu
CEU = [(0.0, (1.0, 0.80, 0.42)), (0.10, (1.0, 0.55, 0.38)), (0.27, (0.96, 0.30, 0.50)), (0.50, (0.56, 0.20, 0.66)),
       (0.78, (0.22, 0.15, 0.55)), (1.0, (0.09, 0.09, 0.36))]
el = np.clip((HZ - yy) / HZ, 0, 1)
ceu = rampa(el, CEU)
d = np.hypot((xx - SX) / 1.25, yy - SY)
ceu += np.exp(-(d / 430) ** 1.1)[..., None] * F([0.42, 0.24, 0.05])
# estrelas no alto
est = (rng.random((H, W)) > 0.9994).astype(F) * rng.random((H, W)).astype(F)
est = cv2.GaussianBlur(est, (0, 0), 0.9) * 5.0
ceu += (est * liso(el, 0.5, 0.95))[..., None]
# nuvens em perspectiva, acesas do lado do sol
h = np.maximum(HZ - yy, 1) / HZ
pr = 1.0 / (h + 0.13)
u = (xx - W * 0.5) / W * pr * 6.0; v = pr * 3.4
n = ruido(u + 40, v * 1.5 + 5, 6, 3)
du = (SX - xx) / W
n2 = ruido(u + 40 + np.tanh(du * 7) * 0.22, v * 1.5 + 5 + 0.16, 6, 3)
dens = liso(n, 0.50, 0.68) * liso(h, 0.03, 0.16)
luz = np.clip(0.5 + (n - n2) * 5.5, 0, 1)
perto = np.exp(-(d / 760) ** 1.2)
sombra = rampa(el, [(0, (0.80, 0.30, 0.42)), (0.4, (0.42, 0.16, 0.50)), (1, (0.16, 0.10, 0.40))])
acesa = rampa(el, [(0, (1.0, 0.82, 0.50)), (0.35, (1.0, 0.52, 0.48)), (0.75, (0.92, 0.36, 0.62)), (1, (0.55, 0.28, 0.72))])
nuv = sombra + (acesa - sombra) * (luz * (0.55 + 0.45 * perto))[..., None]
ceu = ceu + (nuv - ceu) * (dens * 0.92)[..., None]
# disco do sol
ceu = mix(ceu, (1.0, 0.97, 0.82), 1 - liso(d, 54, 58))
ceu += np.exp(-(d / 105) ** 2)[..., None] * F([0.40, 0.30, 0.12])
img = np.clip(ceu, 0, 1.15)


# ---------------- morros (do mais longe ao mais perto), com mata e luz do sol
def morro(img, topo, cor_luz, cor_sombra, nevoa, semente, esc):
    m = np.clip((yy - topo[None, :]) + 0.5, 0, 1) * (yy < HZ)
    t = ruido(xx / esc, yy / (esc * 0.62), 5, semente, 0.6)
    t2 = ruido(xx / esc + (0.35 if True else 0), yy / (esc * 0.62) - 0.35, 5, semente, 0.6)
    lz = np.clip(0.42 + (t - t2) * 3.2, 0, 1) * np.exp(-np.maximum(yy - topo[None, :], 0) / 95)
    cor = F(cor_sombra) + (F(cor_luz) - F(cor_sombra)) * lz[..., None]
    base = liso(yy, HZ - 60, HZ)
    cor = mix(cor, (1.0, 0.56, 0.46), np.clip(nevoa + 0.35 * base, 0, 1))
    return img + (cor - img) * m[..., None]


x = np.arange(W, dtype=F)
def linha(sem, esc, amp): return (ruido(x[None, :] / esc, np.full((1, W), 3.3, F), 5, sem)[0] - 0.5) * amp
def corcova(cx, larg, alt, p=2.0): return alt * np.exp(-np.abs((x - cx * W) / (larg * W)) ** p)

img = morro(img, HZ - 34 - corcova(0.47, 0.10, 52) - corcova(0.60, 0.07, 34) - corcova(0.93, 0.12, 60) + linha(5, 130, 46), (0.98, 0.52, 0.52), (0.72, 0.30, 0.58), 0.40, 21, 16)
t2 = HZ + 14 - corcova(0.985, 0.13, 150, 2.4) - corcova(0.34, 0.09, 62) + linha(8, 90, 34) * (corcova(0.985, 0.18, 1) + corcova(0.34, 0.12, 1))
img = morro(img, t2, (0.95, 0.42, 0.45), (0.30, 0.13, 0.42), 0.16, 22, 26)
t3 = HZ + 26 - corcova(0.10, 0.17, 205, 2.8) + linha(9, 70, 40) * corcova(0.10, 0.2, 1)
img = morro(img, t3, (0.86, 0.36, 0.50), (0.13, 0.08, 0.30), 0.0, 23, 22)
# recorte de copas de árvore na crista do morro da frente
copas = np.zeros((H, W), np.uint8); r = random.Random(4)
for i in range(0, int(W * 0.31), 7):
    ty = t3[i]
    if ty < HZ - 6: cv2.circle(copas, (i, int(ty + r.uniform(-1, 7))), int(r.uniform(6, 13)), 255, -1, cv2.LINE_AA)
img = mix(img, (0.20, 0.10, 0.35), copas.astype(F) / 255 * (yy < HZ))

# ---------------- farol
SS = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H); c = cairo.Context(SS)
FX = 0.135 * W; FY = float(t3[int(FX)]) + 12; fh = 128
g = cairo.LinearGradient(FX - 17, 0, FX + 17, 0)
g.add_color_stop_rgba(0, 0.42, 0.33, 0.62, 1); g.add_color_stop_rgba(0.55, 0.93, 0.74, 0.80, 1); g.add_color_stop_rgba(1, 1.0, 0.90, 0.74, 1)
c.set_source(g); c.move_to(FX - 17, FY); c.line_to(FX - 10, FY - fh); c.line_to(FX + 10, FY - fh); c.line_to(FX + 17, FY); c.close_path(); c.fill()
c.set_source_rgba(0.90, 0.16, 0.34, 0.92)
for a, b in [(0.22, 0.40), (0.60, 0.78)]:
    la, lb = 17 - 7 * a, 17 - 7 * b
    c.move_to(FX - la, FY - fh * a); c.line_to(FX - lb, FY - fh * b); c.line_to(FX + lb, FY - fh * b); c.line_to(FX + la, FY - fh * a); c.close_path(); c.fill()
c.set_source_rgba(0.12, 0.07, 0.26, 1); c.rectangle(FX - 15, FY - fh - 5, 30, 5); c.fill()
c.set_source_rgba(1.0, 0.95, 0.70, 1); c.rectangle(FX - 8, FY - fh - 23, 16, 18); c.fill()
c.set_source_rgba(0.12, 0.07, 0.26, 1); c.move_to(FX - 12, FY - fh - 23); c.line_to(FX, FY - fh - 38); c.line_to(FX + 12, FY - fh - 23); c.close_path(); c.fill()
# casinhas acesas no pé do morro
rr = random.Random(8)
for i in range(26):
    hx = rr.uniform(0.015, 0.29) * W; hy = HZ - rr.uniform(4, 30) - (18 if hx < 0.22 * W else 0) * rr.random()
    lw, lh = rr.uniform(11, 20), rr.uniform(8, 13)
    k = rr.uniform(0.75, 1.0)
    c.set_source_rgba(0.80 * k, 0.55 * k, 0.72 * k, 1); c.rectangle(hx, hy - lh, lw, lh); c.fill()
    c.set_source_rgba(0.72, 0.22, 0.36, 1); c.move_to(hx - 2, hy - lh); c.line_to(hx + lw / 2, hy - lh - 7); c.line_to(hx + lw + 2, hy - lh); c.close_path(); c.fill()
    c.set_source_rgba(1.0, 0.86, 0.45, 1); c.rectangle(hx + lw * 0.3, hy - lh * 0.65, 3, 3.6); c.fill()
SS.flush(); a = np.frombuffer(bytes(SS.get_data()), np.uint8).reshape(H, W, 4).astype(F) / 255
img = a[:, :, 2::-1] + img * (1 - a[:, :, 3:4])
img = np.clip(img, 0, 1.15)

# ---------------- mar: reflexo do céu quebrado pelas ondas
prof = np.maximum(yy - HZ, 0.5)
z = 90.0 / prof
ux = (xx - W * 0.5) / 26.0 * z ** 0.55; vz = z * 34.0
o1 = ruido(ux * 0.42, vz * 0.5 + 80 / (z + 0.3), 4, 31); o2 = ruido(ux * 1.5 + 9, prof ** 0.72 * 2.3, 4, 32)
onda = (o1 * 0.4 + o2 * 0.6) - 0.5
ry = np.clip(HZ - prof * 1.35 - 6 + onda * (30 + prof * 1.4), 0, HZ - 2); rx = np.clip(xx + onda * (18 + prof * 0.5), 0, W - 1)
refl = cv2.remap(cv2.GaussianBlur(img, (0, 0), 3), rx.astype(F), ry.astype(F), cv2.INTER_LINEAR)
fundo = rampa(np.clip(prof / (PRAIA - HZ), 0, 1), [(0, (0.74, 0.32, 0.52)), (0.45, (0.20, 0.24, 0.60)), (1, (0.10, 0.52, 0.68))])
mar = fundo + (refl - fundo) * np.clip(0.62 + onda * 1.3, 0.12, 0.95)[..., None]
faixa = np.exp(-np.abs(xx - SX) / (46 + prof * 0.85))
bri = liso(o2 + faixa * 0.20, 0.62, 0.74) * faixa
mar = mar + bri[..., None] * F([1.0, 0.72, 0.40]) + faixa[..., None] * F([0.20, 0.09, 0.02])
mar = mar + (liso(o2, 0.66, 0.78) * 0.20)[..., None] * F([0.9, 0.7, 0.9])

# ---------------- areia molhada: espelho do céu, espuma na beira
def beira(k, sem): return PRAIA + k + (ruido(x[None, :] / 210, np.full((1, W), 1.7, F), 4, sem)[0] - 0.5) * 70
b0 = beira(0, 41)
pd = np.maximum(yy - b0[None, :], 0)
g1 = ruido(xx / 3.0, yy / 1.6, 3, 51, 0.7); g2 = ruido(xx / 190, yy / 30, 4, 52)
sry = np.clip(HZ - (yy - HZ) * 0.92 + (g2 - 0.5) * 40, 0, HZ - 2)
srefl = cv2.remap(cv2.GaussianBlur(img, (0, 0), 9), np.clip(xx + (g2 - 0.5) * 60, 0, W - 1).astype(F), sry.astype(F), cv2.INTER_LINEAR)
seca = rampa(np.clip(pd / (H - PRAIA), 0, 1), [(0, (0.66, 0.40, 0.62)), (0.5, (0.46, 0.27, 0.56)), (1, (0.25, 0.15, 0.42))])
seca = seca * (0.90 + 0.22 * g1)[..., None]
molh = np.clip(1.05 - pd / 250 + (g2 - 0.5) * 1.1, 0.10, 0.9)
areia = seca + (srefl * 0.98 - seca) * molh[..., None]
areia += (np.exp(-np.abs(xx - SX) / 190) * np.exp(-pd / 210))[..., None] * F([0.34, 0.20, 0.08])
ch = np.where((yy < b0[None, :])[..., None], mar, areia)
for k, esp, f in [(0, 13, 0.95), (-34, 7, 0.62), (-62, 4, 0.40), (30, 4, 0.35)]:
    bb = beira(k, 41 + abs(k)) if k else b0
    dd = yy - bb[None, :]
    furo = ruido(xx / 9, yy / 5, 4, 60 + abs(k), 0.6)
    e = np.where(dd < 0, np.exp(np.minimum(dd, 0) / esp), np.exp(-np.maximum(dd, 0) / (esp * 0.35))) * liso(furo, 0.36, 0.60) * f
    ch = mix(ch, (1.0, 0.90, 0.93), np.clip(e, 0, 1))
img = np.where((yy >= HZ)[..., None], ch, img)
# névoa clara no horizonte e acabamento
img = mix(img, (1.0, 0.66, 0.52), np.exp(-np.abs(yy - HZ) / 13) * 0.45)
cl = cv2.GaussianBlur(np.maximum(img - 0.78, 0), (0, 0), 22); img = img + cl * 0.55
img = np.clip(img, 0, 1); m = img.mean(2, keepdims=True); img = np.clip(m + (img - m) * 1.10, 0, 1)
img += (rng.random((H, W, 1)).astype(F) - 0.5) / 160
cv2.imwrite(os.path.join(AQUI, "paisagem.jpg"), (np.clip(img, 0, 1)[:, :, ::-1] * 255 + 0.5).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 93])
print("farol", FX / W, (FY - fh - 14) / H, "sol", SX / W, SY / H)

# ---------------- coqueiro da frente (o jogo balança e espelha)
PW, PH = 760, 990
s = cairo.ImageSurface(cairo.FORMAT_ARGB32, PW, PH); c = cairo.Context(s); r = random.Random(6)
def tronco(x0, y0, x1, y1, cv, l0, l1):
    n = 60; e, dd = [], []
    for i in range(n + 1):
        t = i / n; px = x0 + (x1 - x0) * t + math.sin(t * math.pi) * cv; py = y0 + (y1 - y0) * t
        l = l0 + (l1 - l0) * t ** 0.6 + (1.6 if i % 3 == 0 else 0)
        e.append((px - l, py)); dd.append((px + l, py))
    c.move_to(*e[0]); [c.line_to(*p) for p in e[1:] + dd[::-1]]; c.close_path()
    g = cairo.LinearGradient(min(x0, x1) - 20, 0, max(x0, x1) + 30, 0); g.add_color_stop_rgba(0, 0.07, 0.04, 0.19, 1); g.add_color_stop_rgba(1, 0.32, 0.12, 0.34, 1)
    c.set_source(g); c.fill()
def folha(x, y, ang, comp, queda):
    n = 46; pts = []
    for i in range(n + 1):
        t = i / n; pts.append((x + math.cos(ang) * comp * t, y + math.sin(ang) * comp * t + queda * t * t))
    lit = max(0.0, math.cos(ang)) * 0.5 + max(0, -math.sin(ang)) * 0.3
    for lado in (-1, 1):
        for i in range(2, n):
            t = i / n; (ax, ay), (bx, by) = pts[i - 1], pts[i + 1]; th = math.atan2(by - ay, bx - ax)
            cl = comp * 0.36 * math.sin(math.pi * min(t * 0.86 + 0.13, 1)) * r.uniform(0.85, 1.1)
            a2 = th + lado * (1.05 - 0.45 * t); ex = pts[i][0] + math.cos(a2) * cl; ey = pts[i][1] + math.sin(a2) * cl + cl * 0.34
            w = 3.6 * (1 - 0.4 * t); nx, ny = -math.sin(a2) * w, math.cos(a2) * w
            k = lit * (0.4 + 0.6 * t) * (1.0 if lado < 0 else 0.55)
            c.set_source_rgba(0.06 + 0.42 * k, 0.07 + 0.12 * k, 0.21 + 0.22 * k, 1)
            c.move_to(pts[i][0] - nx, pts[i][1] - ny); c.line_to(ex, ey); c.line_to(pts[i][0] + nx, pts[i][1] + ny); c.close_path(); c.fill()
    c.set_source_rgba(0.05, 0.04, 0.16, 1); c.set_line_width(4); c.move_to(*pts[0]); [c.line_to(*p) for p in pts[1:]]; c.stroke()
def copa(x, y, e):
    for ang, comp, q in [(-2.95, 250, 150), (-2.55, 270, 120), (-2.1, 235, 90), (-1.6, 200, 60), (-1.1, 235, 80), (-0.62, 270, 125), (-0.22, 255, 160), (0.25, 190, 170), (2.95, 190, 170)]:
        folha(x, y, ang, comp * e, q * e)
    for i in range(5):
        c.set_source_rgba(0.20, 0.08, 0.24, 1); c.arc(x - 16 * e + i * 8 * e, y + (10 + (i % 2) * 9) * e, 10 * e, 0, 7); c.fill()
tronco(70, 990, 300, 300, -60, 21, 10); tronco(20, 990, 120, 520, -26, 17, 9)
copa(120, 520, 0.72); copa(300, 300, 1.0)
s.flush(); a = np.frombuffer(bytes(s.get_data()), np.uint8).reshape(PH, PW, 4).astype(F)
al = np.maximum(a[:, :, 3:4], 1); a[:, :, :3] = np.clip(a[:, :, :3] / al * 255, 0, 255)
cv2.imwrite(os.path.join(AQUI, "coqueiro.png"), a.astype(np.uint8))
