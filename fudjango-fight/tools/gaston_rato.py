"""RATO PODEROSO: arte da transformação do Gaston, feita do próprio desenho aprovado (sprites/gaston.png,
que não muda). Rosto e máscara são copiados pixel por pixel; tronco, braços e pernas alargam; a pele do
corpo vira pelo cinza; ganha uma cauda. Saída: assets/sprites/gaston_rato.png
Uso: python3 tools/gaston_rato.py && python3 tools/make_rigs.py gaston_rato"""
import os
import cv2
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W0, H = 367, 720          # desenho do Gaston
CX = 0.50 * W0            # eixo do corpo
W2 = 980                  # tela nova (sobra dos dois lados: a cauda fica de um lado e o corpo no centro)
Y_ROSTO = 0.158           # daqui para cima nada muda
# cauda: (x, y, meia largura) em alturas do corpo, a partir do eixo; da raiz até a ponta
CAUDA = [(-0.02, 0.50, 0.036), (-0.12, 0.60, 0.034), (-0.22, 0.675, 0.031), (-0.33, 0.685, 0.027), (-0.43, 0.62, 0.023),
         (-0.485, 0.51, 0.018), (-0.47, 0.40, 0.013), (-0.41, 0.33, 0.008), (-0.36, 0.315, 0.004)]


def fator(y):
    """Quanto cada altura do corpo alarga: ombros e braços 1,34; quadril e pernas 1,16."""
    s = lambda a, b: (lambda k: k * k * (3 - 2 * k))(np.clip((y - a) / (b - a), 0, 1))
    return 1.0 + 0.34 * s(Y_ROSTO, 0.225) - 0.18 * s(0.50, 0.66)


def conv(x, y):
    return (W2 / 2 + (x * W0 - CX) * float(fator(y))) / W2


