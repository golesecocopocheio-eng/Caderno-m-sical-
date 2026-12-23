"""Pernas mais fortes e músculos mais marcados (Kelvin, dez/2026), depois do tools/corpo_forte.py.
1. Engrossa cada perna em volta da própria linha do meio (as pernas não se afastam: quadril,
   joelho e tornozelo ficam no mesmo lugar). Começa no meio das pernas, vai até a panturrilha e
   some antes do tornozelo (pés e chinelos iguais ao desenho).
2. Marca mais os músculos da pele (contraste local só na pele, do pescoço para baixo).
A cabeça (acima de H0 da altura) não é tocada: o rosto fica igual ao desenho, pixel por pixel.
Uso: python3 tools/pernas_fortes.py <entrada.png> <saida.png>"""
import os, sys
import numpy as np, cv2
from PIL import Image
from scipy import ndimage

LEG = float(os.environ.get("LEG", "1.25"))
Y_IN, Y_IN2 = float(os.environ.get("Y_IN", "0.635")), float(os.environ.get("Y_IN2", "0.69"))
Y_OUT1, Y_OUT2 = float(os.environ.get("Y_OUT1", "0.84")), float(os.environ.get("Y_OUT2", "0.91"))
DEF = float(os.environ.get("DEF", "0.55"))      # força do contraste dos músculos (0 = nada)
H0 = float(os.environ.get("H0", "0.17"))


def suave(a, b, x):
    k = np.clip((x - a) / (b - a), 0, 1)
    return k * k * (3 - 2 * k)


def pernas(src):
    H, W = src.shape[:2]
    al = src[:, :, 3].astype(np.float32) / 255.0
    cx = W / 2.0
    xs = np.arange(W, dtype=np.float32)
    cl = np.zeros(H, np.float32); cr = np.zeros(H, np.float32)
    for y in range(H):
        m = al[y]
        l = m[: int(cx)]; r = m[int(cx):]
        cl[y] = (xs[: int(cx)] * l).sum() / l.sum() if l.sum() > 1 else cx * 0.5
        cr[y] = (xs[int(cx):] * r).sum() / r.sum() if r.sum() > 1 else cx * 1.5
    cl = ndimage.gaussian_filter1d(cl, 8); cr = ndimage.gaussian_filter1d(cr, 8)
    yy = np.arange(H) / H
    k = suave(Y_IN, Y_IN2, yy) * (1.0 - suave(Y_OUT1, Y_OUT2, yy))
    s = 1.0 + (LEG - 1.0) * k
    mapx = np.tile(xs, (H, 1))
    for y in range(H):
        if k[y] <= 0:
            continue
        row = mapx[y]
        left = xs < cx
        row[left] = cl[y] + (xs[left] - cl[y]) / s[y]
        row[~left] = cr[y] + (xs[~left] - cr[y]) / s[y]
        # perto do meio, cada lado não puxa pixel do outro lado
        row[left] = np.minimum(row[left], cx - 1)
        row[~left] = np.maximum(row[~left], cx)
    mapy = np.tile(np.arange(H, dtype=np.float32)[:, None], (1, W))
    out = cv2.remap(src, mapx.astype(np.float32), mapy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_CONSTANT, borderValue=(0, 0, 0, 0))
    out[k <= 0] = src[k <= 0]   # linhas fora da faixa: cópia exata
    return out


def musculos(src):
    if DEF <= 0:
        return src
    H, W = src.shape[:2]
    rgb = src[:, :, :3]
    hsv = cv2.cvtColor(rgb, cv2.COLOR_RGB2HSV)
    pele = (hsv[:, :, 0] >= 5) & (hsv[:, :, 0] <= 25) & (hsv[:, :, 1] > 90) & (hsv[:, :, 2] > 60) & (src[:, :, 3] > 200)
    pele[: int(H * H0)] = False
    m = ndimage.gaussian_filter(pele.astype(np.float32), 1.2) * DEF
    lab = cv2.cvtColor(rgb, cv2.COLOR_RGB2LAB)
    cl = cv2.createCLAHE(clipLimit=2.2, tileGridSize=(6, 12)).apply(lab[:, :, 0])
    lab2 = lab.copy(); lab2[:, :, 0] = cl
    rgb2 = cv2.cvtColor(lab2, cv2.COLOR_LAB2RGB).astype(np.float32)
    out = src.copy()
    out[:, :, :3] = np.clip(rgb.astype(np.float32) * (1 - m[..., None]) + rgb2 * m[..., None], 0, 255).astype(np.uint8)
    out[: int(H * H0)] = src[: int(H * H0)]
    return out


if __name__ == "__main__":
    src = np.array(Image.open(sys.argv[1]).convert("RGBA"))
    out = musculos(pernas(src))
    Image.fromarray(out).save(sys.argv[2])