def curva(n=260):
    p = np.array(CAUDA); P = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for i in range(1, len(P) - 2):
        for t in np.linspace(0, 1, n // len(p), endpoint=False):
            a, b, c, d = P[i - 1:i + 3]
            o.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    o.append(P[-2]); return np.array(o)


def esqueleto(g):
    """Ficha do make_rigs a partir da ficha do Gaston, com as medidas novas."""
    pc = lambda pts: [(round(conv(x / 100, y / 100) * 100, 2), y) for x, y in pts]
    o = {k: g[k] for k in ("neck", "shoulder", "hip", "ombro_cap", "sem_sec")}
    o["joints"] = {k: (conv(x, y), y) for k, (x, y) in g["joints"].items()}
    o["arm_polys"] = {k: pc(v) for k, v in g["arm_polys"].items()}
    o["corpo_sob_braco"] = pc(g["corpo_sob_braco"])
    px = lambda x: (W2 / 2 + x * H) / W2 * 100
    c = curva()
    fora = c[c[:, 0] < -0.165]
    d = np.gradient(fora[:, :2], axis=0); n = np.stack([-d[:, 1], d[:, 0]], 1); n /= np.linalg.norm(n, axis=1)[:, None]
    e = fora[:, :2] + n * (fora[:, 2:] + 0.008); f = fora[:, :2] - n * (fora[:, 2:] + 0.008)
    o["rabo"] = {"raiz": (px(-0.02) / 100, 0.50), "polys": [[(px(x), y * 100) for x, y in list(e[::4]) + list(f[::-1][::4])]],
                 "desenho": cauda, "linha": []}
    return o


def cauda(fios=None):
    """A cauda inteira (também a parte que fica atrás do corpo): cor e transparência."""
    yy, xx = np.mgrid[0:H, 0:W2].astype(np.float32); mx = (xx - W2 / 2) / H; my = yy / H
    c = curva(); best = np.full((H, W2), 9.0, np.float32); lado = np.zeros((H, W2), np.float32); pos = np.zeros((H, W2), np.float32); raio = np.ones((H, W2), np.float32)
    d = np.gradient(c[:, :2], axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; L = np.cumsum(np.r_[0, np.linalg.norm(np.diff(c[:, :2], axis=0), axis=1)])
    for (cx, cy, cr), (dx, dy), l in zip(c, d, L):
        q = np.hypot(mx - cx, my - cy); m = q / cr < best
        best[m] = (q / cr)[m]; raio[m] = cr; pos[m] = l; lado[m] = ((mx - cx) * -dy + (my - cy) * dx)[m] / cr
    al = np.clip((1.0 - best) * raio * H + 0.5, 0, 1)
    anel = 0.5 + 0.5 * np.cos(pos * 2 * np.pi / 0.021)
    lz = (1.0 - 0.42 * best ** 2 + 0.22 * lado) * (0.80 + 0.20 * anel)
    if fios is not None: lz = lz * (1 + 0.04 * fios)
    cor = np.stack([lz * 212, lz * 142, lz * 134], -1)
    borda = np.clip(1.4 - (1.0 - best) * raio * H / 2.6, 0, 1)[..., None]
    return np.clip(cor * (1 - borda) + np.array([34, 18, 20]) * borda, 0, 255), al


def main():
    src = np.array(Image.open(os.path.join(ROOT, "assets/sprites/gaston.png")).convert("RGBA"))
    assert src.shape[:2] == (H, W0)
    yy, xx = np.mgrid[0:H, 0:W2].astype(np.float32)
    s = fator(yy / H).astype(np.float32)
    corpo = cv2.remap(src, (CX + (xx - W2 / 2) / s).astype(np.float32), yy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_CONSTANT, borderValue=(0, 0, 0, 0))
    top = int(Y_ROSTO * H); x0 = int(round(W2 / 2 - CX))
    corpo[:top] = 0; corpo[:top, x0:x0 + W0] = src[:top]      # rosto: cópia exata
    # pele -> pelo cinza (mesma luz e sombra do desenho)
    rgb = corpo[..., :3].astype(np.float32); hsv = cv2.cvtColor(corpo[..., :3], cv2.COLOR_RGB2HSV).astype(int)
    pele = ((hsv[..., 0] >= 4) & (hsv[..., 0] <= 28) & (hsv[..., 1] > 85) & (hsv[..., 2] > 60)).astype(np.float32)
    pele = cv2.GaussianBlur(pele, (0, 0), 0.8) * np.clip((yy / H - 0.165) / 0.03, 0, 1)
    estampa = (yy / H > 0.22) & (yy / H < 0.335) & (np.abs(xx - W2 / 2) < 0.12 * H)
    pele[estampa] = 0
    luz = rgb @ np.array([0.3, 0.59, 0.11], np.float32)
    rng = np.random.default_rng(3); r = rng.normal(0, 1, (H, W2)).astype(np.float32)
    fios = cv2.GaussianBlur(r, (0, 0), sigmaX=0.7, sigmaY=3.2); fios /= fios.std()
    k = np.clip(luz / 158.0, 0, 1.45) * (1 + 0.13 * fios)
    pelo = np.stack([k * 116, k * 110, k * 116], -1)
    rgb = rgb * (1 - pele[..., None]) + pelo * pele[..., None]
    # músculos: sombra no meio do peito e embaixo do peitoral, luz nos ombros
    mx = (xx - W2 / 2) / H; my = yy / H
    vol = 26 * np.exp(-((np.abs(mx) - 0.155) / 0.035) ** 2 - ((my - 0.225) / 0.03) ** 2)
    vol += 16 * np.exp(-((np.abs(mx + 0.01) - 0.075) / 0.05) ** 2 - ((my - 0.365) / 0.012) ** 2)
    for yb in (0.41, 0.45):
        vol += 11 * np.exp(-((np.abs(mx + 0.005) - 0.032) / 0.02) ** 2 - ((my - yb) / 0.009) ** 2)
    vol[my < Y_ROSTO + 0.01] = 0; vol[estampa] = 0
    rgb = np.clip(rgb + vol[..., None] * np.array([1.0, 1.0, 1.1]), 0, 255)
    corpo = np.dstack([rgb, corpo[..., 3].astype(np.float32)])
    # cauda por trás do corpo
    cor, al = cauda(fios)
    ca = corpo[..., 3:] / 255.0; oa = ca + al[..., None] * (1 - ca)
    out = (corpo[..., :3] * ca + cor * al[..., None] * (1 - ca)) / np.maximum(oa, 1e-4)
    out = np.dstack([out, oa[..., 0] * 255]).clip(0, 255).astype(np.uint8); out[out[..., 3] == 0] = 0
    out[:top, x0:x0 + W0] = np.where(src[:top, :, 3:] > 0, src[:top], out[:top, x0:x0 + W0])
    Image.fromarray(out, "RGBA").save(os.path.join(ROOT, "assets/sprites/gaston_rato.png"))


if __name__ == "__main__":
    main()
